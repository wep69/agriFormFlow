# Observed adjacent-wave transitions

Observed adjacent-wave transitions.

## Usage

``` r
form_transitions(data, id, time, waves, outcome, levels = NULL)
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

- levels:

  Declared category labels; factor levels used by default.

## Value

Wave-specific and pooled transition counts and probabilities. Missing
intermediate waves are never bridged. Empty origin rows have undefined
probabilities.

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
# Example 1: observed adjacent-wave transitions
tr <- form_transitions(d, "id", "wave", 1:3, "state")
tr
#> $transitions
#>     interval from_wave to_wave from  to count origin_n probability
#> 1 interval_1         1       2   no  no     6       20   0.3000000
#> 2 interval_1         1       2  yes  no     8       20   0.4000000
#> 3 interval_1         1       2   no yes    14       20   0.7000000
#> 4 interval_1         1       2  yes yes    12       20   0.6000000
#> 5 interval_2         2       3   no  no     7       14   0.5000000
#> 6 interval_2         2       3  yes  no    12       26   0.4615385
#> 7 interval_2         2       3   no yes     7       14   0.5000000
#> 8 interval_2         2       3  yes yes    14       26   0.5384615
#> 
#> $pooled
#>   interval from_wave to_wave from  to count origin_n probability
#> 1   pooled      <NA>    <NA>   no  no    13       34   0.3823529
#> 2   pooled      <NA>    <NA>  yes  no    20       46   0.4347826
#> 3   pooled      <NA>    <NA>   no yes    21       34   0.6176471
#> 4   pooled      <NA>    <NA>  yes yes    26       46   0.5652174
#> 
#> $counts
#> $counts$interval_1
#>      
#>       no yes
#>   no   6  14
#>   yes  8  12
#> 
#> $counts$interval_2
#>      
#>       no yes
#>   no   7   7
#>   yes 12  14
#> 
#> 
#> $pooled_counts
#>      
#>       no yes
#>   no  13  21
#>   yes 20  26
#> 
#> $coverage
#>              interval from_wave to_wave observed_pairs respondents
#> interval_1 interval_1         1       2             40          40
#> interval_2 interval_2         2       3             40          40
#> 
#> $metadata
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$schedule
#> [1] "1" "2" "3"
#> 
#> $metadata$estimand
#> [1] "adjacent observed pairs"
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_transition"
# Example 2: with a missing visit outcome
d$state[5] <- NA
form_transitions(d, "id", "wave", 1:3, "state")
#> $transitions
#>     interval from_wave to_wave from  to count origin_n probability
#> 1 interval_1         1       2   no  no     6       19   0.3157895
#> 2 interval_1         1       2  yes  no     8       20   0.4000000
#> 3 interval_1         1       2   no yes    13       19   0.6842105
#> 4 interval_1         1       2  yes yes    12       20   0.6000000
#> 5 interval_2         2       3   no  no     7       14   0.5000000
#> 6 interval_2         2       3  yes  no    12       25   0.4800000
#> 7 interval_2         2       3   no yes     7       14   0.5000000
#> 8 interval_2         2       3  yes yes    13       25   0.5200000
#> 
#> $pooled
#>   interval from_wave to_wave from  to count origin_n probability
#> 1   pooled      <NA>    <NA>   no  no    13       33   0.3939394
#> 2   pooled      <NA>    <NA>  yes  no    20       45   0.4444444
#> 3   pooled      <NA>    <NA>   no yes    20       33   0.6060606
#> 4   pooled      <NA>    <NA>  yes yes    25       45   0.5555556
#> 
#> $counts
#> $counts$interval_1
#>      
#>       no yes
#>   no   6  13
#>   yes  8  12
#> 
#> $counts$interval_2
#>      
#>       no yes
#>   no   7   7
#>   yes 12  13
#> 
#> 
#> $pooled_counts
#>      
#>       no yes
#>   no  13  20
#>   yes 20  25
#> 
#> $coverage
#>              interval from_wave to_wave observed_pairs respondents
#> interval_1 interval_1         1       2             39          40
#> interval_2 interval_2         2       3             39          40
#> 
#> $metadata
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$schedule
#> [1] "1" "2" "3"
#> 
#> $metadata$estimand
#> [1] "adjacent observed pairs"
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_transition"
# Example 3: explicit outcome levels
form_transitions(d, "id", "wave", 1:3, "state",
                 levels = c("no", "yes"))
#> $transitions
#>     interval from_wave to_wave from  to count origin_n probability
#> 1 interval_1         1       2   no  no     6       19   0.3157895
#> 2 interval_1         1       2  yes  no     8       20   0.4000000
#> 3 interval_1         1       2   no yes    13       19   0.6842105
#> 4 interval_1         1       2  yes yes    12       20   0.6000000
#> 5 interval_2         2       3   no  no     7       14   0.5000000
#> 6 interval_2         2       3  yes  no    12       25   0.4800000
#> 7 interval_2         2       3   no yes     7       14   0.5000000
#> 8 interval_2         2       3  yes yes    13       25   0.5200000
#> 
#> $pooled
#>   interval from_wave to_wave from  to count origin_n probability
#> 1   pooled      <NA>    <NA>   no  no    13       33   0.3939394
#> 2   pooled      <NA>    <NA>  yes  no    20       45   0.4444444
#> 3   pooled      <NA>    <NA>   no yes    20       33   0.6060606
#> 4   pooled      <NA>    <NA>  yes yes    25       45   0.5555556
#> 
#> $counts
#> $counts$interval_1
#>      
#>       no yes
#>   no   6  13
#>   yes  8  12
#> 
#> $counts$interval_2
#>      
#>       no yes
#>   no   7   7
#>   yes 12  13
#> 
#> 
#> $pooled_counts
#>      
#>       no yes
#>   no  13  20
#>   yes 20  25
#> 
#> $coverage
#>              interval from_wave to_wave observed_pairs respondents
#> interval_1 interval_1         1       2             39          40
#> interval_2 interval_2         2       3             39          40
#> 
#> $metadata
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$schedule
#> [1] "1" "2" "3"
#> 
#> $metadata$estimand
#> [1] "adjacent observed pairs"
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_transition"
```
