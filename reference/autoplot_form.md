# Autoplot agriFormFlow result objects

Autoplot agriFormFlow result objects

## Usage

``` r
autoplot_form(object, type = NULL, axes = c(1, 2), ...)
```

## Arguments

- object:

  A supported agriFormFlow object.

- type:

  Plot type.

- axes:

  Axes for CA/MCA maps.

- ...:

  Additional arguments, forwarded to
  [`form_plot_ca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_ca.md)
  or
  [`form_plot_mca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_mca.md)
  for current correspondence objects.

## Value

A ggplot object.

## Examples

``` r
z <- assoc_table(data.frame(a=c("x","x","y","y"),b=c("m","m","n","m")),"a","b")
if(requireNamespace("ggplot2",quietly=TRUE)) autoplot_form(z)

if(requireNamespace("ggplot2",quietly=TRUE)) autoplot_form(z,type="observed")

if(requireNamespace("ggplot2",quietly=TRUE)) autoplot_form(z,type="contribution")
```
