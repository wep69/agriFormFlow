# Composite reliability from an already fitted CFA model

Composite reliability from an already fitted CFA model

## Usage

``` r
form_composite_reliability(fit,ordinal_scale=TRUE)
```

## Arguments

- fit:

  Converged admissible single-level single-group lavaan CFA fit.

- ordinal_scale:

  Use observed ordinal response scale (TRUE) or latent response scale
  (FALSE).

## Value

An agri_composite_reliability object. No model is fitted or modified.

## Details

Uses semTools compRelSEM with congeneric loadings; validity and
suitability of the CFA must be assessed separately. Mixed indicator
types within a factor are not supported by the ordinal correction.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("lavaan", quietly = TRUE) && requireNamespace("semTools", quietly = TRUE)) {
  source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
  d <- case_data("scale_confirmation")
  f <- form_cfa(d,case_constructs,reverse=c("q4","q8"),validity=FALSE)
  form_composite_reliability(f$fit,ordinal_scale=TRUE)
}
#> $coefficients
#>    construct  estimate
#> 1     Access 0.8034057
#> 2 Usefulness 0.8159468
#> 
#> $metadata
#> $metadata$engine
#> [1] "semTools::compRelSEM"
#> 
#> $metadata$ordinal_scale
#> [1] TRUE
#> 
#> 
#> attr(,"class")
#> [1] "agri_composite_reliability"
```
