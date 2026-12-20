# Post-stratify voluntary survey responses to known cell totals

Post-stratify voluntary survey responses to known cell totals.

## Usage

``` r
form_nonprob_poststrat(data,outcome,stratum,population,caps=NULL)
```

## Arguments

- data:

  Voluntary form or data frame, complete substantive block.

- outcome:

  Numeric outcome (0/1 for a proportion).

- stratum:

  One categorical cell identifier; construct joint cells explicitly.

- population:

  Named strictly positive numeric vector of known cell totals.

- caps:

  Optional weight quantile caps for descriptive sensitivity only.

## Value

An agri_nonprob object with point estimates, balance, weight diagnostics
and sensitivity.

## Details

Requires every population cell to be observed and no sample-only cell.
Assumes exchangeability within cells for population interpretation. No
sampling standard errors are calculated. Caps are not recalibrated and
do not replace the original weights.

## See also

Worked usage in
[`vignette("v05-complex-surveys")`](https://wep69.github.io/agriFormFlow/articles/v05-complex-surveys.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
d <- data.frame(cell = sample(c("a", "b"), 80, TRUE, prob = c(0.7, 0.3)),
                y = rbinom(80, 1, 0.4))
# Example 1: post-stratify to known cell totals
form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700))
#> $estimates
#>               method  estimate se lower upper
#> 1         unweighted 0.4875000 NA    NA    NA
#> 2 poststratification 0.4484787 NA    NA    NA
#> 
#> $balance
#>   variable category        kind target    raw adjusted    raw_smd adjusted_smd
#> 1     cell        a categorical    0.3 0.6375      0.3  0.7364854 1.211353e-16
#> 2     cell        b categorical    0.7 0.3625      0.7 -0.7364854 0.000000e+00
#>   target_outside_range
#> 1                    0
#> 2                    0
#> 
#> $weight_summary
#>    n n_positive n_zero kish_ess fraction unequal_weighting_effect
#> 1 80         80      0 53.58696 0.669837                 1.492901
#>   max_weight_share
#> 1       0.02413793
#> 
#> $sensitivity
#> NULL
#> 
#> $weights
#>  [1] 24.137931 24.137931  5.882353 24.137931  5.882353  5.882353 24.137931
#>  [8]  5.882353  5.882353 24.137931  5.882353 24.137931 24.137931  5.882353
#> [15]  5.882353 24.137931 24.137931  5.882353  5.882353  5.882353 24.137931
#> [22]  5.882353 24.137931 24.137931  5.882353  5.882353  5.882353 24.137931
#> [29]  5.882353 24.137931 24.137931 24.137931  5.882353  5.882353  5.882353
#> [36] 24.137931  5.882353  5.882353 24.137931  5.882353  5.882353  5.882353
#> [43]  5.882353 24.137931  5.882353 24.137931 24.137931  5.882353 24.137931
#> [50]  5.882353  5.882353  5.882353  5.882353 24.137931  5.882353 24.137931
#> [57]  5.882353  5.882353  5.882353  5.882353  5.882353 24.137931 24.137931
#> [64]  5.882353 24.137931  5.882353  5.882353 24.137931  5.882353  5.882353
#> [71]  5.882353  5.882353  5.882353  5.882353  5.882353 24.137931  5.882353
#> [78]  5.882353  5.882353  5.882353
#> 
#> $metadata
#> $metadata$method
#> [1] "poststratification"
#> 
#> $metadata$outcome
#> [1] "y"
#> 
#> $metadata$target_N
#> [1] 1000
#> 
#> $metadata$scope
#> [1] "point estimates; no design-based inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_nonprob"
# Example 2: with a weight cap (sensitivity)
form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700), caps = 0.9)
#> $estimates
#>               method  estimate se lower upper
#> 1         unweighted 0.4875000 NA    NA    NA
#> 2 poststratification 0.4484787 NA    NA    NA
#> 
#> $balance
#>   variable category        kind target    raw adjusted    raw_smd adjusted_smd
#> 1     cell        a categorical    0.3 0.6375      0.3  0.7364854 1.211353e-16
#> 2     cell        b categorical    0.7 0.3625      0.7 -0.7364854 0.000000e+00
#>   target_outside_range
#> 1                    0
#> 2                    0
#> 
#> $weight_summary
#>    n n_positive n_zero kish_ess fraction unequal_weighting_effect
#> 1 80         80      0 53.58696 0.669837                 1.492901
#>   max_weight_share
#> 1       0.02413793
#> 
#> $sensitivity
#>   quantile      cap n_capped weighted_mean kish_ess change
#> 1      0.9 24.13793        0     0.4484787 53.58696      0
#> 
#> $weights
#>  [1] 24.137931 24.137931  5.882353 24.137931  5.882353  5.882353 24.137931
#>  [8]  5.882353  5.882353 24.137931  5.882353 24.137931 24.137931  5.882353
#> [15]  5.882353 24.137931 24.137931  5.882353  5.882353  5.882353 24.137931
#> [22]  5.882353 24.137931 24.137931  5.882353  5.882353  5.882353 24.137931
#> [29]  5.882353 24.137931 24.137931 24.137931  5.882353  5.882353  5.882353
#> [36] 24.137931  5.882353  5.882353 24.137931  5.882353  5.882353  5.882353
#> [43]  5.882353 24.137931  5.882353 24.137931 24.137931  5.882353 24.137931
#> [50]  5.882353  5.882353  5.882353  5.882353 24.137931  5.882353 24.137931
#> [57]  5.882353  5.882353  5.882353  5.882353  5.882353 24.137931 24.137931
#> [64]  5.882353 24.137931  5.882353  5.882353 24.137931  5.882353  5.882353
#> [71]  5.882353  5.882353  5.882353  5.882353  5.882353 24.137931  5.882353
#> [78]  5.882353  5.882353  5.882353
#> 
#> $metadata
#> $metadata$method
#> [1] "poststratification"
#> 
#> $metadata$outcome
#> [1] "y"
#> 
#> $metadata$target_N
#> [1] 1000
#> 
#> $metadata$scope
#> [1] "point estimates; no design-based inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_nonprob"
# Example 3: continuous outcome
d$area <- rnorm(80, mean = 10, sd = 3)
form_nonprob_poststrat(d, "area", "cell", c(a = 300, b = 700))
#> $estimates
#>               method estimate se lower upper
#> 1         unweighted 9.685671 NA    NA    NA
#> 2 poststratification 9.532374 NA    NA    NA
#> 
#> $balance
#>   variable category        kind target    raw adjusted    raw_smd adjusted_smd
#> 1     cell        a categorical    0.3 0.6375      0.3  0.7364854 1.211353e-16
#> 2     cell        b categorical    0.7 0.3625      0.7 -0.7364854 0.000000e+00
#>   target_outside_range
#> 1                    0
#> 2                    0
#> 
#> $weight_summary
#>    n n_positive n_zero kish_ess fraction unequal_weighting_effect
#> 1 80         80      0 53.58696 0.669837                 1.492901
#>   max_weight_share
#> 1       0.02413793
#> 
#> $sensitivity
#> NULL
#> 
#> $weights
#>  [1] 24.137931 24.137931  5.882353 24.137931  5.882353  5.882353 24.137931
#>  [8]  5.882353  5.882353 24.137931  5.882353 24.137931 24.137931  5.882353
#> [15]  5.882353 24.137931 24.137931  5.882353  5.882353  5.882353 24.137931
#> [22]  5.882353 24.137931 24.137931  5.882353  5.882353  5.882353 24.137931
#> [29]  5.882353 24.137931 24.137931 24.137931  5.882353  5.882353  5.882353
#> [36] 24.137931  5.882353  5.882353 24.137931  5.882353  5.882353  5.882353
#> [43]  5.882353 24.137931  5.882353 24.137931 24.137931  5.882353 24.137931
#> [50]  5.882353  5.882353  5.882353  5.882353 24.137931  5.882353 24.137931
#> [57]  5.882353  5.882353  5.882353  5.882353  5.882353 24.137931 24.137931
#> [64]  5.882353 24.137931  5.882353  5.882353 24.137931  5.882353  5.882353
#> [71]  5.882353  5.882353  5.882353  5.882353  5.882353 24.137931  5.882353
#> [78]  5.882353  5.882353  5.882353
#> 
#> $metadata
#> $metadata$method
#> [1] "poststratification"
#> 
#> $metadata$outcome
#> [1] "area"
#> 
#> $metadata$target_N
#> [1] 1000
#> 
#> $metadata$scope
#> [1] "point estimates; no design-based inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_nonprob"
```
