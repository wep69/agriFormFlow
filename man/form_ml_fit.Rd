\name{form_ml_fit}
\alias{form_ml_fit}
\title{Fit binary prediction models}
\usage{
form_ml_fit(data, outcome, predictors, event,
  engine = c("glm", "bias_reduced", "glmnet", "ctree", "ranger", "xgboost"),
  params = list(), balance = c("none", "inverse"), seed = 123L)
}
\arguments{
\item{data}{Data frame or form without survey design.}
\item{outcome}{Binary factor column.}
\item{predictors}{Explicit numeric or factor predictor columns.}
\item{event}{Explicit event category.}
\item{engine}{Prediction engine.}
\item{params}{Named tuning parameters. glmnet: alpha and lambda; ctree: mincriterion and
  minsplit; ranger: num.trees, mtry and min.node.size; xgboost: nrounds, max_depth and
  eta.}
\item{balance}{None or inverse training class frequency (glmnet, ranger, xgboost).}
\item{seed}{Random seed.}
}
\description{Fit with a training-only encoding. Missing predictors and unseen categories
  are rejected. Balancing can distort probability calibration.}
\value{An agri_ml_fit with engine, audit and feature mapping.}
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

# Example 1: logistic regression engine (no optional package needed)
fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
fit
# Example 2: categorical predictor
form_ml_fit(train, "y", c("x", "f"), "yes", engine = "glm")
# Example 3: random forest engine when ranger is available
if (requireNamespace("ranger", quietly = TRUE)) {
  form_ml_fit(train, "y", c("x", "z"), "yes", engine = "ranger",
              seed = 42)
}
}
