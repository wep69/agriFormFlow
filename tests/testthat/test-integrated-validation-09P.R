test_that('native and optional CA engines agree on fixed fractional table', {
  d<-matrix(c(30,3,2,4,15,5,2,8,31),3,byrow=TRUE)/100
  f<-ca_fit(d,nd=2,backend='native')
  P<-d/sum(d); r<-rowSums(P); c<-colSums(P); S<-(P-outer(r,c))/sqrt(outer(r,c))
  expect_equal(f$eigen,svd(S)$d[1:2]^2,tolerance=1e-10)
  expect_equal(sum(f$eigen),sum(S^2),tolerance=1e-10)
  expect_equal(unname(colSums(f$row$contrib)),rep(1,2),tolerance=1e-10)
})
test_that('three CA implementations agree on eigenvalues', {
  skip_if_not_installed('ca');skip_if_not_installed('FactoMineR')
  d<-matrix(c(30,3,2,4,15,5,2,8,31),3,byrow=TRUE)
  f<-ca_fit(d,nd=2,backend='native');g<-ca_fit(d,nd=2,backend='ca')
  h<-FactoMineR::CA(d,ncp=2,graph=FALSE)
  expect_equal(f$eigen,g$eigen,tolerance=1e-8)
  expect_equal(f$eigen,unname(h$eig[1:2,1]),tolerance=1e-8)
})
test_that('MCA agrees with indicator SVD and Burt on the same observed categories', {
  skip_if_not_installed('ca');skip_if_not_installed('FactoMineR')
  d<-expand.grid(q1=factor(0:1),q2=factor(0:1),q3=factor(0:1));d<-d[rep(1:8,c(40,6,7,12,9,8,5,48)),]
  Z<-do.call(cbind,lapply(d,function(v)cbind(v==0,v==1)*1));P<-Z/sum(Z);r<-rowSums(P);c<-colSums(P)
  ref<-svd((P-outer(r,c))/sqrt(outer(r,c)))$d[1:3]^2
  f<-mca_fit(d,method='indicator',nd=2);g<-mca_fit(d,method='Burt',nd=2);h<-FactoMineR::MCA(d,ncp=2,graph=FALSE)
  expect_equal(f$eigen[1:2],ref[1:2],tolerance=1e-8)
  expect_equal(g$eigen[1:2],ref[1:2]^2,tolerance=1e-8)
  expect_equal(f$eigen[1:2],unname(h$eig[1:2,1]),tolerance=1e-8)
})
test_that('exact tests remain valid when counts are small', {
  d<-matrix(c(1,9,11,3),2);a<-form_small_exact(d)
  expect_equal(a$summary$p_value,stats::fisher.test(d)$p.value,tolerance=1e-12)
})
test_that('simulation denominators distinguish rejection from success-and-reject', {
  s<-form_power_simulation(10,function(n) seq_len(n),list(ok=function(d)list(estimate=0,p_value=.01),fail=function(d)stop('planned failure')),0,B=4)
  expect_equal(s$summary$n_test,c(4,0));expect_equal(s$summary$rejection_rate[1],1)
  expect_true(is.na(s$summary$rejection_rate[2]));expect_equal(s$summary$success_rate[2],0)
})
test_that('grouped resampling and calibration are assessed without training leakage', {
  set.seed(98); id<-rep(1:50,each=2);x<-rnorm(100);y<-factor(rbinom(100,1,plogis(x)),levels=0:1)
  d<-data.frame(id=id,x=x,y=y);f<-form_ml_cv(d,'y','x','1',list(logistic=list(engine='glm')),k=4,group='id')
  expect_true(all(vapply(split(f$predictions$fold,id),function(v)length(unique(v))==1L,logical(1))))
  expect_equal(f$metrics$coverage,1);expect_equal(nrow(f$predictions),nrow(d))
})
test_that('weighted specific MCA retains engine spectrum and category coordinates', {
  skip_if_not_installed('GDAtools')
  d<-expand.grid(q1=factor(0:1),q2=factor(0:1),q3=factor(0:1));d<-d[rep(1:8,c(40,6,7,12,9,8,5,48)),]
  w<-seq_len(nrow(d))/nrow(d)+.5
  f<-mca_fit(d,method='specific',passive='q1:0',row_weights=w,nd=2)
  g<-GDAtools::speMCA(d,excl=1,ncp=2,row.w=w)
  expect_equal(f$eigen,as.numeric(g$eig$eigen),tolerance=1e-8)
  expect_equal(abs(f$categories$coord),abs(g$var$coord),tolerance=1e-8)
})
