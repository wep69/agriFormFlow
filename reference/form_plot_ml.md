# Visualize predictive assessment

Create assessment and explanation plots.

## Usage

``` r
form_plot_ml(x, type = c("roc", "pr", "calibration", "scores",
  "importance", "shap"), language = c("en", "pt-BR"))
```

## Arguments

- x:

  Assessment or explanation object.

- type:

  Plot type.

- language:

  English or Brazilian Portuguese.

## Value

A ggplot2 object.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 160
d <- data.frame(x = rnorm(n), z = rnorm(n),
                f = factor(sample(c("a", "b"), n, TRUE)))
d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
                     "yes", "no"), levels = c("no", "yes"))
train <- d[1:120, ]; test <- d[121:160, ]

if (requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
  val <- form_ml_validate(fit, test)
  # Example 1: ROC curve
  form_plot_ml(val, "roc")
  # Example 2: calibration
  form_plot_ml(val, "calibration")
  # Example 3: precision-recall in Portuguese
  form_plot_ml(val, "pr", language = "pt-BR")
}
```
