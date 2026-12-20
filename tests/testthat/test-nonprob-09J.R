test_that('poststratification reproduces known cell totals and mean', {
  d<-data.frame(y=c(0,0,1,1),cell=c('a','a','a','b'))
  x<-form_nonprob_poststrat(d,'y','cell',c(a=30,b=70))
  expect_equal(x$estimates$estimate,c(.5,.8)); expect_equal(sum(x$weights),100)
  expect_equal(x$balance$adjusted,x$balance$target)
  expect_true(all(is.na(x$estimates$se)))
})
test_that('missing target cells and invalid totals are rejected', {
  d<-data.frame(y=1:3,cell=c('a','a','b'))
  expect_error(form_nonprob_poststrat(d,'y','cell',c(a=10,b=10,c=5)),'cells differ')
  expect_error(form_nonprob_poststrat(d,'y','cell',c(a=10,b=0)),'positive')
})
test_that('weight caps preserve original weights and have descriptive scope', {
  d<-data.frame(y=c(0,0,1,1),cell=c('a','a','a','b'))
  x<-form_nonprob_poststrat(d,'y','cell',c(a=30,b=70),caps=.5)
  expect_equal(x$weights,c(10,10,10,70)); expect_equal(x$sensitivity$weighted_mean,.5)
  expect_equal(x$sensitivity$kish_ess,4)
})
test_that('missing values and invalid outcomes do not silently disappear', {
  d<-data.frame(y=c(1,NA),cell=c('a','b'))
  expect_error(form_nonprob_poststrat(d,'y','cell',c(a=2,b=2)),'Complete')
  d$y<-c('a','b'); expect_error(form_nonprob_poststrat(d,'y','cell',c(a=2,b=2)),'Numeric')
})
test_that('calibration reproduces auxiliary totals without probability SE', {
  skip_if_not_installed('survey')
  d<-data.frame(y=c(0,0,1,1),x=c(0,0,0,1))
  x<-form_nonprob_calibrate(d,'y',~x,c('(Intercept)'=100,x=70))
  expect_equal(x$balance$adjusted,c(100,70),tolerance=1e-6)
  expect_equal(x$estimates$estimate[2],.8,tolerance=1e-6); expect_true(all(is.na(x$estimates$se)))
})
test_that('calibration rejects invalid matrix and totals', {
  skip_if_not_installed('survey')
  d<-data.frame(y=1:4,x=c(0,0,1,1),z=c(0,0,1,1))
  expect_error(form_nonprob_calibrate(d,'y',~x+z,c('(Intercept)'=10,x=5,z=5)),'full-rank')
  expect_error(form_nonprob_calibrate(d,'y',~x,c('(Intercept)'=10,z=5)),'exactly')
})
test_that('reference inference preserves the original engine results', {
  skip_if_not_installed('survey');skip_if_not_installed('nonprobsvy',minimum_version='0.3.0')
  set.seed(901); N<-3000; pop<-data.frame(x=rnorm(N)); pop$y<-2+pop$x+rnorm(N)
  a<-pop[runif(N)<plogis(-1.8+.3*pop$x),]; b<-pop[sample.int(N,500),]; b$w<-N/500
  ref<-survey::svydesign(ids=~1,weights=~w,data=b)
  for(m in c('ipw','mi','dr')) {
    z<-form_nonprob(a,ref,'y','x',method=m)
    direct<-nonprobsvy::extract(z$fit)
    expect_equal(z$estimates$estimate[2],as.numeric(direct$mean))
    expect_equal(z$estimates$se[2],as.numeric(direct$SE))
    expect_true(is.finite(z$estimates$estimate[2]))
  }
})
test_that('reference categorical support and genuine design contract are checked', {
  skip_if_not_installed('survey');skip_if_not_installed('nonprobsvy',minimum_version='0.3.0')
  a<-data.frame(y=1:4,x=factor(rep('a',4),levels=c('a','b')))
  b<-data.frame(x=factor(c('a','b','a','b')),w=rep(3,4)); ref<-survey::svydesign(ids=~1,weights=~w,data=b)
  expect_error(form_nonprob(a,b,'y','x'),'survey.design2')
  expect_error(form_nonprob(a,ref,'y','x'),'observed levels')
})
test_that('publication tables and interpretation omit row weights', {
  d<-data.frame(y=1:4,cell=c('a','a','a','b'))
  x<-form_nonprob_poststrat(d,'y','cell',c(a=30,b=70))
  t<-form_table(x,language='pt-BR');expect_equal(t$raw$nonprob_estimates,x$estimates)
  expect_false('weights'%in%names(t$raw));expect_true(length(interpret(x,language='pt-BR'))>0)
})
test_that('diagnostic plots retain the point estimate data', {
  skip_if_not_installed('ggplot2')
  x<-form_nonprob_poststrat(data.frame(y=1:4,cell=c('a','a','a','b')),'y','cell',c(a=30,b=70),caps=.5)
  for(type in c('estimates','balance','sensitivity')) expect_s3_class(form_plot_nonprob(x,type),'ggplot')
})
