# Audit repeated questionnaire visits

Audit repeated questionnaire visits.

## Usage

``` r
form_longitudinal_audit(data, id, time, waves, outcome = NULL)
```

## Arguments

- data:

  Long data frame or metadata-aware form.

- id, time:

  Names of respondent and wave columns.

- waves:

  All scheduled wave labels in chronological order, including unobserved
  waves.

- outcome:

  Name of outcome column.

## Value

Aggregate panel and baseline follow-up counts. Absence of a record does
not prove dropout.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
                state = factor(sample(c("no", "yes"), 120, TRUE),
                         levels = c("no", "yes")))
# Example 1: audit coverage and outcome missingness
form_longitudinal_audit(d, "id", "wave", 1:3, "state")
#> $waves
#>   wave records baseline_n baseline_present outcome_observed baseline_absent
#> 1    1      40         40               40               40               0
#> 2    2      40         40               40               40               0
#> 3    3      40         40               40               40               0
#>   baseline_retention outcome_missing_given_visit
#> 1                  1                           0
#> 2                  1                           0
#> 3                  1                           0
#> 
#> $summary
#>   respondents records baseline_n complete_visits intermittent_record_gap
#> 1          40     120         40              40                       0
#>   single_visit
#> 1            0
#> 
#> $metadata
#> $metadata$schedule
#> [1] "1" "2" "3"
#> 
#> $metadata$cohort
#> [1] "observed at first scheduled wave"
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_audit"
# Example 2: audit without an outcome
form_longitudinal_audit(d, "id", "wave", 1:3)
#> $waves
#>   wave records baseline_n baseline_present outcome_observed baseline_absent
#> 1    1      40         40               40               NA               0
#> 2    2      40         40               40               NA               0
#> 3    3      40         40               40               NA               0
#>   baseline_retention outcome_missing_given_visit
#> 1                  1                          NA
#> 2                  1                          NA
#> 3                  1                          NA
#> 
#> $summary
#>   respondents records baseline_n complete_visits intermittent_record_gap
#> 1          40     120         40              40                       0
#>   single_visit
#> 1            0
#> 
#> $metadata
#> $metadata$schedule
#> [1] "1" "2" "3"
#> 
#> $metadata$cohort
#> [1] "observed at first scheduled wave"
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_audit"
# Example 3: incomplete panel (one visit removed)
form_longitudinal_audit(d[-7, ], "id", "wave", 1:3, "state")
#> $waves
#>   wave records baseline_n baseline_present outcome_observed baseline_absent
#> 1    1      39         39               39               39               0
#> 2    2      40         39               39               40               0
#> 3    3      40         39               39               40               0
#>   baseline_retention outcome_missing_given_visit
#> 1                  1                           0
#> 2                  1                           0
#> 3                  1                           0
#> 
#> $summary
#>   respondents records baseline_n complete_visits intermittent_record_gap
#> 1          40     119         39              39                       0
#>   single_visit
#> 1            0
#> 
#> $metadata
#> $metadata$schedule
#> [1] "1" "2" "3"
#> 
#> $metadata$cohort
#> [1] "observed at first scheduled wave"
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_audit"
```
