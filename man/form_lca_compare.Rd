\name{form_lca_compare}
\alias{form_lca_compare}
\title{Compare latent class counts on identical respondents}
\usage{
form_lca_compare(data,items,k_range=1:4,covariates=character(),nrep=20L,maxiter=3000L,
  tol=1e-8,calc_se=FALSE,start_tol=1e-4,missing=c("error","complete"),seed=123L)
}
\arguments{
\item{data}{Data frame or metadata-aware form; independent unweighted respondents.}
\item{items}{Distinct categorical indicators (numeric codes must be explicitly converted
  to factors).}
\item{covariates}{Optional distinct concomitant variable names.}
\item{nrep}{Number of independent engine starts (one for k=1).}
\item{maxiter}{Maximum iterations per engine attempt.}
\item{tol}{Engine likelihood tolerance.}
\item{calc_se}{Request engine standard errors; engine may require them for regression.}
\item{start_tol}{Absolute log likelihood tolerance for repeated best solution.}
\item{missing}{Error on incomplete rows or explicitly use complete cases.}
\item{seed}{Local random seed.}
\item{k_range}{Candidate positive integer class counts.}
}
\description{Compare latent class counts on identical respondents.}
\value{An agri_form_lca_compare object with criteria, fits and start/failure logs.}
\details{Criteria are descriptive aids, not a decision rule. All candidates share the
  same complete cases and covariates; one class has no concomitant regression. Entropy
  is not an index of likelihood fit.}
\seealso{Worked usage in \code{vignette("v10-farmer-typologies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 240
class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
d <- as.data.frame(lapply(1:5, function(j) {
  factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
                  probs[[2]][j] * (class == 2), "yes", "no"),
         levels = c("no", "yes"))
}))
names(d) <- paste0("q", 1:5)
d$area <- rnorm(n, 10, 3)

if (requireNamespace("poLCA", quietly = TRUE)) {
  # Example 1: compare one to three classes on the same respondents
  form_lca_compare(d, paste0("q", 1:5), k_range = 1:3, nrep = 5,
                   seed = 42)
  # Example 2: comparison with a covariate
  form_lca_compare(d, paste0("q", 1:5), k_range = 1:2,
                   covariates = "area", nrep = 5, seed = 42)
}
}
