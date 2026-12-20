rel_example <- function(n=120L) {
  set.seed(62); f <- rnorm(n)
  as.data.frame(setNames(lapply(1:4,function(i) f+rnorm(n,sd=.7)),letters[1:4]))
}
test_that("observed alpha agrees with covariance and psych", {
  d <- rel_example(); f <- form_reliability(d,names(d)); S <- cov(d)
  expect_equal(unname(f$estimates[1]),4/3*(1-sum(diag(S))/sum(S)))
  expect_equal(f$item_stats$item_total_corrected[1],cor(d$a,rowSums(d[-1])))
  expect_equal(f$item_stats$alpha_drop[1],3/2*(1-sum(diag(S[-1,-1]))/sum(S[-1,-1])))
  skip_if_not_installed("psych")
  p <- psych::alpha(d,check.keys=FALSE)
  expect_equal(unname(f$estimates[1]),unname(p$total$raw_alpha),tolerance=1e-8)
})
test_that("explicit levels and reverse keys are required and preserved", {
  d <- data.frame(a=ordered(c(1,2,3,1,2,3)),b=ordered(c(3,2,1,3,2,1)))
  f <- form_reliability(d,names(d),reverse="b")
  expect_equal(unname(f$estimates[1]),1)
  expect_true(f$item_stats$reverse_key[2]); expect_equal(f$categories$label[4:6],c("3","2","1"))
  expect_error(form_reliability(transform(d,a=as.character(a)),names(d)),"Explicit ordered")
  expect_error(form_reliability(d,names(d),reverse="absent"),"Invalid")
})
test_that("complete case denominators and protected absences are respected", {
  d <- rel_example(); d$a[1] <- NA_real_; x <- form_data(d)
  x$missing_map <- matrix(NA_character_,nrow(d),ncol(d),dimnames=list(rownames(d),names(d)))
  x$missing_map[2,"b"] <- "not_applicable"
  f <- form_reliability(x,names(d)); expect_equal(f$metadata$n_complete,nrow(d)-2)
  expect_equal(f$item_stats$missing[1:2],c(1,1))
  expect_false(is.na(x$data$b[2]))
  x$design <- list(dummy=TRUE); expect_error(form_reliability(x,names(d)),"survey design")
})
test_that("bootstrap is reproducible and seeded calls restore the RNG", {
  d <- rel_example(); set.seed(17); old <- .Random.seed
  x <- form_reliability(d,names(d),B=29,seed=8); expect_identical(.Random.seed,old)
  y <- form_reliability(d,names(d),B=29,seed=8)
  expect_equal(x$draws,y$draws); expect_equal(nrow(x$replicate_log),29)
  expect_true(all(x$coefficients$adequate)); expect_true(all(x$coefficients$conf_high>=x$coefficients$conf_low))
})
test_that("constant items and invalid arguments are rejected", {
  d <- rel_example(); expect_error(form_reliability(transform(d,a=1),names(d)),"Constant")
  expect_error(form_reliability(d,c("a","a")),"Invalid columns")
  expect_error(form_reliability(d,names(d),B=1),"B must")
  expect_error(form_reliability(d,names(d),min_success=0),"positive")
})
test_that("ordinal matrices retain declared category counts and agree with psych", {
  skip_if_not_installed("psych")
  d <- as.data.frame(lapply(rel_example(400),function(x) cut(x,c(-Inf,-.5,.5,Inf),ordered_result=TRUE)))
  f <- form_reliability(d,names(d),correlation="polychoric")
  z <- as.data.frame(lapply(d,as.numeric)); p <- psych::polychoric(z,smooth=FALSE,global=TRUE,correct=.5)$rho
  expect_equal(unname(f$raw_correlation),unname(p),tolerance=1e-8)
  expect_equal(unname(f$estimates["alpha_latent"]),4/3*(1-4/sum(p)),tolerance=1e-8)
  expect_equal(nrow(f$sparse_pairs),6); expect_equal(nrow(f$categories),12)
})
test_that("tetrachoric and absent categories have explicit contracts", {
  skip_if_not_installed("psych")
  d <- as.data.frame(lapply(rel_example(400),function(x) ordered(as.integer(x>0),levels=0:1)))
  f <- form_reliability(d,names(d),correlation="tetrachoric")
  expect_equal(dim(f$correlation),c(4,4))
  expect_error(form_reliability(d,names(d),levels=list(a=0:2),correlation="tetrachoric"),"Declared category absent")
})
test_that("one factor omega uses standardized loadings and uniqueness", {
  skip_if_not_installed("psych")
  d <- rel_example(400); f <- form_reliability(d,names(d),omega=TRUE)
  l <- f$loadings$loading; u <- f$loadings$uniqueness
  expect_equal(unname(f$estimates["omega_standardized"]),sum(l)^2/(sum(l)^2+sum(u)))
  expect_error(form_reliability(d,c("a","b"),omega=TRUE),"requires")
  d$b <- d$a; expect_error(form_reliability(d,names(d),omega=TRUE),"positive definite")
})
test_that("composite reliability is delegated to semTools", {
  skip_if_not_installed("lavaan"); skip_if_not_installed("semTools")
  d <- rel_example(500); fit <- lavaan::cfa("F =~ a+b+c+d",data=d)
  f <- form_composite_reliability(fit)
  # semTools >= 0.5.10 returns a named list of scalars; older versions a named
  # vector. Extract per construct so the delegation check is version-agnostic.
  direct <- semTools::compRelSEM(fit,tau.eq=FALSE,ord.scale=TRUE)
  expect_equal(f$coefficients$construct,names(direct))
  expect_equal(f$coefficients$estimate,unname(vapply(direct,function(z) as.numeric(z)[1],numeric(1))))
})
test_that("bilingual tables and plots preserve estimates", {
  d <- rel_example(); f <- form_reliability(d,names(d)); tab <- form_table(f,language="pt-BR")
  expect_equal(tab$raw$reliability,f$coefficients)
  expect_true(any(grepl("validade",interpret(f,language="pt-BR"))))
  skip_if_not_installed("ggplot2")
  p <- form_plot_reliability(f); expect_s3_class(p,"ggplot"); expect_equal(attr(p,"form_plot_data"),f$coefficients)
})
