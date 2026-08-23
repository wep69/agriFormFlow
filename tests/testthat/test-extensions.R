test_that("Likert summaries preserve ordered categories", {
  d<-data.frame(q1=ordered(c("low","mid","high","mid"),levels=c("low","mid","high")),q2=ordered(c("mid","mid","high","low"),levels=c("low","mid","high")))
  z<-form_likert(d,c("q1","q2"))
  expect_equal(nrow(z$summary),2)
  expect_true(all(z$summary$median_category%in%c("low","mid","high")))
})

test_that("log-linear model is fitted to multiway table", {
  skip_if_not_installed("MASS")
  set.seed(6);d<-data.frame(region=factor(sample(c("N","S"),100,TRUE)),adopt=factor(sample(c("yes","no"),100,TRUE)),ext=factor(sample(c("yes","no"),100,TRUE)))
  z<-assoc_loglinear(d,~region*adopt+ext*adopt)
  expect_s3_class(z,"agri_loglinear")
  expect_true(is.finite(z$deviance))
})

test_that("connector capability table is explicit", {
  z<-form_capabilities()
  expect_true(all(c("feature","backend","available")%in%names(z)))
  expect_true(any(z$backend=="googlesheets4"))
})
