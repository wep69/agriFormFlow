# Assess EGA dimensional stability with respondent bootstrap

Assess EGA dimensional stability with respondent bootstrap.

## Usage

``` r
form_ega_boot(x,B=500L,min_success=.8,seed=123L)
```

## Arguments

- x:

  A form_ega result.

- B:

  Number of bootstrap replicates.

- min_success:

  Minimum successful fraction for summaries.

- seed:

  Optional local seed.

## Value

An agri_ega_boot with dimension frequencies, pair co-membership, exact
community recovery and failure log.

## Details

Reestimates the same correlation and EGA on each nonparametric draw; not
a call to bootEGA. Item neighborhood Jaccard includes the item itself,
comparing its reference and draw communities; disconnected draws count
as zero and disconnected reference items are NA. Disconnected nodes are
not a common community. Exact recovery is invariant to class label
permutations; frequencies condition on successful fits. Pair
co-membership conditions additionally on both nodes being assigned. No
item deletion.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

if (requireNamespace("EGAnet", quietly = TRUE)) {
  ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
  # Example 1: respondent bootstrap stability (small B here;
  # use B >= 500 for reporting)
  form_ega_boot(ega, B = 10, seed = 42)
}
#> $dimensions
#>   dimensions count frequency
#> 1          0     0         0
#> 2          1     0         0
#> 3          2    10         1
#> 4          3     0         0
#> 5          4     0         0
#> 6          5     0         0
#> 7          6     0         0
#> 
#> $pairs
#>    from to n_assigned frequency
#> 1     a  b         10         1
#> 2     a  c         10         1
#> 3     b  c         10         1
#> 4     a  e         10         0
#> 5     b  e         10         0
#> 6     c  e         10         0
#> 7     a  f         10         0
#> 8     b  f         10         0
#> 9     c  f         10         0
#> 10    e  f         10         1
#> 11    a  g         10         0
#> 12    b  g         10         0
#> 13    c  g         10         0
#> 14    e  g         10         1
#> 15    f  g         10         1
#> 
#> $communities
#>   community n_items frequency
#> 1         1       3         1
#> 2         2       3         1
#> 
#> $items
#>   item reference assignment_frequency reference_neighborhood_jaccard
#> 1    a         1                    1                              1
#> 2    b         1                    1                              1
#> 3    c         1                    1                              1
#> 4    e         2                    1                              1
#> 5    f         2                    1                              1
#> 6    g         2                    1                              1
#> 
#> $replicate_log
#>    replicate success error warning
#> 1          1    TRUE  <NA>    <NA>
#> 2          2    TRUE  <NA>    <NA>
#> 3          3    TRUE  <NA>    <NA>
#> 4          4    TRUE  <NA>    <NA>
#> 5          5    TRUE  <NA>    <NA>
#> 6          6    TRUE  <NA>    <NA>
#> 7          7    TRUE  <NA>    <NA>
#> 8          8    TRUE  <NA>    <NA>
#> 9          9    TRUE  <NA>    <NA>
#> 10        10    TRUE  <NA>    <NA>
#> 
#> $metadata
#> $metadata$correlation
#> [1] "pearson"
#> 
#> $metadata$model
#> [1] "glasso"
#> 
#> $metadata$algorithm
#> [1] "walktrap"
#> 
#> $metadata$npd
#> [1] "error"
#> 
#> $metadata$correct
#> [1] 0.5
#> 
#> $metadata$n_total
#> [1] 240
#> 
#> $metadata$n_complete
#> [1] 240
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$n_dimensions
#> [1] 2
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$repaired
#> [1] FALSE
#> 
#> $metadata$repair_max
#> [1] 0
#> 
#> $metadata$B
#> [1] 10
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$bootstrap_seed
#> [1] 42
#> 
#> 
#> attr(,"class")
#> [1] "agri_ega_boot"
```
