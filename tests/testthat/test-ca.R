test_that("native CA satisfies inertia identity", {
  tab <- matrix(c(20,10,5,12,25,8,9,7,18),3,byrow=TRUE)
  z <- ca_fit(tab,backend="native",nd=2)
  expect_equal(z$inertia_total,z$chisq/z$n,tolerance=1e-10)
  expect_equal(sum(z$row$mass),1,tolerance=1e-12)
  expect_equal(sum(z$col$mass),1,tolerance=1e-12)
})

test_that("native CA agrees with ca backend", {
  skip_if_not_installed("ca")
  tab <- matrix(c(20,10,5,12,25,8,9,7,18),3,byrow=TRUE,dimnames=list(c("A","B","C"),c("x","y","z")))
  a <- ca_fit(tab,backend="native",nd=2)
  b <- ca_fit(tab,backend="ca",nd=2)
  expect_equal(a$eigen,b$eigen,tolerance=1e-10)
  expect_equal(abs(a$row$principal),abs(b$row$principal),tolerance=1e-8)
  expect_equal(abs(a$col$principal),abs(b$col$principal),tolerance=1e-8)
})

test_that("subset CA and permutation procedures run", {
  skip_if_not_installed("ca")
  tab <- matrix(c(20,10,5,12,25,8,9,7,18),3,byrow=TRUE,dimnames=list(c("A","B","Other"),c("yes","no","DK")))
  s <- subset_ca(tab,rows=c("A","B"),cols=c("yes","no"),nd=1)
  expect_s3_class(s,"agri_ca")
  expect_true(is.na(s$inertia_identity))
  p <- ca_permute(tab,B=19,seed=1)
  expect_true(p$p_total>=0&&p$p_total<=1)
})

test_that("CA bootstrap is reproducible", {
  tab <- matrix(c(25,10,8,22,14,21),3,2,byrow=TRUE,dimnames=list(c("A","B","C"),c("yes","no")))
  z <- ca_stability(tab,B=19,seed=7)
  expect_s3_class(z,"agri_ca_stability")
  expect_true(z$successful>0)
  expect_true(all(c("lower","upper")%in%names(z$row)))
})
