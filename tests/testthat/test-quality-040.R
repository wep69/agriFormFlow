# Phase 2 (0.4.0): quality indices, combined review rule, design sensitivity.
q040_fixture <- function() {
  set.seed(41); n <- 60; theta <- rnorm(n)
  mk <- function(loc, sign = 1) as.integer(cut(
    sign * theta - loc + rlogis(n), c(-Inf, -1.5, -.5, .5, 1.5, Inf)))
  d <- data.frame(q1 = mk(-1), q2 = mk(0), q3 = mk(1), q4 = mk(-.5),
                  q5 = mk(-1), q6 = mk(0), q7 = mk(1, -1), q8 = mk(-.5, -1),
                  seconds = round(rlnorm(n, log(240), .4)))
  d[1, paste0("q", 1:8)] <- 5L; d$seconds[1] <- 18
  d
}
q040_blocks <- list(scale = paste0("q", 1:8))
q040_levels <- list(scale = 1:5)
q040_indices <- function(d = q040_fixture(), ...) {
  form_quality_indices(d, q040_blocks, q040_levels,
                       synonyms = list(c("q1", "q5"), c("q2", "q6")),
                       antonyms = list(c("q3", "q7"), c("q4", "q8")),
                       duration = "seconds", ...)
}

test_that("indices carry invariant fields and flag nobody by themselves", {
  idx <- q040_indices()
  expect_s3_class(idx, "agri_quality_indices")
  for (f in c("estimand", "assumptions", "limitations", "diagnostics", "n", "call"))
    expect_true(!is.null(idx[[f]]), info = f)
  expect_equal(idx$n, 60L)
  expect_equal(nrow(idx$metrics), 60L)
  expect_match(paste(idx$limitations, collapse = " "), "not validated classifiers")
  out <- capture.output(print(idx))
  expect_match(paste(out, collapse = " "), "no respondent is classified")
  expect_false(any(grepl("fraud", out, ignore.case = TRUE)))
})

test_that("even-odd, synonym and antonym indices have known values", {
  d <- data.frame(a = c(1, 3, 5, 2), b = c(1, 3, 5, 4), c = c(2, 3, 4, 1),
                  e = c(2, 3, 4, 5), f = c(3, 3, 3, 3), g = c(3, 3, 3, 1),
                  h = c(4, 3, 2, 2), i = c(4, 3, 2, 4))
  idx <- form_quality_indices(d, list(s = names(d)), list(s = 1:5),
                              synonyms = list(c("a", "b")),
                              antonyms = list(c("a", "h")),
                              mahalanobis = FALSE)
  # row 1: odd (1,2,3,4), even (1,2,3,4) -> r = 1, mad = 0
  expect_equal(idx$metrics$even_odd_r[1], 1)
  expect_equal(idx$metrics$even_odd_mad[1], 0)
  # row 2: constant -> r undefined, mad 0, counted in diagnostics
  expect_true(is.na(idx$metrics$even_odd_r[2]))
  expect_equal(idx$metrics$even_odd_mad[2], 0)
  expect_gte(idx$diagnostics$even_odd_zero_variance, 1L)
  # synonym a vs b identical in rows 1-3; antonym a vs h: |a - (6 - h)| / 4
  expect_equal(idx$metrics$synonym_mad[1:3], c(0, 0, 0))
  expect_equal(idx$metrics$antonym_mad[1:3], c(0.25, 0, 0.25))
  expect_equal(idx$metrics$synonym_mad[4], abs(2 - 4) / 4)
  expect_equal(idx$metrics$antonym_mad[4], abs(2 - (6 - 2)) / 4)
})

test_that("declared pairs are validated", {
  d <- q040_fixture(); d$r1 <- 1L
  expect_error(form_quality_indices(d, q040_blocks, q040_levels,
                                    synonyms = list(c("q1", "q1"))), "distinct")
  expect_error(form_quality_indices(d, q040_blocks, q040_levels,
                                    synonyms = list(c("q1", "zz"))), "Unknown item")
  expect_error(form_quality_indices(
    d, list(scale = paste0("q", 1:8), other = "r1"),
    list(scale = 1:5, other = 1:5), antonyms = list(c("q1", "r1"))),
    "same block")
})

test_that("robustified Mahalanobis ranks a planted outlier first", {
  idx <- q040_indices()
  expect_equal(idx$metrics$mahalanobis_df[1], 8L)
  expect_true(all(idx$metrics$mahalanobis_p >= 0 &
                  idx$metrics$mahalanobis_p <= 1, na.rm = TRUE))
  set.seed(3); n <- 200
  d <- as.data.frame(replicate(6, sample(2:4, n, replace = TRUE)))
  names(d) <- paste0("x", 1:6); d[1, ] <- c(5, 5, 5, 5, 5, 5)
  d$x7 <- 3L  # constant item must be dropped, not break the distance
  idx2 <- form_quality_indices(d, list(s = names(d)), list(s = 1:5))
  expect_equal(which.max(idx2$metrics$mahalanobis_d2), 1L)
  expect_equal(idx2$diagnostics$mahalanobis$s$items_dropped, "x7")
  idx3 <- form_quality_indices(d, list(s = names(d)), list(s = 1:5),
                               mahalanobis = FALSE)
  expect_true(all(is.na(idx3$metrics$mahalanobis_d2)))
})

