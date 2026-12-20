# Independent complete respondents; shared scoring contract from 09C.
.aff_factor_corr <- function(z,lev,correlation,npd,correct) {
  a <- .aff_rel_one(z,lev,correlation,FALSE,npd,correct)
  if(correlation=='pearson'&&a$minimum_eigenvalue<=1e-8&&npd=='smooth') {
    a$correlation <- psych::cor.smooth(a$raw_correlation); a$repaired <- TRUE; a$repair_max <- max(abs(a$correlation-a$raw_correlation))
  }
  a[c('correlation','raw_correlation','minimum_eigenvalue','repaired','repair_max')]
}
.aff_factor_smc_eigen <- function(R) {
  # Reduced correlation matrix using squared multiple correlations as communalities.
  smc <- 1-1/diag(solve(R)); diag(R) <- pmin(1,pmax(0,smc))
  eigen(R,symmetric=TRUE,only.values=TRUE)$values
}

#' Exploratory factor analysis and permutation parallel analysis
#' @param data Data frame or metadata-aware form, independent respondents only.
#' @param items Distinct item names.
#' @param nfactors Requested factor count; never overwritten by parallel analysis.
#' @param levels Named list of explicitly ordered response levels; ordered factors
#'  retain their levels.
#' @param reverse Explicit reverse-scored item names.
#' @param correlation Correlation family. Polychoric items must have equal numbers of
#'  declared categories.
#' @param extraction MINRES or ULS via psych.
#' @param rotation Oblimin, varimax or none. One factor is unrotated.
#' @param npd Reject non-positive definite matrices or explicitly authorize smoothing.
#' @param correct Nonnegative continuity correction for ordinal cells.
#' @param parallel_B Number of independent column permutations; zero disables.
#' @param quantile Quantile of null reduced-matrix eigenvalues.
#' @param min_success Minimum successful fraction for parallel summaries.
#' @param seed Optional local seed.
#' @return An agri_form_efa result with fit, pattern and structure loadings,
#'  communalities, correlations and optional parallel results.
#' @details The parallel procedure uses squared multiple correlations on the diagonal of
#'  the correlation matrix and independently permutes each item, preserving margins. It
#'  is a reduced-matrix factor retention aid, not the psych fa.parallel algorithm.
#'  Retains consecutive leading dimensions exceeding their null quantile as a
#'  descriptive suggestion. Complete cases; no survey design or automatic item
#'  deletion. EFA fit inference based on ordinal correlation matrices is not equivalent
#'  to WLSMV CFA. Small sample and sparse categories may yield unstable estimates.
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
#' if (requireNamespace("psych", quietly = TRUE)) {
#'   # Example 1: one-factor EFA on polychoric correlations
#'   fit <- form_efa(items, paste0("q", 1:6), nfactors = 1)
#'   fit
#'   # Example 2: Pearson route with varimax rotation
#'   form_efa(items, paste0("q", 1:6), nfactors = 2,
#'            correlation = "pearson", rotation = "varimax")
#'   # Example 3: permutation parallel analysis
#'   form_efa(items, paste0("q", 1:6), correlation = "pearson",
#'            parallel_B = 10, seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_efa <- function(data,items,nfactors=1L,levels=list(),reverse=character(),
                     correlation=c('polychoric','tetrachoric','pearson'),
                     extraction=c('minres','uls'),rotation=c('oblimin','varimax','none'),
                     npd=c('error','smooth'),correct=.5,parallel_B=0L,quantile=.95,
                     min_success=.8,seed=123L) {
  .aff_require('psych','exploratory factor analysis')
  correlation <- match.arg(correlation); extraction <- match.arg(extraction); rotation <- match.arg(rotation); npd <- match.arg(npd)
  nfactors <- .aff_ca_resample_int(nfactors,'nfactors'); B <- .aff_ca_resample_int(parallel_B,'parallel_B',0L)
  if(B==1L) .aff_abort('parallel_B must be zero or at least two.')
  .aff_ca_probability(quantile,'quantile'); .aff_ca_probability(min_success,'min_success',open=FALSE)
  if(min_success<=0||!is.numeric(correct)||length(correct)!=1L||!is.finite(correct)||correct<0) .aff_abort('Invalid success fraction or correction.')
  .aff_ca_seed(seed)
  if(inherits(data,'agri_form_design')) .aff_abort('Complex survey factor models are not supported.')
  a <- .aff_rel_scores(data,items,levels,reverse,correlation!='pearson'); z <- a$z; p <- ncol(z); n <- nrow(z)
  df <- ((p-nfactors)^2-p-nfactors)/2
  if(p<3L||nfactors>=p||df<0||n<=p) .aff_abort('Insufficient items, model degrees of freedom or complete respondents for this implementation; not a power criterion.')
  if(correlation=='polychoric'&&any(lengths(a$levels)!=lengths(a$levels)[1L])) .aff_abort('Polychoric EFA currently requires the same number of declared categories per item.')
  c0 <- .aff_ca_capture_draw(function() .aff_factor_corr(z,a$levels,correlation,npd,correct))
  if(is.null(c0$value)) .aff_abort(c0$error)
  R <- c0$value$correlation
  if(.aff_rel_matrix(R)<=1e-8) .aff_abort('Factor analysis requires a sufficiently positive definite matrix.')
  actual_rotation <- if(nfactors==1L) 'none' else rotation
  if(actual_rotation=='oblimin') .aff_require('GPArotation','oblique rotation')
  cap <- .aff_ca_with_seed(seed,function() .aff_ca_capture_draw(function() psych::fa(R,nfactors=nfactors,n.obs=n,fm=extraction,rotate=actual_rotation,SMC=TRUE)))
  if(is.null(cap$value)) .aff_abort(cap$error)
  fit <- cap$value; L <- as.matrix(unclass(fit$loadings)); Phi <- if(is.null(fit$Phi)) diag(nfactors) else as.matrix(fit$Phi)
  dimnames(Phi) <- list(colnames(L),colnames(L))
  h <- diag(L%*%Phi%*%t(L)); u <- as.numeric(fit$uniquenesses)
  if(length(u)!=p||!all(dim(L)==c(p,nfactors))) .aff_abort('Unexpected factor engine dimensions.')
  admissible <- !isFALSE(fit$converged)&&all(is.finite(c(L,Phi,h,u)))&&all(u>0)&&all(h>=-1e-8&h<1)&&min(eigen(Phi,symmetric=TRUE,only.values=TRUE)$values)>0
  loadings <- data.frame(item=rep(rownames(L),times=ncol(L)),factor=rep(colnames(L),each=nrow(L)),loading=as.vector(L),structure=as.vector(L%*%Phi))
  parallel <- NULL; log <- NULL
  if(B>0L) {
    obs <- .aff_factor_smc_eigen(R)
    draws <- .aff_ca_with_seed(seed,function() lapply(seq_len(B),function(i) .aff_ca_capture_draw(function() {
      zz <- as.data.frame(lapply(z,function(v) sample(v,length(v),replace=FALSE)),check.names=FALSE)
      rr <- .aff_factor_corr(zz,a$levels,correlation,npd,correct)
      if(.aff_rel_matrix(rr$correlation)<=1e-8) .aff_abort('Non-positive definite permuted correlation.')
      list(eigen=.aff_factor_smc_eigen(rr$correlation),repaired=rr$repaired)
    })))
    ok <- vapply(draws,function(v)!is.null(v$value),logical(1)); crit <- rep(NA_real_,p)
    if(sum(ok)>=max(2L,ceiling(B*min_success))) {
      M <- vapply(draws[ok],function(v)v$value$eigen,numeric(p)); crit <- apply(M,1,stats::quantile,probs=quantile,names=FALSE)
    }
    pass <- obs>crit; suggested <- if(anyNA(pass)) NA_integer_ else sum(cumprod(as.integer(pass)))
    parallel <- data.frame(axis=seq_len(p),observed=obs,null_quantile=crit,exceeds=pass)
    log <- data.frame(replicate=seq_len(B),success=ok,error=vapply(draws,`[[`,character(1),'error'),warning=vapply(draws,`[[`,character(1),'warning'),repaired=vapply(draws,function(v)if(is.null(v$value))NA else v$value$repaired,logical(1)))
  } else suggested <- NA_integer_
  structure(list(fit=fit,loadings=loadings,communality=data.frame(item=rownames(L),communality=h,uniqueness=u),
    factor_correlation=Phi,correlation=R,raw_correlation=c0$value$raw_correlation,parallel=parallel,replicate_log=log,
    metadata=list(n_total=a$n_total,n_complete=n,n_items=p,nfactors=nfactors,df=df,correlation=correlation,extraction=extraction,rotation=actual_rotation,
      npd=npd,repaired=c0$value$repaired,repair_max=c0$value$repair_max,minimum_eigenvalue=c0$value$minimum_eigenvalue,correct=correct,
      admissible=admissible,engine_convergence=if(is.null(fit$converged)) NA else isTRUE(fit$converged),warning=cap$warning,correlation_warning=c0$warning,parallel_B=B,parallel_quantile=quantile,parallel_suggested=suggested,min_success=min_success,seed=seed)),class='agri_form_efa')
}

