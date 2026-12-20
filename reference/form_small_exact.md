# Conditional exact or Monte Carlo independence test for integer counts

Conditional exact or Monte Carlo independence test for integer counts.

## Usage

``` r
form_small_exact(table, method = c("exact", "montecarlo"),
  B = 9999L, seed = 123L, conf_level = .95, workspace = 200000L)
```

## Arguments

- table:

  Two-dimensional nonnegative integer count table with positive margins.

- method:

  Exact Fisher test or conditional Monte Carlo Fisher test.

- B:

  Number of simulated tables for Monte Carlo (at least 99).

- seed:

  Optional nonnegative integer seed.

- conf_level:

  Confidence level for exact 2 by 2 odds ratio interval.

- workspace:

  Fisher exact workspace in units specified by stats::fisher.test.

## Value

agri_small_exact with test summary, observed and expected counts.

## Details

Independent sampling units, fixed-margin conditional null. Not for
weighted, paired, clustered or structurally constrained cells. No silent
fallback. For Monte Carlo the p-value uses (b+1)/(B+1); reported MCSE is
a plug-in approximation. Exact 2 by 2 odds ratio is conditional, not the
cross-product ratio.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md)
,
[`vignette("v14-validation")`](https://wep69.github.io/agriFormFlow/articles/v14-validation.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
# Example 1: Fisher exact test on a small 2x2 table
tab <- matrix(c(1, 9, 11, 3), nrow = 2)
form_small_exact(tab)
#> $summary
#>    n     p_value expected_min expected_lt5  B exceedances mcse mc_lower
#> 1 24 0.002759456            5            0 NA          NA   NA       NA
#>   mc_upper odds_ratio        lower    upper
#> 1       NA 0.03723312 0.0006438284 0.425884
#> 
#> $observed
#>      [,1] [,2]
#> [1,]    1   11
#> [2,]    9    3
#> 
#> $expected
#>      [,1] [,2]
#> [1,]    5    7
#> [2,]    5    7
#> 
#> $test
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  a
#> p-value = 0.002759
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.0006438284 0.4258840381
#> sample estimates:
#> odds ratio 
#> 0.03723312 
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "exact"
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$workspace
#> [1] 200000
#> 
#> $metadata$scope
#> [1] "fixed-margin independent integer counts"
#> 
#> 
#> attr(,"class")
#> [1] "agri_small_exact"
# Example 2: exact test on a 2x3 table
tab2 <- matrix(c(4, 1, 2, 6, 5, 3), nrow = 2)
form_small_exact(tab2)
#> $summary
#>    n   p_value expected_min expected_lt5  B exceedances mcse mc_lower mc_upper
#> 1 21 0.1609113     2.380952            6 NA          NA   NA       NA       NA
#>   odds_ratio lower upper
#> 1         NA    NA    NA
#> 
#> $observed
#>      [,1] [,2] [,3]
#> [1,]    4    2    5
#> [2,]    1    6    3
#> 
#> $expected
#>          [,1]     [,2]     [,3]
#> [1,] 2.619048 4.190476 4.190476
#> [2,] 2.380952 3.809524 3.809524
#> 
#> $test
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  a
#> p-value = 0.1609
#> alternative hypothesis: two.sided
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "exact"
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$workspace
#> [1] 200000
#> 
#> $metadata$scope
#> [1] "fixed-margin independent integer counts"
#> 
#> 
#> attr(,"class")
#> [1] "agri_small_exact"
# Example 3: Monte Carlo route for larger tables, fixed seed
form_small_exact(tab2, method = "montecarlo", B = 999, seed = 42)
#> $summary
#>    n p_value expected_min expected_lt5   B exceedances     mcse  mc_lower
#> 1 21   0.161     2.380952            6 999         160 0.011592 0.1379449
#>    mc_upper odds_ratio lower upper
#> 1 0.1843985         NA    NA    NA
#> 
#> $observed
#>      [,1] [,2] [,3]
#> [1,]    4    2    5
#> [2,]    1    6    3
#> 
#> $expected
#>          [,1]     [,2]     [,3]
#> [1,] 2.619048 4.190476 4.190476
#> [2,] 2.380952 3.809524 3.809524
#> 
#> $test
#> 
#>  Fisher's Exact Test for Count Data with simulated p-value (based on 999
#>  replicates)
#> 
#> data:  a
#> p-value = 0.161
#> alternative hypothesis: two.sided
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "montecarlo"
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$workspace
#> [1] 200000
#> 
#> $metadata$scope
#> [1] "fixed-margin independent integer counts"
#> 
#> 
#> attr(,"class")
#> [1] "agri_small_exact"
```
