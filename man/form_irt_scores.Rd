\name{form_irt_scores}
\alias{form_irt_scores}
\title{Latent trait scores and conditional uncertainty}
\usage{
form_irt_scores(x, method=c("EAP", "MAP"))
}
\arguments{
\item{x}{A converged form_irt fit.}
\item{method}{EAP or MAP scoring.}
}
\description{Latent trait scores and conditional uncertainty.}
\value{An agri_form_irt_scores object with complete-respondent positions and score/SE
  columns, not original identifiers.}
\details{Scores are conditional on estimated item parameters; standard errors exclude
  calibration uncertainty. Multidimensional scores retain the engine orientation.
  Individual data may remain identifiable; publication tables omit them by default.}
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
  # Example 1: EAP scores with conditional uncertainty
  scores <- form_irt_scores(fit)
  head(scores$scores)
  # Example 2: MAP scores
  head(form_irt_scores(fit, method = "MAP")$scores)
}
}
