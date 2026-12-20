# Fit hierarchical log-linear models to multiway categorical tables

Fit hierarchical log-linear models to multiway categorical tables

## Usage

``` r
assoc_loglinear(data, formula, fit = TRUE)
```

## Arguments

- data:

  Raw data, \`agri_form_data\`, or a contingency table.

- formula:

  Hierarchical log-linear formula, for example \`~ region \* adoption +
  extension \* adoption\`.

- fit:

  Logical; if \`FALSE\`, return only the constructed multiway table.

## Value

An \`agri_loglinear\` object using \`MASS::loglm\`.

## Examples

``` r
set.seed(3)
d <- data.frame(region=factor(sample(c("N","S"),100,TRUE)),
  adopt=factor(sample(c("yes","no"),100,TRUE)),
  extension=factor(sample(c("yes","no"),100,TRUE)))
if(requireNamespace("MASS",quietly=TRUE)) assoc_loglinear(d,~region*adopt+extension*adopt)
#> Hierarchical log-linear model
#>  ~region * adopt + extension * adopt 
#> Likelihood-ratio G2 = 2.317, df = 2, p = 0.314
if(requireNamespace("MASS",quietly=TRUE)) assoc_loglinear(d,~region+adopt+extension)
#> Hierarchical log-linear model
#>  ~region + adopt + extension 
#> Likelihood-ratio G2 = 2.760, df = 4, p = 0.599
if(requireNamespace("MASS",quietly=TRUE)) assoc_loglinear(d,~region*adopt*extension,
  fit=FALSE)
#> Hierarchical log-linear model
#>  ~region * adopt * extension 
```
