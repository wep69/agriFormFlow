# Non-probability samples: never manufacture a probability design for inference.
.aff_np_data <- function(data, variables) {
  d <- .aff_data(data)
  .aff_quality_columns(d, variables, 'nonprobability block')
  if (!nrow(d) || anyNA(d[variables])) .aff_abort('Complete substantive data are required; define the target domain explicitly.')
  if (inherits(data,'agri_form_data')) {
    if (!is.null(data$design)) .aff_abort('Supply voluntary data without an attached survey design.')
    if (any(.aff_mi_protected(data)[,variables,drop=FALSE])) .aff_abort('Protected missingness in nonprobability block.')
  }
  for (v in variables) {
    z <- d[[v]]
    if (!(is.numeric(z)||is.factor(z)||is.character(z)||is.logical(z)) || !is.null(dim(z))) .aff_abort('Unsupported variable: ',v)
    if (is.numeric(z)&&any(!is.finite(z))) .aff_abort('Nonfinite variable: ',v)
  }
  d
}
.aff_np_weights <- function(w,n) {
  if (!is.numeric(w)||!is.null(dim(w))||length(w)!=n||any(!is.finite(w))||any(w<=0)) .aff_abort('Strictly positive finite weights aligned to rows are required.')
  as.numeric(w)
}
.aff_np_mean <- function(y,w) sum(y*(w/max(w)))/sum(w/max(w))
.aff_np_ess <- function(w) form_effective_n(w)$summary
.aff_np_balance <- function(a,b,variables,wa,wb) {
  out <- lapply(variables,function(v) {
    x <- a[[v]]; z <- b[[v]]
    if (is.numeric(x)&&is.numeric(z)) {
      target <- .aff_np_mean(z,wb); sdref <- sqrt(.aff_np_mean((z-target)^2,wb))
      raw <- mean(x); adj <- if(is.null(wa)) NA_real_ else .aff_np_mean(x,wa)
      data.frame(variable=v,category=NA_character_,kind='numeric',target=target,raw=raw,adjusted=adj,
        raw_smd=if(sdref>0) (raw-target)/sdref else NA_real_,adjusted_smd=if(sdref>0) (adj-target)/sdref else NA_real_,
        target_outside_range=.aff_np_mean(as.numeric(z<min(x)|z>max(x)),wb))
    } else {
      if(is.numeric(x)||is.numeric(z)) .aff_abort('Incompatible types in reference: ',v)
      x <- as.character(x); z <- as.character(z)
      lev <- sort(unique(c(x,z)))
      do.call(rbind,lapply(lev,function(k) {
        target <- .aff_np_mean(as.numeric(z==k),wb); raw <- mean(x==k)
        adj <- if(is.null(wa)) NA_real_ else .aff_np_mean(as.numeric(x==k),wa)
        sdref <- sqrt(target*(1-target))
        data.frame(variable=v,category=k,kind='categorical',target=target,raw=raw,adjusted=adj,
          raw_smd=if(sdref>0) (raw-target)/sdref else NA_real_,adjusted_smd=if(sdref>0) (adj-target)/sdref else NA_real_,target_outside_range=if(raw==0) target else 0)
      }))
    }
  })
  do.call(rbind,out)
}
.aff_np_sensitivity <- function(y,w,caps) {
  if(is.null(caps)) return(NULL)
  if(!is.numeric(caps)||!length(caps)||any(!is.finite(caps))||any(caps<=0|caps>=1)||anyDuplicated(caps)) .aff_abort('Caps must be distinct quantile probabilities in (0,1).')
  do.call(rbind,lapply(caps,function(q) {
    cap <- as.numeric(stats::quantile(w,q,names=FALSE)); wc <- pmin(w,cap)
    data.frame(quantile=q,cap=cap,n_capped=sum(w>cap),weighted_mean=.aff_np_mean(y,wc),kish_ess=.aff_np_ess(wc)$kish_ess,
      change=.aff_np_mean(y,wc)-.aff_np_mean(y,w))
  }))
}

