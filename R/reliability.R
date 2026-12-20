# Explicit scoring and complete-case estimands for independent respondents.
.aff_rel_scores <- function(data,items,levels,reverse,ordinal) {
  if(inherits(data,"agri_form_data") && !is.null(data$design)) .aff_abort("Reliability with a complex survey design is not supported.")
  d <- .aff_quality_data(data); .aff_quality_columns(d,items,"scale items")
  if(length(items)<2L) .aff_abort("At least two items are required.")
  .aff_quality_named(levels,"levels")
  if(!all(names(levels)%in%items)||!is.character(reverse)||anyNA(reverse)||anyDuplicated(reverse)||!all(reverse%in%items)) .aff_abort("Invalid levels or reverse keys.")
  lev <- stats::setNames(vector("list",length(items)),items)
  z <- lapply(items,function(j) {
    x <- d[[j]]; v <- levels[[j]]
    if(is.null(v)&&is.ordered(x)) v <- base::levels(x)
    if(is.null(v)&&is.numeric(x)&&!ordinal&&!j%in%reverse) {
      if(any(!is.na(x)&!is.finite(x))) .aff_abort("Nonfinite item: ",j)
      return(as.numeric(x))
    }
    if(is.null(v)) .aff_abort("Explicit ordered levels required: ",j)
    if(!is.atomic(v)||!is.null(dim(v))||length(v)<2L||anyNA(v)||anyDuplicated(as.character(v))) .aff_abort("Invalid ordered levels: ",j)
    v <- as.character(v); y <- match(as.character(x),v)
    if(any(!is.na(x)&is.na(y))) .aff_abort("Undeclared item response: ",j)
    lev[j] <<- list(v)
    if(j%in%reverse) y <- length(v)+1L-y
    as.numeric(y)
  }); names(z) <- items; z <- as.data.frame(z,check.names=FALSE)
  ok <- stats::complete.cases(z)
  if(sum(ok)<3L) .aff_abort("At least three complete respondents are required; this is a computational minimum, not a sample-size recommendation.")
  list(z=z[ok,,drop=FALSE],n_total=nrow(z),missing=colSums(is.na(z)),levels=lev)
}
.aff_rel_alpha <- function(S) {
  k <- ncol(S); den <- sum(S)
  if(k<2L||!is.finite(den)||den<=sqrt(.Machine$double.eps)*sum(diag(S))) return(NA_real_)
  k/(k-1)*(1-sum(diag(S))/den)
}
.aff_rel_matrix <- function(R) {
  if(!is.matrix(R)||any(!is.finite(R))||max(abs(R-t(R)))>1e-7||max(abs(diag(R)-1))>1e-7||max(abs(R))>1+1e-7) .aff_abort("Invalid correlation matrix from engine.")
  min(eigen(R,symmetric=TRUE,only.values=TRUE)$values)
}
.aff_rel_one <- function(z,lev,correlation,omega,npd,correct) {
  k <- ncol(z); n <- nrow(z)
  if(any(vapply(z,function(x) length(unique(x))<2L,logical(1)))) .aff_abort("Constant item in complete respondents.")
  S <- stats::cov(z); P <- stats::cor(z); R <- P; rawR <- P
  ordinal <- correlation!="pearson"
  if(ordinal) {
    for(j in names(z)) if(!identical(sort(unique(z[[j]])),as.numeric(seq_along(lev[[j]])))) .aff_abort("Declared category absent in complete respondents: ",j)
    if(correlation=="tetrachoric"&&any(lengths(lev)!=2L)) .aff_abort("Tetrachoric correlation requires exactly two categories per item.")
    rawR <- if(correlation=="tetrachoric") psych::tetrachoric(z,smooth=FALSE,correct=correct)$rho else psych::polychoric(z,smooth=FALSE,global=TRUE,correct=correct)$rho
    dimnames(rawR) <- list(names(z),names(z)); R <- rawR
  }
  eig <- .aff_rel_matrix(R); repaired <- FALSE
  if(eig<=1e-8 && (ordinal||omega)) {
    if(npd=="error") .aff_abort("Correlation matrix not sufficiently positive definite; inspect categories or choose npd='smooth' explicitly.")
    R <- psych::cor.smooth(R); dimnames(R) <- list(names(z),names(z)); repaired <- TRUE
    if(.aff_rel_matrix(R)<=0) .aff_abort("Smoothing did not yield a positive definite matrix.")
  }
  estimates <- c(alpha_raw=.aff_rel_alpha(S),alpha_standardized=.aff_rel_alpha(P))
  if(ordinal) estimates <- c(estimates,alpha_latent=.aff_rel_alpha(R))
  loadings <- NULL; om <- NULL
  if(omega) {
    if(k<3L||n<=k) .aff_abort("One-factor omega requires >=3 items and more complete respondents than items; not sufficient for validity.")
    om <- psych::fa(R,nfactors=1,n.obs=n,rotate="none",fm="minres",SMC=FALSE)
    l <- as.numeric(om$loadings[,1]); u <- as.numeric(om$uniquenesses)
    if(isFALSE(om$converged)||length(l)!=k||length(u)!=k||any(!is.finite(c(l,u)))||any(u<=0)||any(u>1+1e-6)) .aff_abort("Inadmissible or unconverged one-factor model.")
    if(sum(l)<0) l <- -l
    den <- sum(l)^2+sum(u)
    estimates <- c(estimates,stats::setNames(if(den>0) sum(l)^2/den else NA_real_,if(ordinal) "omega_latent_standardized" else "omega_standardized"))
    loadings <- data.frame(item=names(z),loading=l,uniqueness=u,negative_loading=l<0)
  }
  item_stats <- do.call(rbind,lapply(seq_len(k),function(j) {
    rest <- rowSums(z[,-j,drop=FALSE]); r <- if(stats::sd(rest)>0) stats::cor(z[[j]],rest) else NA_real_
    data.frame(item=names(z)[j],item_total_corrected=r,negative_item_total=!is.na(r)&&r<0,alpha_drop=.aff_rel_alpha(S[-j,-j,drop=FALSE]),alpha_standardized_drop=.aff_rel_alpha(P[-j,-j,drop=FALSE]))
  }))
  list(estimates=estimates,item_stats=item_stats,loadings=loadings,correlation=R,raw_correlation=rawR,pearson=P,minimum_eigenvalue=eig,repaired=repaired,repair_max=max(abs(R-rawR)),factor_fit=om)
}

