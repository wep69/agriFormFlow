\name{form_plot_ca}
\alias{form_plot_ca}
\title{Publication graphics for correspondence analysis}
\usage{
form_plot_ca(x, type = "symmetric", axes = c(1, 2),
  cloud = c("both", "rows", "columns"), top_n = NULL,
  min_cos2 = NULL, min_contribution = NULL,
  language = c("en", "pt-BR"), decimal_mark = NULL,
  repel = FALSE, seed = 123L, base_size = 11,
  cell_scope = c("reference", "selected"), style = c("bar", "lollipop"))
}
\arguments{
\item{x}{Current CA fit, or adequate native CA stability result for regions.}
\item{type}{Map types: symmetric, rowprincipal, colprincipal, contribution_biplot (map
  aliases symmetric). Diagnostic types: scree, contribution, cos2, cos2_heatmap,
  residual, cell_contribution, regions.}
\item{axes}{One or two axes for maps, two for regions, or a vector for diagnostics.}
\item{cloud}{Rows, columns or both. In contribution biplots the selected cloud is
  principal and both are displayed; both defaults to rows as principal.}
\item{top_n}{Maximum labels per cloud or points per cloud and axis in rankings. NULL
  keeps all. Zero hides map labels.}
\item{min_cos2,min_contribution}{Optional map label thresholds, in fractions.}
\item{language}{English or Brazilian Portuguese.}
\item{decimal_mark}{Period, comma or NULL for language default.}
\item{repel}{Use optional ggrepel for map labels.}
\item{seed}{Label placement seed.}
\item{base_size}{Base text size in points.}
\item{cell_scope}{Reference table or selected residual block.}
\item{style}{Bar or lollipop rankings.}
}
\value{An editable ggplot with form_plot_data, form_alt_text and, for regions,
  form_region_data attributes.}
\description{Construct CA maps and diagnostics without changing the fitted geometry.}
\details{Map scales are equal. Cross-cloud distances are not chi-square distances.
  Contribution coordinates are standard coordinates multiplied by square-root mass.
  Supplementary points in the contribution-scaled cloud are omitted. Bootstrap ellipses
  describe approximate dispersion conditional on successful replicates, not calibrated
  confidence coverage. Rankings and label thresholds are descriptive.}
\references{Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC Press.}
\examples{
f <- ca_fit(matrix(c(30,10,5,12,35,8,7,9,40),3),backend="native")
if(requireNamespace("ggplot2",quietly=TRUE)) form_plot_ca(f,"scree")
}
