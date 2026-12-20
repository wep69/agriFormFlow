# Convert a survey design to replicate weights

Convert a survey design to replicate weights

## Usage

``` r
form_replicate_design(
  design,
  type = c("auto", "JK1", "JKn", "BRR", "bootstrap", "subbootstrap", "mrbbootstrap",
    "Fay"),
  fay_rho = 0,
  ...
)
```

## Arguments

- design:

  An \`agri_form_design\` or survey design.

- type:

  Replicate-weight type supported by \`survey::as.svrepdesign\`.

- fay_rho:

  Fay coefficient for Fay BRR.

- ...:

  Additional arguments passed to \`survey::as.svrepdesign\`.

## Value

An \`agri_form_design\` containing an \`svyrep.design\` object.

## Examples

``` r
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(y=1:12,w=rep(1,12),str=factor(rep(1:3,each=4)),psu=rep(1:6,each=2))
  des <- form_design(d, weights="w", strata="str", cluster="psu")
  form_replicate_design(des, type="bootstrap", replicates=20)
}
#> agriFormFlow survey design
#> $weights
#> [1] "w"
#> 
#> $strata
#> [1] "str"
#> 
#> $cluster
#> [1] "psu"
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> $replicate_design
#> $replicate_design$type
#> [1] "bootstrap"
#> 
#> $replicate_design$fay_rho
#> NULL
#> 
#> $replicate_design$time
#> [1] "2026-12-20 15:58:32 UTC"
#> 
#> 
#> survey.design object created.
if(requireNamespace("survey",quietly=TRUE)) {
  d <- data.frame(y=1:10, w=1)
  des <- form_design(d, weights="w")
  form_replicate_design(des, type="bootstrap", replicates=10)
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
#> $replicate_design
#> $replicate_design$type
#> [1] "bootstrap"
#> 
#> $replicate_design$fay_rho
#> NULL
#> 
#> $replicate_design$time
#> [1] "2026-12-20 15:58:32 UTC"
#> 
#> 
#> survey.design object created.
if(requireNamespace("survey",quietly=TRUE)) {
  d<-data.frame(y=1:8,w=1); des<-form_design(d,weights="w"); form_replicate_design(des,
    type="JK1")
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
#> $replicate_design
#> $replicate_design$type
#> [1] "JK1"
#> 
#> $replicate_design$fay_rho
#> NULL
#> 
#> $replicate_design$time
#> [1] "2026-12-20 15:58:32 UTC"
#> 
#> 
#> survey.design object created.
```
