.ml_example <- function() {
  set.seed(881);d<-data.frame(id=rep(1:60,each=2),x=rnorm(120),z=runif(120),f=factor(rep(c('a','b','c'),40)))
  d$y<-factor(ifelse(runif(120)<stats::plogis(.2+.7*d$x),'yes','no'),levels=c('no','yes'));d
}
test_that('event encoding and logistic prediction agree with reference', {
  d<-.ml_example();fit<-form_ml_fit(d,'y',c('x','z'),'yes');r<-stats::glm(y~x+z,data=d,family=stats::binomial())
  expect_equal(form_ml_predict(fit,d),unname(stats::predict(r,type='response')),tolerance=1e-8)
  rev<-form_ml_fit(d,'y',c('x','z'),'no');expect_equal(form_ml_predict(rev,d),1-form_ml_predict(fit,d),tolerance=1e-8)
})
test_that('training encoding is frozen and unseen levels are rejected', {
  d<-.ml_example();fit<-form_ml_fit(d,'y',c('x','f'),'yes');p<-form_ml_predict(fit,d[1:3,]);expect_length(p,3)
  z<-d[1:3,];z$f<-factor(c('new','a','b'));expect_error(form_ml_predict(fit,z),'Unseen')
  z<-d[1:3,];z$x[1]<-NA;expect_error(form_ml_predict(fit,z),'Missing')
  expect_error(form_ml_fit(d,'y',c('x','y'),'yes'),'Outcome')
})
test_that('proper scoring rules and tied scores have known values', {
  m<-agriFormFlow:::.aff_ml_metrics(c(0,1,0,1),rep(.5,4))$metrics
  expect_equal(m$roc_auc,.5);expect_equal(m$average_precision,.5);expect_equal(m$brier,.25);expect_equal(m$log_loss,log(2))
  m<-agriFormFlow:::.aff_ml_metrics(c(0,0,1,1),c(.1,.2,.8,.9))$metrics;expect_equal(m$roc_auc,1);expect_equal(m$average_precision,1)
})
test_that('folds preserve groups and stratification and seed', {
  d<-.ml_example();set.seed(5);before<-.Random.seed
  f<-form_ml_folds(d$y,4,d$id,seed=8);expect_identical(before,.Random.seed)
  expect_true(all(vapply(split(f,d$id),function(x)length(unique(x))==1L,logical(1))))
  expect_identical(f,form_ml_folds(d$y,4,d$id,seed=8));g<-form_ml_folds(d$y,4);expect_true(all(table(g,d$y)>0))
})
test_that('fixed grouped CV retains one prediction per row', {
  d<-.ml_example();a<-form_ml_cv(d,'y',c('x','z'),'yes',list(logistic=list(engine='glm')),k=4,group='id')
  expect_equal(a$metrics$coverage,1);expect_equal(nrow(a$predictions),nrow(d));expect_true(all(is.finite(a$predictions$glm)))
  expect_equal(a$metrics$log_loss,agriFormFlow:::.aff_ml_metrics(as.integer(d$y=='yes'),a$predictions$glm)$metrics$log_loss)
  expect_false('ml_predictions'%in%names(form_table(a)$raw));expect_true('ml_predictions'%in%names(form_table(a,include_individuals=TRUE)$raw))
})
test_that('nested CV selects within outer training and logs tuning', {
  skip_if_not_installed('glmnet');d<-.ml_example();g<-list(ridge=list(engine='glmnet',params=list(alpha=0,lambda=.1)),lasso=list(engine='glmnet',params=list(alpha=1,lambda=.05)))
  expect_error(form_ml_cv(d,'y',c('x','z'),'yes',g,k=3),'nested')
  a<-form_ml_cv(d,'y',c('x','z'),'yes',g,k=3,inner_k=3,group='id');expect_equal(nrow(a$tuning),6);expect_equal(nrow(a$selection),3);expect_equal(a$metrics$coverage,1)
  for(j in 1:3) {z<-a$tuning[a$tuning$outer==j,];expect_equal(a$selection$candidate[a$selection$outer==j],z$candidate[which.min(z$inner_log_loss)])}
})
test_that('failed folds invalidate pooled metrics', {
  d<-.ml_example();d$x<-1;d$z<-1;a<-form_ml_cv(d,'y',c('x','z'),'yes',list(logistic=list(engine='glm')),k=3)
  expect_equal(a$metrics$coverage,0);expect_true(is.na(a$metrics$log_loss));expect_false(any(a$log$success))
})
test_that('external assessment and importance retain original data', {
  d<-.ml_example();tr<-d[1:80,];te<-d[81:120,];fit<-form_ml_fit(tr,'y',c('x','z'),'yes');a<-form_ml_validate(fit,te);b<-form_ml_importance(fit,te,B=5)
  expect_equal(sum(a$calibration$n),40);expect_equal(nrow(b$importance),2);expect_identical(te,d[81:120,]);expect_true(all(is.finite(b$importance$mean_increase)))
})
test_that('penalized engines support all alpha values and training weights', {
  skip_if_not_installed('glmnet');d<-.ml_example();for(a in c(0,.5,1)) {f<-form_ml_fit(d,'y',c('x','z'),'yes',engine='glmnet',params=list(alpha=a,lambda=.05),balance='inverse');expect_true(all(form_ml_predict(f,d)>=0&form_ml_predict(f,d)<=1))}
})
test_that('conditional trees and probability forest use event probability', {
  d<-.ml_example();skip_if_not_installed('partykit');f<-form_ml_fit(d,'y',c('x','z'),'yes',engine='ctree');expect_length(form_ml_predict(f,d[1,,drop=FALSE]),1)
  skip_if_not_installed('ranger');f<-form_ml_fit(d,'y',c('x','z'),'yes',engine='ranger',params=list(num.trees=30));expect_length(form_ml_predict(f,d),120)
})
test_that('boosting SHAP contributions reconstruct log odds', {
  skip_if_not_installed('xgboost');d<-.ml_example();f<-form_ml_fit(d,'y',c('x','f'),'yes',engine='xgboost',params=list(nrounds=10));a<-form_ml_shap(f,d)
  expect_equal(stats::plogis(a$individual$margin),form_ml_predict(f,d),tolerance=1e-5);expect_equal(a$individual$bias+rowSums(a$individual[c('x','f')]),a$individual$margin,tolerance=1e-4)
  expect_false('ml_shap_individual'%in%names(form_table(a)$raw))
})
test_that('plots and bilingual reporting are available', {
  skip_if_not_installed('ggplot2');d<-.ml_example();a<-form_ml_cv(d,'y',c('x','z'),'yes',list(logistic=list(engine='glm')),k=3)
  expect_s3_class(form_plot_ml(a,'roc'),'ggplot');expect_s3_class(form_plot_ml(a,'calibration',language='pt-BR'),'ggplot');expect_match(interpret(a,language='pt-BR'),'predições');expect_true('ml_metrics'%in%names(form_table(a)$raw))
})
