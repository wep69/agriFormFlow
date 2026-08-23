# Calibrate complex-survey weights

Calibrate complex-survey weights

## Usage

``` r
form_survey_calibrate(
  design,
  population,
  method = c("poststratify", "rake", "linear", "raking", "logit"),
  formula = NULL,
  sample_margins = NULL,
  bounds = c(-Inf, Inf),
  partial = FALSE,
  ...
)
```

## Arguments

- design:

  An \`agri_form_design\` or survey design.

- population:

  Population totals/margins. For \`poststratify\`, use a data frame with
  factor columns and \`Freq\`. For \`rake\`, use a list of population
  margin tables/data frames. For calibration methods, use a named
  numeric vector compatible with \`survey::calibrate\`.

- method:

  \`poststratify\`, \`rake\`, \`linear\`, \`raking\`, or \`logit\`.

- formula:

  Calibration/post-stratification formula. For post-stratification it is
  inferred from population columns when omitted.

- sample_margins:

  Formula list for raking; inferred from population margins when
  omitted.

- bounds:

  Bounds passed to calibration methods.

- partial:

  Allow partial post-stratification cells.

- ...:

  Additional arguments passed to the survey backend.

## Value

An \`agri_form_design\` with calibrated survey design and provenance.

## Examples

``` r
if(requireNamespace("survey",quietly=TRUE)) {
  d <- data.frame(region=factor(c("N","N","S","S","S","N")),y=1:6,w=c(1,2,1,2,1,1))
  des <- form_design(d,weights="w")
  pop <- data.frame(region=factor(c("N","S"),levels=levels(d$region)),Freq=c(60,40))
  form_survey_calibrate(des,pop,method="poststratify")
}
#> agriFormFlow survey design
#> $weights
#> [1] "w"
#> 
#> $strata
#> NULL
#> 
#> $cluster
#> NULL
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> $calibration
#> $calibration$method
#> [1] "poststratify"
#> 
#> $calibration$formula
#> [1] "~region"
#> 
#> $calibration$time
#> [1] "2026-08-23 14:53:52 UTC"
#> 
#> 
#> survey.design object created.
if(requireNamespace("survey",quietly=TRUE)) {
  d <- data.frame(region=factor(rep(c("N","S"),5)),y=1:10,w=1)
  des <- form_design(d, weights="w")
  pop <- table(region=factor(c(rep("N",7),rep("S",3)),
                             levels=c("N","S")))
  form_survey_calibrate(des,list(pop),method="rake",sample_margins=list(~region))
}
#> agriFormFlow survey design
#> $weights
#> [1] "w"
#> 
#> $strata
#> NULL
#> 
#> $cluster
#> NULL
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> $calibration
#> $calibration$method
#> [1] "rake"
#> 
#> $calibration$formula
#> NULL
#> 
#> $calibration$time
#> [1] "2026-08-23 14:53:52 UTC"
#> 
#> 
#> survey.design object created.
if(requireNamespace("survey",quietly=TRUE)) {
  d <- data.frame(x=c(0,0,1,1,1,0),y=1:6,w=1); des<-form_design(d,weights="w")
  form_survey_calibrate(des,c(`(Intercept)`=6,x=3),method="linear",formula=~x)
}
#> agriFormFlow survey design
#> $weights
#> [1] "w"
#> 
#> $strata
#> NULL
#> 
#> $cluster
#> NULL
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> $calibration
#> $calibration$method
#> [1] "linear"
#> 
#> $calibration$formula
#> [1] "~x"
#> 
#> $calibration$time
#> [1] "2026-08-23 14:53:52 UTC"
#> 
#> 
#> survey.design object created.
```
