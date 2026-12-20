.reg09g_data <- function() {
  data.frame(y=factor(rep(c('no','yes','no','yes','yes','no'),20),levels=c('no','yes')),x=rep(c(-2,-1,0,1,2,3),20),g=factor(rep(c('A','B','C','D'),each=30)))
}
test_that('binary coefficients agree with stats and predictions sum to one', {
  d<-.reg09g_data(); f<-form_regression(d,y~x)
  ref<-stats::glm(y~x,data=d,family=stats::binomial())
  expect_equal(f$coefficients$estimate,unname(stats::coef(ref)),tolerance=1e-8)
  p<-form_predict(f,d)$probabilities
  expect_equal(unname(p[,'yes']),unname(stats::predict(ref,type='response')),tolerance=1e-8)
  expect_equal(unname(rowSums(p)),rep(1,nrow(d)))
})
test_that('case deletion and model syntax require explicit choices', {
  d<-.reg09g_data();d$x[2]<-NA_real_
  expect_error(form_regression(d,y~x),'Incomplete')
  expect_equal(form_regression(d,y~x,missing='complete')$audit$n_complete,119)
  expect_error(form_regression(d,y~.,missing='complete'),'explicit columns')
  expect_error(form_regression(d,y~log(x),missing='complete'),'explicit columns')
  expect_error(form_regression(transform(d,y=as.character(y)),y~x),'factor')
})
test_that('bias reduction is explicit and finite under separation', {
  skip_if_not_installed('brglm2')
  d<-data.frame(y=factor(rep(c('no','yes'),each=20)),x=rep(c(-1,1),each=20))
  f<-form_regression(d,y~x,engine='bias_reduced')
  expect_true(all(is.finite(f$coefficients$estimate)))
  expect_equal(f$metadata$engine,'brglm2')
  if(requireNamespace('detectseparation',quietly=TRUE))expect_error(form_regression(d,y~x,separation_check=TRUE),'Separation detected')
})
test_that('multinomial probabilities and labels agree with nnet', {
  skip_if_not_installed('nnet')
  set.seed(12);d<-data.frame(y=factor(sample(letters[1:3],300,TRUE)),x=rnorm(300))
  f<-form_regression(d,y~x,family='multinomial');ref<-nnet::multinom(y~x,d,trace=FALSE,Hess=TRUE)
  p<-form_predict(f,d)$probabilities
  expect_equal(unname(p),unname(stats::predict(ref,newdata=d,type='probs')),tolerance=1e-7)
  expect_identical(colnames(p),levels(d$y));expect_equal(nrow(form_predict(f,d[1,,drop=FALSE])$probabilities),1L)
})
test_that('ordinal probability and partial proportional odds adapter', {
  skip_if_not_installed('ordinal')
  set.seed(42);n<-600;d<-data.frame(x=rnorm(n),g=factor(sample(c('A','B'),n,TRUE)))
  d$y<-ordered(cut(.4*d$x+rlogis(n),c(-Inf,-.7,.8,Inf),labels=c('low','medium','high')))
  f<-form_regression(d,y~x+g,family='ordinal');ref<-ordinal::clm(y~x+g,data=d)
  expect_equal(unname(form_predict(f,d)$probabilities),unname(stats::predict(ref,newdata=d[c('x','g')],type='prob')$fit),tolerance=1e-7)
  pp<-form_regression(d,y~x,family='ordinal',nominal=~g)
  expect_true(pp$metadata$partial_odds);expect_equal(unname(rowSums(form_predict(pp,d)$probabilities)),rep(1,n))
})
test_that('survey design engine cannot be silently ignored', {
  skip_if_not_installed('survey');d<-.reg09g_data();d$w<-rep(c(1,2),60)
  des<-survey::svydesign(ids=~1,weights=~w,data=d)
  expect_error(form_regression(des,y~x),'selected together')
  f<-form_regression(des,y~x,engine='survey');ref<-survey::svyglm(y~x,des,family=stats::quasibinomial())
  expect_equal(f$coefficients$estimate,unname(stats::coef(ref)),tolerance=1e-7)
  expect_error(form_regression_validate(f,d),'Unweighted')
  expect_error(form_marginal_effects(f,d,d),'explicit target')
})
test_that('survey ordinal model retains the design', {
  skip_if_not_installed('survey');set.seed(9);d<-data.frame(x=rnorm(300),w=runif(300,1,3),y=ordered(sample(letters[1:3],300,TRUE)))
  des<-survey::svydesign(ids=~1,weights=~w,data=d);f<-form_regression(des,y~x,family='ordinal',engine='survey')
  expect_true(f$metadata$weighted);expect_equal(unname(rowSums(form_predict(f,d)$probabilities)),rep(1,nrow(d)))
})
test_that('paired scenario contrast preserves probability totals', {
  d<-.reg09g_data();f<-form_regression(d,y~x);b<-transform(d,x=x+1)
  m<-form_marginal_effects(f,d,b,weights=seq_len(nrow(d)))
  expect_equal(sum(m$summary$difference),0,tolerance=1e-12)
  expect_equal(form_marginal_effects(f,d,d)$summary$difference,c(0,0))
  expect_error(form_marginal_effects(f,d,b[-1,]),'same number')
})
test_that('assessment calibration and scoring preserve denominators', {
  d<-.reg09g_data();f<-form_regression(d,y~x);v<-form_regression_validate(f,d,assessment='apparent')
  p<-form_predict(f,d)$probabilities;actual<-p[cbind(seq_len(nrow(d)),as.integer(d$y))]
  expect_equal(v$metrics$log_loss,-mean(log(actual)))
  expect_equal(v$metrics$brier,2*mean((1-actual)^2))
  expect_equal(sum(v$calibration$n),2*nrow(d));expect_error(form_regression_validate(f,d,assessment='external'),'equal training')
})
test_that('tables hide individual probabilities and expose bilingual plots', {
  d<-.reg09g_data();f<-form_regression(d,y~x);p<-form_predict(f,d)
  expect_false('reg_individual'%in%names(form_table(p)$raw))
  expect_true('reg_individual'%in%names(form_table(p,include_individuals=TRUE)$raw))
  expect_true('reg_coefficients'%in%names(form_table(f,language='pt-BR')$raw))
  expect_type(interpret(f,language='pt-BR'),'character')
  if(requireNamespace('ggplot2',quietly=TRUE))expect_s3_class(form_plot_regression(form_regression_validate(f,d)),'ggplot')
})
test_that('random intercept models require explicit prediction estimand', {
  skip_if_not_installed('lme4');set.seed(18);g<-factor(rep(seq_len(40),each=20));x<-rnorm(length(g));u<-rnorm(40,0,1.2);d<-data.frame(g=g,x=x,y=factor(rbinom(length(g),1,plogis(.5*x+u[as.integer(g)]))))
  f<-form_regression(d,y~x,cluster='g')
  expect_equal(f$metadata$engine,'glmer')
  expect_error(form_predict(f,d),'Specify mixed')
  expect_equal(nrow(form_predict(f,d,mixed='zero_random')$probabilities),nrow(d))
})

test_that('mixed ordinal fit retains native engine and blocks unsupported predictions', {
  skip_if_not_installed('ordinal');set.seed(91);g<-factor(rep(seq_len(35),each=20));x<-rnorm(length(g));u<-rnorm(35);d<-data.frame(g=g,x=x,y=ordered(cut(.5*x+u[as.integer(g)]+rlogis(length(g)),c(-Inf,-.7,.7,Inf),labels=c('low','medium','high'))))
  f<-form_regression(d,y~x,family='ordinal',cluster='g');expect_equal(f$metadata$engine,'clmm')
  expect_error(form_predict(f,d,mixed='conditional'),'Mixed ordinal prediction')
})
