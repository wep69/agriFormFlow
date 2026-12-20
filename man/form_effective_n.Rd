\name{form_effective_n}
\alias{form_effective_n}
\title{Kish effective sample size from nonnegative weights}
\usage{
form_effective_n(weights)
}
\arguments{
\item{weights}{Finite nonnegative analytic weights; at least one positive.}
}
\description{Kish effective sample size from nonnegative weights.}
\value{An agri_effective_n object with summary and methodological metadata.}
\details{Describes unequal weighting only. It is not an outcome-specific design effect,
  does not account for clustering or stratification and does not imply
  representativeness.}
\seealso{Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
form_effective_n(c(1, 1, 2, 3))$summary
}
