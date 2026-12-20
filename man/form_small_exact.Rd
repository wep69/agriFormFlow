\name{form_small_exact}
\alias{form_small_exact}
\title{Conditional exact or Monte Carlo independence test for integer counts}
\usage{
form_small_exact(table, method = c("exact", "montecarlo"),
  B = 9999L, seed = 123L, conf_level = .95, workspace = 200000L)
}
\arguments{
\item{table}{Two-dimensional nonnegative integer count table with positive margins.}
\item{method}{Exact Fisher test or conditional Monte Carlo Fisher test.}
\item{B}{Number of simulated tables for Monte Carlo (at least 99).}
\item{seed}{Optional nonnegative integer seed.}
\item{conf_level}{Confidence level for exact 2 by 2 odds ratio interval.}
\item{workspace}{Fisher exact workspace in units specified by stats::fisher.test.}
}
\description{Conditional exact or Monte Carlo independence test for integer counts.}
\value{agri_small_exact with test summary, observed and expected counts.}
\details{Independent sampling units, fixed-margin conditional null. Not for weighted,
  paired, clustered or structurally constrained cells. No silent fallback. For Monte
  Carlo the p-value uses (b+1)/(B+1); reported MCSE is a plug-in approximation. Exact 2
  by 2 odds ratio is conditional, not the cross-product ratio.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")} ,
  \code{vignette("v14-validation")}. Follow the prerequisites and inspect the
  diagnostics; some chunks require optional packages or prior chunks.}
\examples{
# Example 1: Fisher exact test on a small 2x2 table
tab <- matrix(c(1, 9, 11, 3), nrow = 2)
form_small_exact(tab)
# Example 2: exact test on a 2x3 table
tab2 <- matrix(c(4, 1, 2, 6, 5, 3), nrow = 2)
form_small_exact(tab2)
# Example 3: Monte Carlo route for larger tables, fixed seed
form_small_exact(tab2, method = "montecarlo", B = 999, seed = 42)
}
