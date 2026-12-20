\name{form_transitions}
\alias{form_transitions}
\title{Observed adjacent-wave transitions}
\usage{
form_transitions(data, id, time, waves, outcome, levels = NULL)
}
\arguments{
\item{data}{Long data frame or metadata-aware form.}
\item{id, time}{Names of respondent and wave columns.}
\item{waves}{All scheduled wave labels in chronological order, including unobserved
  waves.}
\item{outcome}{Name of outcome column.}
\item{levels}{Declared category labels; factor levels used by default.}
}
\description{Observed adjacent-wave transitions.}
\value{Wave-specific and pooled transition counts and probabilities. Missing
  intermediate waves are never bridged. Empty origin rows have undefined probabilities.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
                state = factor(sample(c("no", "yes"), 120, TRUE),
                         levels = c("no", "yes")))
# Example 1: observed adjacent-wave transitions
tr <- form_transitions(d, "id", "wave", 1:3, "state")
tr
# Example 2: with a missing visit outcome
d$state[5] <- NA
form_transitions(d, "id", "wave", 1:3, "state")
# Example 3: explicit outcome levels
form_transitions(d, "id", "wave", 1:3, "state",
                 levels = c("no", "yes"))
}
