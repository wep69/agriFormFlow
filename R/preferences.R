# Explicit long-format choice data: one row per available alternative, one choice per
# task.
.aff_choice_prepare <- function(data, id, task, alternative, attributes, choice=NULL) {
  f <- .aff_form(data)
  if(!is.null(f$design)) .aff_abort('Complex survey choice models are not supported.')
  d <- .aff_quality_data(f)
  keys <- c(id,task,alternative,choice,attributes)
  .aff_quality_columns(d,keys,'choice design')
  if(!all(lengths(list(id,task,alternative))==1L)||(!is.null(choice)&&length(choice)!=1L)||!length(attributes)||any(!grepl('^[A-Za-z][A-Za-z0-9_.]*$',attributes))||any(make.names(attributes)!=attributes)||any(attributes %in% c('strata','Surv','cluster'))) .aff_abort('Use distinct scalar keys and syntactic numeric attribute names.')
  if(anyNA(d[keys])) .aff_abort('Missing or protected choice cells: supply complete eligible tasks explicitly.')
  if(any(!vapply(d[attributes],function(v) is.numeric(v)&&all(is.finite(v)),logical(1)))) .aff_abort('Attributes must be finite numeric columns; explicitly encode categorical levels.')
  if(any(!nzchar(as.character(d[[id]])))||any(!nzchar(as.character(d[[task]])))||any(!nzchar(as.character(d[[alternative]])))) .aff_abort('Empty choice identifiers.')
  respondent <- match(d[[id]],unique(d[[id]])); tt <- match(d[[task]],unique(d[[task]])); alt <- as.character(d[[alternative]])
  set <- match(paste(respondent,tt,sep='/'),unique(paste(respondent,tt,sep='/')))
  if(anyDuplicated(data.frame(set,alt))) .aff_abort('Duplicate alternative within respondent-task.')
  idx <- split(seq_len(nrow(d)),set)
  if(any(lengths(idx)<2L)) .aff_abort('At least two available alternatives per task required.')
  y <- NULL
  if(!is.null(choice)) {
    y <- d[[choice]]
    if(!(is.logical(y)||is.numeric(y))||any(!y%in%c(0,1))) .aff_abort('Choice must be logical or numeric 0/1.')
    y <- as.integer(y)
    if(any(vapply(idx,function(i) sum(y[i])!=1L,logical(1)))) .aff_abort('Exactly one selected alternative per task required.')
  }
  X <- as.matrix(d[attributes]); xc <- X
  for(i in idx) xc[i,] <- sweep(X[i,,drop=FALSE],2,colMeans(X[i,,drop=FALSE]))
  list(X=X,centered=xc,group=set,respondent=respondent,alt=alt,indices=idx,y=y,attributes=attributes)
}
.aff_choice_softmax <- function(eta,idx) {
  if(any(!is.finite(eta))) .aff_abort('Nonfinite choice utility.')
  p <- numeric(length(eta))
  for(i in idx) {e<-exp(eta[i]-max(eta[i]));p[i]<-e/sum(e)}
  p
}
.aff_choice_coef <- function(b,V,conf_level) {
  se<-sqrt(diag(V)); z<-stats::qnorm((1+conf_level)/2)
  data.frame(term=names(b),estimate=unname(b),se=unname(se),lower=unname(b-z*se),upper=unname(b+z*se),row.names=NULL)
}
#' Audit a long-format discrete choice design
#' @param data Long data frame or form, one row per available alternative.
#' @param id,task,alternative Names of respondent, task and alternative columns.
#' @param attributes Numeric design columns, explicitly coded.
#' @param choice Optional logical or 0/1 choice column.
#' @return An audit with within-task rank, condition number and attribute variation.
#' @export
#' @examples
#' set.seed(42)
#' d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:30)
#' d$cost <- rep(c(100, 200, 300), 120) + rnorm(nrow(d), sd = 5)
#' d$benefit <- rep(c(1, 2, 4), 120)
#' d$choice <- as.integer(d$alternative == "B")
#' # Example 1: audit the design before fitting
#' form_choice_design(d, "id", "task", "alternative",
#'                    c("cost", "benefit"), "choice")
#' # Example 2: audit without observed choices
#' form_choice_design(d, "id", "task", "alternative", c("cost", "benefit"))
#' # Example 3: single-attribute design
#' form_choice_design(d, "id", "task", "alternative", "cost", "choice")
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_choice_design <- function(data,id,task,alternative,attributes,choice=NULL) {
  a<-.aff_choice_prepare(data,id,task,alternative,attributes,choice)
  s<-svd(a$centered,nu=0,nv=0)$d; rank<-qr(a$centered)$rank
  structure(list(design=data.frame(respondents=length(unique(a$respondent)),tasks=length(a$indices),alternatives=nrow(a$X),parameters=ncol(a$X),rank=rank,condition=if(rank<ncol(a$X)) Inf else max(s)/min(s),min_alternatives=min(lengths(a$indices)),max_alternatives=max(lengths(a$indices))),attributes=data.frame(attribute=attributes,within_task_sd=sqrt(colMeans(a$centered^2)),varying_tasks=vapply(seq_along(attributes),function(j) sum(vapply(a$indices,function(i) length(unique(a$X[i,j]))>1L,logical(1))),integer(1))),metadata=list(estimand='within-task utility differences')),class='agri_choice_design')
}
#' Fit conditional, mixed or latent class logit choice models
#' @inheritParams form_choice_design
#' @param model Conditional logit, mixed logit or latent class logit.
#' @param random Named normal random coefficients for mixed logit.
#' @param classes Number of latent preference classes.
#' @param draws Simulation draws for mixed logit.
#' @param seed Local random seed.
#' @param conf_level Confidence level for conditional logit Wald intervals.
#' @return An agri_choice_fit with original engine, coefficients and diagnostics.
#' @details Conditional logit uses the stratified Cox likelihood with one event per task
#'  and respondent-cluster sandwich variance. Mixed and latent class routes require
#'  identical available alternative labels in each task and retain the
#'  engine's parameterization; no automatic model selection or convergence certification.
#' @export
#' @examples
#' set.seed(42)
#' d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
#' d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
#' d$benefit <- rep(c(1, 2, 4), 240)
#' utility <- -0.01 * d$cost + 0.6 * d$benefit +
#'   rnorm(nrow(d), sd = 0.5)
#' d$choice <- as.integer(utility == ave(utility, d$id, d$task,
#'                                       FUN = max))
#'
#' if (requireNamespace("survival", quietly = TRUE)) {
#'   # Example 1: conditional logit choice model
#'   fit <- form_choice(d, "id", "task", "alternative",
#'                      c("cost", "benefit"), "choice",
#'                      model = "conditional")
#'   fit
#'   # Example 2: design audit before fitting
#'   form_choice_design(d, "id", "task", "alternative",
#'                      c("cost", "benefit"), "choice")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_choice <- function(data,id,task,alternative,attributes,choice,model=c('conditional','mixed','latent_class'),random=NULL,classes=2L,draws=200L,seed=123L,conf_level=.95) {
  model<-match.arg(model); .aff_ca_seed(seed); .aff_ca_probability(conf_level,'conf_level')
  if(is.null(choice)) .aff_abort('A choice column is required.')
  a<-.aff_choice_prepare(data,id,task,alternative,attributes,choice)
  audit<-form_choice_design(data,id,task,alternative,attributes,choice)
  if(audit$design$rank<ncol(a$X)) .aff_abort('Within-task design is rank deficient.')
  if(audit$design$respondents<2L) .aff_abort('At least two independent respondents required; not a sample adequacy criterion.')
  z<-as.data.frame(a$X); names(z)<-attributes
  reserved<-c('.aff_chosen','.aff_set','.aff_id','.aff_alt','.aff_time')
  if(any(attributes%in%reserved)) .aff_abort('Reserved attribute name.')
  z$.aff_chosen<-a$y; z$.aff_set<-a$group; z$.aff_id<-a$respondent; z$.aff_alt<-a$alt; z$.aff_time<-1
  if(model=='conditional') {
    if(!is.null(random)) .aff_abort('Random coefficients require mixed logit.')
    .aff_require('survival','conditional choice logit')
    strata<-survival::strata; Surv<-survival::Surv
    fm<-stats::reformulate(c(attributes,'strata(.aff_set)'),response='Surv(.aff_time, .aff_chosen)',env=environment())
    cap<-.aff_ca_capture_draw(function() survival::coxph(fm,data=z,ties='efron',cluster=z$.aff_id,robust=TRUE,singular.ok=FALSE,model=TRUE,x=TRUE,na.action=stats::na.fail))
    if(is.null(cap$value)) .aff_abort(cap$error)
    fit<-cap$value; if(!is.na(cap$warning)) warning(cap$warning,call.=FALSE)
    b<-stats::coef(fit); V<-stats::vcov(fit)
    if(!all(is.finite(b))||any(!is.finite(V))||any(diag(V)<0)||!identical(names(b),attributes)) .aff_abort('Invalid conditional logit coefficients or covariance.')
    tab<-.aff_choice_coef(b,V,conf_level); engine_name<-'survival'; p<-.aff_choice_softmax(drop(a$X%*%b),a$indices)
    diagnostics<-data.frame(log_likelihood=sum(log(p[a$y==1L])),mean_log_loss=-mean(log(p[a$y==1L])),accuracy=mean(vapply(a$indices,function(i) {w<-p[i]==max(p[i]);sum(a$y[i][w])/sum(w)},numeric(1))))
  } else {
    .aff_require('mlogit','heterogeneous choice data'); .aff_require('gmnl','heterogeneous choice models')
    if(!all(vapply(a$indices,function(i) setequal(a$alt[i],a$alt[a$indices[[1L]]]),logical(1)))) .aff_abort('Heterogeneous routes require the same available alternative labels per task.')
    if(model=='mixed'&&(!is.character(random)||!length(random)||is.null(names(random))||anyDuplicated(names(random))||!all(names(random)%in%attributes)||anyNA(random)||!all(random=='n'))) .aff_abort('Supply named normal random coefficients, e.g. c(price="n").')
    if(model=='latent_class'&&!is.null(random)) .aff_abort('Random coefficients are not used in latent class logit.')
    classes<-.aff_ca_resample_int(classes,'classes',2L); draws<-.aff_ca_resample_int(draws,'draws',2L)
    z$.aff_chosen<-as.logical(z$.aff_chosen)
    md<-mlogit::mlogit.data(z,choice='.aff_chosen',shape='long',chid.var='.aff_set',alt.var='.aff_alt',id.var='.aff_id')
    rhs<-paste(attributes,collapse=' + '); fm<-stats::as.formula(paste('.aff_chosen ~',rhs,if(model=='mixed') '| 0' else '| 0 | 0 | 0 | 1'))
    if(is.null(seed)) .aff_abort('An explicit seed is required for heterogeneous choice models.')
    cap<-.aff_ca_capture_draw(function() .aff_ca_with_seed(seed,function() if(model=='mixed') gmnl::gmnl(fm,data=md,model='mixl',ranp=random,R=draws,panel=TRUE,correlation=FALSE,seed=seed) else gmnl::gmnl(fm,data=md,model='lc',Q=classes,panel=TRUE,seed=seed)))
    if(is.null(cap$value)) .aff_abort(cap$error)
    fit<-cap$value; if(!is.na(cap$warning)) warning(cap$warning,call.=FALSE)
    b<-stats::coef(fit); if(!length(b)||any(!is.finite(b))) .aff_abort('Nonfinite heterogeneous choice coefficients.')
    tab<-data.frame(term=names(b),estimate=unname(b)); V<-NULL; engine_name<-'gmnl'; ll<-as.numeric(stats::logLik(fit));if(length(ll)!=1L||!is.finite(ll)) .aff_abort('Invalid heterogeneous log likelihood.'); diagnostics<-data.frame(log_likelihood=ll)
  }
  structure(list(engine=fit,coefficients=tab,covariance=V,design=audit$design,attributes=audit$attributes,diagnostics=diagnostics,engine_warnings=data.frame(warning=cap$warning),metadata=list(model=model,engine=engine_name,conf_level=conf_level,seed=seed,random=random,classes=classes,draws=draws,attribute_names=attributes)),class='agri_choice_fit')
}
#' Predict conditional choice probabilities for a specified choice scenario
#' @param x Conditional choice fit.
#' @inheritParams form_choice_design
#' @return Scenario probabilities in input order; no sampling intervals.
#' @export
#' @examples
#' set.seed(42)
#' d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
#' d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
#' d$benefit <- rep(c(1, 2, 4), 240)
#' utility <- -0.01 * d$cost + 0.6 * d$benefit +
#'   rnorm(nrow(d), sd = 0.5)
#' d$choice <- as.integer(utility == ave(utility, d$id, d$task,
#'                                       FUN = max))
#'
#' if (requireNamespace("survival", quietly = TRUE)) {
#'   fit <- form_choice(d, "id", "task", "alternative",
#'                      c("cost", "benefit"), "choice",
#'                      model = "conditional")
#'   # Example 1: probabilities for a new scenario task
#'   scenario <- data.frame(id = "scenario", task = 1L,
#'                          alternative = c("A", "B", "C"),
#'                          cost = c(100, 200, 300), benefit = c(1, 2, 4))
#'   form_choice_predict(fit, scenario, "id", "task", "alternative")
#'   # Example 2: cheaper alternative B
#'   scenario$cost[2] <- 120
#'   form_choice_predict(fit, scenario, "id", "task", "alternative")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_choice_predict <- function(x,data,id,task,alternative) {
  if(!inherits(x,'agri_choice_fit')||x$metadata$model!='conditional') .aff_abort('Prediction currently supports conditional logit only.')
  a<-.aff_choice_prepare(data,id,task,alternative,x$metadata$attribute_names)
  b<-stats::coef(x$engine); p<-.aff_choice_softmax(drop(a$X%*%b),a$indices)
  structure(list(probabilities=data.frame(row=seq_along(p),scenario=a$group,alternative=a$alt,probability=p),metadata=list(model='conditional',scenario_only=TRUE)),class='agri_choice_prediction')
}
#' Willingness to pay and range-dependent attribute importance
#' @param x Conditional choice fit.
#' @param cost Numeric cost coefficient name, with a strictly negative estimate.
#' @param attributes Names of non-cost coefficients for WTP, or NULL for all.
#' @param ranges Optional named nonnegative numeric ranges of explicitly coded attributes.
#' @param conf_level Wald confidence level.
#' @return WTP estimates with delta intervals (suppressed when cost interval includes
#'  zero), and optional range-specific importance.
#' @export
#' @examples
#' set.seed(42)
#' d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
#' d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
#' d$benefit <- rep(c(1, 2, 4), 240)
#' utility <- -0.01 * d$cost + 0.6 * d$benefit +
#'   rnorm(nrow(d), sd = 0.5)
#' d$choice <- as.integer(utility == ave(utility, d$id, d$task,
#'                                       FUN = max))
#'
#' if (requireNamespace("survival", quietly = TRUE)) {
#'   fit <- form_choice(d, "id", "task", "alternative",
#'                      c("cost", "benefit"), "choice",
#'                      model = "conditional")
#'   # Example 1: willingness to pay for benefit
#'   form_choice_value(fit, "cost")
#'   # Example 2: utility range importance over declared ranges
#'   form_choice_value(fit, "cost", ranges = c(cost = 200, benefit = 3))
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_choice_value <- function(x,cost,attributes=NULL,ranges=NULL,conf_level=.95) {
  if(!inherits(x,'agri_choice_fit')||x$metadata$model!='conditional') .aff_abort('WTP currently supports conditional logit only.')
  .aff_ca_probability(conf_level,'conf_level'); b<-stats::coef(x$engine); V<-x$covariance
  if(length(cost)!=1L||!cost%in%names(b)||b[cost]>=0) .aff_abort('A negative estimated cost coefficient is required.')
  if(is.null(attributes)) attributes<-setdiff(names(b),cost)
  if(!length(attributes)||anyDuplicated(attributes)||!all(attributes%in%setdiff(names(b),cost))) .aff_abort('Invalid WTP attributes.')
  z<-stats::qnorm((1+conf_level)/2); stable<-b[cost]+z*sqrt(V[cost,cost])<0
  wtp<-do.call(rbind,lapply(attributes,function(j) {g<-stats::setNames(rep(0,length(b)),names(b));g[j]<- -1/b[cost];g[cost]<-b[j]/b[cost]^2;vv<-drop(t(g)%*%V%*%g);if(vv < -1e-10) .aff_abort('Invalid WTP variance.');se<-sqrt(max(0,vv));v<- -b[j]/b[cost];data.frame(attribute=j,estimate=unname(v),se=if(stable)se else NA_real_,lower=if(stable)unname(v-z*se) else NA_real_,upper=if(stable)unname(v+z*se) else NA_real_)}))
  imp<-NULL
  if(!is.null(ranges)) {
    if(!is.numeric(ranges)||!length(ranges)||is.null(names(ranges))||anyDuplicated(names(ranges))||!all(names(ranges)%in%names(b))||any(!is.finite(ranges)|ranges<0)) .aff_abort('Supply named finite nonnegative ranges.')
    v<-abs(b[names(ranges)])*ranges; if(sum(v)<=0) .aff_abort('Zero total utility range.')
    imp<-data.frame(attribute=names(ranges),range=unname(ranges),utility_range=unname(v),importance=unname(v/sum(v)))
  }
  structure(list(wtp=wtp,importance=imp,metadata=list(cost=cost,cost_interval_excludes_zero=stable,conf_level=conf_level)),class='agri_choice_value')
}
#' Analyze object-case best-worst scaling
#' @param data Long data with one row per displayed item and separate 0/1 best and worst
#'  markers.
#' @param id,task,item Names of respondent, task and item columns.
#' @param best,worst Names of best and worst indicator columns.
#' @param fit Fit paired MaxDiff model as well as counts.
#' @param max_pairs Maximum number of expanded ordered pairs.
#' @return Descriptive exposure-adjusted scores and optional conditional MaxDiff fit.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' d <- data.frame(id=rep(1:2,each=3), task=1,
#'   item=rep(c("a","b","c"),2), best=c(1,0,0,0,1,0),
#'   worst=c(0,0,1,0,0,1))
#' form_bws(d,"id","task","item","best","worst",fit=FALSE)$scores
form_bws <- function(data,id,task,item,best,worst,fit=TRUE,max_pairs=1000000L) {
  f<-.aff_form(data); if(!is.null(f$design)) .aff_abort('Complex survey BWS not supported.')
  d<-.aff_quality_data(f); .aff_quality_columns(d,c(id,task,item,best,worst),'BWS')
  if(any(lengths(list(id,task,item,best,worst))!=1L)||anyNA(d[c(id,task,item,best,worst)])) .aff_abort('Complete scalar BWS columns required.')
  if(!is.logical(fit)||length(fit)!=1L||is.na(fit)) .aff_abort('fit must be logical.')
  max_pairs<-.aff_ca_resample_int(max_pairs,'max_pairs')
  # The best and worst columns must both have exactly one selected item per task.
  tmp<-data.frame(respondent=d[[id]],task=d[[task]],item=as.character(d[[item]]),best=d[[best]],worst=d[[worst]],dummy=0)
  a<-.aff_choice_prepare(tmp,'respondent','task','item','dummy','best')
  w<-.aff_choice_prepare(tmp,'respondent','task','item','dummy','worst')
  if(any(a$y+w$y>1L)) .aff_abort('Best and worst must be distinct.')
  lev<-sort(unique(a$alt)); exposure<-tabulate(match(a$alt,lev),length(lev)); B<-tabulate(match(a$alt[a$y==1L],lev),length(lev)); W<-tabulate(match(a$alt[w$y==1L],lev),length(lev))
  scores<-data.frame(item=lev,exposure=exposure,best=B,worst=W,score=(B-W)/exposure)
  out<-NULL
  if(fit) {
    if(sum(as.double(lengths(a$indices))*(lengths(a$indices)-1))>max_pairs) .aff_abort('MaxDiff pair expansion exceeds max_pairs.')
    terms<-paste0('item_',seq_len(length(lev)-1L));
    pairs<-lapply(a$indices,function(i) {
      p<-expand.grid(b=i,w=i);p<-p[p$b!=p$w,,drop=FALSE];
      z<-data.frame(respondent=a$respondent[i[1]],task=a$group[i[1]],pair=seq_len(nrow(p)),choice=a$y[p$b]*w$y[p$w]);
      for(j in seq_along(terms)) z[[terms[j]]]<-as.integer(a$alt[p$b]==lev[j+1L])-as.integer(a$alt[p$w]==lev[j+1L]);z
    })
    out<-form_choice(do.call(rbind,pairs),'respondent','task','pair',terms,'choice')
    u<-c(0,stats::coef(out$engine)); scores$utility<-unname(u); e<-exp(u-max(u));scores$share<-unname(e/sum(e))
  }
  structure(list(scores=scores,fit=out,metadata=list(reference=lev[1L],model=if(fit)'paired MaxDiff' else 'counts',tasks=length(a$indices))),class='agri_form_bws')
}
#' Fit Bradley-Terry paired comparisons or Plackett-Luce rankings
#' @param rankings Numeric matrix, one independent ranking per row; zero denotes
#'  unranked, positive integer ranks may tie.
#' @param model Bradley-Terry (two ranked items per row, no ties) or Plackett-Luce.
#' @param npseudo Nonnegative pseudo-ranking weight, explicit regularization (default
#'  zero).
#' @return Engine fit and normalized item worths.
#' @export
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' if (requireNamespace("PlackettLuce", quietly = TRUE)) {
#'   r <- rbind(c(1,2,0),c(2,1,0),c(1,0,2),c(2,0,1),c(0,1,2),c(0,2,1))
#'   colnames(r) <- c("a","b","c")
#'   form_rank_preference(r,"bradley_terry")$worth
#' }
form_rank_preference <- function(rankings,model=c('plackett_luce','bradley_terry'),npseudo=0) {
  model<-match.arg(model); r<-as.matrix(rankings)
  if(!is.numeric(r)||any(!is.finite(r)|r<0|r!=floor(r))||nrow(r)<2L||ncol(r)<2L||is.null(colnames(r))||anyNA(colnames(r))||any(!nzchar(colnames(r)))||anyDuplicated(colnames(r))||any(rowSums(r>0)<2L)||any(colSums(r>0)==0L)) .aff_abort('Complete numeric ranks with unique item names and >=2 ranked items per row required.')
  if(model=='bradley_terry'&&(any(rowSums(r>0)!=2L)||any(apply(r,1,function(v) length(unique(v[v>0]))!=2L)))) .aff_abort('Bradley-Terry requires two strictly ordered items per row.')
  if(!is.numeric(npseudo)||length(npseudo)!=1L||!is.finite(npseudo)||npseudo<0) .aff_abort('Invalid pseudo-ranking weight.')
  .aff_require('PlackettLuce','ranking preference')
  cap<-.aff_ca_capture_draw(function() PlackettLuce::PlackettLuce(PlackettLuce::as.rankings(r,input='rankings'),npseudo=npseudo))
  if(is.null(cap$value)) .aff_abort(cap$error)
  fit<-cap$value; if(!is.na(cap$warning)) warning(cap$warning,call.=FALSE)
  b<-stats::coef(fit,log=FALSE,type='worth'); if(!setequal(names(b),colnames(r))||any(!is.finite(b)|b<0)||abs(sum(b)-1)>1e-6) .aff_abort('Invalid ranking worth estimates.')
  structure(list(engine=fit,worth=data.frame(item=names(b),worth=as.numeric(b)),engine_warnings=data.frame(warning=cap$warning),metadata=list(model=model,npseudo=npseudo,n=nrow(r))),class='agri_rank_preference')
}
#' Plot choice and preference summaries
#' @param x Choice fit, prediction, WTP, BWS or ranking result.
#' @param language English or Brazilian Portuguese.
#' @return A ggplot object.
#' @export
#' @examples
#' set.seed(42)
#' d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
#' d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
#' d$benefit <- rep(c(1, 2, 4), 240)
#' utility <- -0.01 * d$cost + 0.6 * d$benefit +
#'   rnorm(nrow(d), sd = 0.5)
#' d$choice <- as.integer(utility == ave(utility, d$id, d$task,
#'                                       FUN = max))
#'
#' if (requireNamespace("survival", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   fit <- form_choice(d, "id", "task", "alternative",
#'                      c("cost", "benefit"), "choice",
#'                      model = "conditional")
#'   # Example 1: choice coefficients
#'   form_plot_preference(fit)
#'   # Example 2: Portuguese labels
#'   form_plot_preference(fit, language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_plot_preference <- function(x,language=c('en','pt-BR')) {
  .aff_require('ggplot2','preference plots'); language<-.aff_language(language); tr<-function(en,pt).aff_tr(language,en,pt)
  if(inherits(x,'agri_choice_fit')) {d<-x$coefficients;d$label<-d$term;d$value<-d$estimate;lab<-tr('Utility coefficient','Coeficiente de utilidade')}
  else if(inherits(x,'agri_choice_prediction')) {d<-x$probabilities;d$label<-d$alternative;d$value<-d$probability;lab<-tr('Choice probability','Probabilidade de escolha')}
  else if(inherits(x,'agri_choice_value')) {d<-x$wtp;d$label<-d$attribute;d$value<-d$estimate;lab<-tr('Willingness to pay','Disposi\u00e7\u00e3o a pagar')}
  else if(inherits(x,'agri_form_bws')) {d<-x$scores;d$label<-d$item;d$value<-d$score;lab<-tr('Exposure-adjusted best minus worst','Melhor menos pior por exposi\u00e7\u00e3o')}
  else if(inherits(x,'agri_rank_preference')) {d<-x$worth;d$label<-d$item;d$value<-d$worth;lab<-tr('Normalized worth','Valor relativo normalizado')}
  else .aff_abort('Unsupported preference plot object.')
  p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$label,y=.data$value))+ggplot2::geom_point(size=2,colour='#0072B2')+ggplot2::coord_flip()+ggplot2::theme_minimal()+ggplot2::labs(x=NULL,y=lab)
  if(all(c('lower','upper')%in%names(d))) p<-p+ggplot2::geom_errorbar(ggplot2::aes(ymin=.data$lower,ymax=.data$upper),width=.15,na.rm=TRUE)
  if(inherits(x,'agri_choice_prediction')) p<-p+ggplot2::facet_wrap(stats::as.formula('~scenario'))
  p
}
interpret.agri_choice_design <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Within-task rank is an identification screening, not a guarantee of adequate design efficiency or sample size.','O posto dentro das tarefas \u00e9 uma triagem de identifica\u00e7\u00e3o, n\u00e3o uma garantia de efici\u00eancia do delineamento ou adequa\u00e7\u00e3o amostral.')
interpret.agri_choice_fit <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Stated choice coefficients describe relative utilities under the fitted model, not actual adoption. Inspect engine convergence and identification.','Coeficientes de escolha declarada descrevem utilidades relativas sob o modelo ajustado, n\u00e3o ado\u00e7\u00e3o efetiva. Examine a converg\u00eancia e identifica\u00e7\u00e3o do motor.')
interpret.agri_choice_prediction <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Predictions are conditional on the alternatives and attributes supplied; not observed market shares.','Predi\u00e7\u00f5es condicionadas \u00e0s alternativas e atributos fornecidos; n\u00e3o representam participa\u00e7\u00f5es observadas no mercado.')
interpret.agri_choice_value <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'WTP is a utility coefficient ratio, in cost units per attribute unit. Near-zero cost makes ratios unstable; importance depends on specified ranges.','A disposi\u00e7\u00e3o a pagar \u00e9 uma raz\u00e3o de coeficientes, em unidades do custo por unidade do atributo. Custo pr\u00f3ximo de zero torna a raz\u00e3o inst\u00e1vel; a import\u00e2ncia depende dos intervalos especificados.')
interpret.agri_form_bws <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Best-worst counts are exposure-adjusted descriptions; paired MaxDiff assumes utility differences. Shares are model-based, not empirical market shares.','Contagens melhor-pior s\u00e3o descri\u00e7\u00f5es ajustadas pela exposi\u00e7\u00e3o; MaxDiff pareado pressup\u00f5e diferen\u00e7as de utilidade. Participa\u00e7\u00f5es s\u00e3o modeladas, n\u00e3o participa\u00e7\u00f5es emp\u00edricas de mercado.')
interpret.agri_rank_preference <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Worths describe relative preference under independent rankings and the specified pseudo-ranking weight.','Valores relativos descrevem prefer\u00eancias sob ordena\u00e7\u00f5es independentes e o peso especificado de pseudo-ordena\u00e7\u00f5es.')
