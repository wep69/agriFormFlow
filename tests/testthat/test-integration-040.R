# Fase 5 (0.4.0 consolidation): pending integrations.
# form_survey_summary() carries DEFF/n_eff per row (additive columns);
# form_report()/form_table() consume form_survey_metadata() via
# form_metadata_block(), with absence declared when not supplied.

test_that("form_survey_summary carries DEFF/n_eff per row, old columns intact", {
  skip_if_not_installed("survey")
  data("weighted_extension", package = "agriFormFlow")
  des <- form_design(weighted_extension, weights = "weight",
                     strata = "stratum", cluster = "psu")
  z <- form_survey_summary(des, c("adoption", "area_ha"))
  expect_true(all(c("variable", "category", "estimate", "se",
                    "conf_low", "conf_high") %in% names(z$summary)))
  expect_true(all(c("deff", "deft", "kish_deff", "n", "n_eff",
                    "design_df") %in% names(z$summary)))
  expect_true(all(is.finite(z$summary$deff)))
  expect_equal(z$summary$n_eff, z$summary$n / z$summary$deff)
  expect_equal(z$summary$deft, sqrt(z$summary$deff))
  # Values agree with the dedicated DEFF function on the same design.
  dt <- form_design_deff(des, c("adoption", "area_ha"))$table
  key <- function(v, c) paste(v, ifelse(is.na(c), "NA", c))
  m <- match(key(z$summary$variable, z$summary$category),
             key(dt$variable, dt$category))
  expect_equal(z$summary$deff, dt$deff[m])
  expect_equal(z$summary$estimate, dt$estimate[m])
  expect_equal(z$summary$se, dt$se[m])
})

test_that("form_survey_summary DEFF columns work for replicate designs", {
  skip_if_not_installed("survey")
  data("weighted_extension", package = "agriFormFlow")
  des <- form_design(weighted_extension, weights = "weight",
                     strata = "stratum", cluster = "psu")
  set.seed(7)
  rep <- form_replicate_design(des, type = "bootstrap", replicates = 50)
  z <- form_survey_summary(rep, "adoption")
  expect_true(all(is.finite(z$summary$deff)))
  expect_true(all(z$summary$n_eff > 0))
})

test_that("form_report renders survey metadata section, absence declared", {
  set.seed(21)
  d <- data.frame(region = factor(sample(c("N", "S", "C"), 50, TRUE)),
                  adopt = factor(sample(c("yes", "no"), 50, TRUE)),
                  soil = factor(sample(c("tested", "not"), 50, TRUE)),
                  area = rlnorm(50))
  f1 <- tempfile(fileext = ".md")
  form_report(d, f1, format = "md", outcome = "adopt", effect_B = 0,
              plots = FALSE)
  txt1 <- paste(readLines(f1, warn = FALSE), collapse = "\n")
  expect_match(txt1, "## Survey metadata", fixed = TRUE)
  expect_match(txt1, "Survey metadata not reported", fixed = TRUE)

  md <- form_survey_metadata(
    target_population = "Family farms in the study region",
    frame = "Extension registry", design_type = "probability",
    mode = "face-to-face", n_invited = 600, n_respondents = 412,
    response_rate = 0.687,
    response_rate_definition = "AAPOR RR2",
    weighting = "Base weights calibrated to census margins",
    deff = 1.38, n_eff = 299)
  f2 <- tempfile(fileext = ".md")
  form_report(d, f2, format = "md", outcome = "adopt", effect_B = 0,
              plots = FALSE, metadata = md)
  txt2 <- paste(readLines(f2, warn = FALSE), collapse = "\n")
  expect_match(txt2, "## Survey metadata", fixed = TRUE)
  expect_match(txt2, "Extension registry", fixed = TRUE)
  expect_match(txt2, "68.7%", fixed = TRUE)
  expect_match(txt2, "Not reported", fixed = TRUE)
  expect_false(grepl("Survey metadata not reported", txt2, fixed = TRUE))

  f3 <- tempfile(fileext = ".md")
  form_report(d, f3, format = "md", outcome = "adopt", effect_B = 0,
              plots = FALSE, language = "pt-BR", metadata = md)
  txt3 <- paste(readLines(f3, encoding = "UTF-8", warn = FALSE),
                collapse = "\n")
  expect_match(txt3, "Metadados da pesquisa", fixed = TRUE)

  expect_error(form_report(d, tempfile(fileext = ".md"), format = "md",
                           plots = FALSE, metadata = list(a = 1)),
               "form_survey_metadata")
})

test_that("form_table consumes survey metadata, absence declared in notes", {
  f <- ca_fit(matrix(c(30, 10, 12, 28), 2), backend = "native")
  t0 <- form_table(f)
  expect_false("survey_metadata" %in% names(t0$raw))
  expect_true(any(grepl("Survey metadata not reported", t0$notes,
                        fixed = TRUE)))

  md <- form_survey_metadata(mode = "web", n_respondents = 412,
                             response_rate = 0.34,
                             response_rate_definition = "AAPOR RR2",
                             deff = 1.38, n_eff = 299)
  t1 <- form_table(f, metadata = md)
  expect_true("survey_metadata" %in% names(t1$raw))
  sm <- t1$raw$survey_metadata
  expect_equal(sm$value[sm$field == "mode"], "web")
  expect_equal(sm$value[sm$field == "response_rate"], "0.34")
  expect_true(is.na(sm$value[sm$field == "frame"]))
  expect_true(any(grepl("Survey metadata declared", t1$notes, fixed = TRUE)))
  expect_true(any(grepl("Response rate", t1$metadata$survey_metadata_block,
                        fixed = TRUE)))
  # Raw tables stay language-independent.
  t2 <- form_table(f, language = "pt-BR", metadata = md)
  expect_identical(t1$raw, t2$raw)
  expect_false(identical(t1$captions, t2$captions))

  # The metadata object itself is a valid input.
  t3 <- form_table(md)
  expect_identical(names(t3$raw), "survey_metadata")

  expect_error(form_table(f, metadata = "web"), "form_survey_metadata")
})
