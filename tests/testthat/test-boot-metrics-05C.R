.bm05c_ca <- function() ca_fit(matrix(c(60,15,10,20,45,15,10,20,65),3),backend="native",nd=2)
test_that("metric CA bootstrap retains point estimates and complete axis contribution sums", {
  f <- .bm05c_ca(); b <- form_boot_metrics(f,B=12,seed=12,keep_draws=TRUE)
  expect_equal(ncol(b$draws),12L); expect_true(b$adequate)
  s <- b$summary; i <- which(s$cloud=="row"&s$metric=="contribution"&s$dimension==1L)
  expect_equal(s$estimate[i],unname(f$row$contrib[,1]))
  expect_equal(unname(colSums(b$draws[i,b$replicate_log$success,drop=FALSE])),rep(1,b$successful),tolerance=1e-8)
  expect_true(all(s$prob_above_reference[i]>=0&s$prob_above_reference[i]<=1))
  expect_equal(s$rank_point[i],rank(-s$estimate[i]))
  expect_equal(b$rare_risk$absence_probability,(1-b$rare_risk$proportion)^f$n)
})
test_that("explicit seed preserves RNG and reproduces metrics", {
  f <- .bm05c_ca(); set.seed(11); old <- .Random.seed
  a <- form_boot_metrics(f,B=6,seed=5,keep_draws=TRUE)
  expect_identical(.Random.seed,old)
  b <- form_boot_metrics(f,B=6,seed=5,keep_draws=TRUE)
  expect_identical(a$draws,b$draws); expect_identical(a$replicate_log,b$replicate_log)
})
test_that("failed and nonfinite draws withhold metric summaries", {
  p <- agriFormFlow:::.aff_bm_rows("row",c("A","B"),1,"contribution",c(.7,.3),c(FALSE,TRUE),.5)
  d <- matrix(c(.7,.3,NA,NA,.6,.4,.4,.6),2)
  s <- agriFormFlow:::.aff_bm_summarize(p,d,c(TRUE,FALSE,TRUE,TRUE),.95,.8,1L)
  expect_true(all(is.na(s$lower))); expect_equal(s$n_valid,c(3,3))
  s <- agriFormFlow:::.aff_bm_summarize(p,d,c(TRUE,FALSE,TRUE,TRUE),.95,.5,1L)
  expect_equal(s$prob_top_n,c(2/3,1/3)); expect_equal(s$prob_top_n_without_sparse[1],1)
  expect_true(is.na(s$prob_top_n_without_sparse[2]))
})
test_that("near tied and separated eigenvalues are distinguished", {
  expect_equal(agriFormFlow:::.aff_bm_ties(c(.5,.49,.1),2,.05),c(TRUE,TRUE))
  expect_equal(agriFormFlow:::.aff_bm_ties(c(.5,.2),2,.05),c(FALSE,FALSE))
})
test_that("explicit strata and PSU plans preserve whole independent units", {
  s <- rep(c("a","b"),each=6); p <- rep(rep(1:3,each=2),2)
  a <- agriFormFlow:::.aff_bm_plan(12,s,p); expect_equal(unname(lengths(a$units)),c(3L,3L))
  for(i in 1:10) {
    idx <- agriFormFlow:::.aff_bm_indices(a)
    expect_equal(as.integer(table(s[idx])),c(6L,6L))
    n <- tabulate(idx,12); expect_equal(n[seq(1,12,2)],n[seq(2,12,2)])
  }
  expect_error(agriFormFlow:::.aff_bm_plan(12,s,rep(1,12)),"two independent")
})
test_that("MCA metric bootstrap returns variable eta2 and corrected spectra", {
  skip_if_not_installed("ca")
  d <- expand.grid(a=c("a","b","c"),b=c("u","v"),c=c("p","q"),stringsAsFactors=TRUE)
  d <- d[rep(seq_len(nrow(d)),each=20),,drop=FALSE]
  d <- rbind(d,d[rep(1,80),,drop=FALSE]); f <- mca_fit(d,method="indicator",nd=1)
  b <- form_boot_metrics(f,B=6,seed=17,keep_draws=TRUE,gap_tol=0)
  expect_true(b$successful>0); expect_true(all(c("eta2","v_test","Benzecri_percent","Greenacre_percent")%in%b$summary$metric))
  i <- b$summary$metric=="eta2"; expect_true(all(b$summary$estimate[i]>=0&b$summary$estimate[i]<=1))
  expect_false(any(b$summary$cloud=="individual"))
  f$row_weights <- rep(1,nrow(f$data)); expect_error(form_boot_metrics(f,B=2),"not yet validated")
})
test_that("count-table design guards and bilingual report interpretation work", {
  f <- .bm05c_ca(); expect_error(form_boot_metrics(f,B=2,strata=1:3),"sampling units")
  f$survey_table <- TRUE; expect_error(form_boot_metrics(f,B=2),"survey-weighted")
  b <- form_boot_metrics(.bm05c_ca(),B=3,seed=5)
  expect_match(report_text(b,language="pt-BR"),"reajustes totais")
})
test_that("PSOCK metric draws match serial results when installed", {
  skip_on_cran(); skip_if(Sys.getenv("AGRIFORMFLOW_TEST_PSOCK")!="true")
  f <- .bm05c_ca(); a <- form_boot_metrics(f,B=6,seed=5,workers=1,keep_draws=TRUE)
  b <- form_boot_metrics(f,B=6,seed=5,workers=2,keep_draws=TRUE)
  expect_equal(a$draws,b$draws,tolerance=1e-10); expect_identical(a$replicate_log,b$replicate_log)
})
