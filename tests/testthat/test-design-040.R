# Phase 1 (0.4.0): design audit, DEFF per estimate, domain contrasts.
mk_design <- function(seed = 41) {
  set.seed(seed)
  d <- data.frame(
    adopt = rbinom(300, 1, rep(c(0.62, 0.41), each = 150)),
    area = rlnorm(300, rep(c(3.4, 3.0), each = 150), 0.6),
    system = factor(rep(c("irrigated", "rainfed"), each = 150)),
    w = runif(300, 0.5, 3), stratum = rep(1:5, each = 60),
    psu = rep(1:60, each = 5))
  form_design(d, weights = "w", strata = "stratum", cluster = "psu")
}

test_that("audit flags lonely PSU and extreme weights without fixing them", {
  skip_if_not_installed("survey")
  d <- data.frame(adopt = c(1, 0, 1, 0, 1, 1, 0, 1),
                  w = c(1, 1, 1, 1, 1, 1, 1, 60),
                  stratum = c(1, 1, 1, 1, 2, 2, 2, 3),
                  psu = c(1, 1, 2, 2, 3, 3, 4, 5))
  a <- form_design_audit(form_design(d, weights = "w", strata = "stratum",
                                     cluster = "psu"))
  expect_s3_class(a, "agri_design_audit")
  expect_true(all(c("lonely_psu_strata", "extreme_weights") %in% a$issues$check))
  expect_equal(a$summary$lonely_psu_strata, 1L)
  expect_equal(a$summary$weight_ratio, 60)
  expect_true(all(nzchar(a$issues$assumption_at_risk)))
  expect_true(all(c("estimand", "assumptions", "limitations", "diagnostics",
                    "n", "n_eff", "call") %in% names(a)))
  expect_output(print(a), "nothing was corrected")
})

test_that("audit declares variance not identifiable without a design", {
  skip_if_not_installed("survey")
  a <- form_design_audit(form_design(data.frame(adopt = c(1, 0, 1))))
  expect_equal(a$issues$check, "no_design_declared")
  expect_equal(a$issues$severity, "error")
  expect_true(is.na(a$n_eff))
})

test_that("audit flags zero/negative weights and singleton PSUs", {
  skip_if_not_installed("survey")
  d <- data.frame(y = 1:6, w = c(1, 1, 0, 2, -1, 3),
                  stratum = c(1, 1, 1, 2, 2, 2), psu = 1:6)
  a <- form_design_audit(form_design(d, weights = "w", strata = "stratum",
                                     cluster = "psu"))
  expect_true(all(c("zero_weights", "negative_weights", "singleton_psu",
                    "psu_equals_unit") %in% a$issues$check))
  expect_true(is.na(a$n_eff))
})

test_that("clean audit reports ok and Kish n_eff matches form_effective_n", {
  skip_if_not_installed("survey")
  des <- mk_design()
  a <- form_design_audit(des)
  expect_false(any(a$issues$severity == "error"))
  w <- as.numeric(weights(des$survey_design, type = "sampling"))
  expect_equal(a$n_eff, form_effective_n(w)$summary$kish_ess)
  expect_equal(a$summary$n_psu, 60L)
  expect_equal(a$summary$n_strata, 5L)
})

test_that("DEFF table carries estimate, DEFF, Kish and n_eff per estimate", {
  skip_if_not_installed("survey")
  z <- form_design_deff(mk_design(), c("adopt", "area"))
  expect_s3_class(z, "agri_design_deff")
  expect_equal(nrow(z$table), 2L)
  expect_true(all(c("estimate", "se", "conf_low", "conf_high", "deff",
                    "deft", "kish_deff", "n", "n_eff", "design_df") %in%
                    names(z$table)))
  expect_equal(z$table$n_eff, z$table$n / z$table$deff)
  expect_equal(z$table$deft, sqrt(z$table$deff))
  expect_true(all(z$table$conf_low < z$table$estimate &
                  z$table$estimate < z$table$conf_high))
  expect_true(all(c("estimand", "assumptions", "limitations", "diagnostics",
                    "n", "n_eff", "call") %in% names(z)))
})

