# Exploratory factor analysis and permutation parallel analysis

Exploratory factor analysis and permutation parallel analysis

## Usage

``` r
form_efa(data,items,nfactors=1L,levels=list(),reverse=character(),
  correlation=c("polychoric","tetrachoric","pearson"),
  extraction=c("minres","uls"),rotation=c("oblimin","varimax","none"),
  npd=c("error","smooth"),correct=.5,parallel_B=0L,quantile=.95,
  min_success=.8,seed=123L)
```

## Arguments

- data:

  Data frame or metadata-aware form, independent respondents only.

- items:

  Distinct item names.

- nfactors:

  Requested factor count; never overwritten by parallel analysis.

- levels:

  Named list of explicitly ordered response levels; ordered factors
  retain their levels.

- reverse:

  Explicit reverse-scored item names.

- correlation:

  Correlation family. Polychoric items must have equal numbers of
  declared categories.

- extraction:

  MINRES or ULS via psych.

- rotation:

  Oblimin, varimax or none. One factor is unrotated.

- npd:

  Reject non-positive definite matrices or explicitly authorize
  smoothing.

- correct:

  Nonnegative continuity correction for ordinal cells.

- parallel_B:

  Number of independent column permutations; zero disables.

- quantile:

  Quantile of null reduced-matrix eigenvalues.

- min_success:

  Minimum successful fraction for parallel summaries.

- seed:

  Optional local seed.

## Value

An agri_form_efa result with fit, pattern and structure loadings,
communalities, correlations and optional parallel results.

## Details

