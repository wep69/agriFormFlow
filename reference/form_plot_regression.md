# Plot regression calibration or scenario contrasts

Plot regression calibration or scenario contrasts.

## Usage

``` r
form_plot_regression(x,language=c("en","pt-BR"))
```

## Arguments

- x:

  Assessment, scenario contrast, or prediction result.

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot2 object.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 160
d <- data.frame(
  extension = factor(sample(c("none", "public", "private"), n, TRUE)),
  area = rnorm(n, 10, 3))
eta <- -0.5 + 0.8 * (d$extension == "public") +
  1.2 * (d$extension == "private") + 0.08 * d$area
d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
                     levels = c("no", "yes"))
d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
                             prob = c(0.3, 0.4, 0.3)),
                      levels = c("low", "mid", "high"))
d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))

if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_regression(d, adoption ~ extension + area,
                         family = "binary")
  val <- form_regression_validate(fit, d, assessment = "apparent")
  # Example 1: calibration plot
  form_plot_regression(val)
  # Example 2: Portuguese labels
  form_plot_regression(val, language = "pt-BR")
}
```