#' Post-stratify voluntary survey responses to known cell totals
#' @param data Voluntary form or data frame, complete substantive block.
#' @param outcome Numeric outcome (0/1 for a proportion).
#' @param stratum One categorical cell identifier; construct joint cells explicitly.
#' @param population Named strictly positive numeric vector of known cell totals.
#' @param caps Optional weight quantile caps for descriptive sensitivity only.
#' @return An agri_nonprob object with point estimates, balance, weight diagnostics and
#'  sensitivity.
#' @details Requires every population cell to be observed and no sample-only cell.
#'  Assumes exchangeability within cells for population interpretation. No sampling
#'  standard errors are calculated. Caps are not recalibrated and do not replace the
#'  original weights.
#' @export
#' @examples
#' set.seed(42)
#' d <- data.frame(cell = sample(c("a", "b"), 80, TRUE, prob = c(0.7, 0.3)),
#'                 y = rbinom(80, 1, 0.4))
#' # Example 1: post-stratify to known cell totals
#' form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700))
#' # Example 2: with a weight cap (sensitivity)
#' form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700), caps = 0.9)
#' # Example 3: continuous outcome
#' d$area <- rnorm(80, mean = 10, sd = 3)
#' form_nonprob_poststrat(d, "area", "cell", c(a = 300, b = 700))
#' @seealso Worked usage in \code{vignette("v05-complex-surveys")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_nonprob_poststrat <- function(data,outcome,stratum,population,caps=NULL) {
  if(length(outcome)!=1L||length(stratum)!=1L||identical(outcome,stratum)) .aff_abort('Specify one outcome and one distinct stratum.')
  d <- .aff_np_data(data,c(outcome,stratum)); y <- d[[outcome]]
  if(!is.numeric(y)) .aff_abort('Numeric outcome required; explicitly code binary outcomes as 0/1.')
  if(is.numeric(d[[stratum]])) .aff_abort('Stratum must be categorical.')
  s <- as.character(d[[stratum]])
  if(!is.numeric(population)||!is.null(dim(population))||is.null(names(population))||anyNA(names(population))||any(!nzchar(names(population)))||anyDuplicated(names(population))||any(!is.finite(population))||any(population<=0)||!is.finite(sum(population))) .aff_abort('Supply uniquely named positive population cell totals.')
  if(!setequal(unique(s),names(population))) .aff_abort('Population and observed cells differ; positivity or target definition failure.')
  counts <- table(s); w <- unname(population[s]/as.numeric(counts[s])); w <- .aff_np_weights(w,nrow(d))
  ref <- data.frame(cell=names(population)); names(ref)<-stratum
  balance <- .aff_np_balance(d,ref,stratum,w,unname(population))
  structure(list(estimates=data.frame(method=c('unweighted','poststratification'),estimate=c(mean(y),.aff_np_mean(y,w)),se=NA_real_,lower=NA_real_,upper=NA_real_),balance=balance,weight_summary=.aff_np_ess(w),sensitivity=.aff_np_sensitivity(y,w,caps),weights=w,metadata=list(method='poststratification',outcome=outcome,target_N=sum(population),scope='point estimates; no design-based inference')),class='agri_nonprob')
}

