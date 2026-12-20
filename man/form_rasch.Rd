\name{form_rasch}
\alias{form_rasch}
\title{Rasch or partial credit model convenience interface}
\usage{
form_rasch(data, items, polytomous=FALSE, ...)
}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{items}{Distinct item names.}
\item{polytomous}{Use partial credit instead of binary Rasch.}
\item{...}{Arguments forwarded to form_irt, excluding model and dimensions.}
}
\description{Rasch or partial credit model convenience interface.}
\value{An agri_form_irt object.}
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
  # Example 1: Rasch model for dichotomous items
  fit <- form_rasch(items, paste0("q", 1:6))
  fit
  # Example 2: item parameters
  fit$parameters
}
}
