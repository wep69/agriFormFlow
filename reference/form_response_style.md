# Describe raw agreement and extreme response styles

Return unadjusted descriptive response-style metrics without flags or
reverse scoring.

## Usage

``` r
form_response_style(data, blocks, levels, agreement = list(), min_items = 3L)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- blocks:

  Named list of items in presentation order with common response
  anchors.

- levels:

  Named list of response levels in declared order.

- agreement:

  Optional named list of raw agreement labels.

- min_items:

  Minimum observed items per block, at least two.

## Value

An agri_response_quality object. Style measures are in metrics.

## Examples

``` r
d <- data.frame(a=c(1,2),b=c(1,3),c=c(1,2))
form_response_style(d,list(s=names(d)),list(s=1:3),list(s=3))
#> $metrics
#>   row_index block observed missing longstring longstring_prop       irv
#> 1         1     s        3       0          3       1.0000000 0.0000000
#> 2         2     s        3       0          1       0.3333333 0.5773503
#>   irv_normalized extreme_prop agreement_prop
#> 1      0.0000000    1.0000000      0.0000000
#> 2      0.2886751    0.3333333      0.3333333
#> 
#> $items
#>   block item observed missing floor_n ceiling_n floor_prop ceiling_prop
#> 1     s    a        2       0       1         0        0.5          0.0
#> 2     s    b        2       0       1         1        0.5          0.5
#> 3     s    c        2       0       1         0        0.5          0.0
#> 
#> $flags
#> data frame with 0 columns and 2 rows
#> 
#> $review
#>   row_index assessed flag_count review
#> 1         1        0          0     NA
#> 2         2        0          0     NA
#> 
#> $summary
#> [1] indicator    assessed     flagged      not_assessed flag_rate   
#> <0 rows> (or 0-length row.names)
#> 
#> $overview
#>   n assessed flagged not_assessed
#> 1 2        0       0            2
#> 
#> $duration
#> NULL
#> 
#> $settings
#> $settings$blocks
#> $settings$blocks$s
#> [1] "a" "b" "c"
#> 
#> 
#> $settings$levels
#> $settings$levels$s
#> [1] 1 2 3
#> 
#> 
#> $settings$agreement
#> $settings$agreement$s
#> [1] 3
#> 
#> 
#> $settings$thresholds
#> list()
#> 
#> $settings$min_items
#> [1] 3
#> 
#> $settings$duplicate_cols
#> NULL
#> 
#> $settings$duration
#> NULL
#> 
#> $settings$rule_names
#> NULL
#> 
#> 
#> attr(,"class")
#> [1] "agri_response_quality"
```
