\name{form_reliability}
\alias{form_reliability}
\title{Reliability diagnostics for explicitly scored questionnaire scales}
\usage{
form_reliability(data,items,levels=list(),reverse=character(),
                             correlation=c("pearson","polychoric","tetrachoric"),
                             omega=FALSE,
                             npd=c("error","smooth"),correct=.5,B=0L,conf_level=.95,
                             seed=123L,min_success=.8)
}
\arguments{
\item{data}{Data frame or metadata-aware form without complex design.}
\item{items}{Character vector of distinct scale items.}
\item{levels}{Named list of ordered response levels; ordered factors retain their
  declared levels. Numeric Pearson items may retain original scores.}
\item{reverse}{Items to reverse using declared ordered levels, never automatically.}
\item{correlation}{Pearson, polychoric or tetrachoric.}
\item{omega}{Fit a single-factor MINRES model for standardized omega.}
\item{npd}{Error or explicitly smooth a non-positive definite correlation matrix.}
\item{correct}{Nonnegative continuity correction for empty ordinal cells.}
\item{B}{Number of independent respondent bootstrap draws; zero disables.}
\item{conf_level}{Percentile interval level.}
\item{seed}{Optional local random seed.}
\item{min_success}{Minimum successful fraction for bootstrap summaries.}
}
\description{Reliability diagnostics for explicitly scored questionnaire scales}
\value{An agri_form_reliability object with coefficients, item diagnostics, correlation
  matrices, bootstrap intervals and audit log.}
\details{Complete-case analysis on explicitly scored items; semantic absences are
  masked. Ordinal alpha and omega concern latent standardized responses, not observed
  sums. One-factor omega assumes a suitable congeneric model with uncorrelated errors.
  No validity, item deletion or sample adequacy decision follows from these
  coefficients. Bootstrap intervals are conditional on successful draws; coverage is not
  calibrated.}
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

# Example 1: reliability of an explicitly scored scale
fit <- form_reliability(items, paste0("q", 1:6))
fit
# Example 2: polychoric correlation route
form_reliability(items, paste0("q", 1:6), correlation = "polychoric")
# Example 3: bootstrap interval for the coefficients
form_reliability(items, paste0("q", 1:6), B = 50, seed = 42)
}
