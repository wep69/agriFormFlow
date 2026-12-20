.mca05b_data <- function() {
  d <- expand.grid(a=factor(c("a","b","c")),b=factor(c("m","n","o")),c=factor(c("u","v","w")))
  d <- d[rep(seq_len(nrow(d)),each=8L),,drop=FALSE]
  d$s <- factor(rep(c("X","Y"),length.out=nrow(d)))
  d
}
test_that("MCA resampling guards dimensions and method", {
  skip_if_not_installed("ca"); z <- mca_fit(.mca05b_data(),method="indicator",nd=3)
  expect_error(mca_stability(z,B=2,nd=4),"exceed")
  expect_error(mca_stability(z,B=2,method="Burt"),"match")
  expect_error(mca_permute(z,B=0),"integer")
  expect_error(mca_stability(z,B=2,conf_level=1),"probability")
})
test_that("total MCA bootstrap preserves roles and dimensions", {
  skip_if_not_installed("ca"); z <- mca_fit(.mca05b_data(),method="indicator",supplementary="s",nd=3)
  b <- mca_stability(z,B=6,seed=7,alignment="procrustes")
  expect_equal(dim(b$draws),c(nrow(z$categories$coord),3L,6L))
  expect_equal(b$successful+b$failed,6L)
  expect_identical(b$reference$category_map,z$category_map)
  expect_true(b$successful>0)
  for(i in which(b$replicate_log$success)) expect_equal(crossprod(b$rotations[,,i]),diag(3),tolerance=1e-9)
})
test_that("partial indicator bootstrap uses fixed centroid geometry", {
  skip_if_not_installed("ca"); z <- mca_fit(.mca05b_data(),method="indicator",nd=1)
  original <- agriFormFlow:::.aff_mca_partial(z,seq_len(nrow(z$data)),1L)
  expect_equal(unname(original),unname(z$categories$coord),tolerance=1e-7)
  b <- mca_stability(z,B=4,type="partial",seed=9)
  expect_equal(b$alignment,"fixed"); expect_null(b$eigen_draws)
  expect_null(b$regions); expect_equal(dim(b$draws)[2],1L)
  expect_error(mca_stability(z,B=2,type="partial",alignment="procrustes"),"fixed axes")
})
test_that("seed is reproducible and preserves caller stream", {
  skip_if_not_installed("ca"); z <- mca_fit(.mca05b_data(),method="indicator",nd=2)
  set.seed(120); old <- .Random.seed
  a <- mca_stability(z,B=4,seed=77); expect_identical(.Random.seed,old)
  b <- mca_stability(z,B=4,seed=77); expect_equal(a$draws,b$draws)
  p <- mca_permute(z,B=4,seed=77); expect_identical(.Random.seed,old)
  expect_equal(p$p_axis_holm,stats::p.adjust(p$p_axis,"holm"))
})
test_that("absent rare levels are explicit failures, not collapsed", {
  d <- data.frame(a=factor(c("common","common"),levels=c("common","rare")),b=factor(c("x","y")))
  expect_error(agriFormFlow:::.aff_mca_boot_levels(d),"a:rare")
  d <- droplevels(d); expect_silent(agriFormFlow:::.aff_mca_boot_levels(d))
})
test_that("weighted and legacy fits cannot silently discard provenance", {
  skip_if_not_installed("ca"); z <- mca_fit(.mca05b_data(),method="indicator")
  z$row_weights <- rep(1,nrow(z$data)); expect_error(mca_stability(z,B=2),"not yet validated")
  z$row_weights <- NULL; z$geometry$design_present <- TRUE
  expect_error(mca_permute(z,B=2),"not yet validated")
  z$geometry$design_present <- NULL; expect_error(mca_stability(z,B=2),"Refit older")
  expect_error(mca_permute(form_data(.mca05b_data(),design=list(stratum="a")),B=2),"Design-based")
})
test_that("external indicator bootstrap is not silently replaced by Burt", {
  skip_if_not_installed("ca"); z <- mca_fit(.mca05b_data(),method="indicator")
  expect_error(mca_stability(z,B=2,backend="cabootcrs"),"experimental")
  expect_error(mca_stability(z,B=2,backend="GDAtools"),"specific MCA")
})
test_that("passive categories persist in native specific resampling", {
  skip_if_not_installed("GDAtools"); z <- mca_fit(.mca05b_data(),method="specific",passive="a:a",nd=2)
  b <- mca_stability(z,B=4,seed=4)
  expect_identical(b$reference$passive,"a:a")
  expect_false("a.a" %in% dimnames(b$draws)[[1]])
  expect_equal(b$successful+b$failed,4L)
})
test_that("native MCA alignment recovers a shared orthogonal map", {
  A <- matrix(c(1,2,-1,2,0,3),3,2,dimnames=list(letters[1:3],NULL))
  Q <- matrix(c(0,1,-1,0),2)
  out <- agriFormFlow:::.aff_mca_align(A,A%*%Q,c(.2,.3,.5),"procrustes")
  expect_equal(unname(out$coord),unname(A),tolerance=1e-10)
})
