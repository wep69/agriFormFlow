\name{form_network_boot}
\alias{form_network_boot}
\title{Bootstrap edge accuracy and case-deletion centrality stability}
\usage{
form_network_boot(x,B=500L,conf_level=.95,drop=c(.1,.3,.5),min_success=.8,seed=123L)
}
\arguments{
\item{x}{A form_network result.}
\item{B}{Number of independent replicates per scheme.}
\item{conf_level}{Percentile interval level.}
\item{drop}{Fractions of cases deleted without replacement; empty disables case deletion.}
\item{min_success}{Minimum fraction of successful fits for summaries.}
\item{seed}{Optional local seed.}
}
\description{Bootstrap edge accuracy and case-deletion centrality stability.}
\value{An agri_network_boot with edge intervals, selection frequencies, case-deletion
  correlations and replicate logs.}
\details{Refits the identical estimator. Percentile intervals of selected/shrunken edges
  are descriptive, not calibrated post-selection inference. Case-deletion correlation
  quantiles are not a formal CS coefficient. Undefined correlations and failed draws
  remain explicit.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

net <- form_network(d, names(d), model = "pcor")
# Example 1: bootstrap edge accuracy (small B here; use B >= 500
# for reporting)
form_network_boot(net, B = 20, seed = 42)
}