#' Calibrate voluntary survey weights to known auxiliary totals
#' @param data Voluntary form or data frame.
#' @param outcome Numeric outcome column (0/1 for a proportion).
#' @param formula One-sided calibration formula of named covariates.
#' @param population Named numeric totals of model-matrix columns, including intercept.
#' @param method Calibration distance, raking or linear.
#' @param caps Optional quantile caps for descriptive weight sensitivity.
#' @param tolerance Relative tolerance for checking reproduced totals.
#' @return An agri_nonprob object; point estimates only.
#' @details Uses survey::calibrate with unit starting weights solely as a computational
#'  device. It does not turn voluntary data into a probability sample. Negative, zero
#'  or nonconverged weights are rejected. No design standard errors are reported.
#' @export
#' @seealso Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   d <- data.frame(adoption=c(0,0,1,1), region=factor(c("A","A","A","B")))
#'   form_nonprob_calibrate(d,"adoption",~region,
#'     c("(Intercept)"=100,regionB=70),method="raking")
#' }
form_nonprob_calibrate <- function(data,outcome,formula,population,method=c('raking','linear'),caps=NULL,tolerance=1e-6) {
  .aff_require('survey','voluntary sample calibration'); method<-match.arg(method)
  if(!inherits(formula,'formula')||length(formula)!=2L||length(outcome)!=1L||outcome%in%all.vars(formula)) .aff_abort('Specify a one-sided auxiliary formula and separate outcome.')
  d <- .aff_np_data(data,unique(c(outcome,all.vars(formula)))); y<-d[[outcome]]
  if(!is.numeric(y)||!is.numeric(tolerance)||length(tolerance)!=1L||!is.finite(tolerance)||tolerance<=0) .aff_abort('Numeric outcome and positive tolerance required.')
  mm<-stats::model.matrix(formula,d)
  if(!'(Intercept)'%in%colnames(mm)||nrow(mm)!=nrow(d)||any(!is.finite(mm))||qr(mm)$rank<ncol(mm)) .aff_abort('Calibration requires full-rank finite matrix and intercept.')
  if(!is.numeric(population)||!is.null(dim(population))||any(!is.finite(population))||is.null(names(population))||anyDuplicated(names(population))||!setequal(names(population),colnames(mm))||population['(Intercept)']<=0) .aff_abort('Population totals must exactly name model-matrix columns, with positive intercept total.')
  population<-population[colnames(mm)]
  des<-survey::svydesign(ids=~1,data=d,weights=rep(1,nrow(d)))
  cal<-survey::calibrate(des,formula=formula,population=population,calfun=method,epsilon=tolerance,force=FALSE)
  w<-.aff_np_weights(as.numeric(stats::weights(cal)),nrow(d)); achieved<-as.numeric(crossprod(mm,w)); err<-achieved-as.numeric(population)
  if(any(abs(err)>tolerance*pmax(1,abs(population)))) .aff_abort('Calibration totals not reproduced within tolerance.')
  balance<-data.frame(term=colnames(mm),target=as.numeric(population),raw=as.numeric(colMeans(mm))*population['(Intercept)'],adjusted=achieved,residual=err,row.names=NULL)
  structure(list(estimates=data.frame(method=c('unweighted',paste0('calibration_',method)),estimate=c(mean(y),.aff_np_mean(y,w)),se=NA_real_,lower=NA_real_,upper=NA_real_),balance=balance,weight_summary=.aff_np_ess(w),sensitivity=.aff_np_sensitivity(y,w,caps),weights=w,metadata=list(method=method,outcome=outcome,target_N=unname(population['(Intercept)']),tolerance=tolerance,scope='calibration point estimates; no design-based inference')),class='agri_nonprob')
}

