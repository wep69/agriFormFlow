\name{form_ml_validate}
\alias{form_ml_validate}
\title{Assess binary predictions}
\usage{
form_ml_validate(fit, newdata, threshold = .5, bins = 10L)
}
\arguments{
\item{fit}{Prediction fit.}
\item{newdata}{Independent assessment data with outcome.}
\item{threshold}{Fixed threshold.}
\item{bins}{Number of equal-width calibration bins.}
}
\description{Evaluate log loss, Brier, ROC AUC, average precision and threshold metrics.
  Independence must be established externally.}
\value{An agri_ml_validation.}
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

fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
# Example 1: assess on held-out farms
val <- form_ml_validate(fit, test)
val
# Example 2: different decision threshold
form_ml_validate(fit, test, threshold = 0.3)
# Example 3: fewer calibration bins
form_ml_validate(fit, test, bins = 5)
}
