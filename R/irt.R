# IRT adapters. No automatic item removal, recoding or engine fallback.
.aff_irt_data <- function(data,items,levels,reverse) {
  if(inherits(data,'agri_form_design')||(inherits(data,'agri_form_data')&&!is.null(data$design))) .aff_abort('Complex survey IRT is not supported.')
  a <- .aff_rel_scores(data,items,levels,reverse,TRUE)
  z <- a$z; p <- ncol(z); n <- nrow(z)
  if(p<3L||n<=p) .aff_abort('This implementation requires at least three items and more complete respondents than items; this is not a sample-size recommendation.')
  counts <- do.call(rbind,lapply(items,function(j) {
    k <- length(a$levels[[j]]); ct <- tabulate(as.integer(z[[j]]),nbins=k)
    if(any(ct==0L)) .aff_abort('Declared category absent: ',j)
    data.frame(item=j,score=seq_len(k)-1L,label=if(j%in%reverse) rev(a$levels[[j]]) else a$levels[[j]],n=ct,proportion=ct/n)
  }))
  z[] <- lapply(z,function(v) as.integer(v)-1L)
  list(z=z,counts=counts,n_total=a$n_total,levels=a$levels)
}
.aff_irt_type <- function(model,counts,dimensions) {
  binary <- all(counts==2L); poly <- all(counts>=3L)
  if(model%in%c('Rasch','1PL','2PL','3PL')&&!binary) .aff_abort('Selected model requires binary items.')
  if(model%in%c('GRM','PCM','GPCM')&&!poly) .aff_abort('Selected model requires polytomous items.')
  if(dimensions>1L&&!model%in%c('2PL','GRM','GPCM')) .aff_abort('This multidimensional adapter supports 2PL, GRM and GPCM only.')
  switch(model,GRM='graded',PCM='Rasch',GPCM='gpcm',model)
}
.aff_irt_log <- function(cap,diagnostic) data.frame(diagnostic=diagnostic,success=!is.null(cap$value),error=cap$error,warning=cap$warning)
.aff_irt_converged <- function(fit) isTRUE(mirt::extract.mirt(fit,'converged'))
.aff_irt_pair_table <- function(M,items) {
  M <- as.matrix(M)
  if(!all(dim(M)==length(items))) .aff_abort('Unexpected Q3 matrix dimensions.')
  ij <- which(upper.tri(M),arr.ind=TRUE); q <- M[ij]; center <- if(any(is.finite(q))) mean(q[is.finite(q)]) else NA_real_
  data.frame(item1=items[ij[,1]],item2=items[ij[,2]],q3=q,centered_q3=q-center)
}

