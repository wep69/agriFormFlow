# Descriptive questionnaire response quality diagnostics

Compute complementary descriptive screening indicators without excluding
respondents.

## Usage

``` r
form_response_quality(data, blocks, levels, agreement = list(),
  duration = NULL, duplicate_cols = NULL, rules = list(),
  thresholds = list(), min_items = 3L)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- blocks:

  Named list of item names in actual presentation order, with common
  response anchors within each block.

- levels:

  Named list of ordered response labels for each block, including
  unobserved legitimate levels.

- agreement:

  Optional named list of raw agreement labels for agreement-format
  blocks.

- duration:

  Optional numeric duration column in seconds.

- duplicate_cols:

  Explicit columns for exact complete-response duplicate candidates.

- rules:

  Optional named consistency functions, as in
  [`form_consistency()`](https://wep69.github.io/agriFormFlow/reference/form_consistency.md).

- thresholds:

  Optional named thresholds: longstring_prop, irv_max (normalized SD),
  extreme_prop, agreement_prop, min_seconds (strict lower bound). No
  default classification thresholds.

- min_items:

  Minimum observed item count per block, at least two.

## Details

Semantic absences and passive categories are masked. Missing responses
break runs. Longstring proportion uses observed count. IRV is sample SD
of equally spaced raw codes, normalized by the scale range for
thresholds. Extreme and agreement proportions use observed denominators;
neither is trait-adjusted. Floor and ceiling are item-level response
proportions. Identical complete records may be genuine. No survey
inference. Review thresholds are not validated classifiers. Individual
tables require explicit opt-in when exported with form_table().

## Value

An agri_response_quality object with metrics, items, flags, review,
summary, overview, duration and settings.

## References

Ward, M. K. and Meade, A. W. (2023). Dealing with careless responding in
survey data: prevention, identification, and recommended best practices.
Annual Review of Psychology, 74, 577-596.
[doi:10.1146/annurev-psych-040422-045007](https://doi.org/10.1146/annurev-psych-040422-045007)
.

## Examples

``` r
d <- data.frame(a=c(1,2,3),b=c(1,3,2),c=c(1,2,1))
form_response_quality(d,list(scale=c("a","b","c")),
  list(scale=1:3),thresholds=list(longstring_prop=1))
#> $metrics
#>   row_index block observed missing longstring longstring_prop       irv
#> 1         1 scale        3       0          3       1.0000000 0.0000000
#> 2         2 scale        3       0          1       0.3333333 0.5773503
#> 3         3 scale        3       0          1       0.3333333 1.0000000
#>   irv_normalized extreme_prop agreement_prop
#> 1      0.0000000    1.0000000             NA
#> 2      0.2886751    0.3333333             NA
#> 3      0.5000000    0.6666667             NA
#> 
#> $items
#>   block item observed missing floor_n ceiling_n floor_prop ceiling_prop
#> 1 scale    a        3       0       1         1  0.3333333    0.3333333
#> 2 scale    b        3       0       1         1  0.3333333    0.3333333
#> 3 scale    c        3       0       2         0  0.6666667    0.0000000
#> 
#> $flags
#>   scale::longstring
#> 1              TRUE
#> 2             FALSE
#> 3             FALSE
#> 
#> $review
#>   row_index assessed flag_count review
#> 1         1        1          1   TRUE
#> 2         2        1          0  FALSE
#> 3         3        1          0  FALSE
#> 
#> $summary
#>           indicator assessed flagged not_assessed flag_rate
#> 1 scale::longstring        3       1            0 0.3333333
#> 
#> $overview
#>   n assessed flagged not_assessed
#> 1 3        3       1            0
#> 
#> $duration
#> NULL
#> 
#> $settings
#> $settings$blocks
#> $settings$blocks$scale
#> [1] "a" "b" "c"
#> 
#> 
#> $settings$levels
#> $settings$levels$scale
#> [1] 1 2 3
#> 
#> 
#> $settings$agreement
#> list()
#> 
#> $settings$thresholds
#> $settings$thresholds$longstring_prop
#> [1] 1
#> 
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
