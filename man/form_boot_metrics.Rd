\name{form_boot_metrics}
\alias{form_boot_metrics}
\title{Bootstrap uncertainty of correspondence-analysis metrics}
\usage{
form_boot_metrics(x, B = 999, nd = NULL, conf_level = 0.95,
  seed = 123, workers = 1L, resampling = NULL, strata = NULL,
  psu = NULL, min_success = 0.8, top_n = 10L, sparse_prop = 0.01,
  sparse_n = 5L, gap_tol = 0.05, min_alignment = 0.5,
  keep_draws = FALSE)
}
\arguments{
\item{x}{Current ordinary count CA or unweighted non-JCA MCA fit.}
\item{B}{Number of total refits, at least two.}
\item{nd}{Number of retained axes, or NULL for all retained axes.}
\item{conf_level}{Percentile interval level.}
\item{seed}{Nonnegative integer, or NULL to consume a random seed from the caller.}
\item{workers}{Number of PSOCK workers. Parallel use requires the installed package.}
\item{resampling}{CA count-table scheme, or NULL for multinomial. Not used for MCA.}
\item{strata, psu}{Optional vectors in fitted MCA row order identifying independent
  strata and primary sampling units. Not allowed for CA or attached survey designs.}
\item{min_success}{Minimum fraction of all requested draws required per summary.}
\item{top_n}{Descriptive ranking cutoff using average ranks for ties.}
\item{sparse_prop, sparse_n}{Reference rarity thresholds, proportion and count.}
\item{gap_tol}{Relative adjacent eigenvalue gap at or below which signed axes are
  ambiguous.}
\item{min_alignment}{Minimum absolute weighted axis cosine for signed v-tests.}
\item{keep_draws}{Retain the metric-by-replicate matrix.}
}
\value{An \code{agri_boot_metrics} object with point estimates, percentile summaries,
  ranking frequencies, axis diagnostics, category omission risks, replicate logs and
  optional draws.}
\description{Estimate uncertainty of contribution, squared cosine, descriptive
  eta-squared, v-test and inertia metrics using total refits of correspondence models.}
\details{Only total refits estimate uncertainty in eigenvalues and contributions. Axis
  statistics refer to ordered eigenaxes, not Procrustes-rotated coordinates. Signed
  v-tests are withheld for ambiguous axes. Percentiles and ranking frequencies condition
  on valid draws and are not calibrated confidence or posterior probabilities.
  Stratum/cluster resampling is an unweighted with-replacement approximation, not a
  survey-weight variance estimator. Attached designs and weights are rejected. Excluding
  rare categories from rankings does not refit the geometry. Individual MCA identities
  cannot be tracked in a row bootstrap. Each replicate receives its own
  L'Ecuyer-CMRG stream; an explicit seed preserves the caller's RNG state.}
\examples{
fit <- ca_fit(matrix(c(30, 10, 12, 28), 2), backend = "native")
b <- form_boot_metrics(fit, B = 19, nd = 1, seed = 7)
b$summary
}