#' Fit item response theory models
#' @param data Data frame or metadata-aware form, independent respondents only.
#' @param items Distinct item names.
#' @param model Rasch, 1PL, 2PL, 3PL, GRM, PCM or GPCM.
#' @param levels Named ordered levels; ordered factors retain declared levels.
#' @param reverse Explicit reverse-scoring keys.
#' @param dimensions Number of exploratory latent dimensions.
#' @param method EM or QMCEM estimation.
#' @param cycles Maximum engine iteration count.
#' @param SE Request engine parameter uncertainty; inspect the retained engine fit.
#' @param seed Local random seed.
#' @return An agri_form_irt object, including engine fit, parameters, category counts
#'  and metadata.
#' @details Complete-case marginal maximum likelihood via mirt. Rasch and PCM use the
#'  engine Rasch parameterization, not conditional maximum likelihood. Multidimensional
#'  axes are exploratory and orientation dependent. No automatic sample adequacy
#'  decision or item removal; sparse categories and 3PL may yield unstable estimates.
#'  Inspect convergence, information and model fit before interpretation.
#' @export
#' @examples
#' set.seed(42)
#' n <- 300
#' theta <- rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   ordered(as.integer(runif(n) <
#'             plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
#'           levels = 0:1)
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("mirt", quietly = TRUE)) {
#'   # Example 1: two-parameter logistic model
#'   fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
#'   fit
#'   # Example 2: Rasch (1PL) model for comparison
#'   form_irt(items, paste0("q", 1:6), model = "Rasch")
#'   # Example 3: with standard errors
#'   form_irt(items, paste0("q", 1:6), model = "2PL", SE = TRUE)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_irt <- function(data,items,model=c('2PL','Rasch','1PL','3PL','GRM','PCM','GPCM'),levels=list(),reverse=character(),dimensions=1L,method=c('EM','QMCEM'),cycles=1000L,SE=FALSE,seed=123L) {
  .aff_require('mirt','item response theory'); model <- match.arg(model); method <- match.arg(method)
  dimensions <- .aff_ca_resample_int(dimensions,'dimensions'); cycles <- .aff_ca_resample_int(cycles,'cycles'); .aff_ca_seed(seed)
  if(!is.logical(SE)||length(SE)!=1L||is.na(SE)) .aff_abort('SE must be a logical scalar.')
  a <- .aff_irt_data(data,items,levels,reverse); z <- a$z
  if(dimensions>=ncol(z)||((ncol(z)-dimensions)^2-ncol(z)-dimensions)/2<0) .aff_abort('Too few items for requested exploratory dimensions.')
  if(dimensions>2L&&method=='EM') .aff_abort('Choose QMCEM explicitly for more than two dimensions.')
  type <- .aff_irt_type(model,lengths(a$levels),dimensions)
  cap <- .aff_ca_with_seed(seed,function() .aff_ca_capture_draw(function() mirt::mirt(z,model=dimensions,itemtype=type,method=method,SE=SE,technical=list(NCYCLES=cycles),verbose=FALSE)))
  if(is.null(cap$value)) .aff_abort(cap$error)
  fit <- cap$value; converged <- .aff_irt_converged(fit)
  all_pars <- as.data.frame(mirt::mod2values(fit)); pars <- all_pars[as.character(all_pars$item)%in%items,,drop=FALSE]
  latent <- all_pars[!as.character(all_pars$item)%in%items,,drop=FALSE]
  admissible <- converged&&all(is.finite(all_pars$value))&&nrow(pars)>0L
  structure(list(fit=fit,parameters=pars,latent_parameters=latent,categories=a$counts,diagnostic_log=.aff_irt_log(cap,'fit'),metadata=list(model=model,itemtype=type,dimensions=dimensions,method=method,n_total=a$n_total,n_complete=nrow(z),n_items=ncol(z),items=items,cycles=cycles,SE=SE,seed=seed,converged=converged,admissible=admissible,sparse_categories=sum(a$counts$n<5L),engine_version=as.character(utils::packageVersion('mirt')))),class='agri_form_irt')
}

