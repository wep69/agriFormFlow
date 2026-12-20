# Phase 3 (0.4.0): nonresponse audit, R-indicator, AAPOR metadata.
# Simulated frames with known propensities; no external data.

nr_frame <- function(seed = 11, n = 1200, tenant_effect = -1.4) {
  set.seed(seed)
  fr <- data.frame(
    region = factor(sample(c("North", "South"), n, TRUE)),
    tenure = factor(sample(c("owner", "tenant"), n, TRUE, c(0.7, 0.3))),
    size_ha = round(rlnorm(n, 3, 0.7), 1))
  fr$responded <- rbinom(n, 1, plogis(
    0.6 + tenant_effect * (fr$tenure == "tenant") + 0.01 * fr$size_ha))
  fr
}

test_that("audit fits propensity model and reports predictive power", {
  fr <- nr_frame()
  aud <- form_nonresponse_audit(fr, "responded",
                                c("region", "tenure", "size_ha"))
  expect_s3_class(aud, "agri_nonresponse_audit")
  expect_equal(aud$n$n_used, nrow(fr))
  expect_equal(aud$n$n_respondents, sum(fr$responded))
  expect_true(all(aud$propensities$propensity >= 0 &
                  aud$propensities$propensity <= 1))
  expect_gt(aud$summary$auc, 0.6)
  expect_true(is.finite(aud$summary$mcfadden_r2))
  expect_true(all(c("estimand", "assumptions", "limitations",
                    "diagnostics", "n", "n_eff", "call") %in% names(aud)))
  expect_output(print(aud), "Nonresponse audit")
})

test_that("missing auxiliaries/responded are counted, never imputed", {
  fr <- nr_frame()
  fr$size_ha[1:7] <- NA
  fr$responded[8:10] <- NA
  aud <- form_nonresponse_audit(fr, "responded", c("tenure", "size_ha"))
  expect_equal(aud$diagnostics$n_excluded_missing_auxiliaries, 7L)
  expect_equal(aud$diagnostics$n_excluded_missing_responded, 3L)
  expect_equal(aud$n$n_used, nrow(fr) - 10L)
})

test_that("audit input validation is explicit", {
  fr <- nr_frame()
  expect_error(form_nonresponse_audit(fr, "responded", "nope"), "not in")
  expect_error(form_nonresponse_audit(fr, "region", "tenure"), "0/1")
  fr$const <- 1
  expect_error(form_nonresponse_audit(fr, "responded", "const"),
               "fewer than two")
  expect_error(form_nonresponse_audit(fr, "responded", "tenure",
                                      weights = rep(-1, nrow(fr))),
               "positive")
  expect_error(form_r_indicator(list()), "form_nonresponse_audit")
})

test_that("weighted audit uses survey when available and declares engine", {
  skip_if_not_installed("survey")
  fr <- nr_frame(); fr$w <- ifelse(fr$region == "South", 1.4, 0.8)
  aud <- form_nonresponse_audit(fr, "responded", c("region", "tenure"),
                                weights = "w")
  expect_match(aud$summary$engine, "svyglm")
  expect_lt(aud$n_eff, aud$n$n_used)
  ri <- form_r_indicator(aud)
  expect_true(is.finite(ri$summary$r_indicator))
})

test_that("R = 1 - 2 SD(propensities) with declared population SD", {
  fr <- nr_frame()
  aud <- form_nonresponse_audit(fr, "responded", c("region", "tenure"))
  ri <- form_r_indicator(aud, outcome_sd = 2)
  rho <- aud$propensities$propensity
  sdp <- sqrt(mean((rho - mean(rho))^2))
  expect_equal(ri$summary$sd_propensity, sdp)
  expect_equal(ri$summary$r_indicator, 1 - 2 * sdp)
  expect_equal(ri$summary$cv, sdp / mean(rho))
  expect_equal(ri$summary$bias_bound_outcome, ri$summary$cv * 2)
  expect_equal(ri$summary$bias_bound_proportion_max, ri$summary$cv / 2)
  expect_match(ri$limitations[1], "does not guarantee")
  expect_output(print(ri), "does not guarantee")
})

test_that("partials localise the planted under-represented group", {
  fr <- nr_frame(tenant_effect = -1.6)
  aud <- form_nonresponse_audit(fr, "responded",
                                c("region", "tenure", "size_ha"))
  ri <- form_r_indicator(aud, partial = "both")
  pu <- ri$partial_unconditional
  expect_equal(pu$variable[which.max(pu$partial_unconditional)], "tenure")
  cats <- ri$partial_unconditional_categories
  worst <- cats[which.min(cats$partial_category), ]
  expect_equal(worst$variable, "tenure")
  expect_equal(worst$category, "tenant")
  expect_equal(worst$direction, "under-represented")
  pc <- ri$partial_conditional
  expect_equal(pc$variable[which.max(pc$partial_conditional)], "tenure")
  expect_true(all(pc$partial_conditional >= 0))
  # Numeric auxiliary gets quartile-bin localisation rows.
  expect_true(any(cats$variable == "size_ha" &
                  cats$category_basis == "quartile bins"))
})

