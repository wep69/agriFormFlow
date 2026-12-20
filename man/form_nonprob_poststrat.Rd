\name{form_nonprob_poststrat}
\alias{form_nonprob_poststrat}
\title{Post-stratify voluntary survey responses to known cell totals}
\usage{
form_nonprob_poststrat(data,outcome,stratum,population,caps=NULL)
}
\arguments{
\item{data}{Voluntary form or data frame, complete substantive block.}
\item{outcome}{Numeric outcome (0/1 for a proportion).}
\item{stratum}{One categorical cell identifier; construct joint cells explicitly.}
\item{population}{Named strictly positive numeric vector of known cell totals.}
\item{caps}{Optional weight quantile caps for descriptive sensitivity only.}
}
\description{Post-stratify voluntary survey responses to known cell totals.}
\value{An agri_nonprob object with point estimates, balance, weight diagnostics and
  sensitivity.}
\details{Requires every population cell to be observed and no sample-only cell. Assumes
  exchangeability within cells for population interpretation. No sampling standard
  errors are calculated. Caps are not recalibrated and do not replace the original
  weights.}
\seealso{Worked usage in \code{vignette("v05-complex-surveys")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
d <- data.frame(cell = sample(c("a", "b"), 80, TRUE, prob = c(0.7, 0.3)),
                y = rbinom(80, 1, 0.4))
# Example 1: post-stratify to known cell totals
form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700))
# Example 2: with a weight cap (sensitivity)
form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700), caps = 0.9)
# Example 3: continuous outcome
d$area <- rnorm(80, mean = 10, sd = 3)
form_nonprob_poststrat(d, "area", "cell", c(a = 300, b = 700))
}