#' Rasch or partial credit model convenience interface
#' @param data Data frame or metadata-aware form.
#' @param items Distinct item names.
#' @param polytomous Use partial credit instead of binary Rasch.
#' @param ... Arguments forwarded to form_irt, excluding model and dimensions.
#' @return An agri_form_irt object.
#' @export
#' @examples
#' set.seed(42)
#' n <- 300
#' theta <- rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   ordered(as.integer(runif(n) <
#'             plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
#'           levels = 0:1)
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("mirt", quietly = TRUE)) {
#'   # Example 1: Rasch model for dichotomous items
#'   fit <- form_rasch(items, paste0("q", 1:6))
#'   fit
#'   # Example 2: item parameters
#'   fit$parameters
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_rasch <- function(data,items,polytomous=FALSE,...) {
  if(!is.logical(polytomous)||length(polytomous)!=1L||is.na(polytomous)) .aff_abort('polytomous must be a logical scalar.')
  form_irt(data,items,model=if(polytomous)'PCM' else 'Rasch',dimensions=1L,...)
}
.aff_irt_check <- function(x) {
  if(!inherits(x,'agri_form_irt')||!isTRUE(x$metadata$admissible)) .aff_abort('A converged IRT fit with finite item parameters is required.')
  .aff_require('mirt','IRT diagnostics')
}

#' IRT item fit and local dependence diagnostics
#' @param x A converged form_irt fit.
#' @param adjust Multiplicity method for the planned family of item S-X2 tests.
#' @param overall Request C2 limited-information fit statistics.
#' @return An agri_form_itemfit object with item fit, Q3, centered Q3, overall fit and
#'  diagnostic log.
#' @details S-X2 and C2 may be unavailable for sparse cells or insufficient degrees of
#'  freedom. Centered Q3 is descriptive, not a test or universal cutoff. Failed
#'  diagnostics are logged separately.
#' @export
#' @examples
#' set.seed(42)
#' n <- 300
#' theta <- rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   ordered(as.integer(runif(n) <
#'             plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
#'           levels = 0:1)
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("mirt", quietly = TRUE)) {
#'   fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
#'   # Example 1: item fit and Q3 local dependence
#'   diag <- form_itemfit(fit)
#'   diag
#'   # Example 2: Benjamini-Hochberg adjustment
#'   form_itemfit(fit, adjust = "BH")
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_itemfit <- function(x,adjust=c('holm','BH','BY','bonferroni','none'),overall=TRUE) {
  .aff_irt_check(x); adjust <- match.arg(adjust)
  if(!is.logical(overall)||length(overall)!=1L||is.na(overall)) .aff_abort('overall must be a logical scalar.')
  items <- x$metadata$items
  s <- .aff_ca_capture_draw(function() {
    d <- as.data.frame(mirt::itemfit(x$fit,fit_stats='S_X2',p.adjust='none'))
    if(!all(c('item','p.S_X2')%in%names(d))) .aff_abort('Unexpected S-X2 output.')
    d$p_adjusted <- stats::p.adjust(d$p.S_X2,method=adjust,n=length(items)); d
  })
  # mirt::residuals, not stats::residuals: the S4 method is unreachable
  # through the stats generic unless mirt is attached.
  q <- .aff_ca_capture_draw(function() .aff_irt_pair_table(mirt::residuals(x$fit,type='Q3',verbose=FALSE),items))
  m <- if(overall) .aff_ca_capture_draw(function() as.data.frame(mirt::M2(x$fit,type='C2'))) else NULL
  structure(list(itemfit=s$value,local_dependence=q$value,overall=if(overall)m$value else NULL,diagnostic_log=rbind(.aff_irt_log(s,'S_X2'),.aff_irt_log(q,'Q3'),if(overall).aff_irt_log(m,'C2')),metadata=c(x$metadata,list(adjust=adjust))),class='agri_form_itemfit')
}

#' Latent trait scores and conditional uncertainty
#' @param x A converged form_irt fit.
#' @param method EAP or MAP scoring.
#' @return An agri_form_irt_scores object with complete-respondent positions and
#'  score/SE columns, not original identifiers.
#' @details Scores are conditional on estimated item parameters; standard errors exclude
#'  calibration uncertainty. Multidimensional scores retain the engine orientation.
#'  Individual data may remain identifiable; publication tables omit them by default.
#' @export
#' @examples
#' set.seed(42)
#' n <- 300
#' theta <- rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   ordered(as.integer(runif(n) <
#'             plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
#'           levels = 0:1)
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("mirt", quietly = TRUE)) {
#'   fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
#'   # Example 1: EAP scores with conditional uncertainty
#'   scores <- form_irt_scores(fit)
#'   head(scores$scores)
#'   # Example 2: MAP scores
#'   head(form_irt_scores(fit, method = "MAP")$scores)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_irt_scores <- function(x,method=c('EAP','MAP')) {
  .aff_irt_check(x); method <- match.arg(method)
  if(method=='EAP'&&x$metadata$dimensions>2L) .aff_abort('Choose MAP explicitly for more than two dimensions.')
  cap <- .aff_ca_capture_draw(function() mirt::fscores(x$fit,method=method,full.scores=TRUE,full.scores.SE=TRUE))
  if(is.null(cap$value)) .aff_abort(cap$error)
  d <- as.data.frame(cap$value); if(nrow(d)!=x$metadata$n_complete) .aff_abort('Unexpected score row count.')
  structure(list(scores=data.frame(complete_position=seq_len(nrow(d)),d,check.names=FALSE),diagnostic_log=.aff_irt_log(cap,'scores'),metadata=c(x$metadata,list(score_method=method))),class='agri_form_irt_scores')
}

