# Interactive CA and MCA graphics with a static alternative

Reuse fitted geometry and bootstrap summaries in interactive
visualizations.

## Usage

``` r
form_plot_interactive(x, type = "map", axes = c(1, 2), cloud = NULL,
  min_cos2 = NULL, min_contribution = NULL, exclude_sparse = FALSE,
  top_n = 10L, language = c("en", "pt-BR"), decimal_mark = NULL,
  inertia = "fitted", metric = "contribution", third_axis_min = 0.10,
  interactive = TRUE, show_individual_labels = FALSE)
```

## Arguments

- x:

  Current CA/MCA fit, native stability object or metric bootstrap.

- type:

  Map or diagnostic type from the corresponding static plot interface,
  or uncertainty, ranking, or 3d (ordinary indicator MCA only).

- axes:

  Selected axis indices. 3d requires exactly 1:3.

- cloud:

  Cloud selector; NULL uses the method default.

- min_cos2, min_contribution:

  Fractions for displayed map points only.

- exclude_sparse:

  Hide flagged rare map points, not observations in the fit.

- top_n:

  Maximum labels or diagnostic entries per axis; NULL retains all.

- language, decimal_mark:

  Language and decimal display mark.

- inertia:

  MCA scree basis.

- metric:

  Metric for uncertainty, or contribution for ranking.

- third_axis_min:

  Descriptive minimum third-axis inertia fraction for 3d.

- interactive:

  TRUE returns plotly; FALSE returns ggplot2. Static 3d returns pairs.

- show_individual_labels:

  Opt in to individual labels. Coordinates may still be sensitive.

## Details

Filters hide points only. They do not refit or renormalize
contributions. Standalone widgets support zoom, hover and legend
toggles; threshold changes and bootstrap selection are provided in the
Shiny application. Bootstrap intervals are conditional on valid draws.
Three-dimensional plots require ordinary unweighted indicator MCA and
the documented third-axis criterion. Static pairs remain available.

## Value

A plotly widget or ggplot object.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  f <- ca_fit(matrix(c(30, 10, 12, 28), 2), backend = "native")
  form_plot_interactive(f, axes = 1, interactive = FALSE)
}
```
