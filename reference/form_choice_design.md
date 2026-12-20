# Audit a discrete choice design

Audit a discrete choice design.

## Usage

``` r
form_choice_design(data, id, task, alternative, attributes, choice = NULL)
```

## Arguments

- data:

  Long data frame or metadata-aware form with available alternatives
  only.

- id, task, alternative:

  Distinct respondent, task and alternative column names.

- attributes:

  Explicit numeric attribute columns.

- choice:

  Optional logical or 0/1 choice column.

## Value

Within-task rank, condition number and variation. Does not certify
design efficiency.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:30)
d$cost <- rep(c(100, 200, 300), 120) + rnorm(nrow(d), sd = 5)
d$benefit <- rep(c(1, 2, 4), 120)
d$choice <- as.integer(d$alternative == "B")
# Example 1: audit the design before fitting
form_choice_design(d, "id", "task", "alternative",
                   c("cost", "benefit"), "choice")
#> $design
#>   respondents tasks alternatives parameters rank condition min_alternatives
#> 1          30   120          360          2    2  337.9492                3
#>   max_alternatives
#> 1                3
#> 
#> $attributes
#>         attribute within_task_sd varying_tasks
#> cost         cost      81.798123           120
#> benefit   benefit       1.247219           120
#> 
#> $metadata
#> $metadata$estimand
#> [1] "within-task utility differences"
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_design"
# Example 2: audit without observed choices
form_choice_design(d, "id", "task", "alternative", c("cost", "benefit"))
#> $design
#>   respondents tasks alternatives parameters rank condition min_alternatives
#> 1          30   120          360          2    2  337.9492                3
#>   max_alternatives
#> 1                3
#> 
#> $attributes
#>         attribute within_task_sd varying_tasks
#> cost         cost      81.798123           120
#> benefit   benefit       1.247219           120
#> 
#> $metadata
#> $metadata$estimand
#> [1] "within-task utility differences"
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_design"
# Example 3: single-attribute design
form_choice_design(d, "id", "task", "alternative", "cost", "choice")
#> $design
#>   respondents tasks alternatives parameters rank condition min_alternatives
#> 1          30   120          360          1    1         1                3
#>   max_alternatives
#> 1                3
#> 
#> $attributes
#>      attribute within_task_sd varying_tasks
#> cost      cost       81.79812           120
#> 
#> $metadata
#> $metadata$estimand
#> [1] "within-task utility differences"
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_design"
```
