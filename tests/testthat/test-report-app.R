test_that("integrated analysis and deterministic interpretation run", {
  data("farmer_adoption",package="agriFormFlow")
  a <- form_analysis(farmer_adoption,outcome="adoption",mca_method="indicator",effect_B=9)
  expect_s3_class(a,"agri_form_analysis")
  txt <- interpret(a)
  expect_true(length(txt)>2)
  expect_false(any(grepl("causation established",txt,ignore.case=TRUE)))
})

test_that("Markdown report is created", {
  data("farmer_adoption",package="agriFormFlow")
  f <- tempfile(fileext=".md")
  z <- form_report(farmer_adoption,f,format="md",outcome="adoption",mca_method="indicator",effect_B=0,plots=FALSE)
  expect_true(file.exists(f))
  txt <- readLines(f,warn=FALSE)
  expect_true(any(grepl("Data audit",txt,fixed=TRUE)))
  expect_true(any(grepl("Reproducibility",txt,fixed=TRUE)))
})

test_that("Shiny app object can be constructed without launching", {
  skip_if_not_installed("shiny")
  app <- run_form_app(data.frame(a=factor(c("x","y")),b=factor(c("m","n"))),launch=FALSE)
  expect_s3_class(app,"shiny.appobj")
})