#' Differential item functioning with explicit anchors
#' @param data Data frame or metadata-aware form.
#' @param items Distinct item names.
#' @param group Group column name.
#' @param anchors At least two substantively justified anchor items, not tested.
#' @param reference Explicit reference group label.
#' @param model 2PL or GRM.
#' @param levels Named ordered levels.
#' @param reverse Explicit reverse-scoring keys.
#' @param adjust Multiplicity adjustment over all candidate items.
#' @param cycles Maximum iteration count per fit.
#' @param seed Local random seed.
#' @return An agri_form_dif object containing baseline fit, joint DIF tests and failure
#'  log.
#' @details Independent complete cases; two or more groups. Baseline constrains only
#'  anchors and frees focal means and variances. Each nested fit additionally
#'  constrains all parameters of one candidate. Likelihood-ratio tests are asymptotic
#'  and conditional on the specified anchors. No automatic anchor purification, item
#'  removal, uniform/nonuniform separation or bias classification.
#' @export
#' @examples
#' set.seed(42)
#' n <- 200
#' theta <- rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   ordered(as.integer(runif(n) <
#'             plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
#'           levels = 0:1)
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("mirt", quietly = TRUE)) {
#'   # Example 1: DIF with three declared anchor items
#'   fit <- form_dif(items, paste0("q", 1:6), group = "region",
#'                   anchors = c("q1", "q2", "q3"), reference = "A")
#'   fit
#'   # Example 2: plain-language summary
#'   interpret(fit)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_dif <- function(data,items,group,anchors,reference,model=c('2PL','GRM'),levels=list(),reverse=character(),adjust=c('holm','BH','BY','bonferroni','none'),cycles=1000L,seed=123L) {
  .aff_require('mirt','differential item functioning'); model <- match.arg(model); adjust <- match.arg(adjust)
  cycles <- .aff_ca_resample_int(cycles,'cycles'); .aff_ca_seed(seed)
  if(inherits(data,'agri_form_design')||(inherits(data,'agri_form_data')&&!is.null(data$design))) .aff_abort('Complex survey DIF is not supported.')
  d <- .aff_quality_data(data); n_total <- nrow(d); .aff_quality_columns(d,items,'items'); .aff_quality_columns(d,group,'group')
  if(length(group)!=1L||group%in%items||!is.character(anchors)||length(anchors)<2L||anyNA(anchors)||anyDuplicated(anchors)||!all(anchors%in%items)||length(anchors)>=length(items)) .aff_abort('Require distinct group and at least two explicit anchors plus a candidate.')
  if(!is.character(reference)||length(reference)!=1L||is.na(reference)) .aff_abort('Explicit reference group required.')
  d <- d[!is.na(d[[group]]),,drop=FALSE]; rownames(d) <- NULL
  a <- .aff_irt_data(d,items,levels,reverse); z <- a$z
  g <- factor(d[[group]][match(rownames(z),rownames(d))]); g <- droplevels(g)
  if(nlevels(g)<2L||!reference%in%base::levels(g)) .aff_abort('Reference and at least one focal group required.')
  g <- stats::relevel(g,ref=reference); type <- .aff_irt_type(model,lengths(a$levels),1L)
  for(v in base::levels(g)) {
    sub <- z[g==v,,drop=FALSE]
    if(nrow(sub)<=ncol(z)||any(vapply(items,function(j)any(tabulate(sub[[j]]+1L,nbins=length(a$levels[[j]]))==0L),logical(1)))) .aff_abort('Insufficient complete cases or absent categories within group: ',v)
  }
  fit_one <- function(keys) mirt::multipleGroup(z,1,group=g,itemtype=type,invariance=c(keys,'free_means','free_var'),method='EM',technical=list(NCYCLES=cycles),verbose=FALSE)
  .aff_ca_with_seed(seed,function() {
    base <- .aff_ca_capture_draw(function() fit_one(anchors)); if(is.null(base$value)) .aff_abort(base$error)
    if(!.aff_irt_converged(base$value)) .aff_abort('Anchor baseline did not converge.')
    ll <- mirt::extract.mirt(base$value,'logLik'); df <- mirt::extract.mirt(base$value,'df')
    if(!all(is.finite(c(ll,df)))) .aff_abort('Nonfinite baseline likelihood or df.')
    candidates <- setdiff(items,anchors)
    tests <- lapply(candidates,function(j) .aff_ca_capture_draw(function() {
      f <- fit_one(c(anchors,j)); if(!.aff_irt_converged(f)) .aff_abort('Constrained model did not converge.')
      lr <- 2*(ll-mirt::extract.mirt(f,'logLik')); delta <- mirt::extract.mirt(f,'df')-df
      if(!all(is.finite(c(lr,delta)))||delta<=0||lr< -1e-4) .aff_abort('Invalid nested likelihood comparison; inspect optimization.')
      lr <- max(0,lr); c(LR=lr,df=delta,p=stats::pchisq(lr,delta,lower.tail=FALSE))
    }))
    M <- t(vapply(tests,function(t)if(is.null(t$value))rep(NA_real_,3L) else t$value,numeric(3L))); colnames(M) <- c('LR','df','p')
    result <- data.frame(item=candidates,M,p_adjusted=stats::p.adjust(M[,'p'],method=adjust,n=length(candidates)),success=vapply(tests,function(t)!is.null(t$value),logical(1)))
    log <- rbind(.aff_irt_log(base,'baseline'),do.call(rbind,Map(.aff_irt_log,tests,candidates)))
    structure(list(fit=base$value,tests=result,group_counts=data.frame(group=base::levels(g),n=as.integer(table(g))),diagnostic_log=log,metadata=list(model=model,reference=reference,anchors=anchors,adjust=adjust,n_total=n_total,n_complete=nrow(z),cycles=cycles,seed=seed,engine_version=as.character(utils::packageVersion('mirt')))),class='agri_form_dif')
  })
}

