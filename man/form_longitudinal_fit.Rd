\name{form_longitudinal_fit}
\alias{form_longitudinal_fit}
\title{Longitudinal marginal and mixed regression}
\usage{
form_longitudinal_fit(data, id, time, waves, formula,
  family = c("binary", "gaussian", "poisson", "ordinal"),
  engine = c("gee", "mixed"),
  corstr = c("exchangeable", "independence", "ar1"),
  missing = c("error", "complete"), conf_level = .95)
}
\arguments{
\item{data}{Long data frame or metadata-aware form.}
\item{id, time}{Names of respondent and wave columns.}
\item{waves}{All scheduled wave labels in chronological order, including unobserved
  waves.}
\item{formula}{Explicit response and predictors, excluding respondent ID.}
\item{family}{Binary, gaussian, poisson or ordinal (mixed only).}
\item{engine}{Marginal GEE or conditional random-intercept model.}
\item{corstr}{GEE working correlation; AR1 assumes equally spaced scheduled waves.
  Ignored for mixed except AR1, which is rejected.}
\item{missing}{Error or explicit complete-record analysis.}
\item{conf_level}{Level of asymptotic Wald intervals.}
}
\description{Longitudinal marginal and mixed regression.}
\value{Original engine fit, coefficients and audit. Independent respondents; repeated
  observations within respondents. Small numbers of clusters may invalidate asymptotic
  intervals. No complex survey designs.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 80
d <- data.frame(id = rep(1:n, each = 4), wave = rep(1:4, n),
                extension = factor(rep(sample(c("none", "public"), n,
                                              TRUE), each = 4),
                                   levels = c("none", "public")))
eta <- -0.8 + 0.3 * d$wave + 0.7 * (d$extension == "public") +
  rep(rnorm(n, sd = 0.5), each = 4)
d$adoption <- factor(ifelse(runif(nrow(d)) < plogis(eta), "yes", "no"),
                     levels = c("no", "yes"))
d$score <- 10 + 0.5 * d$wave + rep(rnorm(n), each = 4) +
  rnorm(nrow(d))

if (requireNamespace("geepack", quietly = TRUE)) {
  # Example 1: GEE for binary adoption over waves
  fit <- form_longitudinal_fit(d, "id", "wave", 1:4,
                               adoption ~ wave + extension,
                               family = "binary", engine = "gee")
  fit
  # Example 2: Gaussian GEE with AR(1) working correlation
  form_longitudinal_fit(d, "id", "wave", 1:4, score ~ wave,
                        family = "gaussian", engine = "gee",
                        corstr = "ar1")
  # Example 3: mixed model when lme4 is available
  if (requireNamespace("lme4", quietly = TRUE)) {
    form_longitudinal_fit(d, "id", "wave", 1:4, score ~ wave,
                          family = "gaussian", engine = "mixed")
  }
}
}