#' Integrate a voluntary sample with a probability reference survey
#' @param data Voluntary form or data frame; independent respondents.
#' @param reference Genuine survey.design2 or agri_form_design containing it.
#' @param outcome Numeric outcome in voluntary data only (0/1 for binomial).
#' @param covariates Shared auxiliary columns with harmonized definitions and coding.
#' @param method IPW, mass imputation or doubly robust estimation.
#' @param family Outcome regression family, gaussian or binomial.
#' @param conf_level Confidence level for engine intervals.
#' @param caps Optional weight quantile caps; descriptive weighted means only, not DR
#'  sensitivity intervals.
#' @param seed Nonnegative seed.
#' @return agri_nonprob with population estimate and engine uncertainty, overlap/balance
#'  diagnostics and original fit.
#' @details Requires a real probability reference covering the same target population,
#'  ignorable participation given shared covariates, positivity and compatible
#'  measurement. Doubly robust refers to one of the two nuisance models being correctly
#'  specified under identification assumptions, not immunity to unmeasured selection.
#'  Uses nonprobsvy >= 0.3.0 with default analytical variance; no manual pseudo-design
#'  standard errors or fallback. Marginal overlap is necessary but insufficient. No
#'  missingness deletion or automatic trimming.
#' @export
#' @examples
#' if (requireNamespace("nonprobsvy", quietly = TRUE) &&
#'     requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(42)
#'   # Population with known truth; voluntary sample selected on x
#'   pop <- data.frame(x = rnorm(3000))
#'   pop$yield <- 2 + pop$x + rnorm(3000)
#'   vol <- pop[runif(3000) < plogis(-1.8 + 0.3 * pop$x), ]
#'   ref_data <- pop[sample.int(3000, 500), ]
#'   ref_data$weight <- 3000 / 500
#'   ref <- survey::svydesign(ids = ~1, weights = ~weight, data = ref_data)
#'   # Example 1: doubly robust integration
#'   form_nonprob(vol, ref, "yield", "x", method = "dr",
#'                family = "gaussian", seed = 42)
#'   # Example 2: inverse-probability weighting
#'   form_nonprob(vol, ref, "yield", "x", method = "ipw",
#'                family = "gaussian", seed = 42)
#'   # Example 3: mass imputation
#'   form_nonprob(vol, ref, "yield", "x", method = "mi",
#'                family = "gaussian", seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_nonprob <- function(data,reference,outcome,covariates,method=c('dr','ipw','mi'),family=c('gaussian','binomial'),conf_level=.95,caps=NULL,seed=123L) {
  method<-match.arg(method); family<-match.arg(family); .aff_ca_probability(conf_level,'conf_level'); seed<-.aff_ca_resample_int(seed,'seed',0L)
  .aff_require('nonprobsvy','nonprobability inference'); .aff_require('survey','reference survey')
  if(utils::packageVersion('nonprobsvy')<'0.3.0') .aff_abort('nonprobsvy >= 0.3.0 is required.')
  if(!is.character(outcome)||length(outcome)!=1L||!is.character(covariates)||!length(covariates)||anyDuplicated(covariates)||outcome%in%covariates||anyNA(c(outcome,covariates))||any(make.names(c(outcome,covariates))!=c(outcome,covariates))) .aff_abort('Use distinct syntactic column names for outcome and covariates.')
  a<-.aff_np_data(data,c(outcome,covariates))[c(outcome,covariates)]; y<-a[[outcome]]
  if(!is.numeric(y)||(family=='binomial'&&!all(y%in%c(0,1)))) .aff_abort('Numeric outcome required; binomial outcome must be 0/1.')
  if(inherits(reference,'agri_form_design')) reference<-reference$survey_design
  if(!inherits(reference,'survey.design2')||inherits(reference,'svyrep.design')) .aff_abort('Supply genuine survey.design2 reference; replicate designs are not supported here.')
  b<-.aff_np_data(reference$variables,covariates); wb<-.aff_np_weights(as.numeric(stats::weights(reference)),nrow(b))
  for(v in covariates) {
    x<-a[[v]]; z<-b[[v]]
    if(is.factor(x)||is.factor(z)) {
      if(!is.factor(x)||!is.factor(z)||!identical(levels(x),levels(z))||!identical(is.ordered(x),is.ordered(z))||any(table(x)==0L)||any(table(z)==0L)) .aff_abort('Factor coding and observed levels must agree in both samples: ',v)
    } else if(is.character(x)||is.character(z)) .aff_abort('Explicitly harmonize character covariates as factors: ',v)
    else if(is.logical(x)!=is.logical(z)||is.numeric(x)!=is.numeric(z)) .aff_abort('Incompatible covariate types: ',v)
  }
  bal<-.aff_np_balance(a,b,covariates,NULL,wb)
  if(any(bal$kind=='categorical' & bal$target_outside_range>0)) .aff_abort('Observed categorical support failure.')
  if(any(bal$target_outside_range>0)) .aff_warn('Reference values outside voluntary marginal ranges; inspect overlap before interpretation.')
  sf<-stats::reformulate(covariates); of<-stats::reformulate(covariates,response=outcome); tf<-stats::reformulate(outcome)
  args<-list(data=a,svydesign=reference,method_selection='logit',method_outcome='glm',family_outcome=family,se=TRUE,na_action=stats::na.omit,control_inference=nonprobsvy::control_inf(var_method="analytic",alpha=1-conf_level))
  if(method%in%c('dr','ipw')) args$selection<-sf
  if(method%in%c('dr','mi')) args$outcome<-of else args$target<-tf
  fit<-.aff_ca_with_seed(seed,function() do.call(nonprobsvy::nonprob,args))
  ex<-as.data.frame(nonprobsvy::extract(fit)); ci<-as.data.frame(stats::confint(fit,level=conf_level))
  if(nrow(ex)!=1L||nrow(ci)!=1L||!all(c('mean','SE')%in%names(ex))||!all(c('lower_bound','upper_bound')%in%names(ci))) .aff_abort('Unexpected nonprobsvy result contract.')
  vals<-c(ex$mean,ex$SE,ci$lower_bound,ci$upper_bound)
  if(any(!is.finite(vals))||vals[2]<0||vals[3]>vals[4]) .aff_abort('Engine returned invalid estimate or uncertainty.')
  w<-NULL; ps<-NULL; psummary<-NULL
  if(method!='mi') {
    w<-.aff_np_weights(as.numeric(stats::weights(fit)),nrow(a)); bal<-.aff_np_balance(a,b,covariates,w,wb)
    ps<-fit$ps_scores
    if(!is.null(ps)) {
      ps<-as.numeric(ps)
      if(length(ps)==nrow(a)&&all(is.finite(ps)&ps>0&ps<=1)) psummary<-data.frame(min=min(ps),q01=as.numeric(stats::quantile(ps,.01)),median=stats::median(ps),max=max(ps))
    }
  }
  structure(list(estimates=data.frame(method=c('unweighted',method),estimate=c(mean(y),vals[1]),se=c(NA_real_,vals[2]),lower=c(NA_real_,vals[3]),upper=c(NA_real_,vals[4])),balance=bal,weight_summary=if(is.null(w))NULL else .aff_np_ess(w),propensity_summary=psummary,sensitivity=if(is.null(w))NULL else .aff_np_sensitivity(y,w,caps),weights=w,fit=fit,metadata=list(method=method,outcome=outcome,covariates=covariates,n_voluntary=nrow(a),n_reference=nrow(b),family=family,conf_level=conf_level,seed=seed,engine=as.character(utils::packageVersion('nonprobsvy')),scope='engine analytical inference conditional on identification assumptions')),class='agri_nonprob')
}

