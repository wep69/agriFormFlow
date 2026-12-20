# Binary prediction; training-only encoding and explicit resampling.
.aff_ml_data <- function(data) {
  f <- .aff_form(data)
  if(!is.null(f$design)) .aff_abort('Predictive survey-weighted training is not supported.')
  .aff_quality_data(f)
}
.aff_ml_encode <- function(d, vars, schema=NULL) {
  .aff_quality_columns(d,vars,'predictors')
  train <- is.null(schema); if(train) schema <- vector('list',length(vars))
  z <- list(); origin <- character()
  for(i in seq_along(vars)) {
    v <- vars[i]; x <- d[[v]]
    if(anyNA(x)) .aff_abort('Missing or protected predictor: ',v)
    if(train) {
      if(is.factor(x)) schema[[i]] <- list(kind='factor',levels=levels(droplevels(x)))
      else if(is.numeric(x)&&!inherits(x,c('Date','POSIXt'))) schema[[i]] <- list(kind='numeric')
      else .aff_abort('Predictors must be numeric or explicitly coded factors: ',v)
    }
    s <- schema[[i]]
    if(s$kind=='numeric') {
      if(!is.numeric(x)||any(!is.finite(x))) .aff_abort('Invalid numeric predictor: ',v)
      z[[length(z)+1L]] <- as.numeric(x);origin<-c(origin,v)
    } else {
      if(!is.factor(x)||any(!as.character(x)%in%s$levels)) .aff_abort('Unseen or incompatible predictor category: ',v)
      for(l in s$levels[-1L]) {z[[length(z)+1L]]<-as.numeric(as.character(x)==l);origin<-c(origin,v)}
    }
  }
  if(!length(z)) .aff_abort('No encoded features.')
  X <- do.call(cbind,z);colnames(X)<-paste0('x',seq_len(ncol(X)))
  list(X=X,schema=schema,origin=origin)
}
.aff_ml_response <- function(d,outcome,event,require_both=TRUE) {
  .aff_quality_columns(d,outcome,'outcome');y<-d[[outcome]]
  if(length(outcome)!=1L||!is.factor(y)||nlevels(y)!=2L||anyNA(y)||length(event)!=1L||is.na(event)||!event%in%levels(y)) .aff_abort('Declare a complete binary factor outcome and event.')
  z<-as.integer(as.character(y)==event)
  if(require_both&&length(unique(z))!=2L) .aff_abort('Both outcome classes must occur in training/evaluation.')
  z
}
.aff_ml_spec <- function(engine,params) {
  defaults<-switch(engine,glm=list(),bias_reduced=list(),glmnet=list(alpha=1,lambda=.05),ctree=list(mincriterion=.95,minsplit=20L),ranger=list(num.trees=500L,mtry=NULL,min.node.size=5L),xgboost=list(nrounds=100L,max_depth=3L,eta=.1),.aff_abort('Unknown prediction engine.'))
  .aff_quality_named(params,'params'); if(!all(names(params)%in%names(defaults))) .aff_abort('Unsupported engine parameter.')
  for(n in names(params)) defaults[n]<-params[n]
  p<-defaults
  if(engine=='glmnet') { .aff_ca_probability(p$alpha,'alpha',open=FALSE); if(!is.numeric(p$lambda)||length(p$lambda)!=1L||!is.finite(p$lambda)||p$lambda<=0) .aff_abort('Positive finite lambda required.') }
  if(engine=='ctree') {.aff_ca_probability(p$mincriterion,'mincriterion'); .aff_ca_resample_int(p$minsplit,'minsplit',2L)}
  if(engine=='ranger') { .aff_ca_resample_int(p$num.trees,'num.trees');.aff_ca_resample_int(p$min.node.size,'min.node.size');if(!is.null(p$mtry)) .aff_ca_resample_int(p$mtry,'mtry') }
  if(engine=='xgboost') {.aff_ca_resample_int(p$nrounds,'nrounds');.aff_ca_resample_int(p$max_depth,'max_depth');.aff_ca_probability(p$eta,'eta',open=FALSE);if(p$eta==0) .aff_abort('eta must be positive.')}
  p
}
#' Fit a binary questionnaire prediction model
#' @param data Data frame or metadata-aware form, without survey design.
#' @param outcome Binary factor column.
#' @param predictors Explicit predictor columns; exclude identifiers and post-outcome
#'  information.
#' @param event Event category, explicitly declared.
#' @param engine ML logistic, bias-reduced logistic, glmnet, ctree, ranger or xgboost.
#' @param params Named engine-specific tuning parameters. See details.
#' @param balance None or inverse class frequency calculated only on training rows
#'  (glmnet, ranger, xgboost).
#' @param seed Random seed.
#' @return agri_ml_fit, including the training encoding and original engine.
#' @details Complete numeric/factor predictors only. No implicit imputation or
#'  unknown-level fallback. Ordered predictors are dummy coded as nominal. glmnet uses
#'  alpha and lambda; ctree mincriterion and minsplit; ranger num.trees, mtry and
#'  min.node.size; xgboost nrounds, max_depth and eta. Class balancing changes training
#'  loss or sampling and may miscalibrate probabilities. Do not use in-sample
#'  performance as validation.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(x = rnorm(n), z = rnorm(n),
#'                 f = factor(sample(c("a", "b"), n, TRUE)))
#' d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
#'                      "yes", "no"), levels = c("no", "yes"))
#' train <- d[1:120, ]; test <- d[121:160, ]
#'
#' # Example 1: logistic regression engine (no optional package needed)
#' fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
#' fit
#' # Example 2: categorical predictor
#' form_ml_fit(train, "y", c("x", "f"), "yes", engine = "glm")
#' # Example 3: random forest engine when ranger is available
#' if (requireNamespace("ranger", quietly = TRUE)) {
#'   form_ml_fit(train, "y", c("x", "z"), "yes", engine = "ranger",
#'               seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_ml_fit <- function(data,outcome,predictors,event,engine=c('glm','bias_reduced','glmnet','ctree','ranger','xgboost'),params=list(),balance=c('none','inverse'),seed=123L) {
  engine<-match.arg(engine);balance<-match.arg(balance);.aff_ca_seed(seed);p<-.aff_ml_spec(engine,params)
  d<-.aff_ml_data(data);.aff_quality_columns(d,predictors,'predictors');if(outcome%in%predictors) .aff_abort('Outcome cannot be a predictor.')
  y<-.aff_ml_response(d,outcome,event);e<-.aff_ml_encode(d,predictors);X<-e$X
  keep<-apply(X,2L,function(x) length(unique(x))>1L); X<-X[,keep,drop=FALSE]
  if(!ncol(X)) .aff_abort('No varying training features.')
  if(balance=='inverse'&&!engine%in%c('glmnet','ranger','xgboost')) .aff_abort('Class balancing unavailable for this engine.')
  w<-if(balance=='inverse') length(y)/(2*as.numeric(table(y))[y+1L]) else rep(1,length(y))
  cap<-.aff_ca_capture_draw(function() .aff_ca_with_seed(seed,function() {
    if(engine%in%c('glm','bias_reduced')) {
      if(nrow(X)<=ncol(X)+1L||qr(cbind(1,X))$rank!=ncol(X)+1L) .aff_abort('Unpenalized design is rank deficient or too large.')
      z<-data.frame(.y=y,X); if(engine=='bias_reduced') { .aff_require('brglm2','bias-reduced prediction'); f<-stats::glm(.y~.,data=z,family=stats::binomial(),method=brglm2::brglmFit,type='AS_mean') } else f<-stats::glm(.y~.,data=z,family=stats::binomial())
      if(!isTRUE(f$converged)||any(!is.finite(stats::coef(f)))) .aff_abort('Logistic fit did not converge.')
      f
    } else if(engine=='glmnet') {
      .aff_require('glmnet','penalized prediction');if(ncol(X)<2L) .aff_abort('glmnet requires at least two varying encoded features.')
      f<-glmnet::glmnet(X,y,family='binomial',alpha=p$alpha,lambda=c(p$lambda*2,p$lambda),weights=w,standardize=TRUE)
      if(!isTRUE(f$jerr==0)||!any(abs(f$lambda/p$lambda-1)<1e-8)) .aff_abort('Requested lambda not successfully fitted.')
      f
    } else if(engine=='ctree') {
      .aff_require('partykit','conditional inference tree');partykit::ctree(.y~.,data=data.frame(.y=factor(y,levels=0:1),X),control=partykit::ctree_control(mincriterion=p$mincriterion,minsplit=p$minsplit))
    } else if(engine=='ranger') {
      .aff_require('ranger','probability forest');if(!is.null(p$mtry)&&p$mtry>ncol(X)) .aff_abort('mtry exceeds training feature count.')
      ranger::ranger(x=as.data.frame(X),y=factor(y,levels=0:1),probability=TRUE,num.trees=p$num.trees,mtry=p$mtry,min.node.size=p$min.node.size,case.weights=w,num.threads=1L,seed=if(is.null(seed))NULL else if(seed==0L)1L else seed)
    } else {
      .aff_require('xgboost','gradient boosting');xgboost::xgb.train(params=list(objective='binary:logistic',max_depth=p$max_depth,eta=p$eta,nthread=1L,booster='gbtree'),data=xgboost::xgb.DMatrix(X,label=y,weight=w),nrounds=p$nrounds,verbose=0)
    }
  }))
  if(is.null(cap$value)) .aff_abort(cap$error)
  structure(list(fit=cap$value,schema=e$schema,keep=keep,features=data.frame(feature=colnames(X),variable=e$origin[keep]),audit=data.frame(n=length(y),events=sum(y),features=ncol(X),warning=cap$warning),metadata=list(engine=engine,params=p,balance=balance,seed=seed,outcome=outcome,event=event,predictors=predictors,levels=levels(d[[outcome]]))),class='agri_ml_fit')
}
.aff_ml_new <- function(fit,newdata) {
  if(!inherits(fit,'agri_ml_fit')) .aff_abort('Supply a prediction fit.')
  d<-.aff_ml_data(newdata);e<-.aff_ml_encode(d,fit$metadata$predictors,fit$schema);e$X[,fit$keep,drop=FALSE]
}
#' Predict binary event probabilities
#' @param fit Result of form_ml_fit().
#' @param newdata New complete predictor data.
#' @return Numeric event probabilities, in input row order.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
#' a <- case_data("farm_development"); b <- case_data("farm_validation")
#' f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes")
#' head(form_ml_predict(f,b))
form_ml_predict <- function(fit,newdata) {
  X<-.aff_ml_new(fit,newdata);f<-fit$fit
  p<-switch(fit$metadata$engine,glm=stats::predict(f,newdata=as.data.frame(X),type='response'),bias_reduced=stats::predict(f,newdata=as.data.frame(X),type='response'),glmnet=stats::predict(f,newx=X,s=fit$metadata$params$lambda,type='response'),ctree={z<-stats::predict(f,newdata=as.data.frame(X),type='prob');if(is.list(z)) z<-do.call(rbind,z);if(is.null(dim(z))&&nrow(X)==1L) z<-matrix(z,nrow=1L,dimnames=list(NULL,names(z)));z[,'1']},ranger=stats::predict(f,data=as.data.frame(X),num.threads=1L)$predictions[,'1'],xgboost=stats::predict(f,newdata=xgboost::xgb.DMatrix(X)))
  p<-as.numeric(p);if(length(p)!=nrow(X)||any(!is.finite(p)|p<0|p>1)) .aff_abort('Invalid engine probability output.')
  p
}
.aff_ml_metrics <- function(y,p,threshold=.5,bins=10L) {
  .aff_ca_probability(threshold,'threshold');bins<-.aff_ca_resample_int(bins,'bins',2L)
  if(length(y)!=length(p)||!length(y)||anyNA(y)||!all(y%in%0:1)||any(!is.finite(p)|p<0|p>1)) .aff_abort('Invalid observed/predicted values.')
  n1<-sum(y);n0<-length(y)-n1;cl<-p>=threshold; eps<-1e-15;pc<-pmin(1-eps,pmax(eps,p))
  auc<-if(n1&&n0) (sum(rank(p,ties.method='average')[y==1])-n1*(n1+1)/2)/(n1*n0) else NA_real_
  o<-order(p,decreasing=TRUE);end<-which(!duplicated(p[o],fromLast=TRUE));tp<-cumsum(y[o])[end];fp<-cumsum(1-y[o])[end]
  recall<-if(n1) tp/n1 else rep(NA_real_,length(tp));precision<-tp/(tp+fp)
  ap<-if(n1&&n0) sum(diff(c(0,recall))*precision) else NA_real_
  sen<-if(n1) sum(cl&y==1)/n1 else NA_real_;spe<-if(n0) sum(!cl&y==0)/n0 else NA_real_
  b<-cut(p,breaks=seq(0,1,length.out=bins+1L),include.lowest=TRUE,labels=FALSE)
  cal<-do.call(rbind,lapply(sort(unique(b)),function(i) data.frame(bin=i,n=sum(b==i),predicted=mean(p[b==i]),observed=mean(y[b==i]))))
  list(metrics=data.frame(n=length(y),events=n1,prevalence=mean(y),log_loss=-mean(y*log(pc)+(1-y)*log1p(-pc)),brier=mean((p-y)^2),roc_auc=auc,average_precision=ap,accuracy=mean(cl==y),sensitivity=sen,specificity=spe,balanced_accuracy=(sen+spe)/2),curve=data.frame(threshold=c(Inf,p[o][end]),tpr=c(if(n1)0 else NA_real_,recall),fpr=c(if(n0)0 else NA_real_,if(n0)fp/n0 else rep(NA_real_,length(fp))),precision=c(1,precision)),calibration=cal)
}
#' Evaluate external binary predictions
#' @inheritParams form_ml_predict
#' @param threshold Fixed event classification threshold.
#' @param bins Number of equal-width calibration bins.
#' @return agri_ml_validation with discrimination, proper scoring rules and calibration.
#' @details New data must be independent of model development. Independence cannot be
#'  inferred by the package. Average precision uses threshold steps, not trapezoidal PR
#'  area.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(x = rnorm(n), z = rnorm(n),
#'                 f = factor(sample(c("a", "b"), n, TRUE)))
#' d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
#'                      "yes", "no"), levels = c("no", "yes"))
#' train <- d[1:120, ]; test <- d[121:160, ]
#'
#' fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
#' # Example 1: assess on held-out farms
#' val <- form_ml_validate(fit, test)
#' val
#' # Example 2: different decision threshold
#' form_ml_validate(fit, test, threshold = 0.3)
#' # Example 3: fewer calibration bins
#' form_ml_validate(fit, test, bins = 5)
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_ml_validate <- function(fit,newdata,threshold=.5,bins=10L) {
  p<-form_ml_predict(fit,newdata);d<-.aff_ml_data(newdata);y<-.aff_ml_response(d,fit$metadata$outcome,fit$metadata$event,FALSE);if(!setequal(levels(d[[fit$metadata$outcome]]),fit$metadata$levels)) .aff_abort('Evaluation outcome categories differ from training.')
  z<-.aff_ml_metrics(y,p,threshold,bins);structure(c(z,list(predictions=data.frame(row=seq_along(y),observed=y,probability=p),metadata=list(engine=fit$metadata$engine,event=fit$metadata$event,threshold=threshold,assessment='external as declared by user'))),class='agri_ml_validation')
}
#' Construct independent or grouped cross-validation folds
#' @param outcome Complete binary factor.
#' @param k Number of folds.
#' @param groups Optional complete grouping identifiers, kept intact.
#' @param seed Random seed.
#' @return Integer assessment fold per row.
#' @details Independent folds are stratified by outcome. Grouped folds allocate whole
#'  groups to balance row counts, not outcome prevalence. Training sets must contain
#'  both classes; assessment sets may not.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' y <- factor(rep(c("no","yes"),10))
#' form_ml_folds(y,k=5,seed=123)
form_ml_folds <- function(outcome,k=5L,groups=NULL,seed=123L) {
  k<-.aff_ca_resample_int(k,'k',2L);.aff_ca_seed(seed)
  if(!is.factor(outcome)||nlevels(outcome)!=2L||anyNA(outcome)||any(table(outcome)==0L)) .aff_abort('Complete binary factor required.')
  f<-.aff_ca_with_seed(seed,function() {
    n<-length(outcome);f<-integer(n)
    if(is.null(groups)) {
      if(any(table(outcome)<k)) .aff_abort('Stratified folds require at least k observations per class.')
      for(l in levels(outcome)) {i<-which(outcome==l);f[sample(i,length(i))]<-rep(seq_len(k),length.out=length(i))}
    } else {
      if(length(groups)!=n||anyNA(groups)||!is.atomic(groups)||any(!nzchar(as.character(groups)))) .aff_abort('Invalid group IDs.')
      g<-match(groups,unique(groups));sizes<-tabulate(g);if(length(sizes)<k) .aff_abort('Fewer groups than folds.')
      ord<-order(-sizes,stats::runif(length(sizes)));load<-numeric(k);a<-integer(length(sizes))
      for(i in ord) {j<-which.min(load);a[i]<-j;load[j]<-load[j]+sizes[i]};f<-a[g]
    };f
  })
  if(any(vapply(seq_len(k),function(i) length(unique(outcome[f!=i]))<2L,logical(1)))) .aff_abort('A training fold lacks an outcome class; revise the design.')
  f
}
#' Compare prediction procedures by fixed or nested cross-validation
#' @param data,outcome,predictors,event See form_ml_fit().
#' @param candidates Named list of specifications, each with engine, optional params and
#'  balance. Multiple candidates per engine require nested CV.
#' @param k,inner_k Outer and inner fold counts; NULL inner_k means fixed specifications
#'  (one per engine).
#' @param group Optional grouping column, excluded from predictors, kept intact in both
#'  levels.
#' @param seed Random seed.
#' @param threshold Fixed classification threshold, not tuned on assessment data.
#' @return agri_ml_cv with pooled out-of-fold metrics per engine, selection and failure
#'  logs, and row-level predictions.
#' @details Each outer fold refits the selected candidate using outer training only.
#'  Inner tuning minimizes pooled log loss. Failed outer folds invalidate that
#' engine's pooled score; failed inner candidates are ineligible. Never use this same
#'  comparison as independent validation of the overall winning engine. No temporal
#'  splitting, imputation, survey weights, or automatic final model refit.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(x = rnorm(n), z = rnorm(n),
#'                 f = factor(sample(c("a", "b"), n, TRUE)))
#' d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
#'                      "yes", "no"), levels = c("no", "yes"))
#' train <- d[1:120, ]; test <- d[121:160, ]
#'
#' # Example 1: grouped cross-validation of a fixed procedure
#' d$id <- rep(1:40, each = 4)
#' cv <- form_ml_cv(d, "y", c("x", "z"), "yes",
#'                  list(logistic = list(engine = "glm")),
#'                  k = 4, group = "id", seed = 42)
#' cv
#' # Example 2: ungrouped folds
#' form_ml_cv(d, "y", c("x", "z"), "yes",
#'            list(logistic = list(engine = "glm")), k = 4, seed = 42)
#' # Example 3: nested CV when comparing candidates
#' form_ml_cv(d, "y", c("x", "z"), "yes",
#'            list(logistic = list(engine = "glm"),
#'                 logistic_b = list(engine = "glm")),
#'            k = 3, inner_k = 3, group = "id", seed = 42)
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_ml_cv <- function(data,outcome,predictors,event,candidates,k=5L,inner_k=NULL,group=NULL,seed=123L,threshold=.5) {
  d<-.aff_ml_data(data);y<-.aff_ml_response(d,outcome,event);.aff_quality_columns(d,predictors,'predictors');.aff_quality_named(candidates,'candidates');if(!length(candidates)) .aff_abort('At least one candidate required.')
  if(outcome%in%predictors) .aff_abort('Outcome cannot be a predictor.')
  if(!is.null(group)) {if(length(group)!=1L||group%in%c(outcome,predictors)) .aff_abort('Group must be a separate column.');.aff_quality_columns(d,group,'group')}
  specs<-lapply(candidates,function(s) {if(!is.list(s)||is.null(names(s))||anyDuplicated(names(s))||!all(names(s)%in%c('engine','params','balance'))||is.null(s$engine)||length(s$engine)!=1L) .aff_abort('Invalid candidate.');list(engine=s$engine,params=.aff_ml_spec(s$engine,s$params %||% list()),balance=match.arg(s$balance %||% 'none',c('none','inverse')))})
  engines<-vapply(specs,`[[`,character(1),'engine');if(is.null(inner_k)&&anyDuplicated(engines)) .aff_abort('Use nested CV for multiple candidates per engine.')
  .aff_ca_probability(threshold,'threshold');.aff_ca_seed(seed); k<-.aff_ca_resample_int(k,'k',2L);if(!is.null(inner_k))inner_k<-.aff_ca_resample_int(inner_k,'inner_k',2L)
  .aff_ca_with_seed(seed,function() {
    nextseed<-function() sample.int(.Machine$integer.max,1L)
    fold<-form_ml_folds(d[[outcome]],k,if(!is.null(group))d[[group]],nextseed());P<-matrix(NA_real_,nrow(d),length(unique(engines)),dimnames=list(NULL,unique(engines)));logs<-list();selection<-list();tuning<-list()
    run<-function(tr,te,s) {a<-form_ml_fit(d[tr,,drop=FALSE],outcome,predictors,event,s$engine,s$params,s$balance,nextseed());list(p=form_ml_predict(a,d[te,,drop=FALSE]),warning=a$audit$warning)}
    logrow<-function(outer,inner,candidate,stage,cap) data.frame(outer=outer,inner=inner,candidate=candidate,stage=stage,success=!is.null(cap$value),error=cap$error,warning=paste(stats::na.omit(c(cap$warning,if(!is.null(cap$value))cap$value$warning)),collapse=' | '))
    for(j in seq_len(k)) {
      tr<-which(fold!=j);te<-which(fold==j)
      inf<-if(!is.null(inner_k)) .aff_ca_capture_draw(function()form_ml_folds(d[[outcome]][tr],inner_k,if(!is.null(group))d[[group]][tr],nextseed())) else NULL
      for(e in unique(engines)) {
        ids<-which(engines==e);loss<-rep(NA_real_,length(ids))
        if(!is.null(inner_k)) {
          if(is.null(inf$value)) {logs[[length(logs)+1L]]<-logrow(j,NA_integer_,e,'inner_split',inf);next}
          for(h in seq_along(ids)) {
            a<-ids[h];ip<-rep(NA_real_,length(tr))
            for(q in seq_len(inner_k)) {cap<-.aff_ca_capture_draw(function()run(tr[inf$value!=q],tr[inf$value==q],specs[[a]]));logs[[length(logs)+1L]]<-logrow(j,q,names(specs)[a],'inner',cap);if(!is.null(cap$value))ip[inf$value==q]<-cap$value$p}
            if(all(is.finite(ip)))loss[h]<-.aff_ml_metrics(y[tr],ip)$metrics$log_loss
          }
          tuning[[length(tuning)+1L]]<-data.frame(outer=j,engine=e,candidate=names(specs)[ids],inner_log_loss=loss)
          if(!any(is.finite(loss)))next
          a<-ids[which.min(replace(loss,!is.finite(loss),Inf))]
        } else a<-ids[1L]
        selection[[length(selection)+1L]]<-data.frame(outer=j,engine=e,candidate=names(specs)[a],inner_log_loss=loss[match(a,ids)])
        cap<-.aff_ca_capture_draw(function()run(tr,te,specs[[a]]));logs[[length(logs)+1L]]<-logrow(j,NA_integer_,names(specs)[a],'outer',cap);if(!is.null(cap$value)) P[te,e]<-cap$value$p
      }
    }
    results<-lapply(colnames(P),function(e) {p<-P[,e];ok<-all(is.finite(p));m<-if(ok).aff_ml_metrics(y,p,threshold) else NULL; tab<-if(ok)m$metrics else .aff_ml_metrics(y,rep(.5,length(y)),threshold)$metrics; if(!ok) tab[setdiff(names(tab),c('n','events','prevalence'))]<-NA_real_; list(metrics=data.frame(engine=e,coverage=mean(is.finite(p)),tab,row.names=NULL),curve=if(ok)data.frame(engine=e,m$curve) else NULL,calibration=if(ok)data.frame(engine=e,m$calibration) else NULL)})
    structure(list(metrics=do.call(rbind,lapply(results,`[[`,'metrics')),curve=do.call(rbind,lapply(results,`[[`,'curve')),calibration=do.call(rbind,lapply(results,`[[`,'calibration')),selection=if(length(selection))do.call(rbind,selection) else data.frame(),tuning=if(length(tuning))do.call(rbind,tuning) else data.frame(),log=if(length(logs))do.call(rbind,logs) else data.frame(),predictions=data.frame(row=seq_along(y),fold=fold,observed=y,P,check.names=FALSE),metadata=list(k=k,inner_k=inner_k,grouped=!is.null(group),seed=seed,event=event,threshold=threshold,assessment=if(is.null(inner_k))'fixed CV' else 'nested CV')),class='agri_ml_cv')
  })
}
#' Assess held-out permutation importance
#' @inheritParams form_ml_validate
#' @param B Number of permutations per predictor.
#' @param seed Random seed.
#' @return agri_ml_importance with mean increase in log loss and Monte Carlo SD.
#' @details Only independent assessment rows; correlated predictors complicate
#'  interpretation. No causal or inferential interpretation. Never use assessment
#'  importance for feature selection and then report the same assessment as
#'  independent.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
#' a <- case_data("farm_development"); b <- case_data("farm_validation")
#' f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes")
#' form_ml_importance(f,b,B=50,seed=123)
form_ml_importance <- function(fit,newdata,B=50L,seed=123L) {
  B<-.aff_ca_resample_int(B,'B',2L);.aff_ca_seed(seed);d<-.aff_ml_data(newdata);y<-.aff_ml_response(d,fit$metadata$outcome,fit$metadata$event);if(!setequal(levels(d[[fit$metadata$outcome]]),fit$metadata$levels)) .aff_abort('Evaluation outcome categories differ from training.');base<-.aff_ml_metrics(y,form_ml_predict(fit,d))$metrics$log_loss
  tab<-.aff_ca_with_seed(seed,function()do.call(rbind,lapply(fit$metadata$predictors,function(v) {z<-replicate(B,{a<-d;a[[v]]<-a[[v]][sample.int(nrow(a))];.aff_ml_metrics(y,form_ml_predict(fit,a))$metrics$log_loss-base});data.frame(variable=v,mean_increase=mean(z),sd=stats::sd(z),mc_se=stats::sd(z)/sqrt(B))})))
  structure(list(importance=tab,metadata=list(B=B,seed=seed,baseline_log_loss=base,assessment='independent rows as declared by user')),class='agri_ml_importance')
}
#' Summarize native tree SHAP contributions
#' @inheritParams form_ml_predict
#' @return agri_ml_shap with aggregate variable contributions and individual log-odds
#'  contributions.
#' @details XGBoost binary tree models only; encoded features are summed within original
#'  variables. This aggregation is not a newly computed group Shapley game.
#'  Contributions are on the log-odds scale and are not causal.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' if (requireNamespace("xgboost", quietly = TRUE)) {
#'   source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
#'   a <- case_data("farm_development"); b <- case_data("farm_validation")
#'   f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes",
#'     engine="xgboost",params=list(nrounds=30L))
#'   form_ml_shap(f,b)
#' }
form_ml_shap <- function(fit,newdata) {
  X<-.aff_ml_new(fit,newdata);if(fit$metadata$engine!='xgboost') .aff_abort('Native SHAP is available only for xgboost.')
  z<-stats::predict(fit$fit,newdata=xgboost::xgb.DMatrix(X),predcontrib=TRUE)
  if(!is.matrix(z)||!identical(dim(z),c(nrow(X),ncol(X)+1L))||any(!is.finite(z))) .aff_abort('Unexpected SHAP output shape.')
  margin<-as.numeric(stats::predict(fit$fit,newdata=xgboost::xgb.DMatrix(X),outputmargin=TRUE));if(any(abs(rowSums(z)-margin)>1e-4*(1+abs(margin)))) .aff_abort('SHAP additivity failed.')
  vars<-unique(fit$features$variable);a<-do.call(cbind,lapply(vars,function(v)rowSums(z[,which(fit$features$variable==v),drop=FALSE])));colnames(a)<-vars
  structure(list(summary=data.frame(variable=vars,mean_abs=colMeans(abs(a)),mean_signed=colMeans(a)),individual=data.frame(row=seq_len(nrow(X)),bias=z[,ncol(z)],margin=margin,a,check.names=FALSE),metadata=list(scale='log odds',engine='xgboost')),class='agri_ml_shap')
}
#' Plot predictive assessment and model explanation
#' @param x Result of validation, CV, importance or SHAP.
#' @param type ROC, precision-recall, calibration, scores, importance or shap.
#' @param language English or Brazilian Portuguese.
#' @return ggplot2 object.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(x = rnorm(n), z = rnorm(n),
#'                 f = factor(sample(c("a", "b"), n, TRUE)))
#' d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
#'                      "yes", "no"), levels = c("no", "yes"))
#' train <- d[1:120, ]; test <- d[121:160, ]
#'
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
#'   val <- form_ml_validate(fit, test)
#'   # Example 1: ROC curve
#'   form_plot_ml(val, "roc")
#'   # Example 2: calibration
#'   form_plot_ml(val, "calibration")
#'   # Example 3: precision-recall in Portuguese
#'   form_plot_ml(val, "pr", language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_plot_ml <- function(x,type=c('roc','pr','calibration','scores','importance','shap'),language=c('en','pt-BR')) {
  .aff_require('ggplot2','prediction plots');type<-match.arg(type);language<-.aff_language(language);tr<-function(en,pt).aff_tr(language,en,pt)
  if(type%in%c('roc','pr','calibration','scores')) {
    if(!inherits(x,c('agri_ml_cv','agri_ml_validation'))) .aff_abort('Supply predictive assessment.')
    if(type=='scores') {d<-x$metrics;if(!'engine'%in%names(d))d$engine<-x$metadata$engine;p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$engine,y=.data$log_loss))+ggplot2::geom_point()+ggplot2::labs(x=NULL,y=tr('Log loss','Perda logar\u00edtmica'))}
    else {d<-if(type=='calibration')x$calibration else x$curve;if(is.null(d)||!nrow(d)) .aff_abort('No complete assessment available.');if(!'engine'%in%names(d))d$engine<-x$metadata$engine
      if(type=='roc') p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$fpr,y=.data$tpr,colour=.data$engine))+ggplot2::geom_path()+ggplot2::geom_abline(linetype=2)+ggplot2::labs(x=tr('False positive rate','Taxa de falsos positivos'),y=tr('Sensitivity','Sensibilidade'))
      if(type=='pr') p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$tpr,y=.data$precision,colour=.data$engine))+ggplot2::geom_step(direction='vh')+ggplot2::labs(x=tr('Recall','Sensibilidade'),y=tr('Precision','Precis\u00e3o'))
      if(type=='calibration') p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$predicted,y=.data$observed,colour=.data$engine,size=.data$n))+ggplot2::geom_point()+ggplot2::geom_abline(linetype=2)+ggplot2::labs(x=tr('Predicted probability','Probabilidade predita'),y=tr('Observed fraction','Propor\u00e7\u00e3o observada'))
    }
  } else if(type=='importance'&&inherits(x,'agri_ml_importance')) {d<-x$importance;p<-ggplot2::ggplot(d,ggplot2::aes(x=stats::reorder(.data$variable,.data$mean_increase),y=.data$mean_increase))+ggplot2::geom_point()+ggplot2::geom_hline(yintercept=0,linetype=2)+ggplot2::coord_flip()+ggplot2::labs(x=NULL,y=tr('Increase in log loss','Aumento da perda logar\u00edtmica'))}
  else if(type=='shap'&&inherits(x,'agri_ml_shap')) {d<-x$summary;p<-ggplot2::ggplot(d,ggplot2::aes(x=stats::reorder(.data$variable,.data$mean_abs),y=.data$mean_abs))+ggplot2::geom_point()+ggplot2::coord_flip()+ggplot2::labs(x=NULL,y=tr('Mean absolute SHAP (log odds)','SHAP absoluto m\u00e9dio (log-odds)'))}
  else .aff_abort('Incompatible plot type.')
  p+ggplot2::theme_minimal()+ggplot2::labs(title=tr('Binary prediction assessment','Avalia\u00e7\u00e3o da predi\u00e7\u00e3o bin\u00e1ria'),colour=tr('Engine','Motor'),alt=tr('Predictive metric plot.','Gr\u00e1fico de m\u00e9trica preditiva.'))
}
#' @export
interpret.agri_ml_fit <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Training fit only. Review warnings and assess on independent data.','Ajuste de treinamento. Examine as advert\u00eancias e avalie em dados independentes.')
#' @export
interpret.agri_ml_validation <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Assess calibration, discrimination and log loss together; independence is user-declared.','Avalie conjuntamente calibra\u00e7\u00e3o, discrimina\u00e7\u00e3o e perda logar\u00edtmica; a independ\u00eancia \u00e9 declarada pelo usu\u00e1rio.')
#' @export
interpret.agri_ml_cv <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Only complete outer predictions receive pooled scores. Selecting the overall winner requires further independent assessment.','Somente predi\u00e7\u00f5es externas completas recebem m\u00e9tricas combinadas. A sele\u00e7\u00e3o do melhor motor exige avalia\u00e7\u00e3o independente adicional.')
#' @export
interpret.agri_ml_importance <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Permutation importance describes predictive reliance, not causation.','A import\u00e2ncia por permuta\u00e7\u00e3o descreve depend\u00eancia preditiva, n\u00e3o causalidade.')
#' @export
interpret.agri_ml_shap <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'SHAP contributions explain the fitted log odds, not causal effects.','As contribui\u00e7\u00f5es SHAP explicam o log-odds ajustado, n\u00e3o efeitos causais.')
