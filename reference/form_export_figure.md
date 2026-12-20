# Export a publication figure

Export a figure to vector or raster formats.

## Usage

``` r
form_export_figure(plot, file, width = 7, height = 5, dpi = 600, overwrite =
  FALSE)
```

## Arguments

- plot:

  A ggplot object.

- file:

  Destination with pdf, svg, png, tif or tiff extension.

- width,height:

  Physical size in inches.

- dpi:

  Raster resolution in dots per inch.

- overwrite:

  Allow replacement of an existing file.

## Value

Invisibly, the path of the written file.

## Details

PDF and SVG use vector devices. SVG requires optional svglite. TIFF uses
LZW compression. The destination directory must exist. Alternate text
stays on the plot object, not embedded in the file.

## See also

Worked usage in
[`vignette("v06-correspondence-analysis")`](https://wep69.github.io/agriFormFlow/articles/v06-correspondence-analysis.md)
,
[`vignette("v07-mca")`](https://wep69.github.io/agriFormFlow/articles/v07-mca.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("ggplot2", quietly = TRUE)) {
  data(farmer_adoption)
  p <- ggplot2::ggplot(farmer_adoption,
                       ggplot2::aes(x = extension, fill = adoption)) +
    ggplot2::geom_bar(position = "fill")
  # Example 1: export a PDF figure to a temporary file
  f1 <- tempfile(fileext = ".pdf")
  form_export_figure(p, f1)
  file.exists(f1)
  # Example 2: raster export with explicit size and dpi
  f2 <- tempfile(fileext = ".png")
  form_export_figure(p, f2, width = 6, height = 4, dpi = 150)
  file.exists(f2)
  # Example 3: overwrite is explicit, never silent
  form_export_figure(p, f1, overwrite = TRUE)
  unlink(c(f1, f2))
}
```
