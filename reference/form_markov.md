# Homogeneous first-order Markov scenario

Homogeneous first-order Markov scenario.

## Usage

``` r
form_markov(x, initial, steps = 3L, homogeneous = FALSE)
```

## Arguments

- x:

  Transition object.

- initial:

  Named nonnegative category probability vector summing to one.

- steps:

  Positive integer number of steps.

- homogeneous:

  Explicit acknowledgement of homogeneous transitions and equal time
  spacing.

## Value

Projected distributions including step zero and row-normalized
transition matrix. Descriptive scenario only; no forecast uncertainty.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
d <- data.frame(id = rep(1:60, each = 3), wave = rep(1:3, 60),
                state = factor(sample(c("no", "yes"), 180, TRUE,
                                      prob = c(0.6, 0.4)),
                               levels = c("no", "yes")))
tr <- form_transitions(d, "id", "wave", 1:3, "state")
# Example 1: homogeneous scenario from full non-adoption
form_markov(tr, c(no = 1, yes = 0), steps = 3, homogeneous = TRUE)
#> $matrix
#>      
#>              no       yes
#>   no  0.6093750 0.3906250
#>   yes 0.4821429 0.5178571
#> 
#> $projection
#>   step category probability
#> 1    0       no   1.0000000
#> 2    1       no   0.6093750
#> 3    2       no   0.5596749
#> 4    3       no   0.5533515
#> 5    0      yes   0.0000000
#> 6    1      yes   0.3906250
#> 7    2      yes   0.4403251
#> 8    3      yes   0.4466485
#> 
#> $metadata
#> $metadata$homogeneous
#> [1] TRUE
#> 
#> $metadata$steps
#> [1] 3
#> 
#> 
#> attr(,"class")
#> [1] "agri_markov_scenario"
# Example 2: mixed initial distribution, more steps
form_markov(tr, c(no = 0.6, yes = 0.4), steps = 5, homogeneous = TRUE)
#> $matrix
#>      
#>              no       yes
#>   no  0.6093750 0.3906250
#>   yes 0.4821429 0.5178571
#> 
#> $projection
#>    step category probability
#> 1     0       no   0.6000000
#> 2     1       no   0.5584821
#> 3     2       no   0.5531997
#> 4     3       no   0.5525276
#> 5     4       no   0.5524421
#> 6     5       no   0.5524313
#> 7     0      yes   0.4000000
#> 8     1      yes   0.4415179
#> 9     2      yes   0.4468003
#> 10    3      yes   0.4474724
#> 11    4      yes   0.4475579
#> 12    5      yes   0.4475687
#> 
#> $metadata
#> $metadata$homogeneous
#> [1] TRUE
#> 
#> $metadata$steps
#> [1] 5
#> 
#> 
#> attr(,"class")
#> [1] "agri_markov_scenario"
# Example 3: start from full adoption
form_markov(tr, c(no = 0, yes = 1), steps = 2, homogeneous = TRUE)
#> $matrix
#>      
#>              no       yes
#>   no  0.6093750 0.3906250
#>   yes 0.4821429 0.5178571
#> 
#> $projection
#>   step category probability
#> 1    0       no   0.0000000
#> 2    1       no   0.4821429
#> 3    2       no   0.5434869
#> 4    0      yes   1.0000000
#> 5    1      yes   0.5178571
#> 6    2      yes   0.4565131
#> 
#> $metadata
#> $metadata$homogeneous
#> [1] TRUE
#> 
#> $metadata$steps
#> [1] 2
#> 
#> 
#> attr(,"class")
#> [1] "agri_markov_scenario"
```