#' Plot voluntary-sample adjustment diagnostics
#' @param x agri_nonprob result.
#' @param type Estimate, standardized balance or weight-cap sensitivity.
#' @param language English or Brazilian Portuguese.
#' @return ggplot object.
#' @export
#' @examples
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   set.seed(42)
#'   d <- data.frame(cell = sample(c("a", "b"), 80, TRUE,
#'                                 prob = c(0.7, 0.3)),
#'                   y = rbinom(80, 1, 0.4))
#'   fit <- form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700),
#'                                 caps = 0.9)
#'   # Example 1: estimate diagnostics
#'   form_plot_nonprob(fit, "estimates")
#'   # Example 2: covariate balance
#'   form_plot_nonprob(fit, "balance")
#'   # Example 3: cap sensitivity in Portuguese
#'   form_plot_nonprob(fit, "sensitivity", language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_plot_nonprob <- function(x,type=c('estimates','balance','sensitivity'),language=c('en','pt-BR')) {
  if(!inherits(x,'agri_nonprob')) .aff_abort('Expected nonprobability result.')
  .aff_require('ggplot2','nonprobability plots'); type<-match.arg(type); l<-.aff_language(language); tr<-function(en,pt) .aff_tr(l,en,pt)
  if(type=='estimates') {
    d<-x$estimates; p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$method,y=.data$estimate))+ggplot2::geom_point(size=3)+ggplot2::geom_errorbar(data=d[is.finite(d$lower)&is.finite(d$upper),,drop=FALSE],ggplot2::aes(ymin=.data$lower,ymax=.data$upper),width=.15)+ggplot2::labs(x=NULL,y=tr('Mean estimate','Estimativa da m\u00e9dia'))
  } else if(type=='balance') {
    d<-x$balance
    if(!all(c('raw_smd','adjusted_smd')%in%names(d))) .aff_abort('Standardized balance is not available for calibration totals.')
    d$label<-ifelse(is.na(d$category),d$variable,paste(d$variable,d$category,sep=': ')); dd<-rbind(data.frame(label=d$label,value=d$raw_smd,series=tr('Unweighted','Sem pesos')),data.frame(label=d$label,value=d$adjusted_smd,series=tr('Weighted','Ponderado'))); dd<-dd[is.finite(dd$value),,drop=FALSE]
    if(!nrow(dd)) .aff_abort('No standardized differences available.')
    p<-ggplot2::ggplot(dd,ggplot2::aes(x=.data$value,y=.data$label,colour=.data$series))+ggplot2::geom_vline(xintercept=0,linetype=2)+ggplot2::geom_point()+ggplot2::labs(x=tr('Difference / reference SD','Diferen\u00e7a / DP de refer\u00eancia'),y=NULL,colour=NULL)
  } else {
    d<-x$sensitivity; if(is.null(d)) .aff_abort('No cap sensitivity available.')
    p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$quantile,y=.data$weighted_mean))+ggplot2::geom_point()+ggplot2::labs(x=tr('Weight cap quantile','Quantil de truncamento'),y=tr('Weighted mean (descriptive)','M\u00e9dia ponderada (descritiva)'))
  }
  p+ggplot2::theme_bw()+ggplot2::labs(caption=tr('Adjustment does not establish representativeness; inspect assumptions.','O ajuste n\u00e3o comprova representatividade; examine os pressupostos.'))
}

