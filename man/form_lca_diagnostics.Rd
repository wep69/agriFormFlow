\name{form_lca_diagnostics}
\alias{form_lca_diagnostics}
\title{Descriptive local independence and classification diagnostics}
\usage{
form_lca_diagnostics(x,max_cells=10000L)
}
\arguments{
\item{x}{An agri_form_lca fit.}
\item{max_cells}{Maximum pairwise table cells per pair.}
}
\description{Descriptive local independence and classification diagnostics.}
\value{An agri_form_lca_diagnostics object with bivariate Pearson discrepancy and
  posterior classification summaries.}
\details{Expected pair counts integrate the class-conditional product over the mean
  posterior class shares (equal to fitted average shares at convergence). Discrepancies
  are descriptive, not chi-square tests. Zero expected cells with observed counts give
  infinite discrepancy.}
\seealso{Worked usage in \code{vignette("v10-farmer-typologies")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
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
  # Example 1: local independence and classification diagnostics
  form_lca_diagnostics(fit)
  # Example 2: explicit cell budget
  form_lca_diagnostics(fit, max_cells = 100)
}
}
