.net_data <- function(n=160L) {
  set.seed(19); z<-rnorm(n); q<-rnorm(n)
  data.frame(a=z+rnorm(n,sd=.5),b=z+rnorm(n,sd=.5),c=z+rnorm(n,sd=.5),d=q+rnorm(n,sd=.5),e=q+rnorm(n,sd=.5),f=q+rnorm(n,sd=.5))
}
test_that('pcor matches precision matrix and preserves original data',{
 d<-.net_data(); original<-d; x<-form_network(d,names(d),model='pcor'); K<-solve(cor(d)); w<--cov2cor(K);diag(w)<-0
 expect_equal(x$weights,w);expect_identical(d,original);expect_equal(x$nodes$strength,unname(rowSums(abs(w))));expect_equal(x$nodes$expected_influence,unname(rowSums(w)))
})
test_that('complete cases and singular matrices are handled explicitly',{
 d<-.net_data();d$a[1]<-NA; x<-form_network(d,names(d),model='pcor');expect_equal(x$metadata$n_complete,nrow(d)-1L)
 d$b<-d$a;expect_error(form_network(d,names(d),model='pcor'),'positive definite')
})
test_that('network bootstrap is seeded and records every replicate',{
 d<-.net_data();x<-form_network(d,names(d),model='pcor');set.seed(9); before<-.Random.seed
 a<-form_network_boot(x,B=5,drop=.2,seed=55);b<-form_network_boot(x,B=5,drop=.2,seed=55)
 expect_identical(.Random.seed,before);expect_equal(a,b);expect_equal(nrow(a$replicate_log),10);expect_true(all(a$edges$selection_frequency>=0 & a$edges$selection_frequency<=1));expect_equal(nrow(a$centrality),2)
})
test_that('ordinal scores are declared and absent categories fail',{
 skip_if_not_installed('psych');d<-.net_data();d[]<-lapply(d,function(v)ordered(cut(v,breaks=c(-Inf,-.6,.6,Inf),labels=c('low','mid','high'))));x<-form_network(d,names(d),model='pcor',correlation='polychoric',npd='smooth');expect_equal(dim(x$weights),c(6,6))
 d$a[d$a=='mid']<-'low';expect_error(form_network(d,names(d),model='pcor',correlation='polychoric'),'category absent')
})
test_that('regularized network matches qgraph',{
 skip_if_not_installed('qgraph');d<-.net_data();x<-form_network(d,names(d),model='glasso');w<-qgraph::EBICglasso(cor(d),nrow(d),gamma=.5,verbose=FALSE);dimnames(w)<-dimnames(x$weights);diag(w)<-0;expect_equal(x$weights,w)
})
test_that('Ising requires two ordered categories and uses signed edges',{
 d<-.net_data();d[]<-lapply(d,function(v)ordered(ifelse(v>0,'yes','no'),levels=c('no','yes')))
 skip_if_not_installed('bootnet');x<-form_network(d,names(d),model='ising');expect_true(x$signed);expect_equal(x$weights,t(x$weights));expect_equal(diag(x$weights),setNames(rep(0,6),names(d)))
})
test_that('MGM validates declared types and keeps unsigned edges',{
 d<-.net_data();d$a<-factor(ifelse(d$a>0,'yes','no'));t<-setNames(c('c',rep('g',5)),names(d));expect_error(form_network(d,names(d),model='mgm'),'named types')
 skip_if_not_installed('mgm');x<-form_network(d,names(d),model='mgm',types=t);expect_false(x$signed);expect_true(all(is.na(x$nodes$expected_influence)));expect_true(all(x$weights>=0))
})
test_that('EGA returns complete item mapping and boot summaries',{
 skip_if_not_installed('EGAnet');d<-.net_data(240);x<-form_ega(d,names(d),correlation='pearson');expect_identical(x$membership$item,names(d));b<-form_ega_boot(x,B=5,min_success=.4);expect_equal(nrow(b$replicate_log),5);expect_equal(sum(b$dimensions$count),sum(b$replicate_log$success));expect_equal(nrow(b$pairs),15)
 if(sum(b$replicate_log$success)>=2)expect_equal(sum(b$dimensions$frequency),1)
})
test_that('EGA and EFA comparison retains all item allocations',{
 skip_if_not_installed('EGAnet');skip_if_not_installed('psych');skip_if_not_installed('GPArotation');d<-.net_data(240);a<-form_ega(d,names(d),correlation='pearson');b<-form_efa(d,names(d),nfactors=2,correlation='pearson');c<-form_ega_compare(a,b);expect_equal(nrow(c$allocations),6);expect_true('ARI'%in%names(c$comparison))
})
test_that('publication tables omit scored cases and plots are buildable',{
 d<-.net_data();x<-form_network(d,names(d),model='pcor');t<-form_table(x,language='pt-BR');expect_true(all(c('network_edges','network_nodes')%in%names(t$raw)));expect_false('prepared'%in%names(t$raw));expect_match(interpret(x,language='pt-BR'),'condicionais')
 skip_if_not_installed('ggplot2');expect_s3_class(form_plot_network(x,min_weight=100),'ggplot');expect_s3_class(form_plot_network(x,'centrality'),'ggplot')
})
