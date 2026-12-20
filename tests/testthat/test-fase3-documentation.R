test_that("documented dataset sizes match the shipped data", {
  expected <- c(farmer_adoption = 240L, soil_practices = 220L,
                mixed_farm_survey = 200L, weighted_extension = 360L,
                missing_questionnaire = 180L)
  for (nm in names(expected)) {
    env <- new.env()
    utils::data(list = nm, package = "agriFormFlow", envir = env)
    expect_equal(nrow(get(nm, envir = env)), expected[[nm]],
                 info = nm)
  }
})

test_that("CITATION is dynamic and reads the version from meta", {
  f <- system.file("CITATION", package = "agriFormFlow")
  skip_if(!nzchar(f), "CITATION not installed")
  meta <- list(Version = "9.9.9", Date = "2030-01-01",
               Title = "Test Title")
  cit <- utils::readCitationFile(f, meta = meta)
  expect_true(any(grepl("9.9.9", format(cit), fixed = TRUE)))
  expect_true(any(grepl("2030", format(cit), fixed = TRUE)))
})

test_that("GDAtools MCA bootstrap adapter accepts X1/X2 draws", {
  skip_if_not_installed("GDAtools")
  utils::data("farmer_adoption", package = "agriFormFlow",
              envir = environment())
  vars <- c("region", "farm_size", "extension", "adoption",
            "soil_test", "irrigation")
  fit <- mca_fit(farmer_adoption, active = vars, method = "specific",
                 nd = 2)
  out <- mca_stability(fit, B = 4, seed = 81, backend = "GDAtools")
  expect_true(all(c("varcat", "K", "x", "y") %in% names(out$draws)))
  expect_equal(out$successful + out$failed, 4L)
})