The parallel procedure uses squared multiple correlations on the
diagonal of the correlation matrix and independently permutes each item,
preserving margins. It is a reduced-matrix factor retention aid, not the
psych fa.parallel algorithm. Retains consecutive leading dimensions
exceeding their null quantile as a descriptive suggestion. Complete
cases; no survey design or automatic item deletion. EFA fit inference
based on ordinal correlation matrices is not equivalent to WLSMV CFA.
Small sample and sparse categories may yield unstable estimates.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("psych", quietly = TRUE)) {
  # Example 1: one-factor EFA on polychoric correlations
  fit <- form_efa(items, paste0("q", 1:6), nfactors = 1)
  fit
  # Example 2: Pearson route with varimax rotation
  form_efa(items, paste0("q", 1:6), nfactors = 2,
           correlation = "pearson", rotation = "varimax")
  # Example 3: permutation parallel analysis
  form_efa(items, paste0("q", 1:6), correlation = "pearson",
           parallel_B = 10, seed = 42)
}
#> $fit
#> Factor Analysis using method =  minres
#> Call: psych::fa(r = R, nfactors = nfactors, n.obs = n, rotate = actual_rotation, 
#>     SMC = TRUE, fm = extraction)
#> Standardized loadings (pattern matrix) based upon correlation matrix
#>     MR1   h2   u2 com
#> q1 0.63 0.39 0.61   1
#> q2 0.57 0.33 0.67   1
#> q3 0.63 0.39 0.61   1
#> q4 0.69 0.48 0.52   1
#> q5 0.66 0.43 0.57   1
#> q6 0.61 0.38 0.62   1
#> 
#>                MR1
#> SS loadings    2.4
#> Proportion Var 0.4
#> 
#> Mean item complexity =  1
#> Test of the hypothesis that 1 factor is sufficient.
#> 
#> df null model =  15  with the objective function =  2.29 with Chi Square =  539.9
#> df of  the model are 9  and the objective function was  0.82 
#> 
#> The root mean square of the residuals (RMSR) is  0.12 
#> The df corrected root mean square of the residuals is  0.15 
#> 
#> The harmonic n.obs is  240 with the empirical chi square  99.16  with prob <  2.3e-17 
#> The total n.obs was  240  with Likelihood Chi Square =  192.94  with prob <  1e-36 
#> 
#> Tucker Lewis Index of factoring reliability =  0.414
#> RMSEA index =  0.292  and the 90 % confidence intervals are  0.257 0.329
#> BIC =  143.61
#> Fit based upon off diagonal values = 0.93
#> Measures of factor score adequacy             
#>                                                    MR1
#> Correlation of (regression) scores with factors   0.90
#> Multiple R square of scores with factors          0.80
#> Minimum correlation of possible factor scores     0.61
#> 
#> $loadings
#>   item factor   loading structure
#> 1   q1    MR1 0.6284252 0.6284252
#> 2   q2    MR1 0.5730958 0.5730958
#> 3   q3    MR1 0.6265828 0.6265828
#> 4   q4    MR1 0.6921756 0.6921756
#> 5   q5    MR1 0.6560644 0.6560644
#> 6   q6    MR1 0.6149138 0.6149138
#> 
#> $communality
#>    item communality uniqueness
#> q1   q1   0.3949182  0.6050818
#> q2   q2   0.3284387  0.6715613
#> q3   q3   0.3926060  0.6073940
#> q4   q4   0.4791070  0.5208930
#> q5   q5   0.4304205  0.5695795
#> q6   q6   0.3781190  0.6218810
#> 
#> $factor_correlation
#>     MR1
#> MR1   1
#> 
#> $correlation
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.5614397 0.5670286 0.3047654 0.3206880 0.2665754
#> q2 0.5614397 1.0000000 0.6269071 0.2809040 0.2371526 0.1522395
#> q3 0.5670286 0.6269071 1.0000000 0.3114808 0.2540056 0.2637904
#> q4 0.3047654 0.2809040 0.3114808 1.0000000 0.6153552 0.6191221
#> q5 0.3206880 0.2371526 0.2540056 0.6153552 1.0000000 0.6049795
#> q6 0.2665754 0.1522395 0.2637904 0.6191221 0.6049795 1.0000000
#> 
#> $raw_correlation
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.5614397 0.5670286 0.3047654 0.3206880 0.2665754
#> q2 0.5614397 1.0000000 0.6269071 0.2809040 0.2371526 0.1522395
#> q3 0.5670286 0.6269071 1.0000000 0.3114808 0.2540056 0.2637904
#> q4 0.3047654 0.2809040 0.3114808 1.0000000 0.6153552 0.6191221
#> q5 0.3206880 0.2371526 0.2540056 0.6153552 1.0000000 0.6049795
#> q6 0.2665754 0.1522395 0.2637904 0.6191221 0.6049795 1.0000000
#> 
#> $parallel
#>   axis    observed null_quantile exceeds
#> 1    1  2.46745469   0.276430638    TRUE
#> 2    2  0.88090261   0.200010608    TRUE
#> 3    3 -0.08461823   0.131681604   FALSE
#> 4    4 -0.09539197  -0.002449303   FALSE
#> 5    5 -0.16221473  -0.069838876   FALSE
#> 6    6 -0.19765086  -0.151535036   FALSE
#> 
#> $replicate_log
#>    replicate success error warning repaired
#> 1          1    TRUE  <NA>    <NA>    FALSE
#> 2          2    TRUE  <NA>    <NA>    FALSE
#> 3          3    TRUE  <NA>    <NA>    FALSE
#> 4          4    TRUE  <NA>    <NA>    FALSE
#> 5          5    TRUE  <NA>    <NA>    FALSE
#> 6          6    TRUE  <NA>    <NA>    FALSE
#> 7          7    TRUE  <NA>    <NA>    FALSE
#> 8          8    TRUE  <NA>    <NA>    FALSE
#> 9          9    TRUE  <NA>    <NA>    FALSE
#> 10        10    TRUE  <NA>    <NA>    FALSE
#> 
#> $metadata
#> $metadata$n_total
#> [1] 240
#> 
#> $metadata$n_complete
#> [1] 240
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$nfactors
#> [1] 1
#> 
#> $metadata$df
#> [1] 9
#> 
#> $metadata$correlation
#> [1] "pearson"
#> 
#> $metadata$extraction
#> [1] "minres"
#> 
#> $metadata$rotation
#> [1] "none"
#> 
#> $metadata$npd
#> [1] "error"
#> 
#> $metadata$repaired
#> [1] FALSE
#> 
#> $metadata$repair_max
#> [1] 0
#> 
#> $metadata$minimum_eigenvalue
#> [1] 0.3272718
#> 
#> $metadata$correct
#> [1] 0.5
#> 
#> $metadata$admissible
#> [1] TRUE
#> 
#> $metadata$engine_convergence
#> [1] NA
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$correlation_warning
#> [1] NA
#> 
#> $metadata$parallel_B
#> [1] 10
#> 
#> $metadata$parallel_quantile
#> [1] 0.95
#> 
#> $metadata$parallel_suggested
#> [1] 2
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$seed
#> [1] 42
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_efa"
```
