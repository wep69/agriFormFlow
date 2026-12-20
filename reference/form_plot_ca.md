# Publication graphics for correspondence analysis

Construct CA maps and diagnostics without changing the fitted geometry.

## Usage

``` r
form_plot_ca(x, type = "symmetric", axes = c(1, 2),
  cloud = c("both", "rows", "columns"), top_n = NULL,
  min_cos2 = NULL, min_contribution = NULL,
  language = c("en", "pt-BR"), decimal_mark = NULL,
  repel = FALSE, seed = 123L, base_size = 11,
  cell_scope = c("reference", "selected"), style = c("bar", "lollipop"))
```

## Arguments

- x:

  Current CA fit, or adequate native CA stability result for regions.

- type:

  Map types: symmetric, rowprincipal, colprincipal, contribution_biplot
  (map aliases symmetric). Diagnostic types: scree, contribution, cos2,
  cos2_heatmap, residual, cell_contribution, regions.

- axes:

  One or two axes for maps, two for regions, or a vector for
  diagnostics.

- cloud:

  Rows, columns or both. In contribution biplots the selected cloud is
  principal and both are displayed; both defaults to rows as principal.

- top_n:

  Maximum labels per cloud or points per cloud and axis in rankings.
  NULL keeps all. Zero hides map labels.

- min_cos2,min_contribution:

  Optional map label thresholds, in fractions.

- language:

  English or Brazilian Portuguese.

- decimal_mark:

  Period, comma or NULL for language default.

- repel:

  Use optional ggrepel for map labels.

- seed:

  Label placement seed.

- base_size:

  Base text size in points.

- cell_scope:

  Reference table or selected residual block.

- style:

  Bar or lollipop rankings.

## Value

An editable ggplot with form_plot_data, form_alt_text and, for regions,
form_region_data attributes.

## Details

Map scales are equal. Cross-cloud distances are not chi-square
distances. Contribution coordinates are standard coordinates multiplied
by square-root mass. Supplementary points in the contribution-scaled
cloud are omitted. Bootstrap ellipses describe approximate dispersion
conditional on successful replicates, not calibrated confidence
coverage. Rankings and label thresholds are descriptive.

## References

Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC
Press.

## Examples

``` r
f <- ca_fit(matrix(c(30,10,5,12,35,8,7,9,40),3),backend="native")
if(requireNamespace("ggplot2",quietly=TRUE)) form_plot_ca(f,"scree")
```