.aff_factor_model <- function(constructs) {
  .aff_quality_named(constructs,'constructs')
  if(!length(constructs)||any(!vapply(constructs,function(v)is.character(v)&&length(v)>=3L&&!anyNA(v)&&!anyDuplicated(v),logical(1)))) .aff_abort('Each construct requires at least three distinct indicators.')
  items <- unlist(constructs,use.names=FALSE); nm <- c(names(constructs),items)
  if(anyDuplicated(nm)||any(!grepl('^[A-Za-z][A-Za-z0-9_.]*$',nm))||any(make.names(nm)!=nm)) .aff_abort('Use distinct syntactic construct and item names; cross-loadings are unsupported.')
  list(items=items,syntax=paste(vapply(names(constructs),function(v)paste(v,'=~',paste(constructs[[v]],collapse=' + ')),character(1)),collapse='\n'))
}
.aff_factor_data <- function(data,items,levels,reverse,group=NULL) {
  if(inherits(data,'agri_form_design')||(inherits(data,'agri_form_data')&&!is.null(data$design))) .aff_abort('Complex survey factor models are not supported.')
  d <- .aff_quality_data(data); n_total <- nrow(d)
  if(!is.null(group)) {
    if(!is.character(group)||length(group)!=1L||is.na(group)||group%in%items) .aff_abort('Invalid group column.')
    .aff_quality_columns(d,group,'group'); d <- d[!is.na(d[[group]]),,drop=FALSE]
  }
  rownames(d) <- NULL # stable positional mapping after excluding missing group
  a <- .aff_rel_scores(d,items,levels,reverse,TRUE); z <- a$z
  for(j in items) {
    if(!identical(sort(unique(z[[j]])),as.numeric(seq_along(a$levels[[j]])))) .aff_abort('Declared category absent: ',j)
    z[[j]] <- ordered(z[[j]],levels=seq_along(a$levels[[j]]))
  }
  if(!is.null(group)) {
    z[[group]] <- factor(d[[group]][match(rownames(z),rownames(d))]); z[[group]] <- droplevels(z[[group]])
    if(nlevels(z[[group]])<2L) .aff_abort('At least two groups required.')
    if(any(lengths(a$levels)<3L)) .aff_abort('Invariance sequence currently requires at least three categories per item; binary identification differs.')
    for(g in levels(z[[group]])) {
      sub <- z[z[[group]]==g,items,drop=FALSE]
      if(nrow(sub)<=length(items)||any(vapply(sub,function(v)any(table(v)==0),logical(1)))) .aff_abort('Insufficient complete cases or absent categories within group: ',g)
    }
  } else if(nrow(z)<=length(items)) .aff_abort('More complete respondents than items required here; not a sample-size recommendation.')
  list(z=z,n_total=n_total,n_complete=nrow(z),levels=a$levels)
}
.aff_factor_fit_metrics <- function(fit) {
  ids <- c('chisq','df','pvalue','cfi','tli','rmsea','rmsea.ci.lower','rmsea.ci.upper','srmr',
           'chisq.scaled','df.scaled','pvalue.scaled','cfi.scaled','tli.scaled','rmsea.scaled','rmsea.ci.lower.scaled','rmsea.ci.upper.scaled',
           'cfi.robust','tli.robust','rmsea.robust','rmsea.ci.lower.robust','rmsea.ci.upper.robust')
  # Request only the reported measures: an unrestricted fitMeasures() call
  # recomputes every index and, for threshold-restricted (invariance) fits,
  # leaks lavaan's robust-measures warning on every call. Robust indices are
  # unavailable (NA) for such fits; capture that warning instead of leaking
  # it, keeping the same NA estimates and recording it as an attribute.
  robust <- grep('\\.robust$',ids,value=TRUE); plain <- setdiff(ids,robust)
  f <- lavaan::fitMeasures(fit,plain)
  cap <- .aff_ca_capture_draw(function() lavaan::fitMeasures(fit,robust))
  r <- if(is.null(cap$value)) stats::setNames(rep(NA_real_,length(robust)),robust) else cap$value
  out <- data.frame(metric=ids,estimate=unname(c(f,r)[ids]))
  attr(out,'warning') <- cap$warning
  out
}
.aff_factor_admissible <- function(fit) isTRUE(lavaan::lavInspect(fit,'converged'))&&isTRUE(lavaan::lavInspect(fit,'post.check'))
.aff_factor_coefficients <- function(fit) {
  # Free-parameter estimates as a named numeric vector, identical in order and
  # labels to lavaan's coef method. stats::coef() cannot reach that S4 method
  # unless lavaan is attached (it falls through to coef.default, which errors
  # on the S4 object), so the adapter exposes the values directly.
  pt <- lavaan::parameterTable(fit); free <- pt[pt$free>0,,drop=FALSE]
  free <- free[order(free$free),,drop=FALSE]
  stats::setNames(as.numeric(free$est),paste0(free$lhs,free$op,free$rhs))
}
.aff_factor_matrix_long <- function(m) {
  m <- as.matrix(m); data.frame(construct1=rep(rownames(m),ncol(m)),construct2=rep(colnames(m),each=nrow(m)),estimate=as.vector(m))
}

