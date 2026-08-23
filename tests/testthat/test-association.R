test_that("association table cell quantities are coherent", {
  tab <- matrix(c(30,10,12,28),2,dimnames=list(c("tested","not"),c("adopt","no")))
  d <- as.data.frame.table(tab,responseName="Freq")
  rows <- d[rep(seq_len(nrow(d)),d$Freq),c("Var1","Var2")]
  z <- assoc_table(rows,"Var1","Var2")
  expect_equal(sum(z$table),sum(tab))
  expect_equal(unname(rowSums(z$row_percent)),rep(1,nrow(z$table)),tolerance=1e-12)
  expect_equal(unname(colSums(z$col_percent)),rep(1,ncol(z$table)),tolerance=1e-12)
  expect_equal(sum(z$expected),sum(z$table),tolerance=1e-12)
})

test_that("automatic association routing uses sparse diagnostics", {
  d <- data.frame(a=factor(c(rep("x",9),"y")),b=factor(c(rep("m",8),"n","n")))
  z <- assoc_test(d,"a","b")
  expect_true(z$method %in% c("fisher","montecarlo"))
})

test_that("effect size interval is reproducible", {
  tab <- matrix(c(30,10,12,28),2)
  a <- assoc_effect(tab,B=99,seed=44)
  b <- assoc_effect(tab,B=99,seed=44)
  expect_equal(a$cramers_v,b$cramers_v)
  expect_equal(a$cramers_v_confint,b$cramers_v_confint)
  expect_true(all(is.finite(a$cramers_v_confint)))
})

test_that("post-hoc residual table includes multiplicity adjustment", {
  z <- assoc_table(data.frame(a=rep(c("x","y"),each=20),b=c(rep("m",18),rep("n",2),rep("m",3),rep("n",17))),"a","b")
  r <- assoc_residuals(z,p_adjust="holm")
  expect_true(all(c("residual","p_value","p_adjusted","contribution_chisq")%in%names(r)))
  expect_true(all(r$p_adjusted>=r$p_value-1e-12))
})
