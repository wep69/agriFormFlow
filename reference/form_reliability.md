# Reliability diagnostics for explicitly scored questionnaire scales

Reliability diagnostics for explicitly scored questionnaire scales

## Usage

``` r
form_reliability(data,items,levels=list(),reverse=character(),
                             correlation=c("pearson","polychoric","tetrachoric"),
                             omega=FALSE,
                             npd=c("error","smooth"),correct=.5,B=0L,conf_level=.95,
                             seed=123L,min_success=.8)
```

## Arguments

- data:

  Data frame or metadata-aware form without complex design.

- items:

  Character vector of distinct scale items.

- levels:

  Named list of ordered response levels; ordered factors retain their
  declared levels. Numeric Pearson items may retain original scores.

- reverse:

  Items to reverse using declared ordered levels, never automatically.

- correlation:

  Pearson, polychoric or tetrachoric.

- omega:

  Fit a single-factor MINRES model for standardized omega.

- npd:

  Error or explicitly smooth a non-positive definite correlation matrix.

- correct:

  Nonnegative continuity correction for empty ordinal cells.

- B:

  Number of independent respondent bootstrap draws; zero disables.

- conf_level:

  Percentile interval level.

- seed:

  Optional local random seed.

- min_success:

  Minimum successful fraction for bootstrap summaries.

## Value

An agri_form_reliability object with coefficients, item diagnostics,
correlation matrices, bootstrap intervals and audit log.

## Details

Complete-case analysis on explicitly scored items; semantic absences are
masked. Ordinal alpha and omega concern latent standardized responses,
not observed sums. One-factor omega assumes a suitable congeneric model
with uncorrelated errors. No validity, item deletion or sample adequacy
decision follows from these coefficients. Bootstrap intervals are
conditional on successful draws; coverage is not calibrated.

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

