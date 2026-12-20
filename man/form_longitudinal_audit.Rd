\name{form_longitudinal_audit}
\alias{form_longitudinal_audit}
\title{Audit repeated questionnaire visits}
\usage{
form_longitudinal_audit(data, id, time, waves, outcome = NULL)
}
\arguments{
\item{data}{Long data frame or metadata-aware form.}
\item{id, time}{Names of respondent and wave columns.}
\item{waves}{All scheduled wave labels in chronological order, including unobserved
  waves.}
\item{outcome}{Name of outcome column.}
}
\description{Audit repeated questionnaire visits.}
\value{Aggregate panel and baseline follow-up counts. Absence of a record does not prove
  dropout.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
                state = factor(sample(c("no", "yes"), 120, TRUE),
                         levels = c("no", "yes")))
# Example 1: audit coverage and outcome missingness
form_longitudinal_audit(d, "id", "wave", 1:3, "state")
# Example 2: audit without an outcome
form_longitudinal_audit(d, "id", "wave", 1:3)
# Example 3: incomplete panel (one visit removed)
form_longitudinal_audit(d[-7, ], "id", "wave", 1:3, "state")
}
