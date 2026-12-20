# Descriptive local independence and classification diagnostics

Descriptive local independence and classification diagnostics.

## Usage

``` r
form_lca_diagnostics(x,max_cells=10000L)
```

## Arguments

- x:

  An agri_form_lca fit.

- max_cells:

  Maximum pairwise table cells per pair.

## Value

An agri_form_lca_diagnostics object with bivariate Pearson discrepancy
and posterior classification summaries.

## Details

Expected pair counts integrate the class-conditional product over the
mean posterior class shares (equal to fitted average shares at
convergence). Discrepancies are descriptive, not chi-square tests. Zero
expected cells with observed counts give infinite discrepancy.

## See also

Worked usage in
[`vignette("v10-farmer-typologies")`](https://wep69.github.io/agriFormFlow/articles/v10-farmer-typologies.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
d <- as.data.frame(lapply(1:5, function(j) {
  factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
                  probs[[2]][j] * (class == 2), "yes", "no"),
         levels = c("no", "yes"))
}))
names(d) <- paste0("q", 1:5)
d$area <- rnorm(n, 10, 3)

if (requireNamespace("poLCA", quietly = TRUE)) {
  fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
  # Example 1: local independence and classification diagnostics
  form_lca_diagnostics(fit)
  # Example 2: explicit cell budget
  form_lca_diagnostics(fit, max_cells = 100)
}
#> $pairs
#>    item1 item2 discrepancy min_expected zero_expected   status
#> 1     q1    q2 0.613290767     42.09765             0 computed
#> 2     q1    q3 0.219987846     42.73970             0 computed
#> 3     q1    q4 0.063044400     43.94454             0 computed
#> 4     q1    q5 0.308493806     43.90757             0 computed
#> 5     q2    q3 0.000656438     45.90336             0 computed
#> 6     q2    q4 0.024326939     47.40680             0 computed
#> 7     q2    q5 1.256441207     47.26635             0 computed
#> 8     q3    q4 0.615572931     47.01524             0 computed
#> 9     q3    q5 0.673361754     46.87604             0 computed
#> 10    q4    q5 0.105918509     50.75474             0 computed
#> 
#> $classes
#>        class proportion modal_n mean_assigned_probability
#> class1     1  0.5556374     130                 0.9072943
#> class2     2  0.4443626     110                 0.8599570
#> 
#> $criteria
#>   k   n npar    logLik      AIC      BIC    SABIC   entropy mean_max_posterior
#> 1 2 240   11 -788.6505 1599.301 1637.588 1602.721 0.5927644           0.885598
#>   smallest_proportion best_repeated converged_starts higher_unconverged
#> 1           0.4443626             5                5              FALSE
#>   boundary_probabilities
#> 1                      0
#> 
#> $metadata
#> $metadata$engine
#> [1] "poLCA"
#> 
#> $metadata$engine_version
#> [1] "1.6.0.2"
#> 
#> $metadata$k
#> [1] 2
#> 
#> $metadata$n_total
#> [1] 240
#> 
#> $metadata$n_complete
#> [1] 240
#> 
#> $metadata$nrep
#> [1] 5
#> 
#> $metadata$maxiter
#> [1] 3000
#> 
#> $metadata$tol
#> [1] 1e-08
#> 
#> $metadata$start_tol
#> [1] 1e-04
#> 
#> $metadata$calc_se
#> [1] FALSE
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$covariates
#> character(0)
#> 
#> $metadata$nominal
#> [1] TRUE
#> 
#> $metadata$seed
#> [1] 42
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_lca_diagnostics"
```
