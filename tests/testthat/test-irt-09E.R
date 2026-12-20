.irt_example_09e <- function(n=500L, ordinal=FALSE) {
  set.seed(418)
  t <- rnorm(n)
  as.data.frame(setNames(lapply(seq(-1,1,length.out=6),function(b) {
    if(ordinal) cut(t+rnorm(n)+b,c(-Inf,-.8,.2,1,Inf),ordered_result=TRUE)
    else ordered(rbinom(n,1,plogis(t-b)),levels=0:1)
  }),paste0('q',1:6)))
}
test_that('explicit scoring and reversal retain category counts', {
  d <- .irt_example_09e(); a <- agriFormFlow:::.aff_irt_data(d,names(d),list(),'q1')
  expect_equal(a$z$q1,1L-(as.integer(d$q1)-1L)); expect_equal(sum(a$counts$n),nrow(d)*ncol(d))
  expect_equal(a$counts$label[a$counts$item=='q1'],c('1','0'))
})
test_that('absent categories and undeclared ordinal levels fail', {
  d <- .irt_example_09e(); d$q1 <- ordered(rep(0,nrow(d)),levels=0:1)
  expect_error(agriFormFlow:::.aff_irt_data(d,names(d),list(),character()),'absent')
  d$q1 <- as.numeric(d$q1)
  expect_error(agriFormFlow:::.aff_irt_data(d,names(d),list(),character()),'Explicit')
})
test_that('model family mapping distinguishes Rasch PCM and GRM', {
  f <- agriFormFlow:::.aff_irt_type
  expect_equal(f('Rasch',rep(2,6),1),'Rasch'); expect_equal(f('1PL',rep(2,6),1),'1PL')
  expect_equal(f('PCM',rep(4,6),1),'Rasch'); expect_equal(f('GRM',rep(4,6),1),'graded'); expect_equal(f('GPCM',rep(4,6),2),'gpcm')
  expect_error(f('3PL',rep(4,6),1),'binary'); expect_error(f('PCM',rep(4,6),2),'multidimensional')
})
test_that('centered Q3 uses only unique pairs', {
  M <- matrix(c(1,.1,.3,.1,1,.2,.3,.2,1),3)
  d <- agriFormFlow:::.aff_irt_pair_table(M,letters[1:3]); expect_equal(nrow(d),3L); expect_equal(mean(d$centered_q3),0,tolerance=1e-12)
})
test_that('Rasch likelihood matches direct mirt engine', {
  skip_if_not_installed('mirt'); d <- .irt_example_09e(); a <- form_rasch(d,names(d)); expect_true(a$metadata$converged)
  direct <- mirt::mirt(as.data.frame(lapply(d,function(v)as.integer(v)-1L)),1,itemtype='Rasch',verbose=FALSE)
  expect_equal(mirt::extract.mirt(a$fit,'logLik'),mirt::extract.mirt(direct,'logLik'),tolerance=1e-4)
  expect_true('irt_parameters'%in%names(form_table(a)$raw))
})
test_that('2PL item diagnostic and score contracts are available', {
  skip_if_not_installed('mirt'); d <- .irt_example_09e(); f <- form_irt(d,names(d)); expect_true(f$metadata$converged)
  a <- form_itemfit(f); expect_true('Q3'%in%a$diagnostic_log$diagnostic)
  expect_equal(nrow(a$local_dependence),choose(ncol(d),2)); s <- form_irt_scores(f)
  expect_equal(nrow(s$scores),nrow(d)); expect_false('irt_scores'%in%names(form_table(s)$raw)); expect_true('irt_scores'%in%names(form_table(s,include_individuals=TRUE)$raw))
})
test_that('GRM and PCM fit ordered items', {
  skip_if_not_installed('mirt'); d <- .irt_example_09e(700,TRUE)
  g <- form_irt(d,names(d),model='GRM'); p <- form_rasch(d,names(d),polytomous=TRUE)
  expect_equal(g$metadata$itemtype,'graded'); expect_equal(p$metadata$itemtype,'Rasch'); expect_true(g$metadata$converged); expect_true(p$metadata$converged)
})
test_that('DIF anchors and reference are explicit', {
  skip_if_not_installed('mirt'); d <- .irt_example_09e(); d$region <- rep(c('A','B'),250)
  expect_error(form_dif(d,paste0('q',1:6),'region','q1','A'),'anchors')
  expect_error(form_dif(d,paste0('q',1:6),'region',c('q1','q2'),'Z'),'Reference')
  f <- form_dif(d,paste0('q',1:6),'region',c('q1','q2','q3'),'A')
  expect_equal(f$tests$item,paste0('q',4:6)); expect_equal(f$tests$p_adjusted,p.adjust(f$tests$p,'holm',n=3))
  expect_equal(sum(f$group_counts$n),nrow(d)); expect_true('irt_anchors'%in%names(form_table(f)$raw))
})
test_that('probability traces normalize and test information is additive', {
  skip_if_not_installed('mirt'); skip_if_not_installed('ggplot2'); d <- .irt_example_09e(); f <- form_irt(d,names(d)); grid <- seq(-3,3,length.out=31)
  p <- form_plot_irt(f,'trace',theta=grid); expect_equal(as.numeric(aggregate(probability~item+theta,p$data,sum)$probability),rep(1,ncol(d)*length(grid)),tolerance=1e-7)
  a <- form_plot_irt(f,'information',theta=grid); b <- form_plot_irt(f,'test_information',theta=grid)
  expect_equal(aggregate(information~theta,a$data,sum)$information,b$data$information,tolerance=1e-7)
})
test_that('score position is not the original identifier and interpretation is cautious', {
  x <- structure(list(scores=data.frame(complete_position=1:2,F1=c(.2,-.2),SE_F1=c(.4,.4)),diagnostic_log=NULL,metadata=list()),class='agri_form_irt_scores')
  expect_false('irt_scores'%in%names(form_table(x)$raw)); expect_match(paste(interpret(x,language='pt-BR'),collapse=' '),'calibra')
})