#' Confirmatory factor analysis for explicitly ordered indicators
#' @param data Data frame or metadata-aware form, independent respondents only.
#' @param constructs Named list of nonoverlapping constructs, each with at least three
#'  indicators and syntactic names.
#' @param levels Named list of explicitly ordered response levels; ordered factors
#'  retain their levels.
#' @param reverse Explicit reverse-scored item names.
#' @param estimator WLSMV or DWLS. Different test statistics and standard errors.
#' @param validity Request AVE and HTMT2 via semTools when the fit is admissible.
#' @return An agri_form_cfa result with lavaan fit, named free-parameter coefficients
#'  (accessible without S4 dispatch on the fit), fit indices, standardized parameters,
#'  and optional validity diagnostics.
#' @details Single-group first-order correlated factors, simple structure, complete
#'  cases and theta parameterization. WLSMV estimates using DWLS and adjusts standard
#'  errors and test statistics. Conventional, scaled and robust indices are separately
#'  labeled. AVE and HTMT2 do not establish validity. No automatic cutoff decisions or
#'  modification indices. No survey weights, cross-loadings, or mixed
#'  continuous/ordinal model.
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
#' if (requireNamespace("lavaan", quietly = TRUE)) {
#'   constructs <- list(Access = paste0("q", 1:3),
#'                      Usefulness = paste0("q", 4:6))
#'   # Example 1: ordinal CFA without validity indices
#'   fit <- form_cfa(items, constructs, validity = FALSE)
#'   fit
#'   # Example 2: DWLS estimator
#'   form_cfa(items, constructs, estimator = "DWLS", validity = FALSE)
#'   # Example 3: validity indices via semTools when available
#'   if (requireNamespace("semTools", quietly = TRUE)) {
#'     form_cfa(items, constructs, validity = TRUE)
#'   }
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_cfa <- function(data,constructs,levels=list(),reverse=character(),estimator=c('WLSMV','DWLS'),validity=TRUE) {
  .aff_require('lavaan','ordinal CFA'); estimator <- match.arg(estimator)
  if(!is.logical(validity)||length(validity)!=1L||is.na(validity)) .aff_abort('validity must be logical.')
  m <- .aff_factor_model(constructs); a <- .aff_factor_data(data,m$items,levels,reverse)
  cap <- .aff_ca_capture_draw(function() lavaan::cfa(m$syntax,data=a$z,ordered=m$items,estimator=estimator,std.lv=TRUE,parameterization='theta'))
  if(is.null(cap$value)) .aff_abort(cap$error)
  fit <- cap$value; converged <- isTRUE(lavaan::lavInspect(fit,'converged')); admissible <- .aff_factor_admissible(fit)
  metrics <- if(converged) .aff_factor_fit_metrics(fit) else NULL
  pe <- if(converged) lavaan::standardizedSolution(fit) else NULL
  loads <- if(converged) pe[pe$op=='=~',,drop=FALSE] else NULL
  av <- ht <- NULL; valid_log <- NULL
  if(validity&&admissible) {
    .aff_require('semTools','AVE and HTMT')
    v1 <- .aff_ca_capture_draw(function() semTools::AVE(fit))
    if(!is.null(v1$value)) av <- data.frame(construct=names(v1$value),estimate=as.numeric(v1$value))
    v2 <- if(length(constructs)>1L) .aff_ca_capture_draw(function() semTools::htmt(m$syntax,data=a$z,ordered=m$items,absolute=TRUE,htmt2=TRUE)) else list(value=NULL,error=NA_character_,warning=NA_character_)
    if(!is.null(v2$value)) ht <- .aff_factor_matrix_long(v2$value)
    valid_log <- data.frame(metric=c('AVE','HTMT2'),error=c(v1$error,v2$error),warning=c(v1$warning,v2$warning))
  }
  # lavaan::residuals, not stats::residuals: the S4 method is unreachable
  # through the stats generic unless lavaan is attached.
  rc <- if(converged) .aff_ca_capture_draw(function() lavaan::residuals(fit,type='raw')$cov) else list(value=NULL,error=NA_character_,warning=NA_character_)
  residuals <- if(is.matrix(rc$value)) { q <- .aff_factor_matrix_long(rc$value); names(q)[1:2] <- c('item1','item2'); q } else NULL
  counts <- do.call(rbind,lapply(m$items,function(j) data.frame(item=j,score=seq_along(a$levels[[j]]),n=as.integer(table(a$z[[j]])))))
  fc <- if(admissible) .aff_factor_matrix_long(lavaan::lavInspect(fit,'cor.lv')) else NULL
  structure(list(fit=fit,syntax=m$syntax,coefficients=if(converged) .aff_factor_coefficients(fit) else NULL,fit_indices=metrics,parameters=pe,loadings=loads,ave=av,htmt=ht,factor_correlations=fc,residuals=residuals,category_counts=counts,validity_log=valid_log,
    metadata=list(n_total=a$n_total,n_complete=a$n_complete,n_items=length(m$items),constructs=constructs,estimator=estimator,parameterization='theta',converged=converged,admissible=admissible,warning=cap$warning,residual_error=rc$error,residual_warning=rc$warning,validity_requested=validity)),class='agri_form_cfa')
}

