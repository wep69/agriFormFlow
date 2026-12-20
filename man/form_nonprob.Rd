\name{form_nonprob}
\alias{form_nonprob}
\title{Integrate a voluntary sample with a probability reference survey}
\usage{
form_nonprob(data,reference,outcome,covariates,method=c("dr","ipw","mi"),
  family=c("gaussian","binomial"),conf_level=.95,caps=NULL,seed=123L)
}
\arguments{
\item{data}{Voluntary form or data frame; independent respondents.}
\item{reference}{Genuine survey.design2 or agri_form_design containing it.}
\item{outcome}{Numeric outcome in voluntary data only (0/1 for binomial).}
\item{covariates}{Shared auxiliary columns with harmonized definitions and coding.}
\item{method}{IPW, mass imputation or doubly robust estimation.}
\item{family}{Outcome regression family, gaussian or binomial.}
\item{conf_level}{Confidence level for engine intervals.}
\item{caps}{Optional weight quantile caps; descriptive weighted means only, not DR
  sensitivity intervals.}
\item{seed}{Nonnegative seed.}
}
\description{Integrate a voluntary sample with a probability reference survey.}
\value{agri_nonprob with population estimate and engine uncertainty, overlap/balance
  diagnostics and original fit.}
\details{Requires a real probability reference covering the same target population,
  ignorable participation given shared covariates, positivity and compatible
  measurement. Doubly robust refers to one of the two nuisance models being correctly
  specified under identification assumptions, not immunity to unmeasured selection. Uses
  nonprobsvy >= 0.3.0 with default analytical variance; no manual pseudo-design standard
  errors or fallback. Marginal overlap is necessary but insufficient. No missingness
  deletion or automatic trimming.}
\seealso{Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("nonprobsvy", quietly = TRUE) &&
    requireNamespace("survey", quietly = TRUE)) {
  set.seed(42)
  # Population with known truth; voluntary sample selected on x
  pop <- data.frame(x = rnorm(3000))
  pop$yield <- 2 + pop$x + rnorm(3000)
  vol <- pop[runif(3000) < plogis(-1.8 + 0.3 * pop$x), ]
  ref_data <- pop[sample.int(3000, 500), ]
  ref_data$weight <- 3000 / 500
  ref <- survey::svydesign(ids = ~1, weights = ~weight, data = ref_data)
  # Example 1: doubly robust integration
  form_nonprob(vol, ref, "yield", "x", method = "dr",
               family = "gaussian", seed = 42)
  # Example 2: inverse-probability weighting
  form_nonprob(vol, ref, "yield", "x", method = "ipw",
               family = "gaussian", seed = 42)
  # Example 3: mass imputation
  form_nonprob(vol, ref, "yield", "x", method = "mi",
               family = "gaussian", seed = 42)
}
}
