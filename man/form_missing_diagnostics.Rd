\name{form_missing_diagnostics}
\alias{form_missing_diagnostics}
\title{Describe observed and protected missingness}
\usage{
form_missing_diagnostics(data,variables=NULL)
}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{variables}{Selected columns; NULL means all.}
}
\description{Describe observed and protected missingness.}
\value{Aggregate counts, reason counts and patterns; no mechanism test.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
data(missing_questionnaire)
# Example 1: all variables
form_missing_diagnostics(missing_questionnaire)
# Example 2: a declared subset
form_missing_diagnostics(missing_questionnaire,
                         c("soil_advice", "credit_access"))
# Example 3: simulated data with plain NA
set.seed(42)
d <- data.frame(a = rnorm(50), b = sample(c("x", "y"), 50, TRUE))
d$a[c(2, 7)] <- NA
form_missing_diagnostics(d)
}
