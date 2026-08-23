test_that("MCA indicator values agree with direct ca backend", {
  skip_if_not_installed("ca")
  set.seed(10); d<-data.frame(a=factor(sample(letters[1:3],100,TRUE)),b=factor(sample(c("m","n"),100,TRUE)),c=factor(sample(c("u","v","w"),100,TRUE)))
  z <- mca_fit(d,method="indicator",nd=2)
  direct <- ca::mjca(d,lambda="indicator",nd=2,ps=":",reti=TRUE)
  expect_equal(z$eigen,direct$sv^2,tolerance=1e-12)
  expect_equal(z$percent,100*z$eigen/direct$inertia.t,tolerance=1e-12)
})

test_that("adjusted MCA uses method-specific total inertia", {
  skip_if_not_installed("ca")
  set.seed(11); d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),b=factor(sample(c("m","n"),120,TRUE)),c=factor(sample(c("u","v","w"),120,TRUE)),d=factor(sample(c("p","q"),120,TRUE)))
  z <- mca_fit(d,method="adjusted",nd=2)
  expect_equal(z$percent,100*z$eigen/z$total_inertia,tolerance=1e-12)
  expect_true(all(is.finite(z$categories$contrib)))
})

test_that("specific MCA adapter agrees with GDAtools coordinates", {
  skip_if_not_installed("GDAtools")
  set.seed(12); d<-data.frame(a=factor(sample(c("x","y","DK"),100,TRUE)),b=factor(sample(c("m","n"),100,TRUE)),c=factor(sample(c("u","v"),100,TRUE)))
  z <- mca_fit(d,method="specific",passive="a:DK",nd=2)
  direct <- GDAtools::speMCA(d,excl="a.DK",ncp=2)
  expect_equal(abs(z$categories$coord),abs(direct$var$coord),tolerance=1e-10)
})

test_that("MCA permutation and bootstrap return bounded results", {
  skip_if_not_installed("ca")
  set.seed(13); d<-data.frame(a=factor(sample(letters[1:3],80,TRUE)),b=factor(sample(c("m","n"),80,TRUE)),c=factor(sample(c("u","v","w"),80,TRUE)))
  p <- mca_permute(d,method="indicator",B=9,seed=2)
  expect_true(all(p$p_axis>=0&p$p_axis<=1))
  b <- mca_stability(d,method="indicator",B=9,seed=2)
  expect_true(b$successful>0)
})