test_that("R orders scenarios by propensity spread", {
  r_of <- function(effect) {
    fr <- nr_frame(seed = 5, tenant_effect = effect)
    form_r_indicator(form_nonresponse_audit(
      fr, "responded", c("region", "tenure")))$summary$r_indicator
  }
  expect_gt(r_of(0), r_of(-0.8))
  expect_gt(r_of(-0.8), r_of(-2.0))
})

test_that("weighting diagnostic compares base vs adjusted side by side", {
  fr <- nr_frame()
  aud <- form_nonresponse_audit(fr, "responded", c("region", "tenure"))
  ix <- aud$propensities$responded == 1
  adj <- 1 / aud$propensities$propensity[ix]
  y <- as.numeric(aud$data$tenure[ix] == "tenant")
  ri <- form_r_indicator(aud, adjusted_weights = adj, outcome = y)
  expect_equal(ri$weighting$stage, c("base", "adjusted"))
  expect_true(all(ri$weighting$kish_deff >= 1))
  # Inverse-propensity weighting moves tenant share up towards frame share.
  expect_gt(ri$weighting$outcome_mean[2], ri$weighting$outcome_mean[1])
  expect_error(form_r_indicator(aud, adjusted_weights = 1), "respondents")
})

test_that("margins-only plug-in R matches hand calculation", {
  mg <- data.frame(variable = "region", category = c("North", "South"),
                   pop_share = c(0.5, 0.5), resp_share = c(0.38, 0.62))
  aud <- form_nonresponse_audit(margins = mg, response_rate = 0.62)
  expect_equal(aud$propensities$propensity, c(0.62 * 0.76, 0.62 * 1.24))
  ri <- form_r_indicator(aud, partial = "unconditional")
  rho <- c(0.4712, 0.7688)
  expect_equal(ri$summary$r_indicator, 1 - 2 * sqrt(mean((rho - 0.62)^2)))
  cats <- ri$partial_unconditional_categories
  expect_equal(cats$category[cats$direction == "under-represented"], "North")
  expect_warning(form_r_indicator(aud, partial = "conditional"),
                 "unavailable")
  expect_error(form_nonresponse_audit(
    margins = transform(mg, pop_share = c(0.5, 0.6)), response_rate = 0.6),
    "sum to 1")
  expect_error(form_nonresponse_audit(margins = mg), "response_rate")
})

test_that("metadata declares absences and never guesses the rate", {
  md <- form_survey_metadata(mode = "web", n_invited = 1000,
                             n_respondents = 400)
  expect_s3_class(md, "agri_survey_metadata")
  expect_true(is.na(md$fields$response_rate))
  expect_true(all(c("target_population", "frame", "response_rate",
                    "response_rate_definition") %in% md$missing_fields))
  expect_lt(md$completeness, 1)
  block <- form_metadata_block(md)
  expect_true(any(grepl("Not reported", block)))
  expect_true(any(grepl("\\| Mode \\| web \\|", block)))
  expect_identical(format(md), block)
  expect_output(print(md), "completeness")
})

test_that("metadata block snapshot: complete disclosure, pt-BR", {
  md <- form_survey_metadata(
    target_population = "Family farms", frame = "Registry 2026",
    design_type = "probability", mode = "face-to-face",
    field_start = "2026-03-02", field_end = "2026-04-17",
    n_invited = 1200, n_respondents = 864, response_rate = 0.72,
    response_rate_definition = "AAPOR RR3",
    weighting = "Raking", margin_source = "Registry totals",
    ai_use = "None", coders = "Two coders",
    n_by_subgroup = c(North = 402, South = 462), deff = 1.38, n_eff = 626)
  expect_length(md$missing_fields, 0)
  expect_equal(md$completeness, 1)
  expect_length(md$diagnostics$consistency_flags, 0)
  block <- form_metadata_block(md)
  expect_true(any(grepl("72.0%", block, fixed = TRUE)))
  expect_true(any(grepl("North: 402; South: 462", block, fixed = TRUE)))
  pt <- form_metadata_block(md, language = "pt-BR", heading_level = 0)
  expect_false(any(grepl("^#", pt)))
  expect_true(any(grepl("Taxa de resposta", pt)))
})

test_that("metadata consistency flags and validation", {
  md <- form_survey_metadata(n_invited = 1000, n_respondents = 400,
                             response_rate = 0.9)
  expect_true(any(grepl("differs", md$diagnostics$consistency_flags)))
  expect_true(any(grepl("without its definition",
                        md$diagnostics$consistency_flags)))
  md2 <- form_survey_metadata(design_type = "nonprobability",
                              response_rate = 0.3,
                              response_rate_definition = "completes/invites")
  expect_true(any(grepl("nonprobability",
                        md2$diagnostics$consistency_flags)))
  expect_error(form_survey_metadata(response_rate = 72), "proportion")
  expect_error(form_survey_metadata(field_start = "2026-04-01",
                                    field_end = "2026-03-01"), "before")
  expect_error(form_survey_metadata(n_respondents = -1), "nonnegative")
  expect_error(form_metadata_block(list()), "form_survey_metadata")
  # Pipes in declared text are escaped in the Markdown table.
  md3 <- form_survey_metadata(mode = "web | phone")
  expect_true(any(grepl("web \\\\| phone", form_metadata_block(md3))))
})