test_that("DEFF by domain returns one row per domain with domain n", {
  skip_if_not_installed("survey")
  z <- form_design_deff(mk_design(), "adopt", by = "system")
  expect_equal(sort(z$table$domain), c("irrigated", "rainfed"))
  expect_equal(z$table$n, c(150L, 150L))
  expect_true(all(is.finite(z$table$n_eff)))
})

test_that("DEFF is 1 under equal-weight SRS by construction", {
  skip_if_not_installed("survey")
  set.seed(44)
  d <- data.frame(area = rlnorm(200, 3, 0.6), w = 1)
  z <- form_design_deff(form_design(d, weights = "w"), "area")
  expect_equal(z$table$deff, 1, tolerance = 0.02)
  expect_equal(z$table$kish_deff, 1)
})

test_that("factor variables contribute one DEFF row per level", {
  skip_if_not_installed("survey")
  z <- form_design_deff(mk_design(), "system")
  expect_equal(nrow(z$table), 2L)
  expect_equal(sort(z$table$category), c("irrigated", "rainfed"))
  expect_equal(sum(z$table$estimate), 1, tolerance = 1e-8)
  expect_true(all(is.finite(z$table$deff)))
  expect_true(all(is.finite(z$table$n_eff)))
})

test_that("domain contrast reports pp difference and OR for binary outcome", {
  skip_if_not_installed("survey")
  z <- form_domain_contrast(mk_design(), "adopt", "system")
  expect_s3_class(z, "agri_domain_contrast")
  # Levels sort alphabetically: irrigated (0.62) is domain_1, rainfed (0.41)
  # domain_2, so the contrast rainfed - irrigated must be negative.
  expect_equal(z$table$domain_1, "irrigated")
  expect_lt(z$table$difference_pp, 0)
  expect_equal(z$table$difference_pp, 100 * z$table$difference)
  expect_true(is.finite(z$table$odds_ratio) && z$table$odds_ratio < 1)
  expect_true(z$table$conf_low < z$table$difference &&
              z$table$difference < z$table$conf_high)
  expect_equal(z$table$variance, "Taylor")
  expect_true(all(c("estimand", "assumptions", "limitations", "diagnostics",
                    "n", "n_eff", "call") %in% names(z)))
  expect_output(print(z), "not causal")
})

test_that("domain contrast handles numeric outcome and logical domain", {
  skip_if_not_installed("survey")
  des <- mk_design()
  z <- form_domain_contrast(des, "area", des$data$system == "rainfed")
  expect_false(z$table$binary)
  expect_true(is.na(z$table$difference_pp))
  expect_true(is.na(z$table$odds_ratio))
  expect_lt(z$table$difference, 0)
})

test_that("replicate design contrast uses replicate variance", {
  skip_if_not_installed("survey")
  des <- form_replicate_design(mk_design(), type = "bootstrap",
                               replicates = 100)
  z <- form_domain_contrast(des, "adopt", "system")
  expect_equal(z$table$variance, "replicate")
  expect_true(is.finite(z$table$se) && z$table$se > 0)
  a <- form_design_audit(des)
  expect_true("replicate_structure" %in% a$issues$check)
})

test_that("declared multiplicity widens the interval and adjusts p", {
  skip_if_not_installed("survey")
  des <- mk_design()
  z0 <- form_domain_contrast(des, "adopt", "system")
  z1 <- form_domain_contrast(des, "adopt", "system", adjust = "bonferroni",
                             n_contrasts = 4)
  expect_gt(z1$table$conf_high - z1$table$conf_low,
            z0$table$conf_high - z0$table$conf_low)
  expect_equal(z1$table$p_adjusted, min(1, 4 * z0$table$p_value))
  expect_equal(z1$adjust, "bonferroni")
  expect_equal(z1$n_contrasts, 4L)
})

test_that("invalid inputs abort with named reasons", {
  skip_if_not_installed("survey")
  des <- mk_design()
  expect_error(form_design_deff(des, "nope"), "must name columns")
  expect_error(form_domain_contrast(des, "adopt", "stratum"),
               "exactly two observed levels")
  expect_error(form_domain_contrast(des, "nope", "system"), "must name")
  expect_error(form_design_audit(des, extreme_ratio = 0.5), "extreme_ratio")
  expect_error(form_domain_contrast(des, "adopt", "system",
                                    n_contrasts = 0), "n_contrasts")
})
