\name{form_choice_predict}
\alias{form_choice_predict}
\title{Conditional scenario probabilities}
\usage{
form_choice_predict(x, data, id, task, alternative)
}
\arguments{
\item{x}{Conditional choice fit.}
\item{data}{Scenario data with the original attribute columns.}
\item{id, task, alternative}{Names identifying scenarios and available alternatives.}
}
\description{Conditional scenario probabilities.}
\value{Conditional probabilities in input order without sampling intervals. Not
  empirical market shares.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
d$benefit <- rep(c(1, 2, 4), 240)
utility <- -0.01 * d$cost + 0.6 * d$benefit +
  rnorm(nrow(d), sd = 0.5)
d$choice <- as.integer(utility == ave(utility, d$id, d$task,
                                      FUN = max))

if (requireNamespace("survival", quietly = TRUE)) {
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  # Example 1: probabilities for a new scenario task
  scenario <- data.frame(id = "scenario", task = 1L,
                         alternative = c("A", "B", "C"),
                         cost = c(100, 200, 300), benefit = c(1, 2, 4))
  form_choice_predict(fit, scenario, "id", "task", "alternative")
  # Example 2: cheaper alternative B
  scenario$cost[2] <- 120
  form_choice_predict(fit, scenario, "id", "task", "alternative")
}
}
