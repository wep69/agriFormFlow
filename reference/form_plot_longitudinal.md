# Plot longitudinal summaries

Plot longitudinal summaries.

## Usage

``` r
form_plot_longitudinal(x, language = c("en", "pt-BR"))
```

## Arguments

- x:

  Panel audit, observed/latent transitions, Markov scenario or
  longitudinal regression object.

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot object with aggregate results.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  set.seed(42)
  d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
                  state = factor(sample(c("no", "yes"), 120, TRUE),
                         levels = c("no", "yes")))
  tr <- form_transitions(d, "id", "wave", 1:3, "state")
  # Example 1: transition summary plot
  form_plot_longitudinal(tr)
  # Example 2: Portuguese labels
  form_plot_longitudinal(tr, language = "pt-BR")
}
```
