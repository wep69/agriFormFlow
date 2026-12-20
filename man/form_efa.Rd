\name{form_efa}
\alias{form_efa}
\title{Exploratory factor analysis and permutation parallel analysis}
\usage{
form_efa(data,items,nfactors=1L,levels=list(),reverse=character(),
  correlation=c("polychoric","tetrachoric","pearson"),
  extraction=c("minres","uls"),rotation=c("oblimin","varimax","none"),
  npd=c("error","smooth"),correct=.5,parallel_B=0L,quantile=.95,
  min_success=.8,seed=123L)
}
\arguments{
\item{data}{Data frame or metadata-aware form, independent respondents only.}
\item{items}{Distinct item names.}
\item{nfactors}{Requested factor count; never overwritten by parallel analysis.}
\item{levels}{Named list of explicitly ordered response levels; ordered factors retain
  their levels.}
\item{reverse}{Explicit reverse-scored item names.}
\item{correlation}{Correlation family. Polychoric items must have equal numbers of
  declared categories.}
\item{extraction}{MINRES or ULS via psych.}
\item{rotation}{Oblimin, varimax or none. One factor is unrotated.}
\item{npd}{Reject non-positive definite matrices or explicitly authorize smoothing.}
\item{correct}{Nonnegative continuity correction for ordinal cells.}
\item{parallel_B}{Number of independent column permutations; zero disables.}
\item{quantile}{Quantile of null reduced-matrix eigenvalues.}
\item{min_success}{Minimum successful fraction for parallel summaries.}
\item{seed}{Optional local seed.}
}
\description{Exploratory factor analysis and permutation parallel analysis}
\value{An agri_form_efa result with fit, pattern and structure loadings, communalities,
  correlations and optional parallel results.}
\details{The parallel procedure uses squared multiple correlations on the diagonal of
  the correlation matrix and independently permutes each item, preserving margins. It is
  a reduced-matrix factor retention aid, not the psych fa.parallel algorithm. Retains
  consecutive leading dimensions exceeding their null quantile as a descriptive
  suggestion. Complete cases; no survey design or automatic item deletion. EFA fit
  inference based on ordinal correlation matrices is not equivalent to WLSMV CFA. Small
  sample and sparse categories may yield unstable estimates.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
n <- 240
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("psych", quietly = TRUE)) {
  # Example 1: one-factor EFA on polychoric correlations
  fit <- form_efa(items, paste0("q", 1:6), nfactors = 1)
  fit
  # Example 2: Pearson route with varimax rotation
  form_efa(items, paste0("q", 1:6), nfactors = 2,
           correlation = "pearson", rotation = "varimax")
  # Example 3: permutation parallel analysis
  form_efa(items, paste0("q", 1:6), correlation = "pearson",
           parallel_B = 10, seed = 42)
}
}
