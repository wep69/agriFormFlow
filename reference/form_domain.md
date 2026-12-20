# Define a valid survey-analysis domain (subpopulation)

Define a valid survey-analysis domain (subpopulation)

## Usage

``` r
form_domain(design, domain, label = NULL)
```

## Arguments

- design:

  An \`agri_form_design\` or survey design.

- domain:

  Logical vector, one-sided formula, or character expression evaluated
  in the survey variables.

- label:

  Optional descriptive domain label.

## Value

An \`agri_form_design\` retaining the parent survey design structure.

## Examples

``` r
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(system=factor(c("irrigated","rainfed","irrigated","rainfed")),y=1:4,
    w=c(1,2,1,2))
  des<-form_design(d,weights="w"); form_domain(des,~system=="irrigated")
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
#> $domain
#> $domain$label
#> [1] "~system == \"irrigated\""
#> 
#> $domain$n
#> [1] 2
#> 
#> $domain$time
#> [1] "2026-12-20 15:54:57 UTC"
#> 
#> 
#> survey.design object created.
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(system=factor(c("irrigated","rainfed","irrigated","rainfed")),y=1:4,w=1)
  des<-form_design(d,weights="w"); form_domain(des,d$system=="rainfed",
    label="Rainfed farms")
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
#> $domain
#> $domain$label
#> [1] "Rainfed farms"
#> 
#> $domain$n
#> [1] 2
#> 
#> $domain$time
#> [1] "2026-12-20 15:54:57 UTC"
#> 
#> 
#> survey.design object created.
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(region=c("N","S","N","S"),y=1:4,w=1); des<-form_design(d,weights="w")
  form_domain(des,"region == 'N'")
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
#> $domain
#> $domain$label
#> [1] "\"region == 'N'\""
#> 
#> $domain$n
#> [1] 2
#> 
#> $domain$time
#> [1] "2026-12-20 15:54:57 UTC"
#> 
#> 
#> survey.design object created.
```
