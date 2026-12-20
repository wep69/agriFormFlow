# Prepare variable classes and explicit recodes

Prepare variable classes and explicit recodes

## Usage

``` r
form_prepare(
  data,
  factors = NULL,
  ordered = list(),
  numeric = NULL,
  recode = list(),
  trim = TRUE
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- factors:

  Character vector of variables to convert to factor.

- ordered:

  Named list mapping variables to ordered levels.

- numeric:

  Character vector to convert to numeric.

- recode:

  Named list of named vectors, one per variable.

- trim:

  Logical; trim surrounding white space in character columns.

## Value

Updated \`agri_form_data\`.

## Details

Protected cells and passive categories cannot be changed. Rebuild a
materialized survey design after preparation.

## Examples

``` r
d <- data.frame(size=c("small","large"), use=c("Y","N"))
form_prepare(d, factors="use")
#> $data
#>    size use
#> 1 small   Y
#> 2 large   N
#> 
#> $dictionary
#>   variable question   type n_levels block unit
#> 1     size     <NA> binary        2  <NA> <NA>
#> 2      use     <NA> binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:58:47 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_prepare"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_prepare(d, ordered=list(size=c("small","large")))
#> $data
#>    size use
#> 1 small   Y
#> 2 large   N
#> 
#> $dictionary
#>   variable question    type n_levels block unit
#> 1     size     <NA> ordinal        2  <NA> <NA>
#> 2      use     <NA>  binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:58:47 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_prepare"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_prepare(d, recode=list(use=c(Y="yes",N="no")))
#> $data
#>    size use
#> 1 small yes
#> 2 large  no
#> 
#> $dictionary
#>   variable question   type n_levels block unit
#> 1     size     <NA> binary        2  <NA> <NA>
#> 2      use     <NA> binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:58:47 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_prepare"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```
