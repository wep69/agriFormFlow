# Regression adapters. Explicit estimands and no silent engine fallback.
.aff_reg_formula <- function(formula, d, response=TRUE) {
  if(!inherits(formula,'formula') || length(formula)!=(if(response)3L else 2L)) .aff_abort('Supply an explicit formula.')
  if(response && !is.name(formula[[2L]])) .aff_abort('Response must be a single column.')
  valid <- function(z) {
    if(is.name(z)) return(as.character(z)!='.' && as.character(z)%in%names(d))
    if(is.numeric(z)) return(length(z)==1L && z%in%c(0,1))
    is.call(z) && as.character(z[[1L]])[1L]%in%c('+','-','*',':','(') && all(vapply(as.list(z)[-1L],valid,logical(1)))
  }
  if(!valid(formula[[length(formula)]]) || !all(all.vars(formula)%in%names(d))) .aff_abort('Use explicit columns, additive terms and interactions; precompute transformations, no dot, offset or special terms.')
  if(response && any(all.vars(formula[[2L]])%in%all.vars(formula[[3L]]))) .aff_abort('The response cannot be a predictor.')
  formula
}
.aff_reg_coefficients <- function(f,engine,levels,conf_level) {
  s <- summary(f); a <- s$coefficients
  if(engine=='nnet') {
    b <- as.matrix(a); se <- as.matrix(s$standard.errors)
    if(!identical(dim(b),dim(se)) || nrow(b)!=length(levels)-1L) .aff_abort('Unexpected multinomial coefficient dimensions.')
    out <- data.frame(term=rep(colnames(b),each=nrow(b)),category=rep(levels[-1L],ncol(b)),estimate=as.vector(b),se=as.vector(se))
  } else {
    if(is.null(a) || !is.matrix(a) || ncol(a)<2L) .aff_abort('Coefficient table unavailable from engine.')
    out <- data.frame(term=rownames(a),category=NA_character_,estimate=unname(a[,1L]),se=unname(a[,2L]))
  }
  # Survey Wald tests use engine-specific degrees of freedom, not a normal approximation.
  # Retain engine p-values where a named column is provided. Do not exponentiate thresholds.
  out$p_value <- NA_real_; out$lower <- out$upper <- NA_real_
  if(engine!='nnet') {
    pc <- grep('^Pr\\(',colnames(a)); if(length(pc)==1L) out$p_value <- unname(a[,pc])
  }
  if(!engine%in%c('svyglm','svyolr')) {
    q <- stats::qnorm((1+conf_level)/2); out$lower <- out$estimate-q*out$se; out$upper <- out$estimate+q*out$se
    if(engine=='nnet') out$p_value <- 2*stats::pnorm(-abs(out$estimate/out$se))
  }
  out$role <- if(engine%in%c('clm','clmm','svyolr')) ifelse(out$term%in%names(f$beta %||% f$coefficients),'location','threshold_or_nominal') else 'logit'
  if(engine=='svyglm' && length(f$df.residual)==1L && is.finite(f$df.residual)&&f$df.residual>0) {q<-stats::qt((1+conf_level)/2,f$df.residual);out$lower<-out$estimate-q*out$se;out$upper<-out$estimate+q*out$se}
  out
}
#' Fit categorical questionnaire regression models
#' @param data Data frame, metadata-aware form, or materialized survey design.
#' @param formula Explicit two-sided formula with single response and named predictors.
#' @param family Binary, multinomial or ordinal; response must have explicit factor
#'  levels.
#' @param engine ML, bias_reduced (binary only), or survey (requires survey design).
#' @param nominal Optional one-sided nominal formula for partial proportional odds
#'  (ordinal ML only).
#' @param cluster Optional single random-intercept grouping column (binary or ordinal ML
#'  only).
#' @param missing Error or explicitly request complete cases (not for survey designs).
#' @param separation_check Explicitly request exact separation detection for independent
#'  binary ML.
#' @param conf_level Level for Wald coefficient intervals (non-survey and survey binary
#'  where residual degrees of freedom are available).
#' @return agri_form_regression with engine object, coefficient table, audit and model
#'  metadata.
#' @details No automatic model changes. Factor order defines reference/event or ordinal
#'  order. Survey designs must already have protected absences masked, and use complete
#'  variables. Mixed models support one random intercept. Wald intervals can be
#'  unreliable in sparse samples; review engine warnings. No causal interpretation.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(
#'   extension = factor(sample(c("none", "public", "private"), n, TRUE)),
#'   area = rnorm(n, 10, 3))
#' eta <- -0.5 + 0.8 * (d$extension == "public") +
#'   1.2 * (d$extension == "private") + 0.08 * d$area
#' d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
#'                      levels = c("no", "yes"))
#' d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
#'                              prob = c(0.3, 0.4, 0.3)),
#'                       levels = c("low", "mid", "high"))
#' d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))
#'
#' # Example 1: binary logistic regression
#' fit <- form_regression(d, adoption ~ extension + area, family = "binary")
#' fit
#' # Example 2: ordinal (proportional odds) regression
#' form_regression(d, practice ~ extension + area, family = "ordinal")
#' # Example 3: multinomial regression
#' if (requireNamespace("nnet", quietly = TRUE)) {
#'   form_regression(d, plan ~ extension + area, family = "multinomial")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_regression <- function(data,formula,family=c('binary','multinomial','ordinal'),engine=c('ML','bias_reduced','survey'),nominal=NULL,cluster=NULL,missing=c('error','complete'),separation_check=FALSE,conf_level=.95) {
  family<-match.arg(family);engine<-match.arg(engine);missing<-match.arg(missing)
  if(!is.numeric(conf_level)||length(conf_level)!=1L||!is.finite(conf_level)||conf_level<=0||conf_level>=1) .aff_abort('Invalid confidence level.')
  if(!is.logical(separation_check)||length(separation_check)!=1L||is.na(separation_check)) .aff_abort('separation_check must be logical.')
  survey_mode <- inherits(data,c('agri_form_design','survey.design','survey.design2','svyrep.design'))
  if(inherits(data,'agri_form_data')&&!is.null(data$design)) .aff_abort('Use a prepared materialized survey design explicitly; design cannot be ignored.')
  if(survey_mode != (engine=='survey')) .aff_abort('Survey engine and materialized design must be selected together.')
  if(survey_mode) { .aff_require('survey','survey regression'); des<-.aff_unwrap_design(data)$design; d<-des$variables; sw<-stats::weights(des,type='sampling'); if(length(sw)!=nrow(d)||any(!is.finite(sw)|sw<=0)) .aff_abort('Prepare a survey domain with positive finite sampling weights; zero-weight domains are not supported here.') } else d<-.aff_quality_data(data)
  formula<-.aff_reg_formula(formula,d); response<-as.character(formula[[2L]])
  if(!is.null(nominal)) {if(family!='ordinal'||engine!='ML'||!is.null(cluster)) .aff_abort('Nominal terms only supported by independent ordinal ML.'); nominal<-.aff_reg_formula(nominal,d,FALSE); if(response%in%all.vars(nominal)) .aff_abort('Response in nominal terms.'); if(any(all.vars(nominal)%in%all.vars(formula))) .aff_abort('Place non-proportional predictors only in nominal formula to avoid redundant location parameters.')}
  if(!is.null(cluster)) {if(!is.character(cluster)||length(cluster)!=1L||is.na(cluster)||!cluster%in%names(d)||cluster%in%all.vars(formula)||engine!='ML'||family=='multinomial') .aff_abort('Unsupported random-intercept specification.')}
  if(engine=='bias_reduced'&&family!='binary') .aff_abort('Bias reduction implemented for binary logistic regression only.')
  if(engine=='survey'&&family=='multinomial') .aff_abort('Survey multinomial regression is not implemented.')
  if(separation_check&&(family!='binary'||engine!='ML'||!is.null(cluster))) .aff_abort('Separation detection is supported only for independent binary ML.')
  vars<-unique(c(all.vars(formula),all.vars(nominal),cluster)); z<-d[vars]; n_total<-nrow(z)
  if(!is.factor(z[[response]]) || (family=='ordinal'&&!is.ordered(z[[response]]))) .aff_abort('Declare factor response levels explicitly; ordinal response must be ordered.')
  lev<-levels(z[[response]]); if((family=='binary'&&length(lev)!=2L)||(family!='binary'&&length(lev)<3L)) .aff_abort('Incompatible response category count.')
  ok<-stats::complete.cases(z)
  for(v in vars) if(is.numeric(z[[v]])) ok<-ok & (is.na(z[[v]])|is.finite(z[[v]]))
  if(any(!ok)&&(missing=='error'||survey_mode)) .aff_abort('Incomplete or nonfinite model variables; resolve or explicitly use complete cases. Survey design must be prepared first.')
  z<-z[ok,,drop=FALSE]; if(nrow(z)<3L||any(table(z[[response]])==0L)) .aff_abort('Every declared response category must be observed in the analysis sample.')
  if(family!='ordinal') z[[response]]<-factor(z[[response]],levels=lev)
  for(v in setdiff(vars,response)) {
    if(is.character(z[[v]])) .aff_abort('Declare factor levels for character predictor: ',v)
    if(is.factor(z[[v]])&&any(table(z[[v]])==0L)) .aff_abort('Unobserved predictor category: ',v)
  }
  if(!is.null(cluster)) {if(!is.factor(z[[cluster]])||nlevels(z[[cluster]])<2L||nlevels(z[[cluster]])>=nrow(z)) .aff_abort('Grouping variable must be a factor with repeated observations and at least two groups.')}
  if(family=='ordinal'&&attr(stats::terms(formula),'intercept')!=1L) .aff_abort('Ordinal models require an intercept for thresholds.')
  X<-stats::model.matrix(formula,z); if(qr(X)$rank<ncol(X)) .aff_abort('Rank deficient predictor matrix; review model and sparse categories.')
  if(nrow(X)<=ncol(X)) .aff_abort('Too few observations relative to fixed design columns.')
  sep<-NA
  if(separation_check) {
    .aff_require('detectseparation','separation detection'); s<-stats::glm(formula,data=z,family=stats::binomial(),method=detectseparation::detect_separation)
    sep<-any(is.infinite(stats::coef(s))); if(sep) .aff_abort('Separation detected. Explicitly refit using engine="bias_reduced"; no automatic fallback.')
  }
  mixed_formula<-formula
  if(!is.null(cluster)) mixed_formula[[3L]]<-call('+',formula[[3L]],call('(',call('|',1,as.name(cluster))))
  backend<-if(survey_mode) if(family=='binary')'svyglm' else 'svyolr' else if(engine=='bias_reduced')'brglm2' else if(!is.null(cluster)) if(family=='binary')'glmer' else 'clmm' else switch(family,binary='glm',multinomial='nnet',ordinal='clm')
  cap<-.aff_ca_capture_draw(function() switch(backend,
    glm=stats::glm(formula,data=z,family=stats::binomial(),na.action=stats::na.fail),
    brglm2={.aff_require('brglm2','bias-reduced logistic regression');stats::glm(formula,data=z,family=stats::binomial(),method=brglm2::brglmFit,type='AS_mean',na.action=stats::na.fail)},
    nnet={.aff_require('nnet','multinomial regression');nnet::multinom(formula,data=z,Hess=TRUE,trace=FALSE,model=TRUE,maxit=1000)},
    clm={.aff_require('ordinal','ordinal regression');if(is.null(nominal)) ordinal::clm(formula,data=z,link='logit') else ordinal::clm(formula,nominal=nominal,data=z,link='logit')},
    glmer={.aff_require('lme4','mixed logistic regression');lme4::glmer(mixed_formula,data=z,family=stats::binomial())},
    clmm={.aff_require('ordinal','mixed ordinal regression');ordinal::clmm(mixed_formula,data=z,link='logit',Hess=TRUE)},
    svyglm=survey::svyglm(formula,design=des,family=stats::quasibinomial(),na.action=stats::na.fail),
    svyolr=survey::svyolr(formula,design=des,method='logistic',na.action=stats::na.fail)))
  f<-cap$value; if(is.null(f)) .aff_abort('Regression engine failed: ',cap$error)
  b<-.aff_reg_coefficients(f,backend,lev,conf_level)
  converged<-switch(backend,glm=isTRUE(f$converged),brglm2=isTRUE(f$converged),svyglm=isTRUE(f$converged),nnet=isTRUE(f$convergence==0),clm=isTRUE((if(is.list(f$convergence))f$convergence$code else f$convergence)==0),glmer=is.null(f@optinfo$conv$lme4$messages)&&isTRUE(f@optinfo$conv$opt==0),clmm=isTRUE(f$optRes$convergence==0),svyolr=if(is.null(f$convergence))NA else isTRUE(f$convergence==0))
  if(any(!is.finite(b$estimate))) .aff_abort('Nonfinite coefficient estimates; review separation, rank and categories.')
  singular<-if(backend=='glmer')lme4::isSingular(f) else NA
  boundary<-if(backend%in%c('glm','brglm2','svyglm'))any(stats::fitted(f)<1e-8|stats::fitted(f)>1-1e-8) else NA
  if(isTRUE(boundary)&&backend=='glm') .aff_warn('Extreme fitted probabilities may indicate separation; consider explicit separation_check or bias reduction.')
  if(isFALSE(converged)) .aff_warn('Engine convergence criterion not satisfied. Inspect diagnostics before inference or prediction.')
  fit_statistics<-data.frame(AIC=NA_real_,BIC=NA_real_,logLik=NA_real_)
  if(engine=='ML') {fit_statistics$AIC<-stats::AIC(f);fit_statistics$BIC<-stats::BIC(f);fit_statistics$logLik<-as.numeric(stats::logLik(f))}
  structure(list(backend_fit=f,coefficients=b,fit_statistics=fit_statistics,counts=data.frame(category=lev,n=as.integer(table(z[[response]]))),audit=data.frame(n_total=n_total,n_complete=nrow(z),design_columns=ncol(X),converged=converged,singular=singular,boundary=boundary,separation_detected=sep,warning=if(!is.na(cap$warning))cap$warning else ''),data=z,formula=formula,nominal=nominal,metadata=list(engine=backend,family=family,response=response,levels=lev,cluster=cluster,missing=missing,conf_level=conf_level,weighted=survey_mode,partial_odds=!is.null(nominal))),class='agri_form_regression')
}