#' Sequential ordinal measurement invariance with Wu and Estabrook identification
#' @param data Data frame or metadata-aware form, independent respondents only.
#' @param constructs Named list of nonoverlapping constructs, each with at least three
#'  indicators and syntactic names.
#' @param group Grouping column; at least two complete groups.
#' @param levels Named list of explicitly ordered response levels; ordered factors
#'  retain their levels.
#' @param reverse Explicit reverse-scored item names.
#' @param strict Also fit residual equality stage.
#' @return An agri_form_invariance result with fitted stages, log, fit indices and
#'  nested comparisons.
#' @details Uses semTools measEq.syntax and Wu and Estabrook (2016) identification,
#'  WLSMV, theta, standardized latent identification. Every item must have at least
#'  three declared categories present in each group. Threshold, loading and intercept
#'  constraints are cumulative; the optional residual stage follows. No test when
#'  degrees of freedom do not increase. Stops at nonconvergence or inadmissibility.
#'  Does not declare invariance automatically or compare latent means. No automatic
#'  partial invariance or survey inference.
#' @export
#' @examples
#' set.seed(42)
#' n <- 200
#' latent1 <- rnorm(n)
#' latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   base <- if (j <= 3) latent1 else latent2
#'   ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("lavaan", quietly = TRUE)) {
#'   constructs <- list(Access = paste0("q", 1:3),
#'                      Usefulness = paste0("q", 4:6))
#'   # Example 1: sequential ordinal invariance across regions
#'   fit <- form_invariance(items, constructs, "region")
#'   fit
#'   # Example 2: plain-language summary of the stages
#'   interpret(fit)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_invariance <- function(data,constructs,group,levels=list(),reverse=character(),strict=FALSE) {
  .aff_require('lavaan','measurement invariance'); .aff_require('semTools','ordinal identification')
  if(!is.logical(strict)||length(strict)!=1L||is.na(strict)) .aff_abort('strict must be logical.')
  if(!is.character(group)||length(group)!=1L||is.na(group)) .aff_abort('A grouping column is required.')
  m <- .aff_factor_model(constructs); if(is.character(group)&&length(group)==1L&&!is.na(group)&&group%in%names(constructs)) .aff_abort('Group name conflicts with construct.')
  a <- .aff_factor_data(data,m$items,levels,reverse,group)
  stages <- list(configural=character(),thresholds='thresholds',loadings=c('thresholds','loadings'),intercepts=c('thresholds','loadings','intercepts'))
  if(strict) stages$residuals <- c(stages$intercepts,'residuals')
  fits <- list(); indices <- list(); logs <- list(); comparisons <- list(); prev <- NULL; prev_name <- NULL
  for(s in names(stages)) {
    cap <- .aff_ca_capture_draw(function() semTools::measEq.syntax(configural.model=m$syntax,data=a$z,ordered=m$items,group=group,estimator='WLSMV',parameterization='theta',ID.fac='std.lv',ID.cat='Wu.Estabrook.2016',group.equal=stages[[s]],return.fit=TRUE))
    fit <- cap$value; conv <- !is.null(fit)&&isTRUE(lavaan::lavInspect(fit,'converged')); adm <- conv&&.aff_factor_admissible(fit)
    logs[[s]] <- data.frame(stage=s,converged=conv,admissible=adm,error=cap$error,warning=cap$warning)
    if(!is.null(fit)) fits[[s]] <- fit
    if(conv) {
      ix <- .aff_factor_fit_metrics(fit); ix$stage <- s; indices[[s]] <- ix
    }
    if(adm&&!is.null(prev)) {
      v <- function(f,k) unname(lavaan::fitMeasures(f,k)); dd <- v(fit,'df')-v(prev,'df')
      lr <- if(is.finite(dd)&&dd>0) .aff_ca_capture_draw(function() lavaan::lavTestLRT(prev,fit)) else list(value=NULL,error='No positive degrees-of-freedom increment; independent test unavailable.',warning=NA_character_)
      pval <- if(is.null(lr$value)||!'Pr(>Chisq)'%in%names(lr$value)) NA_real_ else utils::tail(lr$value[['Pr(>Chisq)']],1)
      stat <- if(is.null(lr$value)||!'Chisq diff'%in%names(lr$value)) NA_real_ else utils::tail(lr$value[['Chisq diff']],1)
      comparisons[[s]] <- data.frame(previous=prev_name,stage=s,df_diff=dd,chisq_diff=stat,p_value=pval,
        delta_cfi_scaled=v(fit,'cfi.scaled')-v(prev,'cfi.scaled'),delta_rmsea_scaled=v(fit,'rmsea.scaled')-v(prev,'rmsea.scaled'),delta_srmr=v(fit,'srmr')-v(prev,'srmr'),error=lr$error,warning=lr$warning)
    }
    if(!adm) break
    prev <- fit; prev_name <- s
  }
  structure(list(fits=fits,fit_indices=do.call(rbind,indices),stage_log=do.call(rbind,logs),comparisons=do.call(rbind,comparisons),group_counts=data.frame(group=names(table(a$z[[group]])),n=as.integer(table(a$z[[group]]))),metadata=list(n_total=a$n_total,n_complete=a$n_complete,group=group,estimator='WLSMV',identification='Wu.Estabrook.2016',planned_stages=names(stages),strict=strict)),class='agri_form_invariance')
}

