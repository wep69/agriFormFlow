# Predict categorical response probabilities

Predict categorical response probabilities.

## Usage

``` r
form_predict(x,newdata,mixed=c("error","conditional","zero_random"))
```

## Arguments

- x:

  Regression fit.

- newdata:

  Explicit prediction data frame or metadata-aware form.

- mixed:

  Explicit conditional or zero-random-effect prediction for binary mixed
  models.

## Value

agri_form_prediction; row positions, probabilities and aggregate mean
probabilities. No intervals.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
a <- case_data("farm_development"); b <- case_data("farm_validation")
f <- form_regression(a,adoption~extension+area_ha)
head(form_predict(f,b)$probabilities)
#>             no       yes
#> [1,] 0.5398836 0.4601164
#> [2,] 0.5263744 0.4736256
#> [3,] 0.6499351 0.3500649
#> [4,] 0.4968483 0.5031517
#> [5,] 0.5751866 0.4248134
#> [6,] 0.5913805 0.4086195
```
