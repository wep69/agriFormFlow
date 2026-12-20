# Plot reliability coefficients or corrected item-total correlations

Plot reliability coefficients or corrected item-total correlations

## Usage

``` r
form_plot_reliability(x,type=c("coefficients","items"),language=c("en","pt-BR"))
```

## Arguments

- x:

  An agri_form_reliability object.

- type:

  Coefficients or items.

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot object with data and alternate text attributes.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  set.seed(32)
  z <- rnorm(100)
  d <- as.data.frame(lapply(1:4,function(i) z+rnorm(100)))
  f <- form_reliability(d,names(d))
  form_plot_reliability(f,"items")
}
```
