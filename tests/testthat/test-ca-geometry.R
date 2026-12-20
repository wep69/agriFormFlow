# Regression cases for the CA geometric contract. Optional engines are explicit.
test_that("fractional tables preserve profiles and geometry under scaling", {
  tab <- matrix(c(24, 3, 7, 4, 19, 5, 6, 8, 25), 3, byrow=TRUE)
  a <- ca_fit(tab, nd=2, backend="native")
  b <- ca_fit(tab/1000, nd=2, backend="native")
  expect_equal(unname(rowSums(b$row_profiles)), rep(1,3), tolerance=1e-12)
  expect_equal(unname(colSums(b$col_profiles)), rep(1,3), tolerance=1e-12)
  expect_equal(a$eigen,b$eigen,tolerance=1e-12)
  expect_equal(a$row$mass,b$row$mass,tolerance=1e-12)
  expect_equal(b$inertia_total,b$chisq/b$n,tolerance=1e-12)
  expect_identical(b$frequency_type,"fractional")
  expect_error(ca_permute(b,B=9),"integer frequencies")
  expect_error(ca_stability(b,B=9),"integer frequencies")
})

test_that("rank and retained axes are distinct; null axes are not invented", {
  tab <- outer(c(2,4,8),c(3,5,7))
  z <- ca_fit(tab,backend="native",nd=5)
  expect_equal(z$rank,0)
  expect_equal(z$nd_retained,0)
  expect_equal(z$eigen,c(0,0))
  expect_true(all(is.na(z$percent)))
  expect_equal(dim(z$row$principal),c(3,0))
  expect_equal(ncol(ca_diagnostics(z)$row_contrib),0)
  expect_match(paste(interpret(z),collapse=" "),"No nontrivial")
  expect_error(plot(z),"No nontrivial")
  tab <- matrix(c(20,10,5,12,25,8,9,7,18),3,byrow=TRUE)
  z <- ca_fit(tab,backend="native",nd=1)
  expect_equal(length(z$eigen),2)
  expect_equal(nrow(ca_diagnostics(z)$eigen),2)
  expect_equal(ncol(ca_diagnostics(z)$row_contrib),1)
  expect_warning(ca_diagnostics(z,axes=1:2),"Unavailable CA axes")
  expect_error(ca_diagnostics(z,axes=0),"positive integer")
})

test_that("empty margins are recorded and invalid tables rejected", {
  tab <- matrix(c(20,0,5,0,0,0,10,0,25),3,byrow=TRUE,
                dimnames=list(c("A","unused","C"),c("X","empty","Z")))
  expect_warning(z <- ca_fit(tab,backend="native"),"Zero active margins")
  expect_identical(z$excluded$rows,"unused")
  expect_identical(z$excluded$cols,"empty")
  expect_equal(z$table,tab)
  expect_equal(dim(z$reference_table),c(2,2))
  expect_equal(z$n,sum(tab))
  expect_error(ca_fit(matrix(c(1,2,NA,3),2)),"finite nonnegative")
  expect_error(ca_fit(matrix(c(1,2,Inf,3),2)),"finite nonnegative")
  expect_error(ca_fit(matrix(c(1,2,-1,3),2)),"finite nonnegative")
  expect_error(ca_fit(matrix(c("1","2","3","4"),2)),"numeric table")
  expect_error(ca_fit(matrix(c(1,2,0,0),2)),"positive active")
  expect_error(ca_fit(tab,nd=1.5),"positive integer")
  expect_error(ca_fit(tab,suprow=c(1,1)),"duplicate indices")
})

test_that("weighted SVD invariants and full-distance cos2 hold", {
  tab <- matrix(c(24,3,7,4,19,5,6,8,25),3,byrow=TRUE)
  z <- ca_fit(tab,backend="native",nd=2)
  P <- tab/sum(tab); r <- rowSums(P); c <- colSums(P)
  S <- (P-outer(r,c))/sqrt(outer(r,c))
  U <- sweep(z$row$standard,1,sqrt(r),"*")
  V <- sweep(z$col$standard,1,sqrt(c),"*")
  expect_equal(unname(U%*%diag(sqrt(z$eigen))%*%t(V)),S,tolerance=1e-10)
  expect_equal(unname(crossprod(U)),diag(2),tolerance=1e-10)
  expect_equal(unname(colSums(z$row$contrib)),c(1,1),tolerance=1e-10)
  expect_equal(unname(rowSums(z$row$cos2)),rep(1,3),tolerance=1e-10)
  expect_equal(unname(sum(z$row$mass*z$row$distance2)),z$inertia_total,tolerance=1e-10)
  a <- ca_fit(tab,backend="native",nd=1)
  expect_equal(a$row$cos2,z$row$cos2[,1,drop=FALSE],tolerance=1e-10)
  centered <- matrix(c(2,2, 3,1, 1,3),3,byrow=TRUE)
  q <- ca_fit(centered,backend="native")
  expect_true(all(is.na(q$row$cos2[1,])))
})

