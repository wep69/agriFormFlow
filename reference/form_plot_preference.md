# Preference plots

Preference plots.

## Usage

``` r
form_plot_preference(x, language = c("en", "pt-BR"))
```

## Arguments

- x:

  Choice fit, prediction, value, BWS or ranking object.

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot object. WTP intervals are available only for stable cost
ratios.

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

if (requireNamespace("survival", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  # Example 1: choice coefficients
  form_plot_preference(fit)
  # Example 2: Portuguese labels
  form_plot_preference(fit, language = "pt-BR")
}
```