#' Reliability diagnostics for explicitly scored questionnaire scales
#' @param data Data frame or metadata-aware form without complex design.
#' @param items Character vector of distinct scale items.
#' @param levels Named list of ordered response levels; ordered factors retain their
#'  declared levels. Numeric Pearson items may retain original scores.
#' @param reverse Items to reverse using declared ordered levels, never automatically.
#' @param correlation Pearson, polychoric or tetrachoric.
#' @param omega Fit a single-factor MINRES model for standardized omega.
#' @param npd Error or explicitly smooth a non-positive definite correlation matrix.
#' @param correct Nonnegative continuity correction for empty ordinal cells.
#' @param B Number of independent respondent bootstrap draws; zero disables.
#' @param conf_level Percentile interval level.
#' @param seed Optional local random seed.
#' @param min_success Minimum successful fraction for bootstrap summaries.
#' @return An agri_form_reliability object with coefficients, item diagnostics,
#'  correlation matrices, bootstrap intervals and audit log.
#' @details Complete-case analysis on explicitly scored items; semantic absences are
#'  masked. Ordinal alpha and omega concern latent standardized responses, not observed
#'  sums. One-factor omega assumes a suitable congeneric model with uncorrelated
#'  errors. No validity, item deletion or sample adequacy decision follows from these
#'  coefficients. Bootstrap intervals are conditional on successful draws; coverage is
#'  not calibrated.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' latent1 <- rnorm(n)
#' latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   base <- if (j <= 3) latent1 else latent2
#'   ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' # Example 1: reliability of an explicitly scored scale
#' fit <- form_reliability(items, paste0("q", 1:6))
#' fit
#' # Example 2: polychoric correlation route
#' form_reliability(items, paste0("q", 1:6), correlation = "polychoric")
#' # Example 3: bootstrap interval for the coefficients
#' form_reliability(items, paste0("q", 1:6), B = 50, seed = 42)
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_reliability <- function(data,items,levels=list(),reverse=character(),
                             correlation=c("pearson","polychoric","tetrachoric"),omega=FALSE,
                             npd=c("error","smooth"),correct=.5,B=0L,conf_level=.95,seed=123L,min_success=.8) {
  correlation <- match.arg(correlation); npd <- match.arg(npd)
  if(!is.logical(omega)||length(omega)!=1L||is.na(omega)) .aff_abort("omega must be a logical scalar.")
  if(!is.numeric(correct)||length(correct)!=1L||!is.finite(correct)||correct<0) .aff_abort("Invalid continuity correction.")
  B <- .aff_ca_resample_int(B,"B",0L); if(B==1L) .aff_abort("B must be zero or at least two.")
  .aff_ca_probability(conf_level,"conf_level"); .aff_ca_probability(min_success,"min_success",open=FALSE); if(min_success<=0) .aff_abort("min_success must be positive.")
  .aff_ca_seed(seed)
  if(correlation!="pearson"||omega||npd=="smooth") .aff_require("psych","ordinal correlations or model-based reliability")
  a <- .aff_rel_scores(data,items,levels,reverse,correlation!="pearson"); z <- a$z
  one <- function(z) .aff_rel_one(z,a$levels,correlation,omega,npd,correct)
  observed <- .aff_ca_capture_draw(function() one(z))
  if(is.null(observed$value)) .aff_abort(observed$error)
  f <- observed$value; n <- nrow(z); k <- ncol(z)
  f$item_stats$missing <- unname(a$missing[f$item_stats$item]); f$item_stats$reverse_key <- f$item_stats$item%in%reverse
  f$categories <- do.call(rbind,lapply(names(z),function(j) {
    if(is.null(a$levels[[j]])) return(NULL)
    counts <- tabulate(as.integer(z[[j]]),nbins=length(a$levels[[j]])); data.frame(item=j,score=seq_along(counts),label=if(j%in%reverse) rev(a$levels[[j]]) else a$levels[[j]],n=counts,proportion=counts/n)
  }))
  f$sparse_pairs <- if(correlation!="pearson") do.call(rbind,lapply(utils::combn(names(z),2,simplify=FALSE),function(v) {
    t <- table(z[[v[1]]],z[[v[2]]]); data.frame(item1=v[1],item2=v[2],empty_cells=sum(t==0),cells_below_5=sum(t<5),minimum_count=min(t))
  })) else NULL
  f$coefficients <- data.frame(metric=names(f$estimates),estimate=unname(f$estimates),conf_low=NA_real_,conf_high=NA_real_,successful=0L,adequate=FALSE)
  f$replicate_log <- NULL
  if(B>0L) {
    draws <- .aff_ca_with_seed(seed,function() lapply(seq_len(B),function(i) .aff_ca_capture_draw(function() { a <- one(z[sample.int(n,n,replace=TRUE),,drop=FALSE]); a[c("estimates","repaired")] })))
    M <- t(vapply(draws,function(x) if(is.null(x$value)) rep(NA_real_,length(f$estimates)) else unname(x$value$estimates),numeric(length(f$estimates))))
    colnames(M) <- names(f$estimates)
    f$replicate_log <- data.frame(replicate=seq_len(B),success=vapply(draws,function(x)!is.null(x$value),logical(1)),error=vapply(draws,`[[`,character(1),"error"),warning=vapply(draws,`[[`,character(1),"warning"),repaired=vapply(draws,function(x) if(is.null(x$value)) NA else x$value$repaired,logical(1)))
    for(j in seq_len(ncol(M))) {
      ok <- is.finite(M[,j]); f$coefficients$successful[j] <- sum(ok)
      if(sum(ok)>=max(2L,ceiling(B*min_success))) {
        f$coefficients$adequate[j] <- TRUE; q <- stats::quantile(M[ok,j],c((1-conf_level)/2,(1+conf_level)/2),names=FALSE); f$coefficients[j,c("conf_low","conf_high")] <- as.list(q)
      }
    }
    f$draws <- M
  }
  f$metadata <- list(n_total=a$n_total,n_complete=n,n_items=k,correlation=correlation,omega=omega,npd=npd,minimum_eigenvalue=f$minimum_eigenvalue,repaired=f$repaired,repair_max=f$repair_max,correct=correct,B=B,conf_level=conf_level,seed=seed,min_success=min_success,reverse=reverse,missing="complete cases",warning=observed$warning,small_sample_alert=n<=5*k,design_inference=FALSE)
  structure(f,class="agri_form_reliability")
}

