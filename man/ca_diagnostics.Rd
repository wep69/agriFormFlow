% Synchronized with roxygen comments in R/ca.R (03C; regenerate locally).
\name{ca_diagnostics}
\alias{ca_diagnostics}
\title{Diagnostics and interpretation quantities for correspondence analysis}
\usage{
ca_diagnostics(x, axes = seq_len(ncol(x$row$principal)), top_n = 10L,
  min_mass = NULL, min_cos2 = NULL, min_contribution = NULL,
  sparse_mass = 0.01, expected_cutoff = 5)
}
\arguments{
\item{x}{An \code{agri_ca} object fitted with the current geometry contract.}
\item{axes}{Axes to retain in contribution/cos2 tables. Unavailable axes are omitted
  with a warning; all eigenvalues remain in the eigen table.}
\item{top_n}{Maximum number of active points per ranking and axis, and cells per cell
  ranking (zero returns empty rankings).}
\item{min_mass,min_cos2,min_contribution}{Optional minimum fractions in [0,1] applied
  only to point rankings. Total and selected rankings use selected-axis cos2; axis
  rankings use axis-specific cos2. Contribution refers to the quantity being ranked.
  Ties follow input order.}
\item{sparse_mass}{Descriptive low-mass flag threshold, as a fraction.}
\item{expected_cutoff}{Descriptive low expected frequency flag threshold.}
}
\value{A list with class \code{agri_ca_diagnostics}, compatible with \code{interpret()}.
  The original diagnostic list plus row and column point/axis tables, filtered rankings,
  cell Pearson components and metadata.}
\description{Diagnostics and interpretation quantities for correspondence analysis.}
\details{Contributions and cos2 are fractions, not percentages. Full point inertia is
  mass times squared distance, even if some axes were not retained. Selected-axis
  contribution weights axes by their eigenvalues. Supplementary points have no active
  mass or contribution; undefined quantities are NA. Subset cells retain reference
  expected frequencies and have separate reference and selected shares.
  Fractional/weighted frequencies are descriptive only. Equal-share and sparsity
  thresholds are guides, not significance tests. Coordinate signs are arbitrary across
  fits; tied axes may rotate.}
\examples{
z <- ca_fit(matrix(c(20,10,8,22),2),backend="native")
ca_diagnostics(z)
ca_diagnostics(z,axes=1,top_n=2)$row_top_axes
}
