.ca05_tab <- function() matrix(c(45,7,8,5,8,40,6,9,6,5,48,7,9,8,7,43),4,byrow=TRUE,
  dimnames=list(LETTERS[1:4],letters[1:4]))

test_that("CA permutation uses requested axes and preserves RNG state", {
  tab <- .ca05_tab(); ref <- ca_fit(tab,nd=1,backend="native")
  set.seed(12); old <- .Random.seed
  z <- ca_permute(ref,B=11,seed=31)
  expect_identical(.Random.seed,old)
  expect_equal(dim(z$simulated_eigen),c(11L,1L))
  expect_equal(z$successful,11)
  expect_equal(z$p_axis_holm,z$p_axis)
  expect_equal(z$p_total,(1+sum(z$simulated_total>=z$observed_total-64*.Machine$double.eps))/12)
  expect_identical(z$simulated_eigen,ca_permute(ref,B=11,seed=31)$simulated_eigen)
})

test_that("permutation handles exact independence and validates inputs", {
  z <- ca_permute(matrix(10,3,3),B=5,nd=2)
  expect_equal(z$p_total,1); expect_equal(z$p_axis,c(1,1))
  expect_error(ca_permute(.ca05_tab(),B=0),"integer")
  expect_error(ca_permute(.ca05_tab(),nd=1.5),"integer")
  expect_error(ca_permute(.ca05_tab(),seed=-1),"integer")
})

test_that("native total bootstrap supports more than two retained axes", {
  ref <- ca_fit(.ca05_tab(),nd=3,backend="native")
  set.seed(17); old <- .Random.seed
  z <- ca_stability(ref,B=12,seed=32,alignment="procrustes")
  expect_identical(.Random.seed,old)
  expect_equal(dim(z$row_draws),c(4L,3L,12L))
  expect_equal(z$successful+z$failed,z$B)
  expect_equal(nrow(z$replicate_log),12)
  expect_true(z$adequate)
  expect_equal(rowSums(z$eigen_draws[z$replicate_log$success,,drop=FALSE]),z$total_draws[z$replicate_log$success])
  for(b in which(z$replicate_log$success)) expect_equal(crossprod(z$rotation_draws[,,b]),diag(3),tolerance=1e-10)
})

test_that("alignment shares a transform across the two clouds", {
  ref <- ca_fit(.ca05_tab(),nd=2,backend="native")
  Q <- matrix(c(0,1,-1,0),2)
  z <- agriFormFlow:::.aff_ca_align_clouds(ref,ref$row$principal%*%Q,ref$col$principal%*%Q,"procrustes")
  expect_equal(unname(z$row),unname(ref$row$principal),tolerance=1e-10)
  expect_equal(unname(z$col),unname(ref$col$principal),tolerance=1e-10)
  z <- agriFormFlow:::.aff_ca_align_clouds(ref,-ref$row$principal,-ref$col$principal,"sign")
  expect_equal(unname(z$row),unname(ref$row$principal),tolerance=1e-10)
})

test_that("partial bootstrap fixes axes and projects reference profiles", {
  ref <- ca_fit(.ca05_tab(),nd=2,backend="native")
  z <- ca_stability(ref,B=10,seed=42,type="partial",resampling="rowsfixed")
  expect_null(z$eigen_draws); expect_identical(z$alignment,"fixed")
  set.seed(42)
  tb <- agriFormFlow:::.aff_ca_sample_table(ref$reference_table,"rowsfixed")
  rp <- sweep(tb,1,rowSums(tb),"/")
  expected <- sweep(rp,2,ref$col$mass,"-")%*%ref$col$standard
  expect_equal(unname(z$row_draws[,,1]),unname(expected))
  expect_error(ca_stability(ref,B=10,type="partial",alignment="procrustes"),"fixed axes")
})

test_that("bootstrap schemes respect the specified margins", {
  tab <- .ca05_tab()
  set.seed(5)
  sample_table <- agriFormFlow:::.aff_ca_sample_table
  expect_equal(sum(sample_table(tab,"multinomial")),sum(tab))
  expect_equal(rowSums(sample_table(tab,"rowsfixed")),rowSums(tab))
  expect_equal(colSums(sample_table(tab,"columnsfixed")),colSums(tab))
  expect_equal(dimnames(sample_table(tab,"poisson")),dimnames(tab))
})

test_that("failure logs and withheld summaries are explicit", {
  tab <- diag(c(50,1,1)); z <- suppressWarnings(ca_stability(tab,B=40,seed=3,min_success=1))
  expect_true(z$failed>0); expect_false(z$adequate)
  expect_true(all(is.na(z$row$lower))); expect_null(z$row_regions)
  expect_true(all(nzchar(z$replicate_log$error[!z$replicate_log$success])))
  expect_error(ca_stability(tab,B=1),"integer")
  expect_error(ca_stability(tab,B=10,conf_level=1),"probability")
})

test_that("integer weighted survey tables remain blocked even after fitting", {
  at <- structure(list(table=.ca05_tab(),survey=TRUE),class="agri_assoc_table")
  ref <- ca_fit(at,backend="native")
  expect_true(ref$survey_table)
  expect_error(ca_permute(at,B=5),"survey-weighted")
  expect_error(ca_stability(ref,B=5),"survey-weighted")
})

test_that("cabootcrs contract rejects unsupported levels and modes", {
  skip_if_not_installed("cabootcrs")
  expect_error(ca_stability(.ca05_tab(),B=10,backend="cabootcrs",conf_level=.93),"critical values")
  expect_error(ca_stability(.ca05_tab(),B=10,backend="cabootcrs",type="partial"),"partial")
})

test_that("fitted ca backend is not silently replaced", {
  skip_if_not_installed("ca")
  ref <- ca_fit(.ca05_tab(),backend="ca",nd=1)
  z <- ca_stability(ref,B=10,seed=12)
  expect_identical(z$fit_backend,"ca")
  expect_identical(z$reference$backend,"ca")
  expect_equal(z$nd,1)
  expect_identical(ca_permute(ref,B=5)$fit_backend,"ca")
})
