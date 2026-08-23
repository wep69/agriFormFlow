# Define a complex survey design

Define a complex survey design

## Usage

``` r
form_design(
  data,
  weights = NULL,
  strata = NULL,
  cluster = NULL,
  fpc = NULL,
  nest = TRUE
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- weights:

  Optional weight variable name.

- strata:

  Optional stratum variable name.

- cluster:

  Optional PSU/cluster variable name or names.

- fpc:

  Optional finite-population correction variable name or names.

- nest:

  Passed to \`survey::svydesign\`.

## Value

An \`agri_form_design\` object. If \`survey\` is installed and design
variables are supplied, it also contains a \`survey.design\` object.

## Examples

``` r
d <- data.frame(y=factor(c("a","b","a","b")), w=c(1,2,1,2), str=c(1,1,2,2), psu=1:4)
form_design(d, weights="w")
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
#> survey.design object created.
form_design(d, weights="w", strata="str", cluster="psu")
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
#> survey.design object created.
form_design(d)
#> agriFormFlow survey design
#> $weights
#> NULL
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
```
