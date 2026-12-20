\name{form_missing_sensitivity}
\alias{form_missing_sensitivity}
\title{Evaluate matched continuous delta sensitivity scenarios}
\usage{
form_missing_sensitivity(data,variables,formula,deltas,family=c("binary","multinomial",
  "ordinal"),m=20L,maxit=20L,seed=123L,accept_events=FALSE)
}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{variables}{Imputation block.}
\item{formula}{Regression formula.}
\item{deltas}{Named list of named numeric vectors, with identical target variables;
  include a zero scenario.}
\item{family}{Regression family.}
\item{m,maxit,seed}{Imputation controls.}
\item{accept_events}{Explicit acknowledgement of engine events.}
}
\description{Evaluate matched continuous delta sensitivity scenarios.}
\value{Scenario estimates and failure log; no automatic preferred scenario.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 160
d <- data.frame(area = rnorm(n, 10, 3),
                advice = factor(sample(c("no", "yes"), n, TRUE),
                                levels = c("no", "yes")))
d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
                                0.8 * (d$advice == "yes")),
                            "yes", "no"), levels = c("no", "yes"))
d$area[sample(n, 16)] <- NA
d$advice[sample(n, 12)] <- NA

if (requireNamespace("mice", quietly = TRUE)) {
  # Example 1: delta sensitivity around the MAR scenario (small m
  # here; use m >= 20 for reporting)
  form_missing_sensitivity(
    d, c("area", "advice", "adoption"), adoption ~ area + advice,
    deltas = list(zero = c(area = 0), high = c(area = 1)),
    family = "binary", m = 3, maxit = 3, seed = 42,
    accept_events = TRUE)
}
}
