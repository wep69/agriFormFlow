\name{form_invariance}
\alias{form_invariance}
\title{Sequential ordinal measurement invariance}
\usage{
form_invariance(data,constructs,group,levels=list(),reverse=character(),strict=FALSE)
}
\arguments{
\item{data}{Data frame or metadata-aware form, independent respondents only.}
\item{constructs}{Named list of nonoverlapping constructs, each with at least three
  indicators and syntactic names.}
\item{group}{Grouping column; at least two complete groups.}
\item{levels}{Named list of explicitly ordered response levels; ordered factors retain
  their levels.}
\item{reverse}{Explicit reverse-scored item names.}
\item{strict}{Also fit residual equality stage.}
}
\description{Sequential ordinal measurement invariance}
\value{An agri_form_invariance result with fitted stages, log, fit indices and nested
  comparisons.}
\details{Uses semTools measEq.syntax and Wu and Estabrook (2016) identification, WLSMV,
  theta, standardized latent identification. Every item must have at least three
  declared categories present in each group. Threshold, loading and intercept
  constraints are cumulative; the optional residual stage follows. No test when degrees
  of freedom do not increase. Stops at nonconvergence or inadmissibility. Does not
  declare invariance automatically or compare latent means. No automatic partial
  invariance or survey inference.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 200
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("lavaan", quietly = TRUE)) {
  constructs <- list(Access = paste0("q", 1:3),
                     Usefulness = paste0("q", 4:6))
  # Example 1: sequential ordinal invariance across regions
  fit <- form_invariance(items, constructs, "region")
  fit
  # Example 2: plain-language summary of the stages
  interpret(fit)
}
}