test_that("speeding is relative to the sample median, overall and per block", {
  idx <- q040_indices()
  expect_equal(idx$metrics$speeding_ratio,
               idx$metrics$duration_seconds /
                 stats::median(idx$metrics$duration_seconds))
  expect_lt(idx$metrics$speeding_ratio[1], 0.2)
  d <- q040_fixture(); d$t1 <- d$seconds; d$t2 <- rep(100, nrow(d))
  d$r1 <- d$q1; d$r2 <- d$q2; d$r3 <- d$q3; d$r4 <- d$q4
  idx2 <- form_quality_indices(
    d, list(scale = paste0("q", 1:8), other = paste0("r", 1:4)),
    list(scale = 1:5, other = 1:5),
    block_durations = list(scale = "t1", other = "t2"))
  expect_equal(idx2$metrics$block_speeding_min_ratio[1],
               idx$metrics$speeding_ratio[1])
  d$bad_seconds <- -d$seconds
  expect_error(form_quality_indices(d, q040_blocks, q040_levels,
                                    duration = "bad_seconds"), "nonnegative")
})

test_that("Hamming near-duplicates respect k and incomplete records", {
  d <- data.frame(a = c(1, 1, 1, 2, NA), b = c(2, 2, 3, 2, 2),
                  c = c(3, 3, 3, 3, 3), e = c(4, 4, 4, 4, 4))
  idx0 <- form_quality_indices(d, list(s = names(d)), list(s = 1:5),
                               hamming_k = 0L, mahalanobis = FALSE)
  expect_equal(idx0$metrics$near_duplicate, c(TRUE, TRUE, FALSE, FALSE, NA))
  expect_equal(idx0$metrics$min_hamming[1:4], c(0L, 0L, 1L, 1L))
  idx1 <- form_quality_indices(d, list(s = names(d)), list(s = 1:5),
                               hamming_k = 1L, mahalanobis = FALSE)
  expect_equal(idx1$metrics$near_duplicate, c(TRUE, TRUE, TRUE, TRUE, NA))
  expect_equal(idx1$metrics$hamming_neighbours[1], 3L)
})

test_that("open-text indices use only declared generic phrases", {
  d <- q040_fixture()
  d$comment <- c("", "  OK. ", "uses cover crops", "uses cover crops",
                 rep("specific answer", 56))
  idx <- form_quality_indices(d, q040_blocks, q040_levels,
                              text_cols = "comment",
                              generic_text = c("ok", "none"))
  expect_equal(idx$metrics$text_empty_prop[1], 1)
  expect_equal(idx$metrics$text_generic_prop[2], 1)
  expect_equal(idx$metrics$text_generic_prop[3], 0)
  expect_equal(idx$metrics$text_duplicate_prop[3], 1)
  expect_true(is.na(idx$metrics$text_duplicate_prop[1]))
  idx2 <- form_quality_indices(d, q040_blocks, q040_levels,
                               text_cols = "comment")
  expect_true(all(is.na(idx2$metrics$text_generic_prop)))
})

test_that("combined rule requires declared thresholds and counts signals", {
  idx <- q040_indices()
  expect_error(form_quality_rules(idx, thresholds = list()), "Declare")
  expect_error(form_quality_rules(idx, thresholds = list(bogus = 1)), "Unknown")
  expect_error(form_quality_rules(idx, thresholds = list(text_empty_prop_at_least = 1)),
               "not assessed")
  expect_error(form_quality_rules(idx, thresholds = list(speeding_ratio_below = .4),
                                  min_signals = 2L), "exceeds")
  rules <- form_quality_rules(idx, thresholds = list(
    antonym_mad_above = .5, speeding_ratio_below = .4,
    longstring_prop_at_least = .9, irv_normalized_at_most = .05))
  expect_s3_class(rules, "agri_quality_rules")
  expect_true(1L %in% rules$flagged)
  expect_equal(rules$review$signal_count[1], 4L)
  expect_equal(sum(rules$count_distribution$respondents), 60L)
  expect_equal(unname(diag(rules$overlap)), rules$summary$flagged)
  expect_true(all(rules$overlap == t(rules$overlap)))
  out <- capture.output(print(rules))
  expect_match(paste(out, collapse = " "), "flagged for review")
  expect_false(any(grepl("fraud", out, ignore.case = TRUE)))
})

