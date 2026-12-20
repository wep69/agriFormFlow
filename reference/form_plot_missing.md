# Plot missingness, chain traces or delta sensitivity

Plot missingness, chain traces or delta sensitivity.

## Usage

``` r
form_plot_missing(x,language=c("en","pt-BR"))
```

## Arguments

- x:

  Missing diagnostics, MI or sensitivity result.

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot2 object.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 160
d <- data.frame(area = rnorm(n, 10, 3),
                advice = factor(sample(c("no", "yes"), n, TRUE),
                                levels = c("no", "yes")))
d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
                                0.8 * (d$advice == "yes")),
                            "yes", "no"), levels = c("no", "yes"))
d$area[sample(n, 16)] <- NA
d$advice[sample(n, 12)] <- NA

if (requireNamespace("mice", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 3, maxit = 3, seed = 42)
  # Example 1: imputation diagnostics plot
  form_plot_missing(mi)
  # Example 2: Portuguese labels
  form_plot_missing(mi, language = "pt-BR")
}
```
