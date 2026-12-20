\name{form_lca}
\alias{form_lca}
\title{Fit nominal latent class or latent class regression models}
\usage{
form_lca(data,items,k=2L,covariates=character(),nrep=20L,maxiter=3000L,tol=1e-8,
  calc_se=FALSE,start_tol=1e-4,missing=c("error","complete"),seed=123L)
}
\arguments{
\item{data}{Data frame or metadata-aware form; independent unweighted respondents.}
\item{items}{Distinct categorical indicators (numeric codes must be explicitly converted
  to factors).}
\item{k}{Number of classes.}
\item{covariates}{Optional distinct concomitant variable names.}
\item{nrep}{Number of independent engine starts (one for k=1).}
\item{maxiter}{Maximum iterations per engine attempt.}
\item{tol}{Engine likelihood tolerance.}
\item{calc_se}{Request engine standard errors; engine may require them for regression.}
\item{start_tol}{Absolute log likelihood tolerance for repeated best solution.}
\item{missing}{Error on incomplete rows or explicitly use complete cases.}
\item{seed}{Local random seed.}
}
\description{Fit nominal latent class or latent class regression models.}
\value{An agri_form_lca object with fit criteria, conditional probabilities, posterior
  probabilities, classification and start log.}
\details{Indicators are modeled nominally. No automatic class-count selection, causal
  interpretation, or proof of identification. Failed starts are retained; the best
  converged solution is used. A higher unconverged likelihood is flagged. k=1 is an
  intercept-only independence baseline, even with covariates declared.}
\references{Linzer DA, Lewis JB (2011). Journal of Statistical Software, 42(10), 1-29.
  \doi{10.18637/jss.v042.i10}.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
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
  # Example 1: two latent classes
  fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
  fit
  # Example 2: one-class baseline
  form_lca(d, paste0("q", 1:5), k = 1, nrep = 2, seed = 42)
  # Example 3: latent class regression on farm area
  form_lca(d, paste0("q", 1:5), k = 2, covariates = "area",
           nrep = 5, seed = 42)
}
}
