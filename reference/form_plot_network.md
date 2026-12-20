# Plot psychometric networks and their diagnostics

Plot psychometric networks and their diagnostics.

## Usage

``` r
form_plot_network(x,type=c("network","centrality","intervals","stability","dimensions",
  "comembership"),language=c("en","pt-BR"),min_weight=0)
```

## Arguments

- x:

  Network, EGA or corresponding bootstrap object.

- type:

  Network map, centrality, edge intervals, case stability, dimensions or
  co-membership.

- language:

  English or Brazilian Portuguese.

- min_weight:

  Nonnegative display-only edge magnitude threshold.

## Value

A ggplot object, suitable for form_export_figure.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

if (requireNamespace("ggplot2", quietly = TRUE)) {
  net <- form_network(d, names(d), model = "pcor")
  # Example 1: network plot
  form_plot_network(net, "network")
  # Example 2: centrality
  form_plot_network(net, "centrality")
  # Example 3: hide weak edges, Portuguese labels
  form_plot_network(net, "network", language = "pt-BR",
                    min_weight = 0.1)
}
```
