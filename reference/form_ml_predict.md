# Predict event probabilities

Apply the fixed training schema.

## Usage

``` r
form_ml_predict(fit, newdata)
```

## Arguments

- fit:

  Prediction fit.

- newdata:

  New complete predictor data.

## Value

Numeric probabilities in input row order.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
a <- case_data("farm_development"); b <- case_data("farm_validation")
f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes")
head(form_ml_predict(f,b))
#> [1] 0.4601164 0.4736256 0.3500649 0.5031517 0.4248134 0.4086195
```
