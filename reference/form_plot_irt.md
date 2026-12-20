# Item characteristic and information curves

Item characteristic and information curves.

## Usage

``` r
form_plot_irt(x, type=c("trace", "information", "test_information"), items=NULL,
  theta=seq(-4, 4, length.out=161), language=c("en", "pt-BR"))
```

## Arguments

- x:

  A converged form_irt fit.

- type:

  Category probabilities, item information or test information.

- items:

  Optional selected item names; test information uses all items.

- theta:

  Strictly increasing finite latent grid on the fitted scale.

- language:

  Output language.

## Value

An editable ggplot object with curve data.

## Details

Unidimensional curves only; information assumes local independence. No
standardization of the Rasch latent variance or confidence bands.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 300
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  # Example 1: item characteristic (trace) curves
  form_plot_irt(fit, "trace")
  # Example 2: item information
  form_plot_irt(fit, "information")
  # Example 3: test information in Portuguese
  form_plot_irt(fit, "test_information", language = "pt-BR")
}
```
