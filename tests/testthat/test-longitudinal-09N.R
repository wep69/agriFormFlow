.long_fixture <- function() data.frame(id=c(1,1,1,2,2,3,3,4),wave=c(1,2,3,1,3,2,3,1),state=factor(c('no','yes','yes','no','yes','yes','no','yes'),levels=c('no','yes')))
test_that('panel audit distinguishes baseline and intermittent records',{
  d<-.long_fixture();a<-form_longitudinal_audit(d,'id','wave',1:3,'state')
  expect_equal(a$waves$records,c(3,2,3));expect_equal(a$waves$baseline_present,c(3,1,2));expect_equal(a$summary$intermittent_record_gap,1)
  expect_equal(a$summary$complete_visits,1)
})
test_that('duplicate records and undeclared waves fail',{
  d<-.long_fixture();expect_error(form_longitudinal_audit(rbind(d,d[1,]),'id','wave',1:3),'Duplicate')
  expect_error(form_longitudinal_audit(d,'id','wave',1:2),'outside')
})
test_that('transitions never bridge missing scheduled waves',{
  d<-.long_fixture();a<-form_transitions(d,'id','wave',1:3,'state')
  expect_equal(a$coverage$observed_pairs,c(1,2));expect_equal(sum(a$pooled_counts),3)
  expect_equal(as.numeric(a$pooled_counts['no','yes']),1);expect_equal(as.numeric(a$pooled_counts['yes','no']),1)
  expect_equal(as.numeric(a$pooled_counts['yes','yes']),1)
  expect_true(all(is.na(subset(a$transitions,interval=='interval_1'&from=='yes')$probability)))
})
test_that('missing outcome is not counted as an observed transition',{
  d<-.long_fixture();d$state[2]<-NA;a<-form_transitions(d,'id','wave',1:3,'state')
  expect_equal(a$coverage$observed_pairs,c(0,1));expect_equal(form_longitudinal_audit(d,'id','wave',1:3,'state')$waves$outcome_missing_given_visit,c(0,1,0))
})
test_that('Markov scenarios use row-normalized counts and explicit assumptions',{
  a<-form_transitions(.long_fixture(),'id','wave',1:3,'state')
  expect_error(form_markov(a,c(no=1,yes=0)),'acknowledge')
  m<-form_markov(a,c(no=1,yes=0),steps=2,homogeneous=TRUE)
  expect_equal(unname(rowSums(m$matrix)),c(1,1));expect_equal(subset(m$projection,step==2)$probability,c(.5,.5))
  expect_error(form_markov(a,c(no=.8,yes=.8),homogeneous=TRUE),'sum to one')
})
test_that('publication tables omit original respondent identifiers',{
  d<-.long_fixture();d$id<-paste0('private_',d$id);a<-form_longitudinal_audit(d,'id','wave',1:3,'state')
  t<-form_table(a,language='pt-BR');expect_true('panel_waves'%in%names(t$raw));expect_false(any(grepl('private_',unlist(t$raw))))
  expect_match(interpret(a,language='pt-BR'),'retenção')
})
.long_model_fixture <- function(){set.seed(192);d<-expand.grid(wave=1:4,id=1:80);d$x<-rnorm(nrow(d));d$y<-factor(rbinom(nrow(d),1,plogis(.4*d$x+.15*d$wave)),levels=0:1);d$z<-d$x+rep(rnorm(80),each=4)+rnorm(nrow(d));d}
test_that('GEE matches direct sorted geepack engine',{
  skip_if_not_installed('geepack');d<-.long_model_fixture();d<-d[sample(nrow(d)),];a<-form_longitudinal_fit(d,'id','wave',1:4,y~x+wave)
  # geeglm cannot take a factor response (model.response 'numeric' returns it
  # unchanged); the direct reference uses the same 0/1 event coding (second level).
  z<-d[order(d$id,d$wave),];z$yn<-as.integer(z$y)-1L;ref<-geepack::geeglm(yn~x+wave,data=z,id=id,waves=wave,family=binomial(),corstr='exchangeable',std.err='san.se')
  expect_equal(a$coefficients$estimate,unname(coef(ref)),tolerance=1e-6);expect_equal(a$audit$respondents_used,80)
  expect_equal(a$coefficients$se,unname(summary(ref)$coefficients$Std.err),tolerance=1e-6)
})
test_that('gaussian and poisson GEE match direct geepack engine',{
  skip_if_not_installed('geepack');d<-.long_model_fixture();d$cnt<-rpois(nrow(d),2);z<-d[order(d$id,d$wave),]
  a<-form_longitudinal_fit(d,'id','wave',1:4,z~x+wave,family='gaussian')
  ref<-geepack::geeglm(z~x+wave,data=z,id=id,waves=wave,family=gaussian(),corstr='exchangeable',std.err='san.se')
  expect_equal(a$coefficients$estimate,unname(coef(ref)),tolerance=1e-6)
  a<-form_longitudinal_fit(d,'id','wave',1:4,cnt~x+wave,family='poisson',corstr='ar1')
  ref<-geepack::geeglm(cnt~x+wave,data=z,id=id,waves=wave,family=poisson(),corstr='ar1',std.err='san.se')
  expect_equal(a$coefficients$estimate,unname(coef(ref)),tolerance=1e-6);expect_true(a$audit$converged)
})
test_that('mixed gaussian coefficients match a direct random intercept fit',{
  skip_if_not_installed('lme4');d<-.long_model_fixture();a<-form_longitudinal_fit(d,'id','wave',1:4,z~x+wave,family='gaussian',engine='mixed')
  ref<-lme4::lmer(z~x+wave+(1|id),data=d);expect_equal(a$coefficients$estimate,unname(lme4::fixef(ref)),tolerance=1e-6)
  expect_error(form_longitudinal_fit(d,'id','wave',1:4,z~x+wave,family='gaussian',engine='mixed',corstr='ar1'),'AR1')
})
test_that('latent model rejects unbalanced panels',{
  skip_if_not_installed('LMest',minimum_version='4.0.0');expect_error(form_latent_transition(.long_fixture(),'id','wave',1:3,'state'),'balanced complete')
})
test_that('plot returns ggplot and invariance rejects mismatched anchors',{
  skip_if_not_installed('ggplot2');expect_s3_class(form_plot_longitudinal(form_transitions(.long_fixture(),'id','wave',1:3,'state')),'ggplot')
  skip_if_not_installed('semTools');skip_if_not_installed('lavaan');d<-as.data.frame(setNames(rep(list(ordered(rep(1:3,10))),6),letters[1:6]));d$d<-ordered(rep(2:4,10))
  expect_error(form_longitudinal_invariance(d,list(t1=letters[1:3],t2=letters[4:6])),'anchors')
})
test_that('protected structural skip is excluded without changing visit records',{
  d<-.long_fixture();d$state[2]<-NA;f<-form_missing(d,structural=list(state=seq_len(nrow(d))==2))
  a<-form_longitudinal_audit(f,'id','wave',1:3,'state');expect_equal(a$waves$records,c(3,2,3));expect_equal(a$waves$outcome_observed,c(3,1,3))
  expect_equal(form_transitions(f,'id','wave',1:3,'state')$coverage$observed_pairs,c(0,1))
})
test_that('invariance syntax preserves item map without fitting by default',{
  skip_if_not_installed('semTools');skip_if_not_installed('lavaan');set.seed(18)
  d<-as.data.frame(matrix(sample(1:3,600,TRUE),100,6));names(d)<-letters[1:6];d[]<-lapply(d,ordered,levels=1:3)
  a<-form_longitudinal_invariance(d,list(t1=letters[1:3],t2=letters[4:6]),stage='thresholds')
  expect_false(a$audit$fitted);expect_null(a$backend_fit);expect_equal(a$items$original,letters[1:6]);expect_true(nchar(a$syntax)>0)
})
