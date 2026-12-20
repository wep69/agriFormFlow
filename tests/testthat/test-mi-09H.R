.mi_test_data <- function() {
  set.seed(91); n<-240; a<-rnorm(n); d<-data.frame(a=a,b=rnorm(n),y=factor(rbinom(n,1,plogis(a)),levels=0:1),o=ordered(sample(1:3,n,TRUE)),g=factor(sample(letters[1:3],n,TRUE)))
  d$a[1:20]<-NA; d$b[21:30]<-NA; d
}
test_that('missingness partitions counts and keeps protected reasons', {
  d<-data.frame(a=c(1,NA,NA,2),b=c(1,2,3,4)); x<-form_missing(form_data(d),structural=list(a=c(FALSE,TRUE,FALSE,FALSE)))
  s<-form_missing_diagnostics(x);expect_equal(s$summary$protected,c(1,0));expect_equal(s$summary$unclassified,c(1,0));expect_equal(sum(s$patterns$n),4)
})
test_that('MI rejects protected targets and predictors', {
  skip_if_not_installed('mice');d<-.mi_test_data();x<-form_missing(form_data(d),structural=list(a=seq_len(nrow(d))==1L));expect_error(form_impute_multiple(x,c('a','b')),'protected')
})
test_that('MI rejects attached design', {
  skip_if_not_installed('mice');d<-.mi_test_data();expect_error(form_impute_multiple(form_data(d,design=list(ids='a')),c('a','b')),'design')
})
test_that('completed data preserve observations, omitted variables and seed', {
  skip_if_not_installed('mice');d<-.mi_test_data();set.seed(7);state<-.Random.seed;fit<-form_impute_multiple(d,c('a','b','y'),m=3,maxit=2);expect_identical(.Random.seed,state);z<-form_mi_complete(fit,2)$data;expect_false(anyNA(z[c('a','b','y')]));expect_identical(z$g,d$g);expect_identical(z$a[!is.na(d$a)],d$a[!is.na(d$a)]);expect_error(form_mi_complete(fit,4),'exceeds')
})
test_that('declared factors select appropriate imputation engines', {
  skip_if_not_installed('mice');d<-.mi_test_data();d$y[1:4]<-NA;d$o[5:9]<-NA;d$g[10:15]<-NA;fit<-form_impute_multiple(d,names(d),m=2,maxit=2);expect_equal(unname(fit$metadata$methods),c('pmm','pmm','logreg','polr','polyreg'));z<-form_mi_complete(fit)$data;expect_identical(levels(z$o),levels(d$o));expect_true(is.ordered(z$o))
})
test_that('invalid predictor matrix and delta targets fail explicitly', {
  skip_if_not_installed('mice');d<-.mi_test_data();expect_error(form_impute_multiple(d,c('a','b'),predictor_matrix=diag(2)),'Predictor');expect_error(form_impute_multiple(d,c('a','y'),delta=c(y=1)),'continuous')
})
test_that('pooling agrees with mice scalar pooling for binary regression', {
  skip_if_not_installed('mice');d<-.mi_test_data();fit<-form_impute_multiple(d,c('a','b','y'),m=3,maxit=3);p<-form_mi_regression(fit,y~a+b,accept_events=TRUE);q<-vapply(p$fits,function(f)f$coefficients$estimate[2],numeric(1));u<-vapply(p$fits,function(f)f$coefficients$se[2]^2,numeric(1));ref<-mice::pool.scalar(q,u,n=nrow(d),k=3);expect_equal(p$pooled$estimate[2],ref$qbar);expect_equal(p$pooled$total_variance[2],ref$t)
})
test_that('delta sensitivity requires matched zero scenario', {
  d<-.mi_test_data();expect_error(form_missing_sensitivity(d,c('a','y'),y~a,list(low=c(a=-1),high=c(a=1))),'zero scenario')
})
test_that('delta scenarios report failures and preserve scenario names', {
  skip_if_not_installed('mice');d<-.mi_test_data();s<-form_missing_sensitivity(d,c('a','b','y'),y~a+b,list(zero=c(a=0),high=c(a=.3)),m=3,maxit=3,accept_events=TRUE);expect_equal(s$log$scenario,c('zero','high'));expect_true(all(s$log$success));expect_equal(nrow(s$summary),6)
})
test_that('public tables hide patterns unless explicitly allowed', {
  s<-form_missing_diagnostics(.mi_test_data());t<-form_table(s);expect_false('missing_patterns'%in%names(t$raw));expect_true('missing_patterns'%in%names(form_table(s,include_individuals=TRUE)$raw));expect_match(paste(interpret(s),collapse=' '),'MCAR')
})
