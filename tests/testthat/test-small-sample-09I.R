test_that('Kish ESS is invariant to weight scale and handles zeros', {
  expect_equal(form_effective_n(rep(3,10))$summary$kish_ess,10)
  expect_equal(form_effective_n(c(0,2,2))$summary$kish_ess,2)
  expect_equal(form_effective_n(c(1,2,3))$summary$kish_ess,36/14)
  expect_equal(form_effective_n(c(1,2,3)*1e200)$summary$kish_ess,36/14)
  expect_error(form_effective_n(c(0,0)))
  expect_error(form_effective_n(c(1,-2)))
})
test_that('adequacy retains absent levels and protected responses', {
  d<-form_data(data.frame(a=factor(c('A','B','A',NA),levels=c('A','B','C')),b=c(1,Inf,3,4)))
  d$missing_map<-matrix(NA_character_,4,2,dimnames=list(rownames(d$data),names(d$data)))
  d$missing_map[3,'a']<-'structural'
  before<-d
  a<-form_sample_adequacy(d,c('a','b'),method='MCA',parameters=2)
  expect_equal(a$summary$n_complete,1)
  expect_equal(a$categories$n_complete,c(1L,0L,0L))
  expect_equal(a$variables$n_protected,c(1L,0L))
  expect_identical(d,before)
})
test_that('weights and group counts use declared analysis subset', {
  d<-data.frame(a=factor(c('a','b','b')),x=c(NA,2,3),g=factor(c('u','u','v')),w=c(100,1,2))
  s<-form_sample_adequacy(d,c('a','x'),weights='w',group='g')
  expect_equal(s$summary$kish_ess,9/5)
  expect_equal(s$groups$n_complete,c(1L,1L))
  expect_equal(s$pairs$n_complete,c(3L,2L,2L))
})
test_that('Fisher exact matches reference, never accepts fractional tables', {
  a<-matrix(c(1,9,11,3),2); f<-form_small_exact(a); ref<-stats::fisher.test(a)
  expect_equal(f$summary$p_value,ref$p.value)
  expect_equal(f$summary$odds_ratio,unname(ref$estimate))
  expect_equal(sum(f$expected),sum(a))
  expect_error(form_small_exact(a/3))
  expect_error(form_small_exact(rbind(a,c(0,0))))
  expect_error(form_small_exact(a,method='montecarlo'))
})
test_that('conditional Monte Carlo is reproducible and records simulation uncertainty', {
  a<-matrix(c(3,4,1,2,3,5),2)
  set.seed(41); old<-.Random.seed
  f<-form_small_exact(a,'montecarlo',B=199,seed=51)
  expect_identical(.Random.seed,old)
  expect_equal(f$summary$p_value,(f$summary$exceedances+1)/200)
  expect_equal(f$summary$p_value,form_small_exact(a,'montecarlo',B=199,seed=51)$summary$p_value)
  expect_true(f$summary$mc_lower<=f$summary$mc_upper)
})
test_that('simulation summary uses method-specific successful denominators', {
  g<-function(n) rep(1,n)
  a<-list(good=function(z) list(estimate=1,lower=0,upper=2,p_value=.01,recovery=.5),bad=function(z) stop('failure'),partial=function(z) list(estimate=0))
  s<-form_power_simulation(c(5,10),g,a,1,B=4,keep_draws=TRUE)
  good<-s$summary[s$summary$method=='good',]
  bad<-s$summary[s$summary$method=='bad',]
  part<-s$summary[s$summary$method=='partial',]
  expect_equal(good$coverage,c(1,1));expect_equal(good$rejection_rate,c(1,1));expect_equal(good$mean_recovery,c(.5,.5))
  expect_equal(bad$n_success,c(0L,0L));expect_true(all(is.na(bad$coverage)));expect_true(all(is.na(bad$success_and_reject)))
  expect_equal(part$n_test,c(0,0));expect_true(all(is.na(part$rejection_rate)))
})
test_that('simulation uses shared datasets and restores RNG state', {
  g<-function(n) stats::rnorm(n); a<-list(a=function(z) list(estimate=mean(z)),b=function(z) list(estimate=mean(z)))
  set.seed(812); old<-.Random.seed
  s<-form_power_simulation(8,g,a,0,B=8,keep_draws=TRUE)
  expect_identical(.Random.seed,old)
  expect_equal(s$draws$estimate[s$draws$method=='a'],s$draws$estimate[s$draws$method=='b'])
  expect_identical(s,form_power_simulation(8,g,a,0,B=8,keep_draws=TRUE))
})
test_that('warning and malformed result policies are explicit', {
  g<-function(n) seq_len(n); a<-list(w=function(z) {warning('warning');list(estimate=1)},invalid=function(z) list(estimate=1,p_value=2))
  s<-form_power_simulation(5,g,a,1,B=2)
  expect_equal(s$summary$n_success,c(0L,0L));expect_true(all(s$summary$low_success))
  s2<-form_power_simulation(5,g,a,1,B=2,accept_warnings=TRUE)
  expect_equal(s2$summary$n_success,c(2L,0L))
  expect_error(form_power_simulation(5,g,a,1,B=1))
})
test_that('simulation and sample tables do not expose replicate logs by default', {
  s<-form_power_simulation(5,function(n) rep(0,n),list(m=function(z) list(estimate=0)),0,B=2)
  t<-form_table(s,language='pt-BR');expect_equal(t$raw$simulation_performance,s$summary)
  expect_false('log'%in%names(t$raw));expect_true(length(interpret(s,language='pt-BR'))>0)
  expect_equal(form_table(form_effective_n(c(1,2)))$raw$effective_n$kish_ess,9/5)
})
test_that('simulation plots use Monte Carlo uncertainty', {
  skip_if_not_installed('ggplot2')
  s<-form_power_simulation(c(5,10),function(n) rep(0,n),list(m=function(z) list(estimate=0,p_value=.2)),0,B=2)
  expect_s3_class(form_plot_sample(s),'ggplot')
  expect_error(form_plot_sample(s,'coverage'),'unavailable')
})
