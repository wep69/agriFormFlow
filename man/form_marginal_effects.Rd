\name{form_marginal_effects}
\alias{form_marginal_effects}
\title{Average discrete probability contrasts between explicit paired scenarios}
\usage{
form_marginal_effects(x,baseline,comparison,weights=NULL,mixed=c("error","conditional",
  "zero_random"))
}
\arguments{
\item{x}{Regression fit.}
\item{baseline}{Same-sized scenario data frames; rows must correspond by position.}
\item{comparison}{Same-sized scenario data frames; rows must correspond by position.}
\item{weights}{Optional nonnegative target-population averaging weights. Not variance
  weights.}
\item{mixed}{Mixed prediction estimand.}
}
\description{Average discrete probability contrasts between explicit paired scenarios.}
\value{agri_form_marginal with descriptive standardized probability differences; no
  standard errors.}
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
baseline <- d; baseline$extension <- factor("none", levels(d$extension))
comparison <- d
comparison$extension <- factor("public", levels(d$extension))
# Example 1: average discrete contrast, none vs public extension
form_marginal_effects(fit, baseline, comparison)
# Example 2: identical scenarios give a zero contrast
form_marginal_effects(fit, d, d)
# Example 3: weighted target population
form_marginal_effects(fit, baseline, comparison,
                      weights = rep(1, nrow(d)))
}
