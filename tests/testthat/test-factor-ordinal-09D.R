factor09d_data <- function(n=500L,ordinal=TRUE) {
  set.seed(98); f <- rnorm(n); g <- .4*f+sqrt(1-.4^2)*rnorm(n)
  z <- as.data.frame(setNames(lapply(1:6,function(j) (if(j<=3) f else g)+rnorm(n,sd=.65)),paste0('q',1:6)))
  if(ordinal) z[] <- lapply(z,function(v) cut(v,c(-Inf,-.9,0,.9,Inf),ordered_result=TRUE))
  z
}
factor09d_model <- list(F1=paste0('q',1:3),F2=paste0('q',4:6))
test_that('SMC reduced spectrum has trace equal to sum of squared multiple correlations', {
  R <- cor(factor09d_data(300,FALSE)); e <- agriFormFlow:::.aff_factor_smc_eigen(R)
  expect_equal(sum(e),sum(1-1/diag(solve(R))))
  expect_equal(length(e),6)
})
test_that('Pearson EFA agrees with psych and preserves pattern/structure distinction', {
  skip_if_not_installed('psych'); d <- factor09d_data(500,FALSE)
  f <- form_efa(d,names(d),2,correlation='pearson',rotation='varimax')
  m <- psych::fa(cor(d),nfactors=2,n.obs=nrow(d),fm='minres',rotate='varimax',SMC=TRUE)
  expect_equal(abs(f$loadings$loading),abs(as.vector(m$loadings)),tolerance=1e-6)
  expect_equal(f$loadings$loading,f$loadings$structure)
  expect_equal(f$metadata$n_complete,nrow(d))
})
test_that('Oblique EFA communalities use Phi and pattern loadings', {
  skip_if_not_installed('psych'); skip_if_not_installed('GPArotation')
  d <- factor09d_data(600,FALSE); f <- form_efa(d,names(d),2,correlation='pearson')
  L <- matrix(f$loadings$loading,ncol=2); expect_equal(unname(f$communality$communality),unname(diag(L%*%f$factor_correlation%*%t(L))))
  expect_equal(f$loadings$structure,as.vector(L%*%f$factor_correlation))
})
test_that('Parallel analysis is reproducible, logged and does not change requested factor count', {
  skip_if_not_installed('psych'); d <- factor09d_data(350,FALSE); set.seed(17); old <- .Random.seed
  f <- form_efa(d,names(d),correlation='pearson',parallel_B=12,seed=4)
  expect_identical(.Random.seed,old)
  g <- form_efa(d,names(d),correlation='pearson',parallel_B=12,seed=4)
  expect_equal(f$parallel,g$parallel); expect_equal(nrow(f$replicate_log),12); expect_equal(f$metadata$nfactors,1)
})
test_that('Ordinal EFA preserves semantic absences and requires explicit order', {
  skip_if_not_installed('psych'); d <- factor09d_data(); x <- form_data(d)
  x$missing_map <- matrix(NA_character_,nrow(d),ncol(d),dimnames=list(rownames(d),names(d))); x$missing_map[1,'q1'] <- 'not_applicable'
  f <- form_efa(x,names(d)); expect_equal(f$metadata$n_complete,nrow(d)-1L); expect_false(is.na(x$data$q1[1]))
  expect_error(form_efa(transform(d,q1=as.character(q1)),names(d)),'Explicit ordered')
  x$design <- list(dummy=TRUE); expect_error(form_efa(x,names(d)),'survey design')
})
test_that('CFA validates simple structure and agrees with direct lavaan WLSMV', {
  skip_if_not_installed('lavaan'); d <- factor09d_data()
  expect_error(form_cfa(d,list(F1=c('q1','q2','q3'),F2=c('q3','q4','q5')),validity=FALSE),'distinct')
  f <- form_cfa(d,factor09d_model,validity=FALSE)
  g <- lavaan::cfa(f$syntax,data=d,ordered=names(d),estimator='WLSMV',std.lv=TRUE,parameterization='theta')
  expect_true(f$metadata$converged)
  # stats::coef() cannot dispatch to lavaan's S4 coef method unless lavaan is
  # attached; compare the adapter's exposed coefficients with the free
  # parameters of the direct WLSMV fit instead (same values coef() returns).
  pt <- lavaan::parameterTable(g); free <- pt[pt$free>0,]; free <- free[order(free$free),]
  expect_equal(names(f$coefficients),paste0(free$lhs,free$op,free$rhs))
  expect_equal(unname(f$coefficients),free$est,tolerance=1e-5)
  expect_true(all(c('cfi','cfi.scaled','cfi.robust','rmsea','srmr')%in%f$fit_indices$metric))
})
test_that('CFA validity estimates agree with semTools and are not automatic decisions', {
  skip_if_not_installed('lavaan'); skip_if_not_installed('semTools'); d <- factor09d_data(800)
  f <- form_cfa(d,factor09d_model); expect_true(f$metadata$admissible)
  expect_equal(f$ave$estimate,as.numeric(semTools::AVE(f$fit)))
  expect_equal(f$htmt$estimate,as.vector(as.matrix(semTools::htmt(f$syntax,data=d,ordered=names(d),absolute=TRUE,htmt2=TRUE))),tolerance=1e-5)
})
test_that('Group preparation maps complete respondents correctly and rejects binary invariance', {
  d <- factor09d_data(600); d$region <- rep(c('A','B'),300); d$region[2] <- NA; d$q1[3] <- NA
  x <- agriFormFlow:::.aff_factor_data(d,paste0('q',1:6),list(),character(),'region')
  expect_equal(as.character(x$z$region),d$region[-c(2,3)])
  expect_equal(x$n_complete,598)
  d$q1 <- ordered(ifelse(as.integer(d$q1)>2,1,0),levels=0:1)
  expect_error(agriFormFlow:::.aff_factor_data(d,paste0('q',1:6),list(),character(),'region'),'three categories')
})
test_that('Ordinal invariance preserves stages and uses semTools identification', {
  skip_if_not_installed('lavaan'); skip_if_not_installed('semTools'); d <- factor09d_data(1000); d$region <- rep(c('A','B'),500)
  f <- form_invariance(d,factor09d_model,'region')
  expect_equal(f$metadata$identification,'Wu.Estabrook.2016'); expect_equal(f$stage_log$stage[1],'configural'); expect_equal(sum(f$group_counts$n),1000)
  expect_true(all(f$stage_log$stage%in%f$metadata$planned_stages))
  if(!is.null(f$comparisons)) expect_true(all(is.na(f$comparisons$p_value[f$comparisons$df_diff<=0])))
  expect_true('invariance_log'%in%names(form_table(f)$raw))
})
test_that('Factor graphics, export table and bilingual interpretation use stored results', {
  skip_if_not_installed('psych'); skip_if_not_installed('ggplot2'); d <- factor09d_data(400,FALSE)
  f <- form_efa(d,names(d),correlation='pearson',parallel_B=9)
  expect_s3_class(form_plot_factor(f),'ggplot'); expect_s3_class(form_plot_factor(f,'parallel'),'ggplot')
  t <- form_table(f,language='pt-BR'); expect_equal(t$raw$factor_loadings,f$loadings)
  expect_match(report_text(f,language='pt-BR'),'respondentes completos')
})
