# Willingness to pay and utility range importance

Willingness to pay and utility range importance.

## Usage

``` r
form_choice_value(x, cost, attributes = NULL, ranges = NULL, conf_level = .95)
```

## Arguments

- x:

  Conditional choice fit.

- cost:

  Name of a negative cost coefficient.

- attributes:

  Non-cost coefficient names or NULL for all.

- ranges:

  Optional named numeric nonnegative ranges for explicitly coded
  columns.

- conf_level:

  Wald confidence level.

## Value

WTP per unit and delta intervals, suppressed if cost interval reaches
zero. Importance depends on supplied ranges, not an intrinsic measure of
preference.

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
  # Example 1: willingness to pay for benefit
  form_choice_value(fit, "cost")
  # Example 2: utility range importance over declared ranges
  form_choice_value(fit, "cost", ranges = c(cost = 200, benefit = 3))
}
#> $wtp
#>   attribute estimate       se    lower    upper
#> 1   benefit 58.52314 2.157719 54.29409 62.75219
#> 
#> $importance
#>   attribute range utility_range importance
#> 1      cost   200      5.537728  0.5325247
#> 2   benefit     3      4.861279  0.4674753
#> 
#> $metadata
#> $metadata$cost
#> [1] "cost"
#> 
#> $metadata$cost_interval_excludes_zero
#> cost 
#> TRUE 
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_value"
```
