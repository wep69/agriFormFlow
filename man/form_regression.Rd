\name{form_regression}
\alias{form_regression}
\title{Fit categorical questionnaire regression models}
\usage{
form_regression(data,formula,family=c("binary","multinomial","ordinal"),engine=c("ML",
  "bias_reduced","survey"),nominal=NULL,cluster=NULL,missing=c("error","complete"),
  separation_check=FALSE,conf_level=.95)
}
\arguments{
\item{data}{Data frame, metadata-aware form, or materialized survey design.}
\item{formula}{Explicit two-sided formula with single response and named predictors.}
\item{family}{Binary, multinomial or ordinal; response must have explicit factor levels.}
\item{engine}{ML, bias_reduced (binary only), or survey (requires survey design).}
\item{nominal}{Optional one-sided nominal formula for partial proportional odds (ordinal
  ML only).}
\item{cluster}{Optional single random-intercept grouping column (binary or ordinal ML
  only).}
\item{missing}{Error or explicitly request complete cases (not for survey designs).}
\item{separation_check}{Explicitly request exact separation detection for independent
  binary ML.}
\item{conf_level}{Level for Wald coefficient intervals (non-survey and survey binary
  where residual degrees of freedom are available).}
}
\description{Fit categorical questionnaire regression models.}
\value{agri_form_regression with engine object, coefficient table, audit and model
  metadata.}
\details{No automatic model changes. Factor order defines reference/event or ordinal
  order. Survey designs must already have protected absences masked, and use complete
  variables. Mixed models support one random intercept. Wald intervals can be unreliable
  in sparse samples; review engine warnings. No causal interpretation.}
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

# Example 1: binary logistic regression
fit <- form_regression(d, adoption ~ extension + area, family = "binary")
fit
# Example 2: ordinal (proportional odds) regression
form_regression(d, practice ~ extension + area, family = "ordinal")
# Example 3: multinomial regression
if (requireNamespace("nnet", quietly = TRUE)) {
  form_regression(d, plan ~ extension + area, family = "multinomial")
}
}
