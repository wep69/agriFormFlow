# Multiple imputation for explicitly selected independent-respondent blocks.
.aff_mi_protected <- function(x) {
  d <- x$data; p <- !is.na(.aff_missing_map(x))
  for(v in names(d)) p[,v] <- p[,v] | (!is.na(d[[v]]) & paste(v,as.character(d[[v]]),sep=':') %in% (x$passive_categories %||% character()))
  p
}
#' Describe observed and protected missingness
#' @param data Data frame or metadata-aware form.
#' @param variables Selected columns; NULL means all.
#' @return Aggregate counts, reason counts and patterns; no mechanism test.
#' @export
#' @examples
#' data(missing_questionnaire)
#' # Example 1: all variables
#' form_missing_diagnostics(missing_questionnaire)
#' # Example 2: a declared subset
#' form_missing_diagnostics(missing_questionnaire,
#'                          c("soil_advice", "credit_access"))
#' # Example 3: simulated data with plain NA
#' set.seed(42)
#' d <- data.frame(a = rnorm(50), b = sample(c("x", "y"), 50, TRUE))
#' d$a[c(2, 7)] <- NA
#' form_missing_diagnostics(d)
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_missing_diagnostics <- function(data,variables=NULL) {
  x <- .aff_form(data); d <- .aff_quality_data(x); if(is.null(variables)) variables<-names(d)
  .aff_quality_columns(d,variables,'missingness'); p<-.aff_mi_protected(x)[,variables,drop=FALSE]; z<-is.na(d[variables]); u<-z & !p
  summary<-data.frame(variable=variables,n=nrow(d),observed=colSums(!z),unclassified=colSums(u),protected=colSums(p),row.names=NULL)
  summary$unclassified_prop<-ifelse(summary$n-summary$protected>0,summary$unclassified/(summary$n-summary$protected),NA_real_)
  reasons<-.aff_missing_map(x)[,variables,drop=FALSE]; reasons[p&is.na(reasons)]<-'passive_category'
  reason_table<-as.data.frame(table(variable=rep(variables,each=nrow(d)),reason=as.vector(reasons)),stringsAsFactors=FALSE); reason_table<-reason_table[reason_table$Freq>0,,drop=FALSE]
  states<-matrix('O',nrow(d),length(variables)); states[u]<-'M';states[p]<-'P'
  pats<-sort(table(apply(states,1,paste0,collapse='')),decreasing=TRUE)
  structure(list(summary=summary,reasons=reason_table,patterns=data.frame(pattern=names(pats),n=as.integer(pats)),variables=variables,metadata=list(pattern_order=variables,legend='O observed; M unclassified NA; P protected')),class='agri_missing_diagnostics')
}
#' Multiple imputation of a declared substantive block
#' @param data Data frame or metadata-aware form without a survey design.
#' @param variables Explicit columns for targets and predictors.
#' @param m Number of imputations (at least two).
#' @param maxit Number of FCS iterations.
#' @param predictor_matrix Optional named square binary predictor matrix.
#' @param seed Optional nonnegative integer seed.
#' @param delta Named numeric offsets for incomplete continuous variables, in original
#'  units; NULL assumes MAR for the imputation model.
#' @param bounds Optional named list of numeric lower and upper bounds, checked but
#'  never enforced by clipping.
#' @return agri_form_mi containing mids, original form, diagnostics and settings.
#'  Contains respondent data; do not share without review.
#' @details Protected cells in selected columns block the entire analysis. Other columns
#'  are untouched. No inference about MAR from observed patterns. Delta uses NARFCS
#'  normal imputation within each iteration; it changes the imputation model relative
#'  to PMM. For a matched zero-delta baseline specify zero for the same variables. Only
#'  independent respondents supported. Review logged events and convergence before
#'  pooling.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(area = rnorm(n, 10, 3),
#'                 advice = factor(sample(c("no", "yes"), n, TRUE),
#'                                 levels = c("no", "yes")))
#' d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
#'                                 0.8 * (d$advice == "yes")),
#'                             "yes", "no"), levels = c("no", "yes"))
#' d$area[sample(n, 16)] <- NA
#' d$advice[sample(n, 12)] <- NA
#'
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   # Example 1: multiple imputation of the declared block (small m
#'   # and maxit here; use m >= 20 for reporting)
#'   mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
#'                              m = 3, maxit = 3, seed = 42)
#'   mi
#'   # Example 2: imputation diagnostics
#'   form_missing_diagnostics(d, c("area", "advice"))
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_impute_multiple <- function(data,variables,m=20L,maxit=20L,predictor_matrix=NULL,seed=123L,delta=NULL,bounds=list()) {
  .aff_require('mice','multiple imputation'); x<-.aff_form(data)
  if(!is.null(x$design)) .aff_abort('Complex survey or clustered imputation is not implemented; do not discard the design.')
  d<-x$data; .aff_quality_columns(d,variables,'imputation block')
  if(!identical(make.names(variables),variables)) .aff_abort('Use syntactically valid selected column names.')
  if(length(variables)<2L) .aff_abort('Select at least two substantive columns.')
  if(any(.aff_mi_protected(x)[,variables,drop=FALSE])) .aff_abort('Selected block contains protected missingness; restrict to an explicitly applicable substantive block.')
  z<-d[variables]; m<-.aff_ca_resample_int(m,'m',2L); maxit<-.aff_ca_resample_int(maxit,'maxit',1L); .aff_ca_seed(seed)
  if(!anyNA(z)) .aff_abort('No unclassified missing cells in selected block.')
  methods<-stats::setNames(rep('',length(variables)),variables)
  for(v in variables) {
    a<-z[[v]]; if(!is.null(dim(a)) || !(is.factor(a)|| (is.numeric(a)&&!is.object(a)))) .aff_abort('Use plain numeric or explicitly declared factor columns: ',v)
    if(is.numeric(a)&&any(!is.na(a)&!is.finite(a))) .aff_abort('Nonfinite numeric response: ',v)
    if(length(unique(a[!is.na(a)]))<2L) .aff_abort('Constant or entirely missing variable: ',v)
    if(is.factor(a)&&any(table(a)==0L)) .aff_abort('Unobserved declared category: ',v)
    if(anyNA(a)) methods[v]<-if(is.factor(a)) if(nlevels(a)==2L)'logreg' else if(is.ordered(a))'polr' else 'polyreg' else 'pmm'
  }
  if(is.null(predictor_matrix)) {predictor_matrix<-matrix(1L,length(variables),length(variables),dimnames=list(variables,variables));diag(predictor_matrix)<-0L}
  if(!is.matrix(predictor_matrix)||!is.numeric(predictor_matrix)||!identical(rownames(predictor_matrix),variables)||!identical(colnames(predictor_matrix),variables)||anyNA(predictor_matrix)||any(!predictor_matrix%in%c(0,1))||any(diag(predictor_matrix)!=0)) .aff_abort('Predictor matrix must be named binary square matrix in selected column order, with zero diagonal.')
  if(any(rowSums(predictor_matrix)[methods!='']==0L)) .aff_abort('Every incomplete variable requires at least one predictor.')
  blots<-NULL
  if(!is.null(delta)) {
    if(!is.numeric(delta)||!length(delta)||is.null(names(delta))||anyNA(names(delta))||anyDuplicated(names(delta))||any(!names(delta)%in%variables)||any(!is.finite(delta))) .aff_abort('Delta must be named finite numeric offsets.')
    if(any(methods[names(delta)]!='pmm')) .aff_abort('Delta currently supports incomplete continuous variables only.')
    methods[names(delta)]<-'mnar.norm'
    blots<-lapply(delta,function(a) list(ums=format(a,scientific=FALSE,trim=TRUE,digits=17,decimal.mark='.')))
  }
  .aff_check_named_list(bounds,variables,'bounds')
  for(v in names(bounds)) {b<-bounds[[v]];if(!is.numeric(z[[v]])||!is.numeric(b)||length(b)!=2L||anyNA(b)||b[1]>b[2]||any(z[[v]]<b[1]|z[[v]]>b[2],na.rm=TRUE)) .aff_abort('Invalid bounds or observed value outside bounds: ',v)}
  where<-is.na(z); args<-list(data=z,m=m,maxit=maxit,method=methods,predictorMatrix=predictor_matrix,where=where,printFlag=FALSE,remove.constant=FALSE,remove.collinear=FALSE,polr.to.loggedEvents=TRUE)
  if(!is.null(blots)) args$blots<-blots
  cap<-.aff_ca_capture_draw(function() .aff_ca_with_seed(seed,function() do.call(mice::mice,args)))
  imp<-cap$value; if(is.null(imp)) .aff_abort('Imputation failed: ',cap$error)
  if(!identical(as.character(imp$method),as.character(methods))||!isTRUE(all.equal(imp$predictorMatrix,predictor_matrix,check.attributes=FALSE))) .aff_abort('Engine changed the requested imputation specification; review predictors.')
  if(!is.null(imp$loggedEvents)&&any(grepl('polr.*(fall|multinom)|multinom.*polr',paste(imp$loggedEvents$meth,imp$loggedEvents$out),ignore.case=TRUE))) .aff_abort('Ordinal imputation engine reported a multinomial fallback; review sparse categories.')
  out<-structure(list(mids=imp,original=x,variables=variables,where=where,diagnostics=form_missing_diagnostics(x,variables),events=imp$loggedEvents,warning=cap$warning,metadata=list(m=m,maxit=maxit,seed=seed,methods=methods,delta=delta,assumption=if(is.null(delta))'MAR working model' else 'MNAR NARFCS sensitivity scenario',bounds=bounds)),class='agri_form_mi')
  for(i in seq_len(m)) invisible(form_mi_complete(out,i))
  if(!is.null(out$events)&&nrow(out$events)>0L) .aff_warn('Imputation engine logged events; review before pooling.')
  if(!is.na(cap$warning)) .aff_warn('Imputation engine produced warnings; review stored warning before pooling.')
  out
}
#' Recover a completed dataset without changing protected or unselected cells
#' @param x Multiple imputation result.
#' @param action Imputation index.
#' @return Metadata-aware form, with imputation history.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(area = rnorm(n, 10, 3),
#'                 advice = factor(sample(c("no", "yes"), n, TRUE),
#'                                 levels = c("no", "yes")))
#' d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
#'                                 0.8 * (d$advice == "yes")),
#'                             "yes", "no"), levels = c("no", "yes"))
#' d$area[sample(n, 16)] <- NA
#' d$advice[sample(n, 12)] <- NA
#'
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
#'                              m = 3, maxit = 3, seed = 42)
#'   # Example 1: first completed dataset
#'   head(form_mi_complete(mi, 1))
#'   # Example 2: second completed dataset (imputed cells differ)
#'   head(form_mi_complete(mi, 2))
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_mi_complete <- function(x,action=1L) {
  if(!inherits(x,'agri_form_mi')) .aff_abort('Expected multiple imputation result.')
  action<-.aff_ca_resample_int(action,'action',1L); if(action>x$metadata$m) .aff_abort('Imputation index exceeds m.')
  z<-mice::complete(x$mids,action=action); out<-x$original; d<-out$data
  if(!identical(names(z),x$variables)||nrow(z)!=nrow(d)||!identical(rownames(z),rownames(d))||anyNA(z)) .aff_abort('Incomplete or misaligned completed block.')
  for(v in x$variables) {
    old<-d[[v]]; new<-z[[v]]; hit<-x$where[,v]
    if(!identical(as.character(old[!hit]),as.character(new[!hit]))) .aff_abort('Observed values were changed: ',v)
    if(is.factor(old)&&(!identical(levels(old),levels(new))||is.ordered(old)!=is.ordered(new))) .aff_abort('Factor coding changed: ',v)
    if(is.numeric(new)&&any(!is.finite(new))) .aff_abort('Nonfinite imputation: ',v)
    b<-x$metadata$bounds[[v]];if(!is.null(b)&&any(new<b[1]|new>b[2])) .aff_abort('Imputed value outside declared bounds: ',v)
    d[[v]]<-new
  }
  .aff_protect_recodes(out,d);out$data<-d;out$dictionary<-.aff_refresh_dictionary(out,d)
  out$audit_log<-c(out$audit_log,list(list(action='form_mi_complete',index=action,variables=x$variables,imputed=colSums(x$where),assumption=x$metadata$assumption)))
  out
}
#' Pool independent categorical ML regression estimates across imputations
#' @param x Multiple imputation result.
#' @param formula Explicit two-sided formula using selected imputation columns.
#' @param family Binary, multinomial or ordinal.
#' @param conf_level Confidence level.
#' @param accept_events Explicit acknowledgement of engine imputation events or warnings.
#' @return Pooled coefficient table and optional complete-case comparator, with fits
#'  retained.
#' @details Uses Rubin pooling and Barnard-Rubin degrees of freedom via
#'  mice::pool.scalar. No pooling of predictions, likelihood criteria or p-values. All
#'  fits must converge, have identical coefficient identities and finite positive
#'  variances. No mixed or survey inference. Complete-case comparison is descriptive.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(area = rnorm(n, 10, 3),
#'                 advice = factor(sample(c("no", "yes"), n, TRUE),
#'                                 levels = c("no", "yes")))
#' d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
#'                                 0.8 * (d$advice == "yes")),
#'                             "yes", "no"), levels = c("no", "yes"))
#' d$area[sample(n, 16)] <- NA
#' d$advice[sample(n, 12)] <- NA
#'
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
#'                              m = 5, maxit = 3, seed = 42)
#'   # Example 1: pooled binary regression across imputations
#'   form_mi_regression(mi, adoption ~ area + advice, family = "binary",
#'                      accept_events = TRUE)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_mi_regression <- function(x,formula,family=c('binary','multinomial','ordinal'),conf_level=.95,accept_events=FALSE) {
  if(!inherits(x,'agri_form_mi')) .aff_abort('Expected multiple imputation result.')
  family<-match.arg(family);.aff_ca_probability(conf_level,'conf_level')
  if(!is.logical(accept_events)||length(accept_events)!=1L||is.na(accept_events)) .aff_abort('accept_events must be logical.')
  if(!accept_events&&((!is.null(x$events)&&nrow(x$events)>0L)||!is.na(x$warning))) .aff_abort('Review imputation events and warnings before explicitly accepting them.')
  .aff_reg_formula(formula,x$original$data[x$variables]);
  fits<-lapply(seq_len(x$metadata$m),function(i) form_regression(form_mi_complete(x,i),formula,family=family,missing='error',conf_level=conf_level))
  key<-function(f) paste(f$coefficients$term,f$coefficients$category,f$coefficients$role,sep='\r')
  valid<-function(f) isTRUE(f$audit$converged)&&!isTRUE(f$audit$boundary)&&!any(!is.finite(f$coefficients$se)|f$coefficients$se<=0)&&!nzchar(f$audit$warning)
  ids<-key(fits[[1L]]); if(anyDuplicated(ids)||!all(vapply(fits,function(f) valid(f)&&identical(key(f),ids),logical(1)))) .aff_abort('At least one regression is inadmissible or coefficient identities differ; no partial pooling.')
  q<-vapply(fits,function(f) f$coefficients$estimate,numeric(length(ids))); u<-vapply(fits,function(f) f$coefficients$se^2,numeric(length(ids))); dim(q)<-dim(u)<-c(length(ids),length(fits))
  n<-nrow(fits[[1L]]$data); k<-length(ids);if(n<=k) .aff_abort('Insufficient complete-data residual degrees of freedom.')
  pooled<-do.call(rbind,lapply(seq_along(ids),function(j) {p<-mice::pool.scalar(q[j,],u[j,],n=n,k=k);se<-sqrt(p$t);crit<-stats::qt((1+conf_level)/2,p$df);data.frame(estimate=p$qbar,se=se,lower=p$qbar-crit*se,upper=p$qbar+crit*se,df=p$df,p_value=2*stats::pt(-abs(p$qbar/se),p$df),within=p$ubar,between=p$b,total_variance=p$t,fmi=p$fmi)}))
  pooled<-cbind(fits[[1L]]$coefficients[c('term','category','role')],pooled)
  cc<-.aff_ca_capture_draw(function() form_regression(x$original,formula,family=family,missing='complete',conf_level=conf_level)); comparator<-NULL
  if(!is.null(cc$value)&&valid(cc$value)&&identical(key(cc$value),ids)) comparator<-cc$value$coefficients
  structure(list(pooled=pooled,complete_case=comparator,complete_case_warning=cc$warning,complete_case_error=cc$error,fits=fits,metadata=list(m=length(fits),n=n,k=k,family=family,conf_level=conf_level,assumption=x$metadata$assumption,delta=x$metadata$delta)),class='agri_mi_regression')
}
#' Evaluate matched continuous delta sensitivity scenarios
#' @param data Data frame or metadata-aware form.
#' @param variables Imputation block.
#' @param formula Regression formula.
#' @param deltas Named list of named numeric vectors, with identical target variables;
#'  include a zero scenario.
#' @param family Regression family.
#' @param m,maxit,seed Imputation controls.
#' @param accept_events Explicit acknowledgement of engine events.
#' @return Scenario estimates and failure log; no automatic preferred scenario.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(area = rnorm(n, 10, 3),
#'                 advice = factor(sample(c("no", "yes"), n, TRUE),
#'                                 levels = c("no", "yes")))
#' d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
#'                                 0.8 * (d$advice == "yes")),
#'                             "yes", "no"), levels = c("no", "yes"))
#' d$area[sample(n, 16)] <- NA
#' d$advice[sample(n, 12)] <- NA
#'
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   # Example 1: delta sensitivity around the MAR scenario (small m
#'   # here; use m >= 20 for reporting)
#'   form_missing_sensitivity(
#'     d, c("area", "advice", "adoption"), adoption ~ area + advice,
#'     deltas = list(zero = c(area = 0), high = c(area = 1)),
#'     family = "binary", m = 3, maxit = 3, seed = 42,
#'     accept_events = TRUE)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_missing_sensitivity <- function(data,variables,formula,deltas,family=c('binary','multinomial','ordinal'),m=20L,maxit=20L,seed=123L,accept_events=FALSE) {
  family<-match.arg(family);.aff_quality_named(deltas,'deltas')
  if(length(deltas)<2L||!all(vapply(deltas,function(a) is.numeric(a)&&length(a)>0L&&!is.null(names(a))&&!anyDuplicated(names(a))&&all(is.finite(a))&&identical(names(a),names(deltas[[1L]])),logical(1)))||!any(vapply(deltas,function(a) all(a==0),logical(1)))) .aff_abort('Declare matched delta targets and a zero scenario.')
  runs<-lapply(deltas,function(a) .aff_ca_capture_draw(function() form_mi_regression(form_impute_multiple(data,variables,m=m,maxit=maxit,seed=seed,delta=a),formula,family=family,accept_events=accept_events)))
  log<-data.frame(scenario=names(runs),success=vapply(runs,function(a)!is.null(a$value),logical(1)),error=vapply(runs,function(a)a$error,character(1)),warning=vapply(runs,function(a)a$warning,character(1)))
  res<-lapply(names(runs),function(v) {a<-runs[[v]]$value;if(is.null(a))return(NULL);cbind(scenario=v,a$pooled)}); names(res)<-names(runs)
  structure(list(summary=do.call(rbind,res),log=log,metadata=list(deltas=deltas,m=m,maxit=maxit,seed=seed,family=family),results=lapply(runs,`[[`,'value')),class='agri_missing_sensitivity')
}
#' Plot missingness, chain traces or delta sensitivity
#' @param x Missing diagnostics, MI or sensitivity result.
#' @param language English or Brazilian Portuguese.
#' @return Editable ggplot2 object.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(area = rnorm(n, 10, 3),
#'                 advice = factor(sample(c("no", "yes"), n, TRUE),
#'                                 levels = c("no", "yes")))
#' d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
#'                                 0.8 * (d$advice == "yes")),
#'                             "yes", "no"), levels = c("no", "yes"))
#' d$area[sample(n, 16)] <- NA
#' d$advice[sample(n, 12)] <- NA
#'
#' if (requireNamespace("mice", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
#'                              m = 3, maxit = 3, seed = 42)
#'   # Example 1: imputation diagnostics plot
#'   form_plot_missing(mi)
#'   # Example 2: Portuguese labels
#'   form_plot_missing(mi, language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_plot_missing <- function(x,language=c('en','pt-BR')) {
  .aff_require('ggplot2','missingness plots');l<-.aff_language(language);tr<-function(en,pt).aff_tr(l,en,pt)
  if(inherits(x,'agri_missing_diagnostics')) {d<-rbind(data.frame(variable=x$summary$variable,status=tr('Unclassified','Sem motivo registrado'),n=x$summary$unclassified),data.frame(variable=x$summary$variable,status=tr('Protected','Protegida'),n=x$summary$protected));p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$variable,y=.data$n,fill=.data$status))+ggplot2::geom_col(position='dodge')+ggplot2::coord_flip()+ggplot2::labs(x=NULL,y=tr('Cells','C\u00e9lulas'),fill=NULL)}
  else if(inherits(x,'agri_form_mi')) {a<-x$mids$chainMean;if(is.null(a)||length(dim(a))!=3L) .aff_abort('Chain means unavailable.');d<-as.data.frame.table(a,responseName='mean');names(d)[1:3]<-c('variable','iteration','chain');d<-d[as.character(d$variable)%in%names(x$metadata$methods)[x$metadata$methods!=''],,drop=FALSE];d$iteration<-as.integer(as.character(d$iteration));p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$iteration,y=.data$mean,colour=.data$chain))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::facet_wrap(~variable,scales='free_y')+ggplot2::labs(x=tr('Iteration','Itera\u00e7\u00e3o'),y=tr('Chain mean (factor codes for categorical items)','M\u00e9dia da cadeia (c\u00f3digos para fatores)'),colour=tr('Chain','Cadeia'))}
  else if(inherits(x,'agri_missing_sensitivity')&&!is.null(x$summary)) {d<-x$summary;d$label<-paste(d$term,ifelse(is.na(d$category),'',d$category));p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$scenario,y=.data$estimate,ymin=.data$lower,ymax=.data$upper))+ggplot2::geom_pointrange()+ggplot2::facet_wrap(~label,scales='free_y')+ggplot2::labs(x=tr('Scenario','Cen\u00e1rio'),y=tr('Pooled coefficient','Coeficiente combinado'))}
  else .aff_abort('Unsupported result or no successful sensitivity scenarios.')
  p+ggplot2::theme_minimal()+ggplot2::labs(alt=tr('Descriptive missingness or imputation diagnostics.','Diagn\u00f3sticos descritivos de aus\u00eancia ou imputa\u00e7\u00e3o.'))
}
interpret.agri_missing_diagnostics <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Observed patterns do not establish MCAR, MAR or MNAR. Protected cells are not imputation targets.','Os padr\u00f5es observados n\u00e3o estabelecem MCAR, MAR ou MNAR. C\u00e9lulas protegidas n\u00e3o s\u00e3o alvos de imputa\u00e7\u00e3o.')
interpret.agri_form_mi <- function(x,...,language=c('en','pt-BR')) c(sprintf('m = %d; %s.',x$metadata$m,x$metadata$assumption),.aff_tr(.aff_language(language),'Review chain traces, logged events and substantive model compatibility; convergence is not established automatically.','Examine os tra\u00e7os das cadeias, eventos e compatibilidade com o modelo substantivo; a converg\u00eancia n\u00e3o \u00e9 estabelecida automaticamente.'))
interpret.agri_mi_regression <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Rubin pooling combines within- and between-imputation variance. Inference is conditional on imputation and analysis assumptions.','As regras de Rubin combinam vari\u00e2ncia dentro e entre imputa\u00e7\u00f5es. A infer\u00eancia depende dos pressupostos de imputa\u00e7\u00e3o e an\u00e1lise.')
interpret.agri_missing_sensitivity <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Delta scenarios are assumptions, not estimates of the missingness mechanism. Review failures and changes across scenarios.','Os cen\u00e1rios delta s\u00e3o pressupostos, n\u00e3o estimativas do mecanismo de aus\u00eancia. Examine as falhas e mudan\u00e7as entre cen\u00e1rios.')