.aff_reg_prob <- function(x,newdata,mixed) {
  if(!inherits(x,'agri_form_regression')||isFALSE(x$audit$converged)) .aff_abort('A converged or convergence-unreported regression fit is required.')
  f<-x$backend_fit; m<-x$metadata; d<-newdata; d[[m$response]]<-NULL
  need<-unique(c(all.vars(x$formula[[3L]]),all.vars(x$nominal),if(mixed=='conditional')m$cluster))
  if(!all(need%in%names(d))||!nrow(d)||(length(need)&&any(!stats::complete.cases(d[need])))) .aff_abort('Supply all complete prediction variables.')
  for(v in need) {
    if(is.numeric(d[[v]])&&any(!is.finite(d[[v]]))) .aff_abort('Nonfinite prediction covariate.')
    if(is.factor(x$data[[v]])) {if(!all(as.character(d[[v]])%in%levels(x$data[[v]]))) .aff_abort('Unseen predictor level: ',v);d[[v]]<-factor(d[[v]],levels=levels(x$data[[v]]),ordered=is.ordered(x$data[[v]]))}
  }
  if(m$engine=='clmm') .aff_abort('Mixed ordinal prediction is not implemented; use the fitted engine with an explicit conditional estimand.')
  if(m$engine=='glmer'&&mixed=='error') .aff_abort('Specify mixed="conditional" or "zero_random" explicitly.')
  p<-switch(m$engine,glm=stats::predict(f,newdata=d,type='response'),brglm2=stats::predict(f,newdata=d,type='response'),svyglm=stats::predict(f,newdata=d,type='response',se.fit=FALSE),glmer=stats::predict(f,newdata=d,type='response',re.form=if(mixed=='conditional')NULL else NA,allow.new.levels=FALSE),nnet=stats::predict(f,newdata=d,type='probs'),clm=stats::predict(f,newdata=d,type='prob')$fit,svyolr=stats::predict(f,newdata=d,type='probs'))
  if(m$family=='binary') p<-cbind(1-as.numeric(p),as.numeric(p)) else if(is.null(dim(p))&&nrow(d)==1L) p<-matrix(p,nrow=1L,dimnames=list(NULL,names(p))) else p<-as.matrix(p)
  if(nrow(p)!=nrow(d)||ncol(p)!=length(m$levels)||any(!is.finite(p))||any(p<0|p>1)||max(abs(rowSums(p)-1))>1e-6) .aff_abort('Engine returned invalid probabilities; check extrapolation and model admissibility.')
  if(m$family!='binary'&&!is.null(colnames(p))) {if(!setequal(colnames(p),m$levels)) .aff_abort('Unexpected prediction categories.');p<-p[,m$levels,drop=FALSE]}
  colnames(p)<-m$levels; p
}
#' Predict categorical response probabilities
#' @param x Regression fit.
#' @param newdata Explicit prediction data frame or metadata-aware form.
#' @param mixed Explicit conditional or zero-random-effect prediction for binary mixed
#'  models.
#' @return agri_form_prediction; row positions, probabilities and aggregate mean
#'  probabilities. No intervals.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
#' a <- case_data("farm_development"); b <- case_data("farm_validation")
#' f <- form_regression(a,adoption~extension+area_ha)
#' head(form_predict(f,b)$probabilities)
form_predict <- function(x,newdata,mixed=c('error','conditional','zero_random')) {
  mixed<-match.arg(mixed);d<-.aff_quality_data(newdata);p<-.aff_reg_prob(x,d,mixed)
  structure(list(probabilities=p,summary=data.frame(category=colnames(p),mean_probability=colMeans(p)),metadata=list(engine=x$metadata$engine,mixed=mixed,n=nrow(p))),class='agri_form_prediction')
}
#' Average discrete probability contrasts between explicit paired scenarios
#' @param x Regression fit.
#' @param baseline,comparison Same-sized scenario data frames; rows must correspond by
#'  position.
#' @param weights Optional nonnegative target-population averaging weights. Not variance
#'  weights.
#' @param mixed Mixed prediction estimand.
#' @return agri_form_marginal with descriptive standardized probability differences; no
#'  standard errors.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(
#'   extension = factor(sample(c("none", "public", "private"), n, TRUE)),
#'   area = rnorm(n, 10, 3))
#' eta <- -0.5 + 0.8 * (d$extension == "public") +
#'   1.2 * (d$extension == "private") + 0.08 * d$area
#' d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
#'                      levels = c("no", "yes"))
#' d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
#'                              prob = c(0.3, 0.4, 0.3)),
#'                       levels = c("low", "mid", "high"))
#' d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))
#'
#' fit <- form_regression(d, adoption ~ extension + area, family = "binary")
#' baseline <- d; baseline$extension <- factor("none", levels(d$extension))
#' comparison <- d
#' comparison$extension <- factor("public", levels(d$extension))
#' # Example 1: average discrete contrast, none vs public extension
#' form_marginal_effects(fit, baseline, comparison)
#' # Example 2: identical scenarios give a zero contrast
#' form_marginal_effects(fit, d, d)
#' # Example 3: weighted target population
#' form_marginal_effects(fit, baseline, comparison,
#'                       weights = rep(1, nrow(d)))
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_marginal_effects <- function(x,baseline,comparison,weights=NULL,mixed=c('error','conditional','zero_random')) {
  mixed<-match.arg(mixed);a<-form_predict(x,baseline,mixed)$probabilities;b<-form_predict(x,comparison,mixed)$probabilities
  if(!identical(dim(a),dim(b))) .aff_abort('Scenarios must have the same number of paired rows.')
  n<-nrow(a);if(isTRUE(x$metadata$weighted)&&is.null(weights)) .aff_abort('For survey fits, supply explicit target averaging weights; no implicit population estimand.'); weighted_average<-!is.null(weights);if(is.null(weights))weights<-rep(1,n)
  if(!is.numeric(weights)||length(weights)!=n||any(!is.finite(weights)|weights<0)||!is.finite(sum(weights))||sum(weights)<=0) .aff_abort('Invalid averaging weights.')
  w<-weights/sum(weights); p0<-colSums(a*w);p1<-colSums(b*w)
  structure(list(summary=data.frame(category=colnames(a),baseline=p0,comparison=p1,difference=p1-p0),metadata=list(n=n,mixed=mixed,weighted_average=weighted_average,estimand='paired scenario average probability difference; descriptive')),class='agri_form_marginal')
}
#' Evaluate probabilities on explicitly supplied assessment data
#' @param x Regression fit.
#' @param newdata Assessment data containing observed response.
#' @param assessment Declare apparent or external assessment; external independence is
#'  analyst responsibility. Defaults to apparent.
#' @param bins Number of equal-width one-versus-rest calibration bins.
#' @param mixed Mixed prediction estimand.
#' @return agri_form_reg_validation with multiclass Brier score, log loss, accuracy and
#'  calibration table. Unweighted descriptive evaluation.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(
#'   extension = factor(sample(c("none", "public", "private"), n, TRUE)),
#'   area = rnorm(n, 10, 3))
#' eta <- -0.5 + 0.8 * (d$extension == "public") +
#'   1.2 * (d$extension == "private") + 0.08 * d$area
#' d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
#'                      levels = c("no", "yes"))
#' d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
#'                              prob = c(0.3, 0.4, 0.3)),
#'                       levels = c("low", "mid", "high"))
#' d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))
#'
#' fit <- form_regression(d, adoption ~ extension + area, family = "binary")
#' # Example 1: apparent (in-sample) assessment, declared as such
#' val <- form_regression_validate(fit, d, assessment = "apparent")
#' val
#' # Example 2: external assessment on new simulated farms
#' set.seed(7)
#' new <- d[sample(nrow(d), 80), ]
#' new$adoption <- factor(sample(c("no", "yes"), 80, TRUE),
#'                        levels = c("no", "yes"))
#' form_regression_validate(fit, new, assessment = "external", bins = 5)
#' # Example 3: calibration table of the apparent assessment
#' val$calibration
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_regression_validate <- function(x,newdata,assessment=c('apparent','external'),bins=10L,mixed=c('error','conditional','zero_random')) {
  assessment<-match.arg(assessment);mixed<-match.arg(mixed);bins<-.aff_ca_resample_int(bins,'bins',2L)
  if(!inherits(x,'agri_form_regression')||isTRUE(x$metadata$weighted)) .aff_abort('Unweighted validation only; survey performance needs a separate design-based assessment.')
  d<-.aff_quality_data(newdata); y<-match(as.character(d[[x$metadata$response]]),x$metadata$levels)
  if(length(y)!=nrow(d)||anyNA(y)) .aff_abort('Assessment response must be observed in declared categories.')
  # Dimension check first: all.equal() on unequal-length factors warns about
  # recycling instead of simply reporting inequality.
  if(assessment=='external' && all(names(x$data)%in%names(d)) && nrow(d)==nrow(x$data) && isTRUE(all.equal(as.data.frame(d[names(x$data)]),as.data.frame(x$data),check.attributes=FALSE))) .aff_abort('Assessment data equal training data; use assessment="apparent".')
  p<-.aff_reg_prob(x,d,mixed); n<-nrow(p); obs<-outer(y,seq_len(ncol(p)),'==')*1
  actual<-p[cbind(seq_len(n),y)]
  metrics<-data.frame(n=n,brier=mean(rowSums((p-obs)^2)),log_loss=-mean(log(actual)),accuracy=mean(max.col(p,ties.method='first')==y))
  cal<-do.call(rbind,lapply(seq_len(ncol(p)),function(j){g<-cut(p[,j],breaks=seq(0,1,length.out=bins+1L),include.lowest=TRUE,labels=FALSE);do.call(rbind,lapply(sort(unique(g)),function(k){i<-g==k;data.frame(category=colnames(p)[j],bin=k,n=sum(i),predicted=mean(p[i,j]),observed=mean(obs[i,j]))}))}))
  structure(list(metrics=metrics,calibration=cal,metadata=list(assessment=assessment,mixed=mixed,bins=bins,weighted=FALSE)),class='agri_form_reg_validation')
}
#' Plot regression calibration or scenario contrasts
#' @param x Assessment, scenario contrast, or prediction result.
#' @param language English or Brazilian Portuguese.
#' @return Editable ggplot2 object.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(
#'   extension = factor(sample(c("none", "public", "private"), n, TRUE)),
#'   area = rnorm(n, 10, 3))
#' eta <- -0.5 + 0.8 * (d$extension == "public") +
#'   1.2 * (d$extension == "private") + 0.08 * d$area
#' d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
#'                      levels = c("no", "yes"))
#' d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
#'                              prob = c(0.3, 0.4, 0.3)),
#'                       levels = c("low", "mid", "high"))
#' d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))
#'
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   fit <- form_regression(d, adoption ~ extension + area,
#'                          family = "binary")
#'   val <- form_regression_validate(fit, d, assessment = "apparent")
#'   # Example 1: calibration plot
#'   form_plot_regression(val)
#'   # Example 2: Portuguese labels
#'   form_plot_regression(val, language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_plot_regression <- function(x,language=c('en','pt-BR')) {
  .aff_require('ggplot2','regression plots');l<-.aff_language(language);tr<-function(en,pt).aff_tr(l,en,pt)
  if(inherits(x,'agri_form_reg_validation')) p<-ggplot2::ggplot(x$calibration,ggplot2::aes(x=.data$predicted,y=.data$observed,size=.data$n))+ggplot2::geom_abline(slope=1,intercept=0,linetype=2)+ggplot2::geom_point()+ggplot2::facet_wrap(~category)+ggplot2::coord_equal(xlim=c(0,1),ylim=c(0,1))+ggplot2::labs(x=tr('Mean predicted probability','Probabilidade predita m\u00e9dia'),y=tr('Observed fraction','Propor\u00e7\u00e3o observada'))
  else if(inherits(x,'agri_form_marginal'))p<-ggplot2::ggplot(x$summary,ggplot2::aes(x=.data$category,y=.data$difference))+ggplot2::geom_hline(yintercept=0)+ggplot2::geom_point()+ggplot2::labs(x=NULL,y=tr('Average probability difference','Diferen\u00e7a m\u00e9dia de probabilidade'))
  else if(inherits(x,'agri_form_prediction'))p<-ggplot2::ggplot(x$summary,ggplot2::aes(x=.data$category,y=.data$mean_probability))+ggplot2::geom_point()+ggplot2::labs(x=NULL,y=tr('Mean predicted probability','Probabilidade predita m\u00e9dia'))
  else .aff_abort('Unsupported regression plot object.')
  p+ggplot2::theme_minimal()+ggplot2::labs(alt=tr('Descriptive categorical regression results; see numerical table.','Resultados descritivos de regress\u00e3o categ\u00f3rica; consulte a tabela num\u00e9rica.'))
}
interpret.agri_form_regression <- function(x,...,language=c('en','pt-BR')) {l<-.aff_language(language);c(sprintf(.aff_tr(l,'Engine %s; %d complete observations.','Motor %s; %d observa\u00e7\u00f5es completas.'),x$metadata$engine,x$audit$n_complete),.aff_tr(l,'Review convergence, warnings, separation and sparse categories. Coefficients are associations, not causal effects.','Examine converg\u00eancia, advert\u00eancias, separa\u00e7\u00e3o e categorias esparsas. Coeficientes expressam associa\u00e7\u00f5es, n\u00e3o efeitos causais.'))}
interpret.agri_form_prediction <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Predicted probabilities are point estimates, without uncertainty intervals.','Probabilidades preditas s\u00e3o estimativas pontuais, sem intervalos de incerteza.')
interpret.agri_form_marginal <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Scenario contrasts are descriptive averages, not causal effects or statistical tests.','Contrastes de cen\u00e1rios s\u00e3o m\u00e9dias descritivas, n\u00e3o efeitos causais ou testes estat\u00edsticos.')
interpret.agri_form_reg_validation <- function(x,...,language=c('en','pt-BR')) {l<-.aff_language(language);c(sprintf(.aff_tr(l,'Assessment: %s; Brier score %s.','Avalia\u00e7\u00e3o: %s; escore de Brier %s.'),x$metadata$assessment,.aff_fmt(x$metrics$brier,l,3)),.aff_tr(l,'Apparent performance is optimistic; external independence must be verified by the analyst. Calibration bins are descriptive.','Desempenho aparente pode ser otimista; a independ\u00eancia externa deve ser verificada pelo analista. Classes de calibra\u00e7\u00e3o s\u00e3o descritivas.'))}
