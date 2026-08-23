# Treat semantic missing categories explicitly

Treat semantic missing categories explicitly

## Usage

``` r
form_missing(data, rules, strategy = c("metadata", "passive", "missing"))
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- rules:

  Named list by variable. Each variable contains named vectors such as
  \`dont_know\`, \`not_applicable\`, \`refused\`, or \`not_recorded\`.

- strategy:

  \`metadata\` converts codes to \`NA\` and records reasons; \`passive\`
  keeps labelled categories for passive/specific MCA; \`missing\`
  converts to \`NA\` without retaining reason labels.

## Value

Updated \`agri_form_data\`.

## Examples

``` r
d <- data.frame(advice=c("yes","DK","no","NAp"))
form_missing(d, list(advice=list(dont_know="DK", not_applicable="NAp")))
#> $data
#>   advice
#> 1    yes
#> 2   <NA>
#> 3     no
#> 4   <NA>
#> 
#> $dictionary
#>        variable question    type n_levels block unit
#> advice   advice     <NA> nominal        4  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#>      advice          
#> [1,] NA              
#> [2,] "dont_know"     
#> [3,] NA              
#> [4,] "not_applicable"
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
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_missing"
#> 
#> $audit_log[[1]]$strategy
#> [1] "metadata"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_missing(d, list(advice=list(dont_know="DK")), strategy="passive")
#> $data
#>        advice
#> 1         yes
#> 2 [dont_know]
#> 3          no
#> 4         NAp
#> 
#> $dictionary
#>        variable question    type n_levels block unit
#> advice   advice     <NA> nominal        4  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#>      advice     
#> [1,] NA         
#> [2,] "dont_know"
#> [3,] NA         
#> [4,] NA         
#> 
#> $passive_categories
#> [1] "advice:[dont_know]"
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_missing"
#> 
#> $audit_log[[1]]$strategy
#> [1] "passive"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_missing(d, list(advice=list(dont_know="DK")), strategy="missing")
#> $data
#>   advice
#> 1    yes
#> 2   <NA>
#> 3     no
#> 4    NAp
#> 
#> $dictionary
#>        variable question    type n_levels block unit
#> advice   advice     <NA> nominal        4  <NA> <NA>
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
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_missing"
#> 
#> $audit_log[[1]]$strategy
#> [1] "missing"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```
