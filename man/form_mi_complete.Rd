\name{form_mi_complete}
\alias{form_mi_complete}
\title{Recover a completed dataset without changing protected or unselected cells}
\usage{
form_mi_complete(x,action=1L)
}
\arguments{
\item{x}{Multiple imputation result.}
\item{action}{Imputation index.}
}
\description{Recover a completed dataset without changing protected or unselected cells.}
\value{Metadata-aware form, with imputation history.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 160
d <- data.frame(area = rnorm(n, 10, 3),
                advice = factor(sample(c("no", "yes"), n, TRUE),
                                levels = c("no", "yes")))
d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
                                0.8 * (d$advice == "yes")),
                            "yes", "no"), levels = c("no", "yes"))
d$area[sample(n, 16)] <- NA
d$advice[sample(n, 12)] <- NA

if (requireNamespace("mice", quietly = TRUE)) {
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 3, maxit = 3, seed = 42)
  # Example 1: first completed dataset
  head(form_mi_complete(mi, 1))
  # Example 2: second completed dataset (imputed cells differ)
  head(form_mi_complete(mi, 2))
}
}
