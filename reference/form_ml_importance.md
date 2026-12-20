# Held-out permutation importance

Permute original variables on independent assessment rows. Correlation
complicates interpretation. No causal meaning.

## Usage

``` r
form_ml_importance(fit, newdata, B = 50L, seed = 123L)
```

## Arguments

- fit:

  Prediction fit.

- newdata:

  Independent assessment rows including outcome.

- B:

  Permutations per predictor.

- seed:

  Random seed.

## Value

An agri_ml_importance.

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
form_ml_importance(f,b,B=50,seed=123)
#> $importance
#>    variable mean_increase         sd       mc_se
#> 1 extension    0.01782211 0.01242265 0.001756828
#> 2   area_ha    0.01961579 0.01078932 0.001525841
#> 
#> $metadata
#> $metadata$B
#> [1] 50
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$baseline_log_loss
#> [1] 0.6745666
#> 
#> $metadata$assessment
#> [1] "independent rows as declared by user"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ml_importance"
```
