# Kish effective sample size from nonnegative weights

Kish effective sample size from nonnegative weights.

## Usage

``` r
form_effective_n(weights)
```

## Arguments

- weights:

  Finite nonnegative analytic weights; at least one positive.

## Value

An agri_effective_n object with summary and methodological metadata.

## Details

Describes unequal weighting only. It is not an outcome-specific design
effect, does not account for clustering or stratification and does not
imply representativeness.

## See also

Worked usage in
[`vignette("v05-complex-surveys")`](https://wep69.github.io/agriFormFlow/articles/v05-complex-surveys.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
form_effective_n(c(1, 1, 2, 3))$summary
#>   n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 4          4      0 3.266667 0.8166667                  1.22449
#>   max_weight_share
#> 1        0.4285714
```
