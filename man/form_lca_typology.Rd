\name{form_lca_typology}
\alias{form_lca_typology}
\title{Compare modal LCA classification with explicitly aligned typologies}
\usage{
form_lca_typology(x,partitions)
}
\arguments{
\item{x}{An agri_form_lca fit.}
\item{partitions}{Named list of vectors of class labels on original input rows
  (including incomplete rows).}
}
\description{Compare modal LCA classification with explicitly aligned typologies.}
\value{An agri_form_lca_typology object with pairwise ARI on the same complete
  respondents, and cross-tabulations.}
\details{Compare e.g. Ward and k-means on MCA coordinates, but do not infer equivalence
  or choose a method solely by agreement. Only the LCA complete rows are used; all
  supplied labels on those rows must be observed. Row order must match the original
  input.}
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
  # Example 1: agreement with a simple rule-based typology
  rule <- ifelse(rowSums(d[paste0("q", 1:5)] == "yes") >= 3,
                 "adopter", "non_adopter")
  form_lca_typology(fit, list(rule = rule))
  # Example 2: relabelled classes agree perfectly
  form_lca_typology(fit, list(relabel = 3 - fit$classification$class))
}
}
