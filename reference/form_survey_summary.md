# Design-aware summaries for complex agricultural surveys

Design-aware summaries for complex agricultural surveys

## Usage

``` r
form_survey_summary(design, variables, conf_level = 0.95)
```

## Arguments

- design:

  An \`agri_form_design\` or \`survey.design\` object.

- variables:

  Variables to summarize.

- conf_level:

  Confidence level.

## Value

An \`agri_survey_summary\` object with estimates and confidence
intervals.

## Examples

``` r
d <- data.frame(region=factor(rep(c("N","S"),each=10)),
  adopt=factor(sample(c("yes","no"),20,TRUE)), area=1:20,
  w=runif(20,.5,2))
if (requireNamespace("survey", quietly=TRUE)) {
  des <- form_design(d, weights="w")
  form_survey_summary(des, c("adopt","area"))
}
#> Design-aware survey summary
#>  variable category   estimate        se   conf_low  conf_high
#>     adopt       no  0.7104501 0.1027102 0.50914176  0.9117585
#>     adopt      yes  0.2895499 0.1027102 0.08824148  0.4908582
#>      area     <NA> 10.3453243 1.1709900 8.05022614 12.6404224
if (requireNamespace("survey", quietly=TRUE)) {
  des <- form_design(d, weights="w")
  form_survey_summary(des, "adopt", conf_level=.90)
}
#> Design-aware survey summary
#>  variable category  estimate        se  conf_low conf_high
#>     adopt       no 0.7104501 0.1027102 0.5415068 0.8793935
#>     adopt      yes 0.2895499 0.1027102 0.1206065 0.4584932
if (requireNamespace("survey", quietly=TRUE)) {
  form_survey_summary(survey::svydesign(~1, data=d), "area")
}
#> Warning: No weights or probabilities supplied, assuming equal probability
#> Design-aware survey summary
#>  variable category estimate       se conf_low conf_high
#>      area       NA     10.5 1.322876 7.907211  13.09279
```