interpret.agri_nonprob <- function(x,...,language=c('en','pt-BR')) {
  l<-.aff_language(language); tr<-function(en,pt) .aff_tr(l,en,pt)
  c(tr('Voluntary participation does not establish population representativeness.','A participa\u00e7\u00e3o volunt\u00e1ria n\u00e3o comprova representatividade populacional.'),
    tr('Compare unweighted and adjusted estimates; marginal balance is not proof of ignorability or joint overlap.','Compare estimativas sem pesos e ajustadas; o balanceamento marginal n\u00e3o comprova ignorabilidade ou sobreposi\u00e7\u00e3o conjunta.'),
    if(all(is.na(x$estimates$se))) tr('Only point estimates are reported; no probability-sample margin of error.','S\u00e3o apresentadas apenas estimativas pontuais, sem margem de erro de amostra probabil\u00edstica.') else tr('Engine intervals depend on reference design and identification and modeling assumptions.','Os intervalos do motor dependem do delineamento de refer\u00eancia e dos pressupostos de identifica\u00e7\u00e3o e modelagem.'),
    if(!is.null(x$sensitivity)) tr('Capped weights are descriptive sensitivity only; no recalibration or DR inference.','Pesos truncados servem apenas \u00e0 sensibilidade descritiva; sem recalibra\u00e7\u00e3o ou infer\u00eancia duplamente resistente.'))
}