#' Factor loadings, CFA diagram and parallel analysis plots
#' @param x An agri_form_efa or agri_form_cfa result.
#' @param type Loadings, parallel analysis (EFA) or simplified diagram (CFA).
#' @param language English or Brazilian Portuguese.
#' @return Editable ggplot2 object.
#' @details The CFA diagram depicts standardized measurement loadings only; thresholds,
#'  residuals and factor covariances are omitted. The EFA loadings plot shows the
#'  pattern matrix. Parallel analysis plots the observed and permutation quantile of
#'  the reduced matrix eigenvalues.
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
#' if (requireNamespace("ggplot2", quietly = TRUE) &&
#'     requireNamespace("psych", quietly = TRUE)) {
#'   efa <- form_efa(items, paste0("q", 1:6), nfactors = 1,
#'                   correlation = "pearson", parallel_B = 10, seed = 42)
#'   # Example 1: loadings plot
#'   form_plot_factor(efa, "loadings")
#'   # Example 2: parallel analysis plot
#'   form_plot_factor(efa, "parallel")
#'   # Example 3: CFA diagram when lavaan is available
#'   if (requireNamespace("lavaan", quietly = TRUE)) {
#'     cfa <- form_cfa(items, list(Access = paste0("q", 1:3),
#'                                 Usefulness = paste0("q", 4:6)),
#'                     validity = FALSE)
#'     form_plot_factor(cfa, "diagram")
#'   }
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_plot_factor <- function(x,type=c('loadings','parallel','diagram'),language=c('en','pt-BR')) {
  .aff_require('ggplot2','factor graphics'); type <- match.arg(type); language <- .aff_language(language); tr <- function(en,pt).aff_tr(language,en,pt)
  if(!inherits(x,c('agri_form_efa','agri_form_cfa'))) .aff_abort('Supply an EFA or CFA result.')
  if(type=='parallel') {
    if(is.null(x$parallel)) .aff_abort('Parallel analysis unavailable.')
    d <- rbind(data.frame(axis=x$parallel$axis,value=x$parallel$observed,series=tr('Observed','Observado')),data.frame(axis=x$parallel$axis,value=x$parallel$null_quantile,series=tr('Permutation quantile','Quantil de permuta\u00e7\u00e3o')))
    return(ggplot2::ggplot(d,ggplot2::aes(x=.data$axis,y=.data$value,colour=.data$series))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::labs(x=tr('Dimension','Dimens\u00e3o'),y=tr('Reduced-matrix eigenvalue','Autovalor da matriz reduzida'),colour=NULL)+ggplot2::theme_minimal())
  }
  if(is.null(x$loadings)) .aff_abort('Loadings unavailable.')
  d <- if(inherits(x,'agri_form_cfa')) data.frame(item=x$loadings$rhs,factor=x$loadings$lhs,loading=x$loadings$est.std) else x$loadings
  if(type=='diagram') {
    if(!inherits(x,'agri_form_cfa')) .aff_abort('Diagram is restricted to simple CFA models.')
    d$iy <- rev(seq_len(nrow(d))); f <- data.frame(factor=unique(d$factor)); f$fy <- vapply(f$factor,function(v)mean(d$iy[d$factor==v]),numeric(1)); d$fy <- f$fy[match(d$factor,f$factor)]
    d$label <- formatC(d$loading,digits=2,format='f',decimal.mark=tr('.',',')); d$mid <- (d$fy+d$iy)/2
    return(ggplot2::ggplot(d)+ggplot2::geom_segment(ggplot2::aes(x=.15,y=.data$fy,xend=.85,yend=.data$iy),arrow=grid::arrow(length=grid::unit(2,'mm')),colour='grey45')+ggplot2::geom_label(data=f,ggplot2::aes(x=0,y=.data$fy,label=.data$factor),inherit.aes=FALSE)+ggplot2::geom_label(ggplot2::aes(x=1,y=.data$iy,label=.data$item))+ggplot2::geom_label(ggplot2::aes(x=.5,y=.data$mid,label=.data$label),size=3)+ggplot2::coord_cartesian(xlim=c(-.2,1.2))+ggplot2::theme_void()+ggplot2::labs(title=tr('Standardized measurement loadings','Cargas de mensura\u00e7\u00e3o padronizadas'),caption=tr('Thresholds, residuals and factor covariances omitted.','Limiares, res\u00edduos e covari\u00e2ncias fatoriais omitidos.')))
  }
  ggplot2::ggplot(d,ggplot2::aes(x=.data$loading,y=.data$item))+ggplot2::geom_vline(xintercept=0,colour='grey70')+ggplot2::geom_point(colour='#0072B2')+ggplot2::facet_wrap(~factor)+ggplot2::theme_minimal()+ggplot2::labs(x=tr('Loading','Carga fatorial'),y=NULL)
}

