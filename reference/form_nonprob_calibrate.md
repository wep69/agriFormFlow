# Calibrate voluntary survey weights to known auxiliary totals

Calibrate voluntary survey weights to known auxiliary totals.

## Usage

``` r
form_nonprob_calibrate(data,outcome,formula,population,method=c("raking","linear"),
  caps=NULL,tolerance=1e-6)
```

## Arguments

- data:

  Voluntary form or data frame.

- outcome:

  Numeric outcome column (0/1 for a proportion).

- formula:

  One-sided calibration formula of named covariates.

- population:

  Named numeric totals of model-matrix columns, including intercept.

- method:

  Calibration distance, raking or linear.

- caps:

  Optional quantile caps for descriptive weight sensitivity.

- tolerance:

  Relative tolerance for checking reproduced totals.

## Value

An agri_nonprob object; point estimates only.

## Details

Uses survey::calibrate with unit starting weights solely as a
computational device. It does not turn voluntary data into a probability
sample. Negative, zero or nonconverged weights are rejected. No design
standard errors are reported.

## See also

Worked usage in
[`vignette("v05-complex-surveys")`](https://wep69.github.io/agriFormFlow/articles/v05-complex-surveys.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("survey", quietly = TRUE)) {
  d <- data.frame(adoption=c(0,0,1,1), region=factor(c("A","A","A","B")))
  form_nonprob_calibrate(d,"adoption",~region,
    c("(Intercept)"=100,regionB=70),method="raking")
}
#> $estimates
#>               method estimate se lower upper
#> 1         unweighted      0.5 NA    NA    NA
#> 2 calibration_raking      0.8 NA    NA    NA
#> 
#> $balance
#>          term target raw adjusted      residual
#> 1 (Intercept)    100 100      100  1.442423e-06
#> 2     regionB     70  25       70 -1.421085e-14
#> 
#> $weight_summary
#>   n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 4          4      0 1.923077 0.4807692                     2.08
#>   max_weight_share
#> 1              0.7
#> 
#> $sensitivity
#> NULL
#> 
#> $weights
#> [1] 10 10 10 70
#> 
#> $metadata
#> $metadata$method
#> [1] "raking"
#> 
#> $metadata$outcome
#> [1] "adoption"
#> 
#> $metadata$target_N
#> [1] 100
#> 
#> $metadata$tolerance
#> [1] 1e-06
#> 
#> $metadata$scope
#> [1] "calibration point estimates; no design-based inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_nonprob"
```