#' Item characteristic and information curves
#' @param x A converged form_irt fit.
#' @param type Category probabilities, item information or test information.
#' @param items Optional selected item names; test information uses all items.
#' @param theta Strictly increasing finite latent grid on the fitted scale.
#' @param language Output language.
#' @return An editable ggplot object with curve data.
#' @details Unidimensional curves only; information assumes local independence. No
#'  standardization of the Rasch latent variance or confidence bands.
#' @export
#' @examples
#' set.seed(42)
#' n <- 300
#' theta <- rnorm(n)
#' items <- as.data.frame(lapply(1:6, function(j) {
#'   ordered(as.integer(runif(n) <
#'             plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
#'           levels = 0:1)
#' }))
#' names(items) <- paste0("q", 1:6)
#' items$region <- factor(sample(c("A", "B"), n, TRUE))
#'
#' if (requireNamespace("mirt", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
#'   # Example 1: item characteristic (trace) curves
#'   form_plot_irt(fit, "trace")
#'   # Example 2: item information
#'   form_plot_irt(fit, "information")
#'   # Example 3: test information in Portuguese
#'   form_plot_irt(fit, "test_information", language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_plot_irt <- function(x,type=c('trace','information','test_information'),items=NULL,theta=seq(-4,4,length.out=161),language=c('en','pt-BR')) {
  .aff_irt_check(x); .aff_require('ggplot2','IRT curves'); type <- match.arg(type); language <- .aff_language(language); tr <- function(en,pt).aff_tr(language,en,pt)
  if(x$metadata$dimensions!=1L) .aff_abort('Curve plots require a unidimensional fit.')
  if(!is.numeric(theta)||length(theta)<2L||any(!is.finite(theta))||any(diff(theta)<=0)) .aff_abort('Require increasing finite theta grid.')
  all_items <- x$metadata$items; if(is.null(items))items <- all_items
  if(!is.character(items)||!length(items)||anyNA(items)||anyDuplicated(items)||!all(items%in%all_items)) .aff_abort('Invalid item selection.')
  T <- matrix(theta,ncol=1L)
  if(type=='test_information') {
    if(!setequal(items,all_items)) .aff_abort('Test information uses all items.')
    d <- data.frame(theta=theta,information=as.numeric(mirt::testinfo(x$fit,T)))
    return(ggplot2::ggplot(d,ggplot2::aes(x=.data$theta,y=.data$information))+ggplot2::geom_line(colour='#0072B2')+ggplot2::theme_minimal()+ggplot2::labs(x=expression(theta),y=tr('Test information','Informa\u00e7\u00e3o do instrumento')))
  }
  d <- do.call(rbind,lapply(items,function(j) {
    item <- mirt::extract.item(x$fit,match(j,all_items))
    if(type=='information') return(data.frame(item=j,theta=theta,information=as.numeric(mirt::iteminfo(item,T))))
    P <- mirt::probtrace(item,T); labels <- x$categories$label[x$categories$item==j]
    if(!all(dim(P)==c(length(theta),length(labels)))||any(!is.finite(P))||max(abs(rowSums(P)-1))>1e-6) .aff_abort('Invalid probability trace.')
    data.frame(item=j,theta=rep(theta,ncol(P)),category=rep(labels,each=length(theta)),probability=as.vector(P))
  }))
  if(type=='trace') ggplot2::ggplot(d,ggplot2::aes(x=.data$theta,y=.data$probability,colour=.data$category))+ggplot2::geom_line()+ggplot2::facet_wrap(~item)+ggplot2::scale_y_continuous(limits=c(0,1))+ggplot2::scale_colour_viridis_d()+ggplot2::theme_minimal()+ggplot2::labs(x=expression(theta),y=tr('Response probability','Probabilidade de resposta'),colour=tr('Category','Categoria'))
  else ggplot2::ggplot(d,ggplot2::aes(x=.data$theta,y=.data$information))+ggplot2::geom_line(colour='#0072B2')+ggplot2::facet_wrap(~item)+ggplot2::theme_minimal()+ggplot2::labs(x=expression(theta),y=tr('Item information','Informa\u00e7\u00e3o do item'))
}

