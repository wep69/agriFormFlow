# IRT item fit and local dependence diagnostics

IRT item fit and local dependence diagnostics.

## Usage

``` r
form_itemfit(x, adjust=c("holm", "BH", "BY", "bonferroni", "none"), overall=TRUE)
```

## Arguments

- x:

  A converged form_irt fit.

- adjust:

  Multiplicity method for the planned family of item S-X2 tests.

- overall:

  Request C2 limited-information fit statistics.

## Value

An agri_form_itemfit object with item fit, Q3, centered Q3, overall fit
and diagnostic log.

## Details

S-X2 and C2 may be unavailable for sparse cells or insufficient degrees
of freedom. Centered Q3 is descriptive, not a test or universal cutoff.
Failed diagnostics are logged separately.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 300
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE)) {
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  # Example 1: item fit and Q3 local dependence
  diag <- form_itemfit(fit)
  diag
  # Example 2: Benjamini-Hochberg adjustment
  form_itemfit(fit, adjust = "BH")
}
#> $itemfit
#>   item     S_X2 df.S_X2 RMSEA.S_X2    p.S_X2 p_adjusted
#> 1   q1 5.239159       3 0.04996274 0.1550993  0.3836539
#> 2   q2 1.838010       3 0.00000000 0.6066987  0.6230161
#> 3   q3 1.763015       3 0.00000000 0.6230161  0.6230161
#> 4   q4 5.464355       3 0.05241498 0.1407862  0.3836539
#> 5   q5 4.286714       3 0.03787432 0.2321223  0.3836539
#> 6   q6 4.053268       3 0.03426677 0.2557693  0.3836539
#> 
#> $local_dependence
#>    item1 item2           q3 centered_q3
#> 1     q1    q2 -0.034059624  0.09182053
#> 2     q1    q3 -0.048415533  0.07746463
#> 3     q2    q3 -0.185197464 -0.05931731
#> 4     q1    q4 -0.276826519 -0.15094636
#> 5     q2    q4 -0.086411672  0.03946849
#> 6     q3    q4 -0.198429224 -0.07254907
#> 7     q1    q5 -0.181049221 -0.05516906
#> 8     q2    q5 -0.097428689  0.02845147
#> 9     q3    q5 -0.104385283  0.02149488
#> 10    q4    q5 -0.103701195  0.02217896
#> 11    q1    q6  0.002073829  0.12795399
#> 12    q2    q6 -0.088854696  0.03702546
#> 13    q3    q6 -0.030463792  0.09541637
#> 14    q4    q6 -0.271561674 -0.14568152
#> 15    q5    q6 -0.183491611 -0.05761145
#> 
#> $overall
#>             M2 df         p      RMSEA RMSEA_5   RMSEA_95     SRMSR      TLI
#> stats 15.25831  9 0.0840807 0.04822493       0 0.08852884 0.0471621 0.933224
#>             CFI
#> stats 0.9599344
#> 
#> $diagnostic_log
#>   diagnostic success error warning
#> 1       S_X2    TRUE  <NA>    <NA>
#> 2         Q3    TRUE  <NA>    <NA>
#> 3         C2    TRUE  <NA>    <NA>
#> 
#> $metadata
#> $metadata$model
#> [1] "2PL"
#> 
#> $metadata$itemtype
#> [1] "2PL"
#> 
#> $metadata$dimensions
#> [1] 1
#> 
#> $metadata$method
#> [1] "EM"
#> 
#> $metadata$n_total
#> [1] 300
#> 
#> $metadata$n_complete
#> [1] 300
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$items
#> [1] "q1" "q2" "q3" "q4" "q5" "q6"
#> 
#> $metadata$cycles
#> [1] 1000
#> 
#> $metadata$SE
#> [1] FALSE
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$converged
#> [1] TRUE
#> 
#> $metadata$admissible
#> [1] TRUE
#> 
#> $metadata$sparse_categories
#> [1] 0
#> 
#> $metadata$engine_version
#> [1] "1.49"
#> 
#> $metadata$adjust
#> [1] "BH"
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_itemfit"
```
