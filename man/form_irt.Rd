\name{form_irt}
\alias{form_irt}
\title{Fit item response theory models}
\usage{
form_irt(data, items, model=c("2PL", "Rasch", "1PL", "3PL", "GRM", "PCM", "GPCM"),
  levels=list(), reverse=character(), dimensions=1L, method=c("EM", "QMCEM"),
  cycles=1000L, SE=FALSE, seed=123L)
}
\arguments{
\item{data}{Data frame or metadata-aware form, independent respondents only.}
\item{items}{Distinct item names.}
\item{model}{Rasch, 1PL, 2PL, 3PL, GRM, PCM or GPCM.}
\item{levels}{Named ordered levels; ordered factors retain declared levels.}
\item{reverse}{Explicit reverse-scoring keys.}
\item{dimensions}{Number of exploratory latent dimensions.}
\item{method}{EM or QMCEM estimation.}
\item{cycles}{Maximum engine iteration count.}
\item{SE}{Request engine parameter uncertainty; inspect the retained engine fit.}
\item{seed}{Local random seed.}
}
\description{Fit item response theory models.}
\value{An agri_form_irt object, including engine fit, parameters, category counts and
  metadata.}
\details{Complete-case marginal maximum likelihood via mirt. Rasch and PCM use the
  engine Rasch parameterization, not conditional maximum likelihood. Multidimensional
  axes are exploratory and orientation dependent. No automatic sample adequacy decision
  or item removal; sparse categories and 3PL may yield unstable estimates. Inspect
  convergence, information and model fit before interpretation.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 300
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE)) {
  # Example 1: two-parameter logistic model
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  fit
  # Example 2: Rasch (1PL) model for comparison
  form_irt(items, paste0("q", 1:6), model = "Rasch")
  # Example 3: with standard errors
  form_irt(items, paste0("q", 1:6), model = "2PL", SE = TRUE)
}
}
