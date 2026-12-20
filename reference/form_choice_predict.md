# Conditional scenario probabilities

Conditional scenario probabilities.

## Usage

``` r
form_choice_predict(x, data, id, task, alternative)
```

## Arguments

- x:

  Conditional choice fit.

- data:

  Scenario data with the original attribute columns.

- id, task, alternative:

  Names identifying scenarios and available alternatives.

## Value

Conditional probabilities in input order without sampling intervals. Not
empirical market shares.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
d$benefit <- rep(c(1, 2, 4), 240)
utility <- -0.01 * d$cost + 0.6 * d$benefit +
  rnorm(nrow(d), sd = 0.5)
d$choice <- as.integer(utility == ave(utility, d$id, d$task,
                                      FUN = max))

if (requireNamespace("survival", quietly = TRUE)) {
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  # Example 1: probabilities for a new scenario task
  scenario <- data.frame(id = "scenario", task = 1L,
                         alternative = c("A", "B", "C"),
                         cost = c(100, 200, 300), benefit = c(1, 2, 4))
  form_choice_predict(fit, scenario, "id", "task", "alternative")
  # Example 2: cheaper alternative B
  scenario$cost[2] <- 120
  form_choice_predict(fit, scenario, "id", "task", "alternative")
}
#> $probabilities
#>   row scenario alternative probability
#> 1   1        1           A   0.2265489
#> 2   2        1           B   0.6582694
#> 3   3        1           C   0.1151817
#> 
#> $metadata
#> $metadata$model
#> [1] "conditional"
#> 
#> $metadata$scenario_only
#> [1] TRUE
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_prediction"
```
