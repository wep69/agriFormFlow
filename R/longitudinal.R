# Explicit scheduled waves; no bridging of missing visits or responses.
# geepack::geeglm() extracts id/waves by non-standard evaluation from `data`
# (model.extract on the model frame), so they must be passed as bare column
# symbols; declare them to keep R CMD check from flagging undefined globals.
utils::globalVariables(c('.aff_long_id','.aff_long_wave'))
.aff_long_prepare <- function(data,id,time,waves,variables=character()) {
  f <- .aff_form(data)
  if(!is.null(f$design)) .aff_abort('Longitudinal complex survey designs are not supported.')
  d <- .aff_quality_data(f)
  if(length(id)!=1L||length(time)!=1L) .aff_abort('Supply scalar respondent and time columns.')
  .aff_quality_columns(d,c(id,time,variables),'longitudinal data')
  if(!is.atomic(waves)||!is.null(dim(waves))||length(waves)<2L||anyNA(waves)||anyDuplicated(as.character(waves))||any(!nzchar(as.character(waves)))) .aff_abort('Declare at least two unique scheduled waves in chronological order.')
  waves <- as.character(waves)
  if(anyNA(d[[id]])||anyNA(d[[time]])||any(!nzchar(as.character(d[[id]])))) .aff_abort('Missing or empty respondent/time identifier.')
  unit <- match(as.character(d[[id]]),unique(as.character(d[[id]])))
  wave <- match(as.character(d[[time]]),waves)
  if(anyNA(wave)) .aff_abort('Observed wave outside declared schedule.')
  if(anyDuplicated(data.frame(unit,wave))) .aff_abort('Duplicate respondent-wave record; resolve explicitly.')
  o <- order(unit,wave)
  list(d=d[o,,drop=FALSE],unit=unit[o],wave=wave[o],waves=waves,n=length(unique(unit)))
}
.aff_long_index <- function(a,max_cells=1e7) {
  if(as.double(a$n)*length(a$waves)>max_cells) .aff_abort('Panel grid too large for this route.')
  z <- matrix(NA_integer_,a$n,length(a$waves)); z[cbind(a$unit,a$wave)] <- seq_along(a$unit); z
}
#' Audit repeated questionnaire visits and follow-up
#' @param data Long data frame or metadata-aware form.
#' @param id,time Respondent and wave columns.
#' @param waves Scheduled wave labels in chronological order, including unobserved waves.
#' @param outcome Optional outcome column for item nonresponse counts.
#' @return An agri_long_audit with aggregate visit and baseline follow-up counts.
#' @details Baseline cohort comprises respondents with a record in wave one. Absence of
#'  a record is not proof of dropout or ineligibility. No individual identifiers are
#'  exported.
#' @export
#' @examples
#' set.seed(42)
#' d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
#'                 state = factor(sample(c("no", "yes"), 120, TRUE),
#'                          levels = c("no", "yes")))
#' # Example 1: audit coverage and outcome missingness
#' form_longitudinal_audit(d, "id", "wave", 1:3, "state")
#' # Example 2: audit without an outcome
#' form_longitudinal_audit(d, "id", "wave", 1:3)
#' # Example 3: incomplete panel (one visit removed)
#' form_longitudinal_audit(d[-7, ], "id", "wave", 1:3, "state")
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_longitudinal_audit <- function(data,id,time,waves,outcome=NULL) {
  if(!is.null(outcome)&&length(outcome)!=1L) .aff_abort('Supply one outcome.')
  a <- .aff_long_prepare(data,id,time,waves,outcome); ix <- .aff_long_index(a); present <- !is.na(ix)
  baseline <- present[,1L]; nbase <- sum(baseline); nvisit <- rowSums(present)
  returned <- vapply(seq_len(nrow(ix)),function(i) {v<-which(present[i,]); length(v)>1L&&any(!present[i,seq.int(min(v),max(v))])},logical(1))
  observed <- if(is.null(outcome)) rep(NA_integer_,ncol(ix)) else vapply(seq_len(ncol(ix)),function(j) sum(!is.na(a$d[[outcome]][ix[,j]])),integer(1))
  bywave <- data.frame(wave=a$waves,records=colSums(present),baseline_n=nbase,baseline_present=colSums(present[baseline,,drop=FALSE]),outcome_observed=observed)
  bywave$baseline_absent <- nbase-bywave$baseline_present
  bywave$baseline_retention <- if(nbase) bywave$baseline_present/nbase else NA_real_
  bywave$outcome_missing_given_visit <- bywave$records-observed
  structure(list(waves=bywave,summary=data.frame(respondents=a$n,records=nrow(a$d),baseline_n=nbase,complete_visits=sum(nvisit==length(a$waves)),intermittent_record_gap=sum(returned),single_visit=sum(nvisit==1L)),metadata=list(schedule=a$waves,cohort='observed at first scheduled wave')),class='agri_long_audit')
}
#' Estimate adjacent-wave observed transition tables
#' @inheritParams form_longitudinal_audit
#' @param levels Explicit category labels; default uses declared factor levels.
#' @return An agri_long_transition with wave-specific and pooled counts, row
#'  probabilities and denominators.
#' @details Only adjacent scheduled waves with both outcomes observed contribute. Empty
#'  origin rows have NA probabilities. Pooled transitions describe observed pairs, not
#'  independent subjects or homogeneous Markov evidence.
#' @export
#' @examples
#' set.seed(42)
#' d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
#'                 state = factor(sample(c("no", "yes"), 120, TRUE),
#'                          levels = c("no", "yes")))
#' # Example 1: observed adjacent-wave transitions
#' tr <- form_transitions(d, "id", "wave", 1:3, "state")
#' tr
#' # Example 2: with a missing visit outcome
#' d$state[5] <- NA
#' form_transitions(d, "id", "wave", 1:3, "state")
#' # Example 3: explicit outcome levels
#' form_transitions(d, "id", "wave", 1:3, "state",
#'                  levels = c("no", "yes"))
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_transitions <- function(data,id,time,waves,outcome,levels=NULL) {
  if(length(outcome)!=1L) .aff_abort('Supply one outcome.')
  a <- .aff_long_prepare(data,id,time,waves,outcome); ix <- .aff_long_index(a); y <- a$d[[outcome]]
  if(is.null(levels)) {if(!is.factor(y)) .aff_abort('Declare outcome levels explicitly.');levels <- levels(y)}
  lev <- as.character(levels)
  if(length(lev)<2L||anyNA(lev)||anyDuplicated(lev)||any(!nzchar(lev))||any(!is.na(y)&!as.character(y)%in%lev)) .aff_abort('Invalid outcome categories.')
  if(as.double(length(lev))^2*length(a$waves)>1e7) .aff_abort('Transition table too large.')
  z <- matrix(match(as.character(y[ix]),lev),nrow(ix),ncol(ix)); K <- length(lev)
  counts <- lapply(seq_len(ncol(z)-1L),function(j) table(factor(z[,j],levels=seq_len(K),labels=lev),factor(z[,j+1L],levels=seq_len(K),labels=lev)))
  names(counts) <- paste0('interval_',seq_along(counts)); pooled <- Reduce('+',counts)
  long <- function(m,interval,from_wave,to_wave) {n<-rowSums(m); p<-sweep(m,1,ifelse(n>0,n,NA_real_),'/');data.frame(interval=interval,from_wave=from_wave,to_wave=to_wave,from=rep(lev,K),to=rep(lev,each=K),count=as.vector(m),origin_n=rep(n,K),probability=as.vector(p),row.names=NULL)}
  tab <- do.call(rbind,lapply(seq_along(counts),function(j)long(counts[[j]],names(counts)[j],a$waves[j],a$waves[j+1L])))
  coverage <- data.frame(interval=names(counts),from_wave=utils::head(a$waves,-1L),to_wave=utils::tail(a$waves,-1L),observed_pairs=vapply(counts,sum,numeric(1)),respondents=a$n)
  structure(list(transitions=tab,pooled=long(pooled,'pooled',NA_character_,NA_character_),counts=counts,pooled_counts=pooled,coverage=coverage,metadata=list(levels=lev,schedule=a$waves,estimand='adjacent observed pairs')),class='agri_long_transition')
}
#' Project an observed homogeneous first-order Markov scenario
#' @param x Result of form_transitions().
#' @param initial Named probability vector matching the category labels.
#' @param steps Positive integer number of equally spaced future steps.
#' @param homogeneous Explicit acknowledgement of homogeneous transitions and equally
#'  spaced waves.
#' @return An agri_markov_scenario with row-normalized matrix and projected
#'  distributions, including step zero.
#' @details Uses pooled complete adjacent pairs. No inferential test, missingness
#'  correction or forecast uncertainty. Undefined origin rows are rejected.
#' @export
#' @examples
#' set.seed(42)
#' d <- data.frame(id = rep(1:60, each = 3), wave = rep(1:3, 60),
#'                 state = factor(sample(c("no", "yes"), 180, TRUE,
#'                                       prob = c(0.6, 0.4)),
#'                                levels = c("no", "yes")))
#' tr <- form_transitions(d, "id", "wave", 1:3, "state")
#' # Example 1: homogeneous scenario from full non-adoption
#' form_markov(tr, c(no = 1, yes = 0), steps = 3, homogeneous = TRUE)
#' # Example 2: mixed initial distribution, more steps
#' form_markov(tr, c(no = 0.6, yes = 0.4), steps = 5, homogeneous = TRUE)
#' # Example 3: start from full adoption
#' form_markov(tr, c(no = 0, yes = 1), steps = 2, homogeneous = TRUE)
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_markov <- function(x,initial,steps=3L,homogeneous=FALSE) {
  if(!inherits(x,'agri_long_transition')||!isTRUE(homogeneous)) .aff_abort('Supply transitions and explicitly acknowledge equal spacing and homogeneous first-order assumptions.')
  lev<-x$metadata$levels; m<-x$pooled_counts; n<-rowSums(m)
  if(any(n<=0)) .aff_abort('Undefined transition probabilities for an unobserved origin category.')
  if(!is.numeric(initial)||is.null(names(initial))||anyDuplicated(names(initial))||!setequal(names(initial),lev)||any(!is.finite(initial)|initial<0)||abs(sum(initial)-1)>1e-8) .aff_abort('Initial distribution must be named, nonnegative and sum to one.')
  if(!is.numeric(steps)||length(steps)!=1L||!is.finite(steps)||steps<1||steps!=floor(steps)||steps>10000) .aff_abort('Invalid number of steps (1 to 10000).')
  P<-sweep(m,1,n,'/'); p<-matrix(NA_real_,steps+1L,length(lev),dimnames=list(NULL,lev));p[1L,]<-initial[lev]
  for(j in seq_len(steps)) p[j+1L,]<-p[j,]%*%P
  structure(list(matrix=P,projection=data.frame(step=rep(0:steps,times=length(lev)),category=rep(lev,each=steps+1L),probability=as.vector(p)),metadata=list(homogeneous=TRUE,steps=steps)),class='agri_markov_scenario')
}
#' Fit longitudinal marginal or random-intercept regression
#' @inheritParams form_longitudinal_audit
#' @param formula Explicit model formula; do not include respondent ID.
#' @param family Binary, gaussian, poisson or ordinal response.
#' @param engine GEE (marginal) or mixed (conditional random intercept).
#' @param corstr GEE working correlation: independence, exchangeable or ar1 (equally
#'  spaced scheduled waves).
#' @param missing Error or explicit complete-record analysis.
#' @param conf_level Wald confidence level.
#' @return An agri_long_fit with original engine, coefficients and audit.
#' @details Independent respondents are assumed. GEE uses sandwich variance;
#'  finite-cluster inference may be unreliable. Mixed models do not model residual AR1.
#'  Missingness may bias estimates; no IPW or imputation is automatic. Ordinal is
#'  supported only by the mixed route.
#' @export
#' @examples
#' set.seed(42)
#' n <- 80
#' d <- data.frame(id = rep(1:n, each = 4), wave = rep(1:4, n),
#'                 extension = factor(rep(sample(c("none", "public"), n,
#'                                               TRUE), each = 4),
#'                                    levels = c("none", "public")))
#' eta <- -0.8 + 0.3 * d$wave + 0.7 * (d$extension == "public") +
#'   rep(rnorm(n, sd = 0.5), each = 4)
#' d$adoption <- factor(ifelse(runif(nrow(d)) < plogis(eta), "yes", "no"),
#'                      levels = c("no", "yes"))
#' d$score <- 10 + 0.5 * d$wave + rep(rnorm(n), each = 4) +
#'   rnorm(nrow(d))
#'
#' if (requireNamespace("geepack", quietly = TRUE)) {
#'   # Example 1: GEE for binary adoption over waves
#'   fit <- form_longitudinal_fit(d, "id", "wave", 1:4,
#'                                adoption ~ wave + extension,
#'                                family = "binary", engine = "gee")
#'   fit
#'   # Example 2: Gaussian GEE with AR(1) working correlation
#'   form_longitudinal_fit(d, "id", "wave", 1:4, score ~ wave,
#'                         family = "gaussian", engine = "gee",
#'                         corstr = "ar1")
#'   # Example 3: mixed model when lme4 is available
#'   if (requireNamespace("lme4", quietly = TRUE)) {
#'     form_longitudinal_fit(d, "id", "wave", 1:4, score ~ wave,
#'                           family = "gaussian", engine = "mixed")
#'   }
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_longitudinal_fit <- function(data,id,time,waves,formula,family=c('binary','gaussian','poisson','ordinal'),engine=c('gee','mixed'),corstr=c('exchangeable','independence','ar1'),missing=c('error','complete'),conf_level=.95) {
  family<-match.arg(family);engine<-match.arg(engine);corstr<-match.arg(corstr);missing<-match.arg(missing);.aff_ca_probability(conf_level,'conf_level')
  if(!inherits(formula,'formula')||id%in%all.vars(formula)) .aff_abort('Use an explicit model formula without respondent ID.')
  a<-.aff_long_prepare(data,id,time,waves,setdiff(all.vars(formula),time));d<-a$d;formula<-.aff_reg_formula(formula,d);resp<-as.character(formula[[2L]])
  if(resp==time||family=='ordinal'&&engine=='gee') .aff_abort('Unsupported longitudinal response or family/engine combination.')
  if(engine=='mixed'&&corstr=='ar1') .aff_abort('AR1 residual correlation is not supported by this mixed route.')
  if(any(c('.aff_long_id','.aff_long_wave')%in%names(d))) .aff_abort('Reserved internal column name.')
  vars<-all.vars(formula); ok<-stats::complete.cases(d[vars]);for(v in vars) if(is.numeric(d[[v]])) ok<-ok & is.finite(d[[v]])
  if(any(!ok)&&missing=='error') .aff_abort('Incomplete model records; resolve or explicitly request complete-record analysis.')
  d<-d[ok,,drop=FALSE]; d$.aff_long_id<-factor(a$unit[ok]);d$.aff_long_wave<-a$wave[ok];y<-d[[resp]]
  if(nlevels(d$.aff_long_id)<2L||nlevels(d$.aff_long_id)>=nrow(d)) .aff_abort('At least two respondents and repeated observations are required.')
  if(family%in%c('binary','ordinal')) {
    if(!is.factor(y)||(family=='ordinal'&&!is.ordered(y))||(family=='binary'&&nlevels(y)!=2L)||(family=='ordinal'&&nlevels(y)<3L)||any(table(y)==0L)) .aff_abort('Declare and observe all response levels; ordinal response must be ordered.')
    if(family=='binary') d[[resp]]<-factor(y,levels=levels(y))
  } else if(!is.numeric(y)||any(!is.finite(y))||(family=='poisson'&&any(y<0|y!=floor(y)))) .aff_abort('Invalid numeric response.')
  # geepack::geeglm() takes model.response(mf,'numeric'), which returns a
  # factor response unchanged and then fails in geese.fit (NA/NaN/Inf in 'y');
  # unlike glm/glmer it never applies the binomial factor recoding. Recode
  # explicitly for the GEE route only, event = second level as in glm/glmer.
  if(engine=='gee'&&family=='binary') d[[resp]]<-as.integer(d[[resp]])-1L
  for(v in setdiff(vars,resp)) if(is.character(d[[v]])||(is.factor(d[[v]])&&any(table(d[[v]])==0L))) .aff_abort('Declare predictor levels and resolve empty categories: ',v)
  X<-stats::model.matrix(formula,d);if(nrow(X)<=ncol(X)||qr(X)$rank<ncol(X)) .aff_abort('Insufficient or rank-deficient fixed design.')
  fam<-switch(family,binary=stats::binomial(),gaussian=stats::gaussian(),poisson=stats::poisson(),ordinal=NULL)
  fm<-formula; if(engine=='mixed') fm[[3L]]<-call('+',formula[[3L]],call('(',call('|',1,as.name('.aff_long_id'))))
  cap<-.aff_ca_capture_draw(function(){if(engine=='gee') { .aff_require('geepack','longitudinal GEE');geepack::geeglm(formula,data=d,id=.aff_long_id,waves=.aff_long_wave,family=fam,corstr=corstr,std.err='san.se',na.action=stats::na.fail) } else if(family=='ordinal') {.aff_require('ordinal','ordinal mixed model');ordinal::clmm(fm,data=d,Hess=TRUE,link='logit',na.action=stats::na.fail)} else {.aff_require('lme4','random intercept');if(family=='gaussian')lme4::lmer(fm,data=d,REML=TRUE,na.action=stats::na.fail) else lme4::glmer(fm,data=d,family=fam,na.action=stats::na.fail)}})
  fit<-cap$value;if(is.null(fit)) .aff_abort('Longitudinal model failed: ',cap$error)
  # summary.geeglm() returns coefficients as a data.frame, lme4/ordinal as a matrix.
  co<-summary(fit)$coefficients;if(is.data.frame(co)) co<-as.matrix(co)
  if(!is.matrix(co)||!is.numeric(co)||ncol(co)<2L||any(!is.finite(co[,1L]))) .aff_abort('Invalid coefficient table.')
  q<-stats::qnorm((1+conf_level)/2); b<-data.frame(term=rownames(co),estimate=co[,1L],se=co[,2L],lower=co[,1L]-q*co[,2L],upper=co[,1L]+q*co[,2L],row.names=NULL)
  b$role<-if(family=='ordinal')ifelse(b$term%in%names(fit$beta),'location','threshold')else 'location'
  converged<-if(engine=='gee')isTRUE(fit$geese$error==0) else if(family=='ordinal')isTRUE(fit$optRes$convergence==0)else is.null(fit@optinfo$conv$lme4$messages)&&isTRUE(fit@optinfo$conv$opt==0)
  singular<-if(engine=='mixed'&&family!='ordinal')lme4::isSingular(fit) else NA
  audit<-data.frame(records_total=nrow(a$d),records_used=nrow(d),respondents_total=a$n,respondents_used=nlevels(d$.aff_long_id),converged=converged,singular=singular,warning=cap$warning)
  structure(list(backend_fit=fit,coefficients=b,audit=audit,metadata=list(engine=engine,family=family,corstr=if(engine=='gee')corstr else NA_character_,estimand=if(engine=='gee')'population-average' else 'subject-specific random intercept',missing=missing,conf_level=conf_level)),class='agri_long_fit')
}
#' Fit a basic categorical latent Markov model
#' @inheritParams form_longitudinal_audit
#' @param items Categorical factor items with all declared levels observed.
#' @param k Single number of latent states.
#' @param homogeneous Logical; equal transition matrices across waves if TRUE.
#' @param ntry Number of additional random initializations.
#' @param maxit Maximum EM iterations.
#' @param seed Local random seed.
#' @return An agri_latent_transition containing original LMest model, fit indices and
#'  latent probabilities.
#' @details Balanced complete panels only; constant measurement model, no covariates, no
#'  survey weights. Labels of latent states are arbitrary. No automatic model selection
#'  or convergence certification.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' if (requireNamespace("LMest", quietly = TRUE)) {
#'   set.seed(2026)
#'   n <- 250L; T <- 4L
#'   state <- matrix(0L,n,T); state[,1] <- rbinom(n,1,.5)
#'   for(t in 2:T) state[,t] <- rbinom(n,1,ifelse(state[,t-1]==1,.8,.2))
#'   d <- expand.grid(wave=seq_len(T),id=seq_len(n)); s <- as.vector(t(state))
#'   for(j in 1:4) d[[paste0("q",j)]] <- factor(
#'     rbinom(n*T,1,ifelse(s==1,.85,.15)),levels=0:1)
#'   form_latent_transition(d,"id","wave",1:T,paste0("q",1:4),k=2,ntry=5)$criteria
#' }
form_latent_transition <- function(data,id,time,waves,items,k=2L,homogeneous=TRUE,ntry=10L,maxit=1000L,seed=123L) {
  .aff_require('LMest','latent Markov model'); .aff_ca_seed(seed)
  k<-.aff_ca_resample_int(k,'k'); ntry<-.aff_ca_resample_int(ntry,'ntry'); maxit<-.aff_ca_resample_int(maxit,'maxit')
  if(!is.logical(homogeneous)||length(homogeneous)!=1L||is.na(homogeneous)||is.null(seed)) .aff_abort('Supply homogeneous and a seed explicitly.')
  if(!length(items)) .aff_abort('Supply at least one categorical item.')
  a<-.aff_long_prepare(data,id,time,waves,items);ix<-.aff_long_index(a)
  if(anyNA(ix)||anyNA(a$d[items])) .aff_abort('Latent Markov route requires balanced complete panels; no structural imputation.')
  if(a$n<2L||k>=a$n) .aff_abort('Too few respondents relative to states.')
  z<-data.frame(id=a$unit,time=a$wave)
  for(j in seq_along(items)) {y<-a$d[[items[j]]];if(!is.factor(y)||nlevels(y)<2L||any(table(y)==0L)) .aff_abort('Declare and observe all item categories.');z[[paste0('item',j)]]<-as.integer(y)-1L}
  cap<-.aff_ca_capture_draw(function() .aff_ca_with_seed(seed,function() LMest::lmest(data=z,index=c('id','time'),k=as.integer(k),modBasic=if(homogeneous)1L else 0L,start=0L,ntry=as.integer(ntry),maxit=as.integer(maxit),seed=seed,output=FALSE)))
  fit<-cap$value;if(is.null(fit)) .aff_abort('Latent Markov engine failed: ',cap$error)
  if(!inherits(fit,'LMbasic')||length(fit$lk)!=1L||!is.finite(fit$lk)||length(fit$piv)!=k) .aff_abort('Unexpected LMest result contract.')
  pi<-as.numeric(fit$piv);if(any(!is.finite(pi)|pi<0)||abs(sum(pi)-1)>1e-6) .aff_abort('Invalid initial state probabilities.')
  P<-fit$Pi; if(length(dim(P))!=3L||any(dim(P)!=c(k,k,length(waves)))) .aff_abort('Unexpected LMest transition array dimensions.')
  tab<-do.call(rbind,lapply(seq.int(2L,length(waves)),function(j){m<-matrix(P[,,j],k,k);if(any(!is.finite(m)|m<0)||any(abs(rowSums(m)-1)>1e-6)) .aff_abort('Invalid transition matrix.');data.frame(interval=paste0('interval_',j-1L),from_wave=a$waves[j-1L],to_wave=a$waves[j],from=rep(seq_len(k),k),to=rep(seq_len(k),each=k),probability=as.vector(m))}))
  structure(list(backend_fit=fit,initial=data.frame(state=seq_len(k),probability=pi),transitions=tab,criteria=data.frame(k=k,logLik=fit$lk,AIC=fit$aic,BIC=fit$bic,parameters=fit$np),warnings=data.frame(warning=cap$warning),metadata=list(items=items,respondents=a$n,waves=a$waves,homogeneous=homogeneous,ntry=ntry,seed=seed,convergence='not certified')),class='agri_latent_transition')
}
#' Generate or fit one stage of longitudinal ordinal measurement invariance
#' @param data Wide data frame, one row per independent respondent.
#' @param occasion_items Named list of occasion-specific ordered factor columns in
#'  matching item order.
#' @param stage Configural, thresholds, loadings, intercepts or residuals; constraints
#'  are cumulative.
#' @param fit Logical; FALSE returns syntax for review, TRUE fits the specified stage.
#' @return An agri_long_invariance with syntax and optional fit indices.
#' @details One repeated construct, at least three items per occasion and three observed
#'  categories per item, complete cases only (errors otherwise). Uses Wu-Estabrook
#'  identification, theta, WLSMV. No automatic invariance decision.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' if (requireNamespace("lavaan", quietly = TRUE) && requireNamespace("semTools", quietly = TRUE)) {
#'   set.seed(18)
#'   d <- as.data.frame(matrix(sample(1:3,600,TRUE),100,6))
#'   names(d) <- letters[1:6]; d[] <- lapply(d,ordered,levels=1:3)
#'   form_longitudinal_invariance(d,list(t1=letters[1:3],t2=letters[4:6]),
#'     stage="thresholds",fit=FALSE)$syntax
#' }
form_longitudinal_invariance <- function(data,occasion_items,stage=c('configural','thresholds','loadings','intercepts','residuals'),fit=FALSE) {
  .aff_require('semTools','longitudinal invariance');.aff_require('lavaan','longitudinal invariance');stage<-match.arg(stage)
  f<-.aff_form(data);if(!is.null(f$design)) .aff_abort('Complex survey invariance not supported.');d<-.aff_quality_data(f);.aff_quality_named(occasion_items,'occasion_items')
  if(length(occasion_items)<2L||length(unique(lengths(occasion_items)))!=1L||min(lengths(occasion_items))<3L||!is.logical(fit)||length(fit)!=1L||is.na(fit)) .aff_abort('Supply at least two occasions and three matching items per occasion.')
  items<-unlist(occasion_items,use.names=FALSE);.aff_quality_columns(d,items,'longitudinal invariance');z<-d[items]
  if(anyNA(z)||nrow(z)<=length(items)||any(!vapply(z,function(y)is.ordered(y)&&nlevels(y)>=3L&&all(table(y)>0L),logical(1)))) .aff_abort('Complete ordered indicators with at least three observed categories and more respondents than indicators required.')
  for(j in seq_len(length(occasion_items[[1L]]))) {ls<-lapply(occasion_items,function(v)levels(z[[v[j]]]));if(!all(vapply(ls,identical,logical(1),ls[[1L]]))) .aff_abort('Repeated item anchors must match across occasions.')}
  # Safe internal manifest and latent names; preserve the original column map.
  original<-names(z);names(z)<-paste0('item',seq_along(z)); v<-split(names(z),rep(seq_along(occasion_items),lengths(occasion_items)));fac<-paste0('latent',seq_along(v))
  syntax<-paste(vapply(seq_along(v),function(j)paste(fac[j],'=~',paste(v[[j]],collapse=' + ')),character(1)),collapse='\n')
  seqc<-c('thresholds','loadings','intercepts','residuals');eq<-if(stage=='configural')'' else seqc[seq_len(match(stage,seqc))]
  s<-semTools::measEq.syntax(configural.model=syntax,data=z,ordered=names(z),parameterization='theta',ID.fac='std.lv',ID.cat='Wu.Estabrook.2016',longFacNames=list(construct=fac),long.equal=eq,return.fit=FALSE)
  text<-as.character(s);res<-NULL;metrics<-NULL;admissible<-NA;warn<-NA_character_
  if(fit) {cap<-.aff_ca_capture_draw(function() lavaan::cfa(text,data=z,ordered=names(z),parameterization='theta',estimator='WLSMV'));res<-cap$value;if(is.null(res)) .aff_abort(cap$error);admissible<-.aff_factor_admissible(res);warn<-cap$warning;if(admissible)metrics<-.aff_factor_fit_metrics(res)}
  structure(list(syntax=text,backend_fit=res,fit_indices=metrics,items=data.frame(original=original,internal=names(z)),audit=data.frame(stage=stage,respondents=nrow(z),fitted=fit,admissible=admissible,warning=warn),metadata=list(stage=stage,constraints=eq)),class='agri_long_invariance')
}
#' Plot longitudinal summaries
#' @param x Longitudinal audit, transitions, Markov scenario, latent transitions or
#'  fitted regression.
#' @param language English or Brazilian Portuguese.
#' @return A ggplot object.
#' @export
#' @examples
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   set.seed(42)
#'   d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
#'                   state = factor(sample(c("no", "yes"), 120, TRUE),
#'                          levels = c("no", "yes")))
#'   tr <- form_transitions(d, "id", "wave", 1:3, "state")
#'   # Example 1: transition summary plot
#'   form_plot_longitudinal(tr)
#'   # Example 2: Portuguese labels
#'   form_plot_longitudinal(tr, language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_plot_longitudinal <- function(x,language=c('en','pt-BR')) {
  .aff_require('ggplot2','longitudinal plots');tr<-function(en,pt).aff_tr(.aff_language(language),en,pt)
  if(inherits(x,'agri_long_audit')) {d<-x$waves;d$wave<-factor(d$wave,levels=d$wave);return(ggplot2::ggplot(d,ggplot2::aes(x=.data$wave,y=.data$baseline_retention,group=1))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::coord_cartesian(ylim=c(0,1))+ggplot2::labs(x=tr('Wave','Onda'),y=tr('Baseline cohort retention','Reten\u00e7\u00e3o da coorte inicial'))+ggplot2::theme_minimal())}
  if(inherits(x,c('agri_long_transition','agri_latent_transition'))) {d<-x$transitions;d$interval<-factor(d$interval,levels=unique(d$interval));return(ggplot2::ggplot(d,ggplot2::aes(x=factor(.data$to),y=factor(.data$from),fill=.data$probability))+ggplot2::geom_tile()+ggplot2::facet_wrap(stats::as.formula('~interval'))+ggplot2::scale_fill_gradient(limits=c(0,1),low='white',high='#0072B2',na.value='grey75')+ggplot2::labs(x=tr('Destination','Destino'),y=tr('Origin','Origem'),fill=tr('Probability','Probabilidade'))+ggplot2::theme_minimal())}
  if(inherits(x,'agri_markov_scenario')) return(ggplot2::ggplot(x$projection,ggplot2::aes(x=.data$step,y=.data$probability,colour=.data$category))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::coord_cartesian(ylim=c(0,1))+ggplot2::labs(x=tr('Step','Passo'),y=tr('Scenario probability','Probabilidade do cen\u00e1rio'),colour=tr('Category','Categoria'))+ggplot2::theme_minimal())
  if(inherits(x,'agri_long_fit')) return(ggplot2::ggplot(x$coefficients,ggplot2::aes(x=.data$term,y=.data$estimate))+ggplot2::geom_hline(yintercept=0,linetype=2)+ggplot2::geom_point()+ggplot2::geom_errorbar(ggplot2::aes(ymin=.data$lower,ymax=.data$upper),width=.15)+ggplot2::coord_flip()+ggplot2::labs(x=NULL,y=tr('Coefficient (Wald interval)','Coeficiente (intervalo de Wald)'))+ggplot2::theme_minimal())
  .aff_abort('Unsupported longitudinal plot object.')
}
interpret.agri_long_audit <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Retention is relative to respondents recorded at the first wave. Missing visits do not establish dropout or ineligibility.','A reten\u00e7\u00e3o refere-se aos respondentes registrados na primeira onda. Visitas ausentes n\u00e3o comprovam abandono ou inelegibilidade.')
interpret.agri_long_transition <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Transition probabilities condition on observed adjacent pairs; repeated pairs are dependent. Gaps are not bridged.','Probabilidades de transi\u00e7\u00e3o condicionadas aos pares consecutivos observados; pares repetidos s\u00e3o dependentes. Lacunas n\u00e3o s\u00e3o interligadas.')
interpret.agri_markov_scenario <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Projection assumes homogeneous first-order transitions and equally spaced waves; it is a scenario, not a validated forecast.','A proje\u00e7\u00e3o pressup\u00f5e transi\u00e7\u00f5es homog\u00eaneas de primeira ordem e ondas equidistantes; \u00e9 um cen\u00e1rio, n\u00e3o uma previs\u00e3o validada.')
interpret.agri_long_fit <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'GEE estimates marginal associations; mixed models estimate conditional associations. Inspect clustering, missingness and engine convergence; no causal interpretation.','GEE estima associa\u00e7\u00f5es marginais; modelos mistos estimam associa\u00e7\u00f5es condicionais. Examine agrupamento, aus\u00eancias e converg\u00eancia; sem interpreta\u00e7\u00e3o causal.')
interpret.agri_latent_transition <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Latent states are model-dependent and arbitrarily labeled. Inspect identification, local maxima and convergence before interpreting transitions.','Estados latentes dependem do modelo e possuem r\u00f3tulos arbitr\u00e1rios. Examine identifica\u00e7\u00e3o, m\u00e1ximos locais e converg\u00eancia antes de interpretar transi\u00e7\u00f5es.')
interpret.agri_long_invariance <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Review generated syntax and fit before proceeding to additional constraints. No automatic decision of longitudinal invariance.','Examine a sintaxe gerada e o ajuste antes de impor novas restri\u00e7\u00f5es. N\u00e3o h\u00e1 decis\u00e3o autom\u00e1tica de invari\u00e2ncia longitudinal.')
