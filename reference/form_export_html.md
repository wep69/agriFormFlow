# Save an interactive plot as a self-contained HTML file

Export via htmlwidgets with local Pandoc; no fallback to external
resources.

## Usage

``` r
form_export_html(plot, file, overwrite = FALSE)
```

## Arguments

- plot:

  Plotly widget returned by form_plot_interactive.

- file:

  Destination HTML filename.

- overwrite:

  Allow replacement of an existing file.

## Value

Destination path, invisibly.

## Details

The exported document includes the plotted values. Do not share
sensitive respondent coordinates or labels without authorization.
Browser and offline behavior require local validation.

## See also

Worked usage in
[`vignette("v13-reporting-interface")`](https://wep69.github.io/agriFormFlow/articles/v13-reporting-interface.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("plotly", quietly = TRUE) &&
    requireNamespace("htmlwidgets", quietly = TRUE)) {
  data(soil_practices)
  fit <- mca_fit(soil_practices,
                 active = c("soil_testing", "fertilizer_plan", "liming",
                            "cover_crop", "no_till"))
  w <- form_plot_interactive(fit)
  # Example 1: save the interactive map as self-contained HTML
  f <- tempfile(fileext = ".html")
  form_export_html(w, f)
  file.exists(f)
  # Example 2: explicit overwrite
  form_export_html(w, f, overwrite = TRUE)
  unlink(f)
}
```