test_that("unassessed signals make the verdict indeterminate, not a pass", {
  d <- q040_fixture(); d$seconds[2] <- NA
  idx <- q040_indices(d)
  rules <- form_quality_rules(idx, thresholds = list(
    speeding_ratio_below = .4, longstring_prop_at_least = .9),
    min_signals = 2L)
  # row 2: speeding unassessed, longstring absent -> could still reach 2? No:
  # potential = 0 + 1 unassessed = 1 < 2, so definitively not flagged.
  expect_identical(rules$review$flagged_for_review[2], FALSE)
  rules1 <- form_quality_rules(idx, thresholds = list(
    speeding_ratio_below = .4, longstring_prop_at_least = .9),
    min_signals = 1L)
  expect_true(is.na(rules1$review$flagged_for_review[2]))
  expect_equal(rules1$diagnostics$n_indeterminate,
               sum(is.na(rules1$review$flagged_for_review)))
})

test_that("quality flags merge as extra signals with alignment checks", {
  d <- q040_fixture(); idx <- q040_indices(d)
  q <- form_response_quality(d, q040_blocks, q040_levels,
                             thresholds = list(longstring_prop = 1))
  rules <- form_quality_rules(idx, thresholds = list(speeding_ratio_below = .4),
                              quality = q)
  expect_true("quality::scale::longstring" %in% names(rules$signals))
  expect_true(1L %in% rules$flagged)
  q0 <- form_response_quality(d, q040_blocks, q040_levels)
  expect_error(form_quality_rules(idx, thresholds = list(speeding_ratio_below = .4),
                                  quality = q0), "no configured flags")
})

test_that("design sensitivity reports displacement with overlap-aware SE", {
  skip_if_not_installed("survey")
  set.seed(7)
  d <- data.frame(y = rnorm(120, 10, 2), w = runif(120, .5, 2),
                  stratum = rep(1:4, each = 30), psu = rep(1:24, each = 5))
  d$y[1:6] <- 25
  des <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
  flagged <- seq_len(120) %in% 1:6
  s <- form_quality_sensitivity_design(des, flagged, "y", "reviewed flags")
  expect_s3_class(s, "agri_quality_sensitivity_design")
  expect_equal(s$estimates$estimate_full, weighted.mean(d$y, d$w))
  expect_equal(s$estimates$estimate_retained,
               weighted.mean(d$y[!flagged], d$w[!flagged]))
  expect_equal(s$estimates$displacement,
               s$estimates$estimate_retained - s$estimates$estimate_full)
  expect_equal(s$estimates$se_full,
               as.numeric(survey::SE(survey::svymean(~y, des$survey_design))))
  expect_gt(s$estimates$se_displacement, 0)
  expect_true(s$estimates$ci_displacement_lower < s$estimates$displacement &&
              s$estimates$displacement < s$estimates$ci_displacement_upper)
  expect_true(all(s$n_eff > 0 & s$n_eff <= 120))
  # categorical outcome: proportions sum to one in both domains
  d$adopted <- factor(ifelse(d$y > 10, "yes", "no"))
  des2 <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
  s2 <- form_quality_sensitivity_design(des2, flagged, "adopted", "reviewed")
  expect_equal(sum(s2$estimates$estimate_full), 1)
  expect_equal(sum(s2$estimates$estimate_retained), 1)
  expect_equal(sum(s2$estimates$displacement), 0)
  # replicate design agrees with survey on the full-sample SE
  rep_des <- survey::as.svrepdesign(des$survey_design, type = "JKn")
  s3 <- form_quality_sensitivity_design(rep_des, flagged, "y", "reviewed")
  expect_equal(s3$estimates$se_full,
               as.numeric(survey::SE(survey::svymean(~y, rep_des))))
  expect_equal(s3$estimates$estimate_full, s$estimates$estimate_full)
  # missing outcome is outside both estimates and counted
  d$y[10] <- NA
  des3 <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
  s4 <- form_quality_sensitivity_design(des3, flagged, "y", "reviewed")
  expect_equal(s4$diagnostics$n_outcome_missing, 1L)
  expect_equal(s4$diagnostics$n_full, 119L)
})

test_that("design sensitivity validates its inputs", {
  skip_if_not_installed("survey")
  d <- data.frame(y = 1:20, w = rep(1, 20), stratum = rep(1:2, each = 10),
                  psu = rep(1:10, each = 2))
  des <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
  expect_error(form_quality_sensitivity_design(
    des, c(rep(FALSE, 19), NA), "y", "r"), "without NA")
  expect_error(form_quality_sensitivity_design(
    des, rep(TRUE, 20), "y", "r"), "retaining")
  expect_error(form_quality_sensitivity_design(
    des, rep(FALSE, 20), "zz", "r"), "outcome")
  expect_error(form_quality_sensitivity_design(
    des, rep(FALSE, 20), "y", "  "), "reason")
})
