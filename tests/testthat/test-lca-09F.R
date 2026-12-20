.lca_fixture_09f <- function(n=500L) {
  set.seed(449); g <- rbinom(n,1,.5); z <- lapply(seq_len(5),function(j) factor(rbinom(n,1,ifelse(g==1,.87,.13)),levels=0:1)); names(z)<-paste0('q',1:5);as.data.frame(z)
}
test_that('LCA entropy and ARI are label invariant', {
  e <- agriFormFlow:::.aff_lca_entropy
  expect_equal(e(rbind(c(1,0),c(0,1))),1)
  expect_equal(e(matrix(.5,3,2)),0)
  expect_true(is.na(e(matrix(1,3,1))))
  expect_equal(agriFormFlow:::.aff_lca_ari(c(1,1,2,2),c(2,2,1,1)),1)
  expect_equal(agriFormFlow:::.aff_lca_ari(c(1,1,2,2),c(1,2,1,2)),-.5)
})
test_that('profile assignment and posterior calculations agree with closed form', {
  P<-list(rbind(c(.8,.2),c(.2,.8)),rbind(c(.9,.1),c(.1,.9)))
  m<-agriFormFlow:::.aff_lca_match(P,lapply(P,function(v)v[2:1,,drop=FALSE]))
  expect_equal(m$path,c(2L,1L));expect_equal(m$cost,0);expect_gt(m$second,0)
  z<-data.frame(a=c(1,2),b=c(1,2));post<-agriFormFlow:::.aff_lca_predict(z,P,c(.5,.5))
  expect_equal(post[1,1],.72/(.72+.02));expect_equal(rowSums(post),c(1,1))
})
test_that('preparation requires explicit missing handling and nominal encoding', {
  d<-.lca_fixture_09f();d$q1[1]<-NA
  expect_error(agriFormFlow:::.aff_lca_prepare(d,names(d),character(),'error'),'Missing')
  a<-agriFormFlow:::.aff_lca_prepare(d,names(d),character(),'complete')
  expect_equal(a$positions,2:nrow(d)); expect_equal(nrow(a$z),nrow(d)-1L)
  d$q1<-as.integer(d$q1);expect_error(agriFormFlow:::.aff_lca_prepare(d,names(d),character(),'complete'),'categor')
})
test_that('one-class engine agrees with independent multinomial likelihood', {
  skip_if_not_installed('poLCA'); d<-.lca_fixture_09f();f<-form_lca(d,names(d),k=1)
  ll<-sum(vapply(d,function(z){ct<-table(z);sum(ct*log(ct/sum(ct)))},numeric(1)))
  expect_equal(f$criteria$logLik,ll,tolerance=1e-6)
  expect_equal(f$criteria$npar,5L);expect_equal(f$classes$proportion,1)
  expect_equal(f$criteria$SABIC,-2*ll+5*log((nrow(d)+2)/24),tolerance=1e-6)
})
test_that('candidate counts share complete respondents and log failures', {
  skip_if_not_installed('poLCA');d<-.lca_fixture_09f();d$q1[1]<-NA
  x<-form_lca_compare(d,names(d),k_range=c(1,2,100),missing='complete',nrep=4,maxiter=2000)
  expect_true(x$model_log$success[1]);expect_false(x$model_log$success[3]);expect_true(all(x$criteria$n==nrow(d)-1))
  expect_equal(x$fits[['1']]$classification$position,2:nrow(d))
})
test_that('multi-class fits expose posterior and aggregate tables without identifiers', {
  skip_if_not_installed('poLCA');d<-.lca_fixture_09f();f<-form_lca(d,names(d),k=2,nrep=6)
  expect_equal(rowSums(f$posterior),rep(1,nrow(d)),tolerance=1e-6)
  expect_equal(sum(f$classes$proportion),1);expect_equal(nrow(f$starts),6)
  expect_false('lca_posterior'%in%names(form_table(f)$raw));expect_true('lca_posterior'%in%names(form_table(f,include_individuals=TRUE)$raw))
  expect_true(length(interpret(f,language='pt-BR'))>1)
})
test_that('pair discrepancies reduce to Pearson independence for one class', {
  skip_if_not_installed('poLCA');d<-.lca_fixture_09f(); f<-form_lca(d,names(d),k=1);r<-form_lca_diagnostics(f)
  expect_equal(r$pairs$discrepancy[1],unname(stats::chisq.test(table(d$q1,d$q2),correct=FALSE)$statistic),tolerance=1e-6)
  expect_true(all(form_lca_diagnostics(f,max_cells=1)$pairs$status=='cell_budget'))
})
test_that('regression fits and one-class baseline share sample', {
  skip_if_not_installed('poLCA');d<-.lca_fixture_09f();d$area<-seq_len(nrow(d))/nrow(d)
  x<-form_lca_compare(d,paste0('q',1:5),k_range=1:2,covariates='area',nrep=5)
  expect_true(x$model_log$success[1]); expect_equal(x$fits[['1']]$criteria$npar,5L)
  if(x$model_log$success[2]) {expect_equal(x$fits[['2']]$criteria$npar,12L);expect_true(nrow(x$fits[['2']]$coefficients)>0)}
})
test_that('bootstrap returns a full log and aligned intervals or unavailable values', {
  skip_if_not_installed('poLCA');d<-.lca_fixture_09f();f<-form_lca(d,names(d),k=2,nrep=6);b<-form_lca_boot(f,B=4,nrep=4,seed=2)
  expect_equal(nrow(b$replicate_log),4);expect_equal(b$metadata$successful,sum(b$replicate_log$success))
  expect_equal(b$profiles$estimate,f$profiles$probability)
  if(b$metadata$successful/4>=.8) expect_true(all(b$profiles$lower<=b$profiles$upper)) else expect_true(all(is.na(b$profiles$lower)))
})
test_that('typology comparison is label invariant and rejects misalignment', {
  skip_if_not_installed('poLCA');d<-.lca_fixture_09f();f<-form_lca(d,names(d),k=2,nrep=6)
  expect_equal(form_lca_typology(f,list(relabel=3-f$classification$class))$agreement$ARI,1)
  expect_error(form_lca_typology(f,list(short=1:3)),'align')
  skip_if_not_installed('ggplot2');expect_s3_class(form_plot_lca(f),'ggplot')
})
