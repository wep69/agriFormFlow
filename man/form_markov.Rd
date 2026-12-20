\name{form_markov}
\alias{form_markov}
\title{Homogeneous first-order Markov scenario}
\usage{
form_markov(x, initial, steps = 3L, homogeneous = FALSE)
}
\arguments{
\item{x}{Transition object.}
\item{initial}{Named nonnegative category probability vector summing to one.}
\item{steps}{Positive integer number of steps.}
\item{homogeneous}{Explicit acknowledgement of homogeneous transitions and equal time
  spacing.}
}
\description{Homogeneous first-order Markov scenario.}
\value{Projected distributions including step zero and row-normalized transition matrix.
  Descriptive scenario only; no forecast uncertainty.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
d <- data.frame(id = rep(1:60, each = 3), wave = rep(1:3, 60),
                state = factor(sample(c("no", "yes"), 180, TRUE,
                                      prob = c(0.6, 0.4)),
                               levels = c("no", "yes")))
tr <- form_transitions(d, "id", "wave", 1:3, "state")
# Example 1: homogeneous scenario from full non-adoption
form_markov(tr, c(no = 1, yes = 0), steps = 3, homogeneous = TRUE)
# Example 2: mixed initial distribution, more steps
form_markov(tr, c(no = 0.6, yes = 0.4), steps = 5, homogeneous = TRUE)
# Example 3: start from full adoption
form_markov(tr, c(no = 0, yes = 1), steps = 2, homogeneous = TRUE)
}