test_that("supplementary projections leave the active solution unchanged", {
  tab <- matrix(c(24,3,7,2,4,19,5,3,6,8,25,4,10,6,9,20),4,byrow=TRUE,
    dimnames=list(LETTERS[1:4],letters[1:4]))
  ref <- ca_fit(tab[1:3,1:3],backend="native")
  z <- ca_fit(tab,backend="native",suprow="D",supcol="d")
  expect_equal(z$eigen,ref$eigen,tolerance=1e-12)
  expect_equal(z$n,ref$n)
  expect_equal(z$original_n,sum(tab))
  expect_equal(z$reference_table,ref$table)
  expect_identical(unname(z$row$status["D"]),"supplementary")
  expect_true(is.na(z$row$mass["D"]))
  expect_true(all(is.na(z$row$contrib["D",])))
  expect_equal(unname(z$row$principal["D",]),
    as.numeric((tab[4,1:3]/sum(tab[4,1:3])-ref$col$mass)%*%ref$col$standard),tolerance=1e-10)
  expect_equal(unname(z$col$principal["d",]),
    as.numeric((tab[1:3,4]/sum(tab[1:3,4])-ref$row$mass)%*%ref$row$standard),tolerance=1e-10)
  expect_error(ca_stability(z,B=9),"supplementary")
  expect_error(ca_fit(tab,backend="native",subsetrow=1:2),"Subset CA requires")
  expect_error(ca_fit(tab,suprow=4,subsetcol=1:2),"Combined subset")
  tab[4,1:3] <- 0
  q <- ca_fit(tab,backend="native",suprow=4,supcol=4)
  expect_identical(unname(q$row$status["D"]),"unprojectable")
  expect_true(all(is.na(q$row$principal["D",])))
})

test_that("subset CA keeps reference masses and residual geometry", {
  skip_if_not_installed("ca")
  tab <- matrix(c(20,10,5,12,25,8,9,7,18),3,byrow=TRUE)
  P <- tab/sum(tab); r <- rowSums(P); c <- colSums(P)
  S <- (P-outer(r,c))/sqrt(outer(r,c))
  z <- ca_fit(tab,backend="ca",subsetrow=1:2,subsetcol=1:2,nd=2)
  expect_equal(z$inertia_total,sum(S[1:2,1:2]^2),tolerance=1e-10)
  expect_equal(unname(z$row$mass),r[1:2],tolerance=1e-12)
  expect_true(is.na(z$inertia_identity))
  expect_equal(z$n,sum(tab))
  expect_error(ca_permute(z,B=9),"subset")
})

test_that("FactoMineR agrees on ordinary and supplementary CA geometry", {
  skip_if_not_installed("FactoMineR")
  tab <- matrix(c(24,3,7,2,4,19,5,3,6,8,25,4,10,6,9,20),4,byrow=TRUE,
    dimnames=list(LETTERS[1:4],letters[1:4]))
  z <- ca_fit(tab,backend="native",suprow=4,supcol=4,nd=2)
  f <- FactoMineR::CA(as.data.frame(tab),ncp=2,row.sup=4,col.sup=4,graph=FALSE)
  expect_equal(z$eigen,unname(f$eig[1:2,1]),tolerance=1e-9)
  # Pairwise Gram matrices are invariant to common axis reflections.
  expect_equal(unname(tcrossprod(z$row$principal)),
    unname(tcrossprod(rbind(f$row$coord,f$row.sup$coord))),tolerance=1e-8)
  expect_equal(unname(tcrossprod(z$col$principal)),
    unname(tcrossprod(rbind(f$col$coord,f$col.sup$coord))),tolerance=1e-8)
})

test_that("native bootstrap arrays use retained rather than full spectrum", {
  tab <- matrix(c(30,4,7,5,4,29,6,8,7,6,32,5,6,8,4,30),4,byrow=TRUE)
  z <- ca_stability(tab,B=15,seed=44)
  expect_equal(dim(z$row_draws),c(4,2,15))
  expect_equal(dim(z$col_draws),c(4,2,15))
  expect_true(z$successful>0)
})

test_that("ca adapter uses the same active table and supplementary geometry", {
  skip_if_not_installed("ca")
  tab <- matrix(c(24,3,7,2,4,19,5,3,6,8,25,4,10,6,9,20),4,byrow=TRUE,
    dimnames=list(LETTERS[1:4],letters[1:4])) / 1000
  a <- ca_fit(tab,backend="native",suprow=4,supcol=4)
  b <- ca_fit(tab,backend="ca",suprow=4,supcol=4)
  expect_s3_class(b$backend_fit,"ca")
  expect_equal(a$eigen,b$eigen,tolerance=1e-10)
  expect_equal(tcrossprod(a$row$principal),tcrossprod(b$row$principal),tolerance=1e-8)
  expect_equal(tcrossprod(a$col$principal),tcrossprod(b$col$principal),tolerance=1e-8)
  expect_equal(a$row$contrib,b$row$contrib,tolerance=1e-8)
})
