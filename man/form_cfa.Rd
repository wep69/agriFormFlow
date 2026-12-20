\name{form_cfa}
\alias{form_cfa}
\title{Confirmatory factor analysis for explicitly ordered indicators}
\usage{
form_cfa(data,constructs,levels=list(),reverse=character(),
  estimator=c("WLSMV","DWLS"),validity=TRUE)
}
\arguments{
\item{data}{Data frame or metadata-aware form, independent respondents only.}
\item{constructs}{Named list of nonoverlapping constructs, each with at least three
  indicators and syntactic names.}
\item{levels}{Named list of explicitly ordered response levels; ordered factors retain
  their levels.}
\item{reverse}{Explicit reverse-scored item names.}
\item{estimator}{WLSMV or DWLS. Different test statistics and standard errors.}
\item{validity}{Request AVE and HTMT2 via semTools when the fit is admissible.}
}
\description{Confirmatory factor analysis for explicitly ordered indicators}
\value{An agri_form_cfa result with lavaan fit, fit indices, standardized parameters,
  and optional validity diagnostics.}
\details{Single-group first-order correlated factors, simple structure, complete cases
  and theta parameterization. WLSMV estimates using DWLS and adjusts standard errors and
  test statistics. Conventional, scaled and robust indices are separately labeled. AVE
  and HTMT2 do not establish validity. No automatic cutoff decisions or modification
  indices. No survey weights, cross-loadings, or mixed continuous/ordinal model.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
n <- 240
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("lavaan", quietly = TRUE)) {
  constructs <- list(Access = paste0("q", 1:3),
                     Usefulness = paste0("q", 4:6))
  # Example 1: ordinal CFA without validity indices
  fit <- form_cfa(items, constructs, validity = FALSE)
  fit
  # Example 2: DWLS estimator
  form_cfa(items, constructs, estimator = "DWLS", validity = FALSE)
  # Example 3: validity indices via semTools when available
  if (requireNamespace("semTools", quietly = TRUE)) {
    form_cfa(items, constructs, validity = TRUE)
  }
}
}
