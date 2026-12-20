# Fit choice models

Fit choice models.

## Usage

``` r
form_choice(data, id, task, alternative, attributes, choice,
  model = c("conditional", "mixed", "latent_class"), random = NULL,
  classes = 2L, draws = 200L, seed = 123L, conf_level = .95)
```

## Arguments

- data:

  Long data with available alternatives only.

- id, task, alternative:

  Distinct respondent, task and alternative column names.

- attributes:

  Explicit numeric attribute columns.

- choice:

  Logical or 0/1 choice column.

- model:

  Conditional, mixed or latent class logit.

- random:

  Named normal random coefficients, mixed logit only.

- classes:

  Number of latent classes.

- draws:

  Number of simulated draws.

- seed:

  Local seed; required for heterogeneous fits.

- conf_level:

  Confidence level for conditional Wald intervals.

## Value

Engine and diagnostics. Conditional logit uses respondent-cluster
sandwich covariance. Heterogeneous models use gmnl and common
alternative labels, and require local convergence assessment.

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
  # Example 1: conditional logit choice model
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  fit
  # Example 2: design audit before fitting
  form_choice_design(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice")
}
#> $design
#>   respondents tasks alternatives parameters rank condition min_alternatives
#> 1          60   240          720          2    2  317.7857                3
#>   max_alternatives
#> 1                3
#> 
#> $attributes
#>         attribute within_task_sd varying_tasks
#> cost         cost      82.312622           240
#> benefit   benefit       1.247219           240
#> 
#> $metadata
#> $metadata$estimand
#> [1] "within-task utility differences"
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_design"
```
