test_that("semantic reasons accumulate and types survive metadata recoding", {
  d <- data.frame(a=ordered(c("low","DK","high"),levels=c("low","high","DK")),b=c(1,-99,2))
  x <- form_missing(d,list(a=list(dont_know="DK")))
  y <- form_missing(x,list(b=list(refused=-99)))
  expect_identical(y$missing_map[2,"a"],"dont_know")
  expect_identical(y$missing_map[2,"b"],"refused")
  expect_true(is.ordered(y$data$a)); expect_identical(levels(y$data$a),c("low","high"))
  expect_type(y$data$b,"double")
})

test_that("structural masks are explicit, aligned and cannot overwrite answers", {
  d <- data.frame(a=c("no","yes","yes"),b=c(NA,"drip",NA))
  x <- form_missing(d,structural=list(b=c(TRUE,FALSE,FALSE)))
  expect_identical(x$missing_map[1,"b"],"structural_skip")
  expect_true(is.na(x$missing_map[3,"b"]))
  expect_error(form_missing(d,structural=list(b=c(FALSE,TRUE,FALSE))),"conflicts")
  expect_error(form_missing(d,structural=list(b=c(TRUE,NA,FALSE))),"aligned")
  expect_error(form_missing(d,structural=list(bb=rep(TRUE,3))),"unknown")
  expect_error(form_missing(d,list(a=list(refused="no",skip="no"))),"Overlapping")
})

test_that("legacy missing strategy does not remove protection", {
  x <- form_missing(data.frame(a=c("NAP","DK","yes"),b=c("x","y","x")),
    list(a=list(not_applicable="NAP",dont_know="DK")),strategy="missing")
  expect_identical(unname(x$missing_map[1:2,"a"]),c("not_applicable","semantic_missing"))
  expect_error(form_impute_mca(x,ncp=0),"protected")
})

test_that("dictionary extensions and passive protection survive transformations", {
  d <- data.frame(a=c("x","DK","y","x"),b=c("m","n","m","n"))
  dict <- form_dictionary(d,questions=c(a="Question A"));dict$custom <- c("aa","bb")
  x <- form_missing(form_data(d,dict),list(a=list(dont_know="DK")),strategy="passive")
  y <- form_prepare(x,factors="b")
  expect_identical(y$dictionary$custom,dict$custom)
  expect_identical(y$dictionary$question,dict$question)
  expect_identical(y$missing_map,x$missing_map)
  expect_error(form_prepare(x,recode=list(a=c("[dont_know]"="x"))),"protected")
  expect_error(form_sparse_categories(x,action="collapse",mapping=list(a=c(x="[dont_know]"))),"passive")
  z <- form_sparse_categories(x,action="collapse",mapping=list(b=c(n="m")))$data
  expect_identical(z$dictionary$custom,dict$custom)
})

test_that("audit separates unlabelled NA from protected cells and detects stale rows", {
  d <- data.frame(a=c(NA,"yes",NA),b=c("m","n","n"),row.names=c("r1","r2","r3"))
  x <- form_missing(d,structural=list(a=c(TRUE,FALSE,FALSE)))
  a <- form_audit(x)
  expect_equal(unname(a$variables$protected_n),c(1,0));expect_equal(unname(a$variables$unlabelled_na_n),c(1,0))
  expect_equal(sum(a$semantic_missing$Freq),1)
  x$data <- x$data[3:1,]
  expect_error(form_audit(x),"not aligned")
})

test_that("imputation guards execute even without optional engine", {
  d <- data.frame(a=c("yes","no",NA,"no"),b=c("x","y","x","y"),c=c("m","n","n","m"))
  x <- form_missing(d,structural=list(a=is.na(d$a)))
  expect_error(form_impute_mca(x,ncp=1),"protected")
  expect_error(form_impute_mca(form_data(d,design=list(weights="w")),ncp=1),"survey design")
  expect_error(form_impute_mca(d,variables=c("a","absent"),ncp=1),"unknown")
  expect_error(form_impute_mca(d,ncp=99),"maximum MCA rank")
  expect_error(form_impute_mca(rbind(d,c(NA,NA,NA)),ncp=1),"entirely missing")
  expect_identical(form_impute_mca(x,variables=c("b","c"),ncp=0),x)
})

test_that("single MCA reconstruction preserves observations and records targets", {
  skip_if_not_installed("missMDA")
  d <- data.frame(a=ordered(rep(c("low","high"),12),levels=c("low","high")),
                  b=rep(c("m","n","m"),8),c=rep(c(TRUE,FALSE),12),skip=rep(NA_character_,24))
  d$a[3] <- NA; d$b[4] <- NA; d$c[5] <- NA
  x <- form_missing(d,structural=list(skip=rep(TRUE,24)))
  fit <- form_impute_mca(x,variables=c("a","b","c"),ncp=0)
  expect_true(all(stats::complete.cases(fit$data[c("a","b","c")])))
  expect_true(all(is.na(fit$data$skip)))
  for (v in c("a","b","c")) expect_identical(fit$data[[v]][!is.na(d[[v]])],d[[v]][!is.na(d[[v]])])
  expect_identical(fit$missing_map,x$missing_map)
  expect_equal(fit$provenance$imputation$n_imputed,3)
  expect_equal(nrow(fit$provenance$imputation$cells),3)
})

test_that("multiple responses distinguish unknown and explicit none", {
  d <- data.frame(src=c("a;b",NA,"","a","DK"))
  x <- form_missing(d,list(src=list(dont_know="DK")),strategy="passive")
  z <- form_multiselect(x,"src")
  expect_true(all(is.na(z$matrix[c(2,5),])))
  expect_true(all(z$matrix[3,]==0))
  expect_equal(z$n_answered,3);expect_equal(unname(z$n_observed),c(3,3))
  expect_equal(z$jaccard["a","b"],.5);expect_equal(z$pair_n["a","b"],3)
  b <- form_multiselect(data.frame(a=c(1,NA,0),b=c(1,1,0)),columns=c("a","b"))
  expect_equal(b$cooccurrence["a","b"],1);expect_equal(b$pair_n["a","b"],2)
  expect_error(form_multiselect(data.frame(a=c(1,2)),columns="a"),"0/1")
})

test_that("materialized design cannot become stale after recoding", {
  skip_if_not_installed("survey")
  d <- data.frame(a=c("DK","yes","no"),w=c(1,2,1))
  x <- form_data(d,design=form_design(d,weights="w"))
  expect_error(form_missing(x,list(a=list(dont_know="DK"))),"rebuild the design")
})
