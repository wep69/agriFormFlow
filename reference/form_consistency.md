# Evaluate explicitly declared logical consistency rules

Evaluate analyst-specified consistency and applicability rules, without
changing the source data.

## Usage

``` r
form_consistency(data, rules)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- rules:

  Named list of functions receiving the masked data frame and returning
  an aligned logical vector: TRUE violation, FALSE no violation, NA not
  assessed.

## Details

Semantic absences and passive categories are masked. Applicability must
be explicitly encoded by the analyst. Rule errors stop evaluation, not
count as passing.

## Value

An agri_form_consistency object with flags, summary and n.

## Examples

``` r
d <- data.frame(area=c(2,1,NA),irrigated=c(1,3,2))
form_consistency(d,list(area=function(d) d$irrigated>d$area))
#> $flags
#>    area
#> 1 FALSE
#> 2  TRUE
#> 3    NA
#> 
#> $summary
#>   rule assessed flagged not_assessed flag_rate
#> 1 area        2       1            1       0.5
#> 
#> $n
#> [1] 3
#> 
#> attr(,"class")
#> [1] "agri_form_consistency"
```
