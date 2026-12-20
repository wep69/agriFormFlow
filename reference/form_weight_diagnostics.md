# Diagnose complex-survey weights and effective sample size

Diagnose complex-survey weights and effective sample size

## Usage

``` r
form_weight_diagnostics(design, trimming = NULL)
```

## Arguments

- design:

  An \`agri_form_design\` or survey design.

- trimming:

  Optional upper quantiles (for example \`.99\`, \`.975\`) used only for
  a sensitivity table. Weights are never modified by this function.

## Value

An \`agri_weight_diagnostics\` object.

## Examples

``` r
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(y=1:8,w=c(1,1,1,2,2,4,7,10)); form_weight_diagnostics(form_design(d,
    weights="w"))
}
#> Survey-weight diagnostics
#>  raw_n sum_weights min q1 median mean   q3 max cv_weights kish_ess ess_ratio
#>      8          28   1  1      2  3.5 4.75  10  0.9537405 4.454545 0.5568182
#>  kish_design_effect design_df
#>            1.795918         7
if(requireNamespace("survey",quietly=TRUE)) {
  d <- data.frame(y=1:8, w=c(1,1,1,2,2,4,7,10))
  des <- form_design(d, weights="w")
  form_weight_diagnostics(des, trimming=c(.95,.90))
}
#> Survey-weight diagnostics
#>  raw_n sum_weights min q1 median mean   q3 max cv_weights kish_ess ess_ratio
#>      8          28   1  1      2  3.5 4.75  10  0.9537405 4.454545 0.5568182
#>  kish_design_effect design_df
#>            1.795918         7
#> Sensitivity only (weights not modified):
#>  upper_quantile  cap percent_capped kish_ess ess_ratio kish_design_effect
#>            0.95 8.95           12.5 4.652728 0.5815910           1.719421
#>            0.90 7.90           12.5 4.846543 0.6058179           1.650661
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(y=1:6,w=rep(1,6)); form_weight_diagnostics(form_design(d,weights="w"))
}
#> Survey-weight diagnostics
#>  raw_n sum_weights min q1 median mean q3 max cv_weights kish_ess ess_ratio
#>      6           6   1  1      1    1  1   1          0        6         1
#>  kish_design_effect design_df
#>                   1         5
```
