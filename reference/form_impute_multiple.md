# Multiple imputation of a declared substantive block

Multiple imputation of a declared substantive block.

## Usage

``` r
form_impute_multiple(data,variables,m=20L,maxit=20L,predictor_matrix=NULL,seed=123L,
  delta=NULL,bounds=list())
```

## Arguments

- data:

  Data frame or metadata-aware form without a survey design.

- variables:

  Explicit columns for targets and predictors.

- m:

  Number of imputations (at least two).

- maxit:

  Number of FCS iterations.

- predictor_matrix:

  Optional named square binary predictor matrix.

- seed:

  Optional nonnegative integer seed.

- delta:

  Named numeric offsets for incomplete continuous variables, in original
  units; NULL assumes MAR for the imputation model.

- bounds:

  Optional named list of numeric lower and upper bounds, checked but
  never enforced by clipping.

## Value

agri_form_mi containing mids, original form, diagnostics and settings.
Contains respondent data; do not share without review.

## Details

Protected cells in selected columns block the entire analysis. Other
columns are untouched. No inference about MAR from observed patterns.
Delta uses NARFCS normal imputation within each iteration; it changes
the imputation model relative to PMM. For a matched zero-delta baseline
specify zero for the same variables. Only independent respondents
supported. Review logged events and convergence before pooling.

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
n <- 160
d <- data.frame(area = rnorm(n, 10, 3),
                advice = factor(sample(c("no", "yes"), n, TRUE),
                                levels = c("no", "yes")))
d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
                                0.8 * (d$advice == "yes")),
                            "yes", "no"), levels = c("no", "yes"))
d$area[sample(n, 16)] <- NA
d$advice[sample(n, 12)] <- NA

if (requireNamespace("mice", quietly = TRUE)) {
  # Example 1: multiple imputation of the declared block (small m
  # and maxit here; use m >= 20 for reporting)
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 3, maxit = 3, seed = 42)
  mi
  # Example 2: imputation diagnostics
  form_missing_diagnostics(d, c("area", "advice"))
}
#> $summary
#>   variable   n observed unclassified protected unclassified_prop
#> 1     area 160      144           16         0             0.100
#> 2   advice 160      148           12         0             0.075
#> 
#> $reasons
#> [1] variable Freq    
#> <0 rows> (or 0-length row.names)
#> 
#> $patterns
#>   pattern   n
#> 1      OO 133
#> 2      MO  15
#> 3      OM  11
#> 4      MM   1
#> 
#> $variables
#> [1] "area"   "advice"
#> 
#> $metadata
#> $metadata$pattern_order
#> [1] "area"   "advice"
#> 
#> $metadata$legend
#> [1] "O observed; M unclassified NA; P protected"
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_diagnostics"
```
