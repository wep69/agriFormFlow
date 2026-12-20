\name{form_plot_mca}
\alias{form_plot_mca}
\title{Publication graphics for multiple correspondence analysis}
\usage{
form_plot_mca(x, type = "categories", axes = c(1, 2),
  cloud = c("categories", "variables", "individuals"),
  inertia = c("fitted", "indicator", "Burt", "Benzecri", "Greenacre", "all"),
  top_n = NULL, min_cos2 = NULL, min_contribution = NULL,
  language = c("en", "pt-BR"), decimal_mark = NULL, repel = FALSE,
  seed = 123L, base_size = 11, style = c("bar", "lollipop"),
  group = NULL, group_ellipses = FALSE, ellipse_level = .95,
  show_individual_labels = FALSE, metric = "contribution",
  third_axis_min = .10)
}
\arguments{
\item{x}{Current MCA fit; native MCA stability result for regions; metric bootstrap
  result for uncertainty or ranking; or list of current fits for compare.}
\item{type}{categories (map alias), individuals, variables, pairs, scree, contribution,
  cos2, cos2_heatmap, eta2, v_test, regions, uncertainty, ranking, arch or compare.}
\item{axes}{Retained axis indices: one or two for maps, two for arch and regions, two to
  six for pairs, or any retained axes for diagnostics.}
\item{cloud}{Categories, variables or individuals for applicable diagnostics.}
\item{inertia}{Fitted, indicator, Burt, Benzecri, Greenacre or all for scree.}
\item{top_n}{Maximum labels per map panel or entries per axis in diagnostic plots. NULL
  keeps all. Zero hides map labels only.}
\item{min_cos2,min_contribution}{Optional label-only thresholds in fractions for
  category and individual maps.}
\item{language}{English or Brazilian Portuguese.}
\item{decimal_mark}{Period, comma or NULL for language default.}
\item{repel}{Use optional ggrepel.}
\item{seed}{Label placement seed.}
\item{base_size}{Base text size in points.}
\item{style}{Bar or lollipop diagnostics.}
\item{group}{Optional grouping vector in fitted respondent order. Names, if supplied,
  must match row names.}
\item{group_ellipses}{Descriptive group covariance ellipses, equal weights only.}
\item{ellipse_level}{Gaussian reference probability for dispersion ellipses, not a
  confidence level.}
\item{show_individual_labels}{Allow original respondent identifiers in plotted data and
  labels. Default uses sequential pseudonyms; coordinates and serialized plot
  environments may still be sensitive.}
\item{metric}{Bootstrap metric for uncertainty: contribution, cos2, eta2, v_test,
  eigenvalue, percent, indicator_percent, Burt_percent, Benzecri_percent or
  Greenacre_percent.}
\item{third_axis_min}{Descriptive threshold for third-axis fitted inertia fraction.}
}
\value{Editable ggplot with form_plot_data, form_alt_text, form_region_data and
  form_3d_assessment attributes (where applicable).}
\description{Construct publication graphics from the fitted MCA geometry and existing
  diagnostics without changing the fit.}
\details{Map scales are equal. Passive categories have no coordinates. Rare categories
  are marked, not deleted. Eta-squared coordinates are not factor scores. Adjusted
  spectra require the ordinary unweighted MCA contract of \code{mca_inertia()}.
  Greenacre percentages need not sum to 100. JCA fitted axis percentages and ordinary
  contributions are not fabricated. Variant comparison uses identical fitted data and
  active variables; separate denominators remain. Group ellipses are descriptive, and
  singular groups are skipped. Bootstrap intervals and regions condition on valid draws
  and are not coverage-calibrated. Bootstrap ranking frequencies use the original
  cutoff. Pair panels are static, and the 3D assessment is only a descriptive
  ordinary-indicator heuristic, not a renderer.}
\examples{
if (requireNamespace("ca", quietly=TRUE) && requireNamespace("ggplot2", quietly=TRUE)) {
  d <- expand.grid(a=factor(1:3),b=factor(1:2),c=factor(1:3))
  f <- mca_fit(d,method="indicator",nd=3)
  form_plot_mca(f,"scree",inertia="all")
  form_plot_mca(f,"variables")
  form_plot_mca(f,"pairs",axes=1:3,top_n=6)
}
}
