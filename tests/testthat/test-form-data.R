test_that("form metadata and semantic missingness are preserved", {
  d <- data.frame(a=c("yes","DK","no","NAP"), b=1:4)
  f <- form_data(d)
  expect_s3_class(f,"agri_form_data")
  expect_equal(nrow(f$dictionary),2)
  fm <- form_missing(f,list(a=list(dont_know="DK",not_applicable="NAP")),strategy="metadata")
  expect_equal(sum(is.na(fm$data$a)),2)
  expect_true(any(fm$missing_map=="dont_know",na.rm=TRUE))
  fp <- form_missing(f,list(a=list(dont_know="DK")),strategy="passive")
  expect_true(any(grepl("dont_know",levels(fp$data$a))))
})

test_that("multiselect returns respondent and selection scales", {
  d <- data.frame(src=c("extension;coop","coop","web;extension"))
  z <- form_multiselect(d,"src")
  expect_equal(z$n_respondents,3)
  expect_equal(z$n_selections,5)
  expect_equal(unname(diag(z$jaccard)),rep(1,ncol(z$jaccard)))
})

test_that("form plan routes categorical and mixed structures", {
  d <- data.frame(a=factor(rep(c("x","y"),10)),b=factor(rep(c("m","n"),10)),c=factor(rep(c("u","v"),each=10)),z=rnorm(20))
  p1 <- form_plan(d,variables=c("a","b","c"))
  expect_true(any(grepl("MCA",p1$recommendations$method)))
  p2 <- form_plan(d)
  expect_true(any(grepl("FAMD",p2$recommendations$method)))
})
