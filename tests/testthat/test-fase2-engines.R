# Phase 2 regression tests: backend routes exercised with the 19 optional
# Suggests installed. Each block pins a defect found by executing the route
# against the current backend version.
test_that('CFA residuals are returned without lavaan attached', {
  skip_if_not_installed('lavaan')
  set.seed(98); n <- 500L; f <- rnorm(n); g <- .4*f + sqrt(1-.16)*rnorm(n)
  z <- as.data.frame(setNames(lapply(1:6, function(j)
    (if (j <= 3) f else g) + rnorm(n, sd = .65)), paste0('q', 1:6)))
  z[] <- lapply(z, function(v) cut(v, c(-Inf, -.9, 0, .9, Inf),
                                   ordered_result = TRUE))
  fit <- form_cfa(z, list(F1 = paste0('q', 1:3), F2 = paste0('q', 4:6)),
                  validity = FALSE)
  # stats::residuals cannot dispatch to lavaan's S4 method unattached; the
  # adapter must call lavaan::residuals so this table is not silently NULL.
  expect_false(is.null(fit$residuals))
  expect_equal(nrow(fit$residuals), 36L)
  expect_true(is.na(fit$metadata$residual_error))
})
test_that('Q3 local dependence is returned without mirt attached', {
  skip_if_not_installed('mirt')
  set.seed(418); t <- rnorm(500)
  d <- as.data.frame(setNames(lapply(seq(-1, 1, length.out = 6), function(b)
    ordered(rbinom(500, 1, plogis(t - b)), levels = 0:1)), paste0('q', 1:6)))
  a <- form_itemfit(form_irt(d, names(d)))
  expect_equal(nrow(a$local_dependence), choose(6, 2))
  expect_true(a$diagnostic_log$success[a$diagnostic_log$diagnostic == 'Q3'])
})
test_that('external validation on different-sized data does not warn', {
  set.seed(7)
  mk <- function(n) data.frame(
    y = factor(rbinom(n, 1, .4), levels = 0:1, labels = c('no', 'yes')),
    grp = factor(sample(c('a', 'b', 'c'), n, TRUE)), x = rnorm(n))
  train <- mk(120); test <- mk(80)
  f <- form_regression(train, y ~ grp + x, family = 'binary')
  expect_no_warning(form_regression_validate(f, test,
                                             assessment = 'external'))
  expect_error(form_regression_validate(f, train, assessment = 'external'),
               'equal training data')
})
test_that('text rows are plain positions and worths are plain numerics', {
  skip_if_not_installed('quanteda')
  d <- data.frame(text = c('solo agua planta', 'agua solo colheita',
                           'planta colheita solo', 'colheita agua planta'))
  x <- form_text(d, 'text', min_docfreq = 1, min_termfreq = 1)
  expect_null(names(x$rows))
  skip_if_not_installed('PlackettLuce')
  r <- rbind(c(1,2,0), c(2,1,0), c(1,0,2), c(2,0,1), c(0,1,2), c(0,2,1))
  colnames(r) <- c('a', 'b', 'c')
  w <- form_rank_preference(r, 'bradley_terry')$worth$worth
  expect_null(attributes(w))
  expect_equal(w, rep(1/3, 3), tolerance = 1e-4)
})