#' @export
interpret.agri_form_efa <- function(x,language=c('en','pt-BR'),...) {
  tr <- function(en,pt).aff_tr(.aff_language(language),en,pt)
  c(sprintf(tr('Exploratory model: %d factors, %d complete respondents.','Modelo explorat\u00f3rio: %d fatores, %d respondentes completos.'),x$metadata$nfactors,x$metadata$n_complete),if(!x$metadata$admissible)tr('Potentially inadmissible solution; review before interpretation.','Solu\u00e7\u00e3o potencialmente inadmiss\u00edvel; revisar antes de interpretar.'),tr('Parallel analysis is a descriptive retention aid, not proof of dimensionality. Independent confirmation is recommended.','A an\u00e1lise paralela orienta a reten\u00e7\u00e3o; n\u00e3o comprova dimensionalidade. Recomenda-se confirma\u00e7\u00e3o independente.'))
}
#' @export
interpret.agri_form_cfa <- function(x,language=c('en','pt-BR'),...) {
  tr <- function(en,pt).aff_tr(.aff_language(language),en,pt)
  c(sprintf(tr('Ordinal CFA: %s, %d complete respondents.','AFC ordinal: %s, %d respondentes completos.'),x$metadata$estimator,x$metadata$n_complete),if(!x$metadata$admissible)tr('Nonconvergence or inadmissible estimates; validity indices withheld.','N\u00e3o converg\u00eancia ou estimativas inadmiss\u00edveis; \u00edndices de validade n\u00e3o apresentados.'),tr('Review fit indices, uncertainty, residuals and substantive validity jointly; AVE and HTMT2 are descriptive.','Avalie conjuntamente ajuste, incerteza, res\u00edduos e validade substantiva; AVE e HTMT2 s\u00e3o descritivos.'))
}
#' @export
interpret.agri_form_invariance <- function(x,language=c('en','pt-BR'),...) {
  tr <- function(en,pt).aff_tr(.aff_language(language),en,pt)
  c(tr('Ordinal invariance uses Wu and Estabrook identification; comparisons use nested tests when degrees of freedom increase.','A invari\u00e2ncia ordinal utiliza identifica\u00e7\u00e3o de Wu e Estabrook; as compara\u00e7\u00f5es usam testes aninhados quando aumentam os graus de liberdade.'),tr('No automatic invariance or group mean comparison decision. Inspect all stages, changes in fit and substantive implications.','Sem decis\u00e3o autom\u00e1tica de invari\u00e2ncia ou compara\u00e7\u00e3o de m\u00e9dias de grupos. Examine as etapas, mudan\u00e7as de ajuste e implica\u00e7\u00f5es substantivas.'))
}