#' Composite reliability from an already fitted CFA model
#' @param fit Converged admissible single-level single-group lavaan CFA fit.
#' @param ordinal_scale Use observed ordinal response scale (TRUE) or latent response
#'  scale (FALSE).
#' @return An agri_composite_reliability object. No model is fitted or modified.
#' @details Uses semTools compRelSEM with congeneric loadings; validity and suitability
#'  of the CFA must be assessed separately. Mixed indicator types within a factor are
#'  not supported by the ordinal correction.
#' @export
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
#' @examples
#' if (requireNamespace("lavaan", quietly = TRUE) && requireNamespace("semTools", quietly = TRUE)) {
#'   source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
#'   d <- case_data("scale_confirmation")
#'   f <- form_cfa(d,case_constructs,reverse=c("q4","q8"),validity=FALSE)
#'   form_composite_reliability(f$fit,ordinal_scale=TRUE)
#' }
form_composite_reliability <- function(fit,ordinal_scale=TRUE) {
  .aff_require("lavaan","CFA composite reliability"); .aff_require("semTools","CFA composite reliability")
  if(!is.logical(ordinal_scale)||length(ordinal_scale)!=1L||is.na(ordinal_scale)) .aff_abort("ordinal_scale must be a logical scalar.")
  if(!inherits(fit,"lavaan")||!isTRUE(lavaan::lavInspect(fit,"converged"))||!isTRUE(lavaan::lavInspect(fit,"post.check"))) .aff_abort("A converged admissible lavaan fit is required.")
  if(lavaan::lavInspect(fit,"ngroups")!=1L||lavaan::lavInspect(fit,"nlevels")!=1L) .aff_abort("Only single-group single-level CFA is supported.")
  if(any(lavaan::parameterTable(fit)$op=="~")) .aff_abort("Supply a measurement model, not a structural regression model.")
  v <- semTools::compRelSEM(fit,tau.eq=FALSE,ord.scale=ordinal_scale)
  # semTools >= 0.5.10 returns a named list of lavaan.vector scalars (one per
  # construct, simplify=FALSE by default); older versions returned a named
  # numeric vector. Normalize both shapes to a named numeric vector.
  if(is.list(v)) {
    ok <- length(v)&&!is.null(names(v))&&all(nzchar(names(v)))&&
      all(vapply(v,function(z) is.numeric(z)&&length(z)==1L&&is.null(dim(z)),logical(1)))
    if(!ok) .aff_abort("Unsupported composite reliability output.")
    v <- stats::setNames(vapply(v,function(z) as.numeric(z),numeric(1)),names(v))
  }
  if(!is.numeric(v)||!is.null(dim(v))||!length(v)||is.null(names(v))||any(!nzchar(names(v)))) .aff_abort("Unsupported composite reliability output.")
  v <- stats::setNames(as.numeric(v),names(v)) # drop lavaan.vector header attribute
  structure(list(coefficients=data.frame(construct=names(v),estimate=unname(v)),metadata=list(engine="semTools::compRelSEM",ordinal_scale=ordinal_scale)),class="agri_composite_reliability")
}

