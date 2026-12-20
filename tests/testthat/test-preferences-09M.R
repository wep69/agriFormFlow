choice_demo_09M <- function() {
  set.seed(90)
  d<-expand.grid(alt=c('A','B','C'),task=1:4,id=1:100)
  d$cost<-runif(nrow(d),1,8);d$benefit<-runif(nrow(d),0,4)
  d$choice<-0L
  for(i in split(seq_len(nrow(d)),interaction(d$id,d$task))) {
    e<-exp(-.8*d$cost[i]+.9*d$benefit[i]);d$choice[sample(i,1,prob=e)]<-1L
  }
  d
}
fit_choice_09M <- function(d=choice_demo_09M()) form_choice(d,'id','task','alt',c('cost','benefit'),'choice')
test_that('choice audit uses respondent-task keys and detects within-task rank', {
  d<-choice_demo_09M(); a<-form_choice_design(d,'id','task','alt',c('cost','benefit'),'choice')
  expect_equal(a$design$tasks,400);expect_equal(a$design$respondents,100);expect_equal(a$design$rank,2)
  d$constant<-d$id; a<-form_choice_design(d,'id','task','alt',c('cost','constant'),'choice');expect_equal(a$design$rank,1)
  expect_error(form_choice(d,'id','task','alt',c('cost','constant'),'choice'),'rank deficient')
})
test_that('choice design refuses duplicate alternatives, missing cells and multiple choices', {
  d<-choice_demo_09M();expect_error(form_choice_design(rbind(d,d[1,]),'id','task','alt','cost','choice'),'Duplicate')
  d$cost[1]<-NA_real_;expect_error(form_choice_design(d,'id','task','alt','cost','choice'),'Missing')
  d<-choice_demo_09M();d$choice[1:3]<-1L;expect_error(form_choice_design(d,'id','task','alt','cost','choice'),'Exactly one')
})
test_that('softmax is stable under additive utility constants', {
  idx<-list(1:3,4:5);p<-agriFormFlow:::.aff_choice_softmax(c(1000,1001,999,-1000,-999),idx)
  expect_equal(sum(p[1:3]),1);expect_equal(sum(p[4:5]),1)
  expect_equal(p,agriFormFlow:::.aff_choice_softmax(c(0,1,-1,0,1),idx))
})
test_that('conditional likelihood agrees with direct softmax likelihood', {
  skip_if_not_installed('survival'); d<-choice_demo_09M(); f<-fit_choice_09M(d)
  expect_equal(f$diagnostics$log_likelihood,as.numeric(stats::logLik(f$engine)),tolerance=1e-7)
  expect_equal(f$coefficients$se,unname(sqrt(diag(stats::vcov(f$engine)))))
  expect_true(f$coefficients$estimate[1]<0);expect_true(f$coefficients$estimate[2]>0)
})
test_that('scenario probabilities are invariant to row permutation', {
  skip_if_not_installed('survival'); d<-choice_demo_09M();f<-fit_choice_09M(d);new<-d[1:12,];p<-form_choice_predict(f,new,'id','task','alt')$probabilities
  expect_equal(as.numeric(tapply(p$probability,p$scenario,sum)),rep(1,4));ix<-rev(seq_len(nrow(new)))
  expect_equal(form_choice_predict(f,new[ix,],'id','task','alt')$probabilities$probability[order(ix)],p$probability)
})
test_that('WTP and range shares use the fitted coefficient units', {
  skip_if_not_installed('survival'); f<-fit_choice_09M();v<-form_choice_value(f,'cost',ranges=c(cost=7,benefit=4));b<-stats::coef(f$engine)
  expect_equal(v$wtp$estimate,unname(-b['benefit']/b['cost']));expect_equal(sum(v$importance$importance),1)
  expect_error(form_choice_value(f,'benefit'),'negative')
  expect_true('choice_wtp'%in%names(form_table(v)$raw))
})
test_that('BWS exposure scores and pair validation are explicit', {
  d<-data.frame(id=rep(1:2,each=3),task=1,item=rep(c('a','b','c'),2),best=c(1,0,0,0,1,0),worst=c(0,0,1,0,0,1))
  f<-form_bws(d,'id','task','item','best','worst',fit=FALSE);expect_equal(f$scores$score,c(.5,.5,-1));expect_equal(sum(f$scores$best),2)
  expect_error(form_bws(d,'id','task','item','best','worst',max_pairs=2),'max_pairs')
  d$worst<-d$best;expect_error(form_bws(d,'id','task','item','best','worst',fit=FALSE),'distinct')
})
test_that('Bradley-Terry rejects ties and estimates normalized worths', {
  r<-rbind(c(1,2,0),c(2,1,0),c(1,0,2),c(2,0,1),c(0,1,2),c(0,2,1));colnames(r)<-letters[1:3]
  bad<-r;bad[1,2]<-1;expect_error(form_rank_preference(bad,'bradley_terry'),'strictly')
  skip_if_not_installed('PlackettLuce');fit<-form_rank_preference(r,'bradley_terry');expect_equal(sum(fit$worth$worth),1);expect_equal(unname(fit$worth$worth),rep(1/3,3),tolerance=1e-4)
  expect_true('ranking_worth'%in%names(form_table(fit)$raw))
})
test_that('heterogeneous model contracts reject unavailable attributes or unbalanced tasks', {
  skip_if_not_installed('mlogit');skip_if_not_installed('gmnl');d<-choice_demo_09M()
  expect_error(form_choice(d,'id','task','alt',c('cost','benefit'),'choice',model='mixed',random=c(unknown='n')),'random coefficients')
  i<-which(d$choice==0)[1];expect_error(form_choice(d[-i,],'id','task','alt',c('cost','benefit'),'choice',model='latent_class'),'same available')
})
test_that('preference plots retain coefficient table and bilingual output', {
  skip_if_not_installed('survival');skip_if_not_installed('ggplot2');f<-fit_choice_09M()
  expect_s3_class(form_plot_preference(f,language='pt-BR'),'ggplot');expect_true('choice_coefficients'%in%names(form_table(f)$raw));expect_match(interpret(f,language='pt-BR'),'utilidades')
})
