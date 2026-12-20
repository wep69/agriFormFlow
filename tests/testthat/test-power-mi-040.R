# Phase 4 (0.4.0): categorical power + MI diagnostics.
# Tabulated references (tolerance declared per test):
# - two proportions 0.50 vs 0.65, alpha .05 two-sided, power .80:
#   standard tables / pwr-style normal approximation give ~170 per group
#   (total ~340); we require total in [330, 350].
# - chi-square w = 0.3, df = 1: noncentrality 7.849 -> N = 87.2, ceil 88
#   (Cohen 1988; pwr::pwr.chisq.test).
# - chi-square w = 0.1, df = 2: N ~ 964 (Cohen 1988 table).
# - ordinal Whitehead (1993): OR = 2, probs (.3,.4,.3):
#   n/group = 6 (1.96+0.842)^2 / ((log 2)^2 (1 - sum p^3)) = 111.3 -> total ~223.

test_that("two proportions matches tabulated total and returns curve + MDE", {
  x <- form_power_categorical("two_proportions", list(p1 = 0.50, p2 = 0.65))
  expect_gte(x$summary$n_field_required, 330)
  expect_lte(x$summary$n_field_required, 350)
  expect_gte(x$summary$achieved_power, 0.80)
  expect_true(all(diff(x$curve$power) > 0))
  expect_equal(x$mde$mde, 0.15, tolerance = 0.01)
  expect_true(all(c("estimand", "assumptions", "limitations", "diagnostics",
                    "n", "call", "seed") %in% names(x)))
})

test_that("chisq matches Cohen tabulated N", {
  x <- form_power_categorical("chisq", list(w = 0.3, df = 1))
  expect_equal(x$summary$n_field_required, 88)
  y <- form_power_categorical("chisq", list(w = 0.1, df = 2))
  expect_equal(y$summary$n_field_required, 964, tolerance = 2)
  # w derived from declared cell probabilities equals explicit w
  z <- form_power_categorical("chisq", list(
    df = 1, p_alt = c(0.35, 0.15, 0.15, 0.35),
    p_null = c(0.25, 0.25, 0.25, 0.25)))
  expect_equal(z$spec$w, 0.4, tolerance = 1e-8)
})

test_that("logistic binary and continuous sizes are sane and monotone in OR", {
  a <- form_power_categorical("logistic",
                              list(p0 = 0.2, odds_ratio = 2, prevalence = 0.5))
  expect_equal(a$summary$n_field_required, 352, tolerance = 4)
  b <- form_power_categorical("logistic",
                              list(p_event = 0.2, odds_ratio = 1.5, sd_x = 1))
  expect_equal(b$summary$n_field_required, 299, tolerance = 4)
  c2 <- form_power_categorical("logistic",
                               list(p_event = 0.2, odds_ratio = 2, sd_x = 1))
  expect_lt(c2$summary$n_field_required, b$summary$n_field_required)
  # adjustment r2 inflates n by 1/(1-r2)
  d <- form_power_categorical("logistic", list(p_event = 0.2,
                                               odds_ratio = 1.5, sd_x = 1,
                                               r2 = 0.25))
  expect_equal(d$summary$n_analysable_required /
                 b$summary$n_analysable_required, 1 / 0.75, tolerance = 0.02)
})

test_that("ordinal matches Whitehead hand calculation", {
  x <- form_power_categorical("ordinal",
                              list(odds_ratio = 2, probs = c(0.3, 0.4, 0.3)),
                              n = 300)
  hand <- 2 * 6 * (qnorm(0.975) + qnorm(0.8))^2 /
    ((log(2))^2 * (1 - sum(c(0.3, 0.4, 0.3)^3)))
  expect_equal(x$summary$n_analysable_required, ceiling(hand), tolerance = 2)
  expect_lt(x$mde$odds_ratio_mde, 2)  # larger planned n detects smaller OR
  expect_gt(x$diagnostics$power_at_planned_n, 0.8)
})

test_that("cluster inflation matches manual DEFF account", {
  x <- form_power_categorical("cluster_proportion",
                              list(p1 = 0.30, p2 = 0.45),
                              icc = 0.05, cluster_size = 20)
  expect_equal(x$summary$cluster_deff, 1 + 19 * 0.05)
  # individual n/group ~163; x1.95 = ~317; /20 -> 16 clusters per arm
  expect_equal(x$summary$clusters_per_arm, 16)
  expect_equal(x$summary$clusters_total, 32)
  expect_equal(x$summary$n_field_required, 640)
  expect_error(form_power_categorical("cluster_proportion",
                                      list(p1 = 0.3, p2 = 0.45)),
               "requires declared")
})