#' @export
interpret.agri_form_irt <- function(x,language=c('en','pt-BR'),...) {
  tr <- function(en,pt).aff_tr(.aff_language(language),en,pt)
  c(sprintf(tr('IRT %s: %d complete respondents, %d dimensions.','TRI %s: %d respondentes completos, %d dimens\u00f5es.'),x$metadata$model,x$metadata$n_complete,x$metadata$dimensions),if(!x$metadata$admissible)tr('Unconverged or nonfinite estimates; diagnostics blocked.','Estimativas n\u00e3o convergentes ou n\u00e3o finitas; diagn\u00f3sticos bloqueados.'),tr('Inspect category sparsity, model fit and parameter uncertainty. Convergence alone does not establish validity.','Examine esparsidade, ajuste e incerteza param\u00e9trica. Converg\u00eancia n\u00e3o comprova validade.'))
}
#' @export
interpret.agri_form_itemfit <- function(x,language=c('en','pt-BR'),...) {
  .aff_tr(.aff_language(language),'S-X2 tests and centered Q3 address different aspects of fit. No automatic item deletion; inspect failures and multiplicity.','Os testes S-X2 e Q3 centrado abordam aspectos distintos do ajuste. Sem retirada autom\u00e1tica de itens; examine falhas e multiplicidade.')
}
#' @export
interpret.agri_form_irt_scores <- function(x,language=c('en','pt-BR'),...) {
  .aff_tr(.aff_language(language),'Scores and uncertainty are conditional on item calibration; individual outputs may disclose identities.','Escores e incerteza condicionados \u00e0 calibra\u00e7\u00e3o dos itens; sa\u00eddas individuais podem identificar respondentes.')
}
#' @export
interpret.agri_form_dif <- function(x,language=c('en','pt-BR'),...) {
  .aff_tr(.aff_language(language),'Joint DIF tests are conditional on explicit anchors and asymptotic inference; significance is not proof of item bias.','Testes conjuntos de DIF condicionados \u00e0s \u00e2ncoras expl\u00edcitas e \u00e0 infer\u00eancia assint\u00f3tica; signific\u00e2ncia n\u00e3o comprova vi\u00e9s do item.')
}
