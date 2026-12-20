\name{form_lca_boot}
\alias{form_lca_boot}
\title{Bootstrap a fixed latent class solution}
\usage{
form_lca_boot(x,B=199L,nrep=10L,conf_level=0.95,min_success=0.80,seed=123L)
}
\arguments{
\item{x}{An intercept-only agri_form_lca fit with 2 to 7 classes.}
\item{B}{Number of respondent bootstrap replicates, at least two.}
\item{nrep}{Starts per replicate.}
\item{conf_level}{Percentile interval level.}
\item{min_success}{Minimum successful fraction for intervals.}
\item{seed}{Local seed.}
}
\description{Bootstrap a fixed latent class solution.}
\value{An agri_form_lca_boot object with aligned profile and share intervals,
  reference-sample ARI, and replicate log.}
\details{Nonparametric independent respondent resampling. Categories disappearing in a
  draw trigger failure. Exact minimum-distance class assignment aligns profiles;
  ambiguous matches are reported. ARI is evaluated on original respondents, not
  independent validation. Intervals condition on successful refits and fixed k; no
  calibrated coverage claim.}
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
  fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
  # Example 1: bootstrap the fixed two-class solution (small B here;
  # use B >= 199 for reporting)
  form_lca_boot(fit, B = 10, nrep = 3, seed = 42)
}
}