test_that("DEFF, nonresponse and multiplicity inflation are manual-checkable", {
  base <- form_power_categorical("two_proportions", list(p1 = 0.3, p2 = 0.45))
  infl <- form_power_categorical("two_proportions", list(p1 = 0.3, p2 = 0.45),
                                 deff = 1.5, nonresponse = 0.2)
  expect_equal(infl$summary$inflation_factor, 1.5 / 0.8)
  expect_equal(infl$summary$n_field_required,
               ceiling(base$summary$n_analysable_required * 1.5 / 0.8),
               tolerance = 1)
  mult <- form_power_categorical("two_proportions", list(p1 = 0.3, p2 = 0.45),
                                 multiplicity = 4)
  expect_equal(mult$summary$alpha_adjusted, 0.05 / 4)
  expect_gt(mult$summary$n_field_required, base$summary$n_field_required)
})

test_that("post hoc power and silent Cohen defaults are refused", {
  expect_error(form_power_categorical("two_proportions",
                                      list(p1 = 0.3, p2 = 0.45),
                                      post_hoc = TRUE),
               "Post hoc")
  expect_error(form_power_categorical("two_proportions",
                                      list(p1 = 0.3, observed_effect = 0.15)),
               "Post hoc")
  expect_error(form_power_categorical("chisq", list(df = 1)),
               "no default effect")
  expect_error(form_power_categorical("two_proportions"),
               "explicit `effect`")
  expect_error(form_power_categorical("ordinal", list(probs = c(.3, .4, .3))),
               "no default effect")
})

test_that("seeded simulation check is reproducible and near closed form", {
  a <- form_power_categorical("two_proportions", list(p1 = 0.3, p2 = 0.45),
                              simulate = TRUE, seed = 42, B = 2000)
  b <- form_power_categorical("two_proportions", list(p1 = 0.3, p2 = 0.45),
                              simulate = TRUE, seed = 42, B = 2000)
  expect_identical(a$summary$power_simulated, b$summary$power_simulated)
  expect_equal(a$summary$power_simulated, 0.80, tolerance = 0.04)
  expect_error(form_power_categorical("two_proportions",
                                      list(p1 = 0.3, p2 = 0.45),
                                      simulate = TRUE),
               "Supply `seed`")
})

.mi040_data <- function() {
  set.seed(42); n <- 160
  d <- data.frame(area = rnorm(n, 10, 3),
                  advice = factor(sample(c("no", "yes"), n, TRUE),
                                  levels = c("no", "yes")))
  d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
                                  0.8 * (d$advice == "yes")),
                              "yes", "no"), levels = c("no", "yes"))
  d$area[sample(n, 16)] <- NA; d$advice[sample(n, 12)] <- NA
  d
}

test_that("MI diagnostics report trace, plausibility, FMI and m recommendation", {
  skip_if_not_installed("mice")
  mi <- form_impute_multiple(.mi040_data(),
                             c("area", "advice", "adoption"),
                             m = 5, maxit = 10, seed = 42)
  dg <- form_mi_diagnostics(mi)
  expect_true(all(c("trace", "plausibility", "fmi", "flags", "estimand",
                    "assumptions", "limitations", "diagnostics", "n",
                    "call", "seed") %in% names(dg)))
  expect_true(all(is.finite(dg$trace$rhat_mean)))
  expect_true(all(dg$fmi$fmi >= 0 & dg$fmi$fmi <= 1))
  expect_gte(dg$diagnostics$m_recommended, 2)
  reg <- form_mi_diagnostics(mi, formula = adoption ~ area + advice,
                             accept_events = TRUE)
  expect_equal(nrow(reg$fmi), 3)
  expect_true(all(reg$fmi$fmi >= 0 & reg$fmi$fmi <= 1))
})

test_that("MI diagnostics flag planted non-convergence", {
  skip_if_not_installed("mice")
  d <- .mi040_data()
  short <- form_impute_multiple(d, c("area", "advice", "adoption"),
                                m = 5, maxit = 1, seed = 42)
  dg <- form_mi_diagnostics(short)
  expect_true(any(dg$flags$check == "trace_length" &
                    dg$flags$status == "review"))
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 5, maxit = 10, seed = 42)
  cm <- mi$mids$chainMean
  cm["area", , ] <- cm["area", , ] + rep(c(0, 5, -5, 10, -10),
                                         each = dim(cm)[2])
  mi$mids$chainMean <- cm
  dg2 <- form_mi_diagnostics(mi)
  expect_gt(dg2$trace$rhat_mean[dg2$trace$variable == "area"], 1.1)
  expect_true(any(dg2$flags$check == "rhat" & dg2$flags$status == "review"))
})

test_that("overimputation runs seeded and reports held-out accuracy", {
  skip_if_not_installed("mice")
  mi <- form_impute_multiple(.mi040_data(),
                             c("area", "advice", "adoption"),
                             m = 5, maxit = 5, seed = 42)
  dg <- form_mi_diagnostics(mi, overimpute = TRUE, seed = 7, m_over = 5)
  expect_identical(dg$overimputation$status, "ok")
  s <- dg$overimputation$summary
  expect_true(all(s$held_out > 0))
  expect_true(is.finite(s$rmse[s$variable == "area"]))
  expect_true(s$accuracy[s$variable == "advice"] >= 0 &&
                s$accuracy[s$variable == "advice"] <= 1)
  expect_error(form_mi_diagnostics(mi, overimpute = TRUE), "Supply `seed`")
})
