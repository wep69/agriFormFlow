\name{form_ml_cv}
\alias{form_ml_cv}
\title{Compare fixed or nested prediction procedures}
\usage{
form_ml_cv(data, outcome, predictors, event, candidates,
  k = 5L, inner_k = NULL, group = NULL, seed = 123L, threshold = .5)
}
\arguments{
\item{data}{Data frame or form.}
\item{outcome}{Binary factor column.}
\item{predictors}{Explicit predictors excluding group identifiers.}
\item{event}{Event category.}
\item{candidates}{Named list of engine specifications; each contains engine, optional
  params and balance.}
\item{k, inner_k}{Outer and inner fold counts; NULL inner count uses fixed candidates,
  one per engine.}
\item{group}{Optional grouping column.}
\item{seed}{Random seed.}
\item{threshold}{Fixed decision threshold.}
}
\description{Choose candidates per engine by inner log loss; score only complete outer
  predictions. No automatic final refit. Overall winner selection needs independent
  assessment.}
\value{An agri_ml_cv with metrics, folds, tuning and logs.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 160
d <- data.frame(x = rnorm(n), z = rnorm(n),
                f = factor(sample(c("a", "b"), n, TRUE)))
d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
                     "yes", "no"), levels = c("no", "yes"))
train <- d[1:120, ]; test <- d[121:160, ]

# Example 1: grouped cross-validation of a fixed procedure
d$id <- rep(1:40, each = 4)
cv <- form_ml_cv(d, "y", c("x", "z"), "yes",
                 list(logistic = list(engine = "glm")),
                 k = 4, group = "id", seed = 42)
cv
# Example 2: ungrouped folds
form_ml_cv(d, "y", c("x", "z"), "yes",
           list(logistic = list(engine = "glm")), k = 4, seed = 42)
# Example 3: nested CV when comparing candidates
form_ml_cv(d, "y", c("x", "z"), "yes",
           list(logistic = list(engine = "glm"),
                logistic_b = list(engine = "glm")),
           k = 3, inner_k = 3, group = "id", seed = 42)
}
