\name{form_regression_validate}
\alias{form_regression_validate}
\title{Evaluate probabilities on explicitly supplied assessment data}
\usage{
form_regression_validate(x,newdata,assessment=c("apparent","external"),bins=10L,
  mixed=c("error","conditional","zero_random"))
}
\arguments{
\item{x}{Regression fit.}
\item{newdata}{Assessment data containing observed response.}
\item{assessment}{Declare apparent or external assessment; external independence is
  analyst responsibility. Defaults to apparent.}
\item{bins}{Number of equal-width one-versus-rest calibration bins.}
\item{mixed}{Mixed prediction estimand.}
}
\description{Evaluate probabilities on explicitly supplied assessment data.}
\value{agri_form_reg_validation with multiclass Brier score, log loss, accuracy and
  calibration table. Unweighted descriptive evaluation.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 160
d <- data.frame(
  extension = factor(sample(c("none", "public", "private"), n, TRUE)),
  area = rnorm(n, 10, 3))
eta <- -0.5 + 0.8 * (d$extension == "public") +
  1.2 * (d$extension == "private") + 0.08 * d$area
d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
                     levels = c("no", "yes"))
d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
                             prob = c(0.3, 0.4, 0.3)),
                      levels = c("low", "mid", "high"))
d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))

fit <- form_regression(d, adoption ~ extension + area, family = "binary")
# Example 1: apparent (in-sample) assessment, declared as such
val <- form_regression_validate(fit, d, assessment = "apparent")
val
# Example 2: external assessment on new simulated farms
set.seed(7)
new <- d[sample(nrow(d), 80), ]
new$adoption <- factor(sample(c("no", "yes"), 80, TRUE),
                       levels = c("no", "yes"))
form_regression_validate(fit, new, assessment = "external", bins = 5)
# Example 3: calibration table of the apparent assessment
val$calibration
}
