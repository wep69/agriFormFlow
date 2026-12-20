\name{form_itemfit}
\alias{form_itemfit}
\title{IRT item fit and local dependence diagnostics}
\usage{
form_itemfit(x, adjust=c("holm", "BH", "BY", "bonferroni", "none"), overall=TRUE)
}
\arguments{
\item{x}{A converged form_irt fit.}
\item{adjust}{Multiplicity method for the planned family of item S-X2 tests.}
\item{overall}{Request C2 limited-information fit statistics.}
}
\description{IRT item fit and local dependence diagnostics.}
\value{An agri_form_itemfit object with item fit, Q3, centered Q3, overall fit and
  diagnostic log.}
\details{S-X2 and C2 may be unavailable for sparse cells or insufficient degrees of
  freedom. Centered Q3 is descriptive, not a test or universal cutoff. Failed
  diagnostics are logged separately.}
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
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  # Example 1: item fit and Q3 local dependence
  diag <- form_itemfit(fit)
  diag
  # Example 2: Benjamini-Hochberg adjustment
  form_itemfit(fit, adjust = "BH")
}
}