# Example 1: reliability of an explicitly scored scale
fit <- form_reliability(items, paste0("q", 1:6))
fit
#> $estimates
#>          alpha_raw alpha_standardized 
#>          0.7989035          0.7993962 
#> 
#> $item_stats
#>   item item_total_corrected negative_item_total alpha_drop
#> 1   q1            0.5557273               FALSE  0.7684877
#> 2   q2            0.4989993               FALSE  0.7800696
#> 3   q3            0.5486693               FALSE  0.7690652
#> 4   q4            0.6083736               FALSE  0.7545998
#> 5   q5            0.5754163               FALSE  0.7627487
#> 6   q6            0.5376417               FALSE  0.7718767
#>   alpha_standardized_drop missing reverse_key
#> 1               0.7666980       0       FALSE
#> 2               0.7785005       0       FALSE
#> 3               0.7664950       0       FALSE
#> 4               0.7582462       0       FALSE
#> 5               0.7658231       0       FALSE
#> 6               0.7750563       0       FALSE
#> 
#> $loadings
#> NULL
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
#> $pearson
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.5614397 0.5670286 0.3047654 0.3206880 0.2665754
#> q2 0.5614397 1.0000000 0.6269071 0.2809040 0.2371526 0.1522395
#> q3 0.5670286 0.6269071 1.0000000 0.3114808 0.2540056 0.2637904
#> q4 0.3047654 0.2809040 0.3114808 1.0000000 0.6153552 0.6191221
#> q5 0.3206880 0.2371526 0.2540056 0.6153552 1.0000000 0.6049795
#> q6 0.2665754 0.1522395 0.2637904 0.6191221 0.6049795 1.0000000
#> 
#> $minimum_eigenvalue
#> [1] 0.3272718
#> 
#> $repaired
#> [1] FALSE
#> 
#> $repair_max
#> [1] 0
#> 
#> $factor_fit
#> NULL
#> 
#> $categories
#>    item score          label   n  proportion
#> 1    q1     1   (-3.5,-2.04]  12 0.050000000
#> 2    q1     2 (-2.04,-0.582]  64 0.266666667
#> 3    q1     3 (-0.582,0.871] 112 0.466666667
#> 4    q1     4   (0.871,2.32]  50 0.208333333
#> 5    q1     5    (2.32,3.79]   2 0.008333333
#> 6    q2     1  (-3.74,-2.33]   8 0.033333333
#> 7    q2     2 (-2.33,-0.931]  41 0.170833333
#> 8    q2     3 (-0.931,0.469] 115 0.479166667
#> 9    q2     4   (0.469,1.87]  60 0.250000000
#> 10   q2     5    (1.87,3.28]  16 0.066666667
#> 11   q3     1  (-3.38,-2.04]  13 0.054166667
#> 12   q3     2 (-2.04,-0.701]  58 0.241666667
#> 13   q3     3 (-0.701,0.634]  95 0.395833333
#> 14   q3     4   (0.634,1.97]  65 0.270833333
#> 15   q3     5    (1.97,3.31]   9 0.037500000
#> 16   q4     1   (-3.44,-2.2]  10 0.041666667
#> 17   q4     2  (-2.2,-0.973]  40 0.166666667
#> 18   q4     3 (-0.973,0.258]  95 0.395833333
#> 19   q4     4   (0.258,1.49]  73 0.304166667
#> 20   q4     5    (1.49,2.72]  22 0.091666667
#> 21   q5     1  (-3.54,-2.22]  11 0.045833333
#> 22   q5     2 (-2.22,-0.903]  40 0.166666667
#> 23   q5     3 (-0.903,0.412] 100 0.416666667
#> 24   q5     4   (0.412,1.73]  69 0.287500000
#> 25   q5     5    (1.73,3.05]  20 0.083333333
#> 26   q6     1   (-3.5,-2.23]   8 0.033333333
#> 27   q6     2 (-2.23,-0.961]  39 0.162500000
#> 28   q6     3 (-0.961,0.306]  98 0.408333333
#> 29   q6     4   (0.306,1.57]  70 0.291666667
#> 30   q6     5    (1.57,2.85]  25 0.104166667
#> 
#> $coefficients
#>               metric  estimate conf_low conf_high successful adequate
#> 1          alpha_raw 0.7989035       NA        NA          0    FALSE
#> 2 alpha_standardized 0.7993962       NA        NA          0    FALSE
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
#> $metadata$correlation
#> [1] "pearson"
#> 
#> $metadata$omega
#> [1] FALSE
#> 
#> $metadata$npd
#> [1] "error"
#> 
#> $metadata$minimum_eigenvalue
#> [1] 0.3272718
#> 
#> $metadata$repaired
#> [1] FALSE
#> 
#> $metadata$repair_max
#> [1] 0
#> 
#> $metadata$correct
#> [1] 0.5
#> 
#> $metadata$B
#> [1] 0
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$reverse
#> character(0)
#> 
#> $metadata$missing
#> [1] "complete cases"
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$small_sample_alert
#> [1] FALSE
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_reliability"
# Example 2: polychoric correlation route
form_reliability(items, paste0("q", 1:6), correlation = "polychoric")
#> $estimates
#>          alpha_raw alpha_standardized       alpha_latent 
#>          0.7989035          0.7993962          0.8276113 
#> 
#> $item_stats
#>   item item_total_corrected negative_item_total alpha_drop
#> 1   q1            0.5557273               FALSE  0.7684877
#> 2   q2            0.4989993               FALSE  0.7800696
#> 3   q3            0.5486693               FALSE  0.7690652
#> 4   q4            0.6083736               FALSE  0.7545998
#> 5   q5            0.5754163               FALSE  0.7627487
#> 6   q6            0.5376417               FALSE  0.7718767
#>   alpha_standardized_drop missing reverse_key
#> 1               0.7666980       0       FALSE
#> 2               0.7785005       0       FALSE
#> 3               0.7664950       0       FALSE
#> 4               0.7582462       0       FALSE
#> 5               0.7658231       0       FALSE
#> 6               0.7750563       0       FALSE
#> 
#> $loadings
#> NULL
#> 
#> $correlation
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.6363812 0.6398411 0.3425375 0.3614188 0.2993714
#> q2 0.6363812 1.0000000 0.7021988 0.3095529 0.2638760 0.1685526
#> q3 0.6398411 0.7021988 1.0000000 0.3430095 0.2824601 0.2928377
#> q4 0.3425375 0.3095529 0.3430095 1.0000000 0.6768658 0.6828877
#> q5 0.3614188 0.2638760 0.2824601 0.6768658 1.0000000 0.6655265
#> q6 0.2993714 0.1685526 0.2928377 0.6828877 0.6655265 1.0000000
#> 
#> $raw_correlation
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.6363812 0.6398411 0.3425375 0.3614188 0.2993714
#> q2 0.6363812 1.0000000 0.7021988 0.3095529 0.2638760 0.1685526
#> q3 0.6398411 0.7021988 1.0000000 0.3430095 0.2824601 0.2928377
#> q4 0.3425375 0.3095529 0.3430095 1.0000000 0.6768658 0.6828877
#> q5 0.3614188 0.2638760 0.2824601 0.6768658 1.0000000 0.6655265
#> q6 0.2993714 0.1685526 0.2928377 0.6828877 0.6655265 1.0000000
#> 
#> $pearson
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.5614397 0.5670286 0.3047654 0.3206880 0.2665754
#> q2 0.5614397 1.0000000 0.6269071 0.2809040 0.2371526 0.1522395
#> q3 0.5670286 0.6269071 1.0000000 0.3114808 0.2540056 0.2637904
#> q4 0.3047654 0.2809040 0.3114808 1.0000000 0.6153552 0.6191221
#> q5 0.3206880 0.2371526 0.2540056 0.6153552 1.0000000 0.6049795
#> q6 0.2665754 0.1522395 0.2637904 0.6191221 0.6049795 1.0000000
#> 
#> $minimum_eigenvalue
#> [1] 0.2510335
#> 
#> $repaired
#> [1] FALSE
#> 
#> $repair_max
#> [1] 0
#> 
#> $factor_fit
#> NULL
#> 
#> $categories
#>    item score          label   n  proportion
#> 1    q1     1   (-3.5,-2.04]  12 0.050000000
#> 2    q1     2 (-2.04,-0.582]  64 0.266666667
#> 3    q1     3 (-0.582,0.871] 112 0.466666667
#> 4    q1     4   (0.871,2.32]  50 0.208333333
#> 5    q1     5    (2.32,3.79]   2 0.008333333
#> 6    q2     1  (-3.74,-2.33]   8 0.033333333
#> 7    q2     2 (-2.33,-0.931]  41 0.170833333
#> 8    q2     3 (-0.931,0.469] 115 0.479166667
#> 9    q2     4   (0.469,1.87]  60 0.250000000
#> 10   q2     5    (1.87,3.28]  16 0.066666667
#> 11   q3     1  (-3.38,-2.04]  13 0.054166667
#> 12   q3     2 (-2.04,-0.701]  58 0.241666667
#> 13   q3     3 (-0.701,0.634]  95 0.395833333
#> 14   q3     4   (0.634,1.97]  65 0.270833333
#> 15   q3     5    (1.97,3.31]   9 0.037500000
#> 16   q4     1   (-3.44,-2.2]  10 0.041666667
#> 17   q4     2  (-2.2,-0.973]  40 0.166666667
#> 18   q4     3 (-0.973,0.258]  95 0.395833333
#> 19   q4     4   (0.258,1.49]  73 0.304166667
#> 20   q4     5    (1.49,2.72]  22 0.091666667
#> 21   q5     1  (-3.54,-2.22]  11 0.045833333
#> 22   q5     2 (-2.22,-0.903]  40 0.166666667
#> 23   q5     3 (-0.903,0.412] 100 0.416666667
#> 24   q5     4   (0.412,1.73]  69 0.287500000
#> 25   q5     5    (1.73,3.05]  20 0.083333333
#> 26   q6     1   (-3.5,-2.23]   8 0.033333333
#> 27   q6     2 (-2.23,-0.961]  39 0.162500000
#> 28   q6     3 (-0.961,0.306]  98 0.408333333
#> 29   q6     4   (0.306,1.57]  70 0.291666667
#> 30   q6     5    (1.57,2.85]  25 0.104166667
#> 
#> $sparse_pairs
#>    item1 item2 empty_cells cells_below_5 minimum_count
#> 1     q1    q2           8            14             0
#> 2     q1    q3           6            14             0
#> 3     q1    q4           4            14             0
#> 4     q1    q5           5            15             0
#> 5     q1    q6           3            14             0
#> 6     q2    q3           7            15             0
#> 7     q2    q4           2            11             0
#> 8     q2    q5           1            11             0
#> 9     q2    q6           3            12             0
#> 10    q3    q4           3            13             0
#> 11    q3    q5           3            10             0
#> 12    q3    q6           4             9             0
#> 13    q4    q5           6            14             0
#> 14    q4    q6           7            13             0
#> 15    q5    q6           6            14             0
#> 
#> $coefficients
#>               metric  estimate conf_low conf_high successful adequate
#> 1          alpha_raw 0.7989035       NA        NA          0    FALSE
#> 2 alpha_standardized 0.7993962       NA        NA          0    FALSE
#> 3       alpha_latent 0.8276113       NA        NA          0    FALSE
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
#> $metadata$correlation
#> [1] "polychoric"
#> 
#> $metadata$omega
#> [1] FALSE
#> 
#> $metadata$npd
#> [1] "error"
#> 
#> $metadata$minimum_eigenvalue
#> [1] 0.2510335
#> 
#> $metadata$repaired
#> [1] FALSE
#> 
#> $metadata$repair_max
#> [1] 0
#> 
#> $metadata$correct
#> [1] 0.5
#> 
#> $metadata$B
#> [1] 0
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$reverse
#> character(0)
#> 
#> $metadata$missing
#> [1] "complete cases"
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$small_sample_alert
#> [1] FALSE
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_reliability"
# Example 3: bootstrap interval for the coefficients
form_reliability(items, paste0("q", 1:6), B = 50, seed = 42)
#> $estimates
#>          alpha_raw alpha_standardized 
#>          0.7989035          0.7993962 
#> 
#> $item_stats
#>   item item_total_corrected negative_item_total alpha_drop
#> 1   q1            0.5557273               FALSE  0.7684877
#> 2   q2            0.4989993               FALSE  0.7800696
#> 3   q3            0.5486693               FALSE  0.7690652
#> 4   q4            0.6083736               FALSE  0.7545998
#> 5   q5            0.5754163               FALSE  0.7627487
#> 6   q6            0.5376417               FALSE  0.7718767
#>   alpha_standardized_drop missing reverse_key
#> 1               0.7666980       0       FALSE
#> 2               0.7785005       0       FALSE
#> 3               0.7664950       0       FALSE
#> 4               0.7582462       0       FALSE
#> 5               0.7658231       0       FALSE
#> 6               0.7750563       0       FALSE
#> 
#> $loadings
#> NULL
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
#> $pearson
#>           q1        q2        q3        q4        q5        q6
#> q1 1.0000000 0.5614397 0.5670286 0.3047654 0.3206880 0.2665754
#> q2 0.5614397 1.0000000 0.6269071 0.2809040 0.2371526 0.1522395
#> q3 0.5670286 0.6269071 1.0000000 0.3114808 0.2540056 0.2637904
#> q4 0.3047654 0.2809040 0.3114808 1.0000000 0.6153552 0.6191221
#> q5 0.3206880 0.2371526 0.2540056 0.6153552 1.0000000 0.6049795
#> q6 0.2665754 0.1522395 0.2637904 0.6191221 0.6049795 1.0000000
#> 
#> $minimum_eigenvalue
#> [1] 0.3272718
#> 
#> $repaired
#> [1] FALSE
#> 
#> $repair_max
#> [1] 0
#> 
#> $factor_fit
#> NULL
#> 
#> $categories
#>    item score          label   n  proportion
#> 1    q1     1   (-3.5,-2.04]  12 0.050000000
#> 2    q1     2 (-2.04,-0.582]  64 0.266666667
#> 3    q1     3 (-0.582,0.871] 112 0.466666667
#> 4    q1     4   (0.871,2.32]  50 0.208333333
#> 5    q1     5    (2.32,3.79]   2 0.008333333
#> 6    q2     1  (-3.74,-2.33]   8 0.033333333
#> 7    q2     2 (-2.33,-0.931]  41 0.170833333
#> 8    q2     3 (-0.931,0.469] 115 0.479166667
#> 9    q2     4   (0.469,1.87]  60 0.250000000
#> 10   q2     5    (1.87,3.28]  16 0.066666667
#> 11   q3     1  (-3.38,-2.04]  13 0.054166667
#> 12   q3     2 (-2.04,-0.701]  58 0.241666667
#> 13   q3     3 (-0.701,0.634]  95 0.395833333
#> 14   q3     4   (0.634,1.97]  65 0.270833333
#> 15   q3     5    (1.97,3.31]   9 0.037500000
#> 16   q4     1   (-3.44,-2.2]  10 0.041666667
#> 17   q4     2  (-2.2,-0.973]  40 0.166666667
#> 18   q4     3 (-0.973,0.258]  95 0.395833333
#> 19   q4     4   (0.258,1.49]  73 0.304166667
#> 20   q4     5    (1.49,2.72]  22 0.091666667
#> 21   q5     1  (-3.54,-2.22]  11 0.045833333
#> 22   q5     2 (-2.22,-0.903]  40 0.166666667
#> 23   q5     3 (-0.903,0.412] 100 0.416666667
#> 24   q5     4   (0.412,1.73]  69 0.287500000
#> 25   q5     5    (1.73,3.05]  20 0.083333333
#> 26   q6     1   (-3.5,-2.23]   8 0.033333333
#> 27   q6     2 (-2.23,-0.961]  39 0.162500000
#> 28   q6     3 (-0.961,0.306]  98 0.408333333
#> 29   q6     4   (0.306,1.57]  70 0.291666667
#> 30   q6     5    (1.57,2.85]  25 0.104166667
#> 
#> $coefficients
#>               metric  estimate  conf_low conf_high successful adequate
#> 1          alpha_raw 0.7989035 0.7565549 0.8220528         50     TRUE
#> 2 alpha_standardized 0.7993962 0.7589989 0.8228066         50     TRUE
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
#> 11        11    TRUE  <NA>    <NA>    FALSE
#> 12        12    TRUE  <NA>    <NA>    FALSE
#> 13        13    TRUE  <NA>    <NA>    FALSE
#> 14        14    TRUE  <NA>    <NA>    FALSE
#> 15        15    TRUE  <NA>    <NA>    FALSE
#> 16        16    TRUE  <NA>    <NA>    FALSE
#> 17        17    TRUE  <NA>    <NA>    FALSE
#> 18        18    TRUE  <NA>    <NA>    FALSE
#> 19        19    TRUE  <NA>    <NA>    FALSE
#> 20        20    TRUE  <NA>    <NA>    FALSE
#> 21        21    TRUE  <NA>    <NA>    FALSE
#> 22        22    TRUE  <NA>    <NA>    FALSE
#> 23        23    TRUE  <NA>    <NA>    FALSE
#> 24        24    TRUE  <NA>    <NA>    FALSE
#> 25        25    TRUE  <NA>    <NA>    FALSE
#> 26        26    TRUE  <NA>    <NA>    FALSE
#> 27        27    TRUE  <NA>    <NA>    FALSE
#> 28        28    TRUE  <NA>    <NA>    FALSE
#> 29        29    TRUE  <NA>    <NA>    FALSE
#> 30        30    TRUE  <NA>    <NA>    FALSE
#> 31        31    TRUE  <NA>    <NA>    FALSE
#> 32        32    TRUE  <NA>    <NA>    FALSE
#> 33        33    TRUE  <NA>    <NA>    FALSE
#> 34        34    TRUE  <NA>    <NA>    FALSE
#> 35        35    TRUE  <NA>    <NA>    FALSE
#> 36        36    TRUE  <NA>    <NA>    FALSE
#> 37        37    TRUE  <NA>    <NA>    FALSE
#> 38        38    TRUE  <NA>    <NA>    FALSE
#> 39        39    TRUE  <NA>    <NA>    FALSE
#> 40        40    TRUE  <NA>    <NA>    FALSE
#> 41        41    TRUE  <NA>    <NA>    FALSE
#> 42        42    TRUE  <NA>    <NA>    FALSE
#> 43        43    TRUE  <NA>    <NA>    FALSE
#> 44        44    TRUE  <NA>    <NA>    FALSE
#> 45        45    TRUE  <NA>    <NA>    FALSE
#> 46        46    TRUE  <NA>    <NA>    FALSE
#> 47        47    TRUE  <NA>    <NA>    FALSE
#> 48        48    TRUE  <NA>    <NA>    FALSE
#> 49        49    TRUE  <NA>    <NA>    FALSE
#> 50        50    TRUE  <NA>    <NA>    FALSE
#> 
#> $draws
#>       alpha_raw alpha_standardized
#>  [1,] 0.8205921          0.8212290
#>  [2,] 0.7863056          0.7869295
#>  [3,] 0.7827974          0.7832658
#>  [4,] 0.7739958          0.7746531
#>  [5,] 0.7907793          0.7910783
#>  [6,] 0.8235761          0.8248362
#>  [7,] 0.7725934          0.7745332
#>  [8,] 0.7847868          0.7855368
#>  [9,] 0.7884410          0.7870015
#> [10,] 0.8088136          0.8090862
#> [11,] 0.7757921          0.7761451
#> [12,] 0.7903926          0.7939561
#> [13,] 0.7940674          0.7942803
#> [14,] 0.7986760          0.7997703
#> [15,] 0.7911225          0.7917589
#> [16,] 0.7621020          0.7618083
#> [17,] 0.8139285          0.8142449
#> [18,] 0.8224768          0.8232646
#> [19,] 0.7792068          0.7800680
#> [20,] 0.7860808          0.7869311
#> [21,] 0.7448627          0.7463758
#> [22,] 0.7847857          0.7856988
#> [23,] 0.8185904          0.8187897
#> [24,] 0.8129916          0.8130441
#> [25,] 0.7844205          0.7864021
#> [26,] 0.7783408          0.7771116
#> [27,] 0.7968417          0.7972663
#> [28,] 0.8141434          0.8144184
#> [29,] 0.8107063          0.8111997
#> [30,] 0.8190925          0.8200999
#> [31,] 0.7988937          0.7992714
#> [32,] 0.7870931          0.7879201
#> [33,] 0.7595041          0.7614832
#> [34,] 0.8009833          0.8003763
#> [35,] 0.8137970          0.8146769
#> [36,] 0.8101620          0.8112755
#> [37,] 0.8084116          0.8090139
#> [38,] 0.8102939          0.8111770
#> [39,] 0.8189155          0.8211879
#> [40,] 0.7664527          0.7672998
#> [41,] 0.8127052          0.8133054
#> [42,] 0.8024460          0.8026285
#> [43,] 0.7877645          0.7875542
#> [44,] 0.8099530          0.8107958
#> [45,] 0.7556987          0.7582777
#> [46,] 0.7824474          0.7835052
#> [47,] 0.7797084          0.7814184
#> [48,] 0.7731728          0.7729589
#> [49,] 0.8018557          0.8023506
#> [50,] 0.7689368          0.7693607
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
#> $metadata$correlation
#> [1] "pearson"
#> 
#> $metadata$omega
#> [1] FALSE
#> 
#> $metadata$npd
#> [1] "error"
#> 
#> $metadata$minimum_eigenvalue
#> [1] 0.3272718
#> 
#> $metadata$repaired
#> [1] FALSE
#> 
#> $metadata$repair_max
#> [1] 0
#> 
#> $metadata$correct
#> [1] 0.5
#> 
#> $metadata$B
#> [1] 50
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$reverse
#> character(0)
#> 
#> $metadata$missing
#> [1] "complete cases"
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$small_sample_alert
#> [1] FALSE
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_reliability"
```