#' Plot reliability coefficients or corrected item-total correlations
#' @param x An agri_form_reliability object.
#' @param type Coefficients or items.
#' @param language English or Brazilian Portuguese.
#' @return Editable ggplot object with data and alternate text attributes.
#' @export
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
#' @examples
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   set.seed(32)
#'   z <- rnorm(100)
#'   d <- as.data.frame(lapply(1:4,function(i) z+rnorm(100)))
#'   f <- form_reliability(d,names(d))
#'   form_plot_reliability(f,"items")
#' }
form_plot_reliability <- function(x,type=c("coefficients","items"),language=c("en","pt-BR")) {
  .aff_require("ggplot2","reliability plots"); type <- match.arg(type); language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  if(!inherits(x,"agri_form_reliability")) .aff_abort("Supply a form_reliability result.")
  if(type=="coefficients") {
    z <- x$coefficients; p <- ggplot2::ggplot(z,ggplot2::aes(x=metric,y=estimate))+ggplot2::geom_point(na.rm=TRUE)+ggplot2::geom_errorbar(ggplot2::aes(ymin=conf_low,ymax=conf_high),width=.15,na.rm=TRUE)+ggplot2::labs(x=NULL,y=tr("Coefficient","Coeficiente"))
    alt <- tr("Reliability estimates and available percentile intervals; latent and observed scales differ.","Estimativas de confiabilidade e intervalos percentis dispon\u00edveis; escalas latentes e observadas diferem.")
  } else {
    z <- x$item_stats; p <- ggplot2::ggplot(z,ggplot2::aes(x=item,y=item_total_corrected))+ggplot2::geom_point(na.rm=TRUE)+ggplot2::geom_hline(yintercept=0,linetype=2)+ggplot2::labs(x=NULL,y=tr("Corrected item-total correlation","Correla\u00e7\u00e3o item-total corrigida"))
    alt <- tr("Corrected item-total correlations after explicit scoring.","Correla\u00e7\u00f5es item-total corrigidas ap\u00f3s codifica\u00e7\u00e3o expl\u00edcita.")
  }
  p <- p+ggplot2::coord_flip()+ggplot2::theme_minimal()+ggplot2::labs(caption=alt)
  attr(p,"form_plot_data") <- z; attr(p,"form_alt_text") <- alt; p
}
#' @export
interpret.agri_form_reliability <- function(x,language=c("en","pt-BR"),...) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt); m <- x$metadata
  c(sprintf(tr("%d of %d respondents had complete scored items.","%d de %d respondentes apresentaram itens completos ap\u00f3s codifica\u00e7\u00e3o."),m$n_complete,m$n_total),
    paste(paste(x$coefficients$metric,formatC(x$coefficients$estimate,digits=3,format="f",decimal.mark=tr(".",",")),sep=" = "),collapse="; "),
    tr("Latent-response coefficients do not estimate reliability of the observed sum. Reliability does not establish validity or unidimensionality.","Coeficientes de respostas latentes n\u00e3o estimam a confiabilidade da soma observada. Confiabilidade n\u00e3o estabelece validade nem unidimensionalidade."),
    if(m$repaired) tr("Correlation smoothing was explicitly requested and applied.","Suaviza\u00e7\u00e3o da correla\u00e7\u00e3o solicitada explicitamente e aplicada."),
    if(m$small_sample_alert) tr("Limited information relative to item count; assess stability and category counts. This is not a minimum sample-size rule.","Informa\u00e7\u00e3o limitada em rela\u00e7\u00e3o ao n\u00famero de itens; avalie estabilidade e frequ\u00eancias. N\u00e3o \u00e9 uma regra de tamanho amostral m\u00ednimo."),
    if(m$B>0) tr("Percentile intervals are conditional on successful independent respondent resampling; coverage is not calibrated.","Intervalos percentis condicionados \u00e0 reamostragem bem-sucedida de respondentes independentes; cobertura n\u00e3o calibrada."))
}
#' @export
interpret.agri_composite_reliability <- function(x,language=c("en","pt-BR"),...) {
  language <- .aff_language(language); .aff_tr(language,"Composite reliability is conditional on the supplied CFA model; assess its fit and assumptions separately.","A confiabilidade composta \u00e9 condicionada ao modelo AFC fornecido; avalie separadamente seu ajuste e pressupostos.")
}
