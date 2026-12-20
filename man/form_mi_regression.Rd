\name{form_mi_regression}
\alias{form_mi_regression}
\title{Pool independent categorical ML regression estimates across imputations}
\usage{
form_mi_regression(x,formula,family=c("binary","multinomial","ordinal"),conf_level=.95,
  accept_events=FALSE)
}
\arguments{
\item{x}{Multiple imputation result.}
\item{formula}{Explicit two-sided formula using selected imputation columns.}
\item{family}{Binary, multinomial or ordinal.}
\item{conf_level}{Confidence level.}
\item{accept_events}{Explicit acknowledgement of engine imputation events or warnings.}
}
\description{Pool independent categorical ML regression estimates across imputations.}
\value{Pooled coefficient table and optional complete-case comparator, with fits
  retained.}
\details{Uses Rubin pooling and Barnard-Rubin degrees of freedom via mice::pool.scalar.
  No pooling of predictions, likelihood criteria or p-values. All fits must converge,
  have identical coefficient identities and finite positive variances. No mixed or
  survey inference. Complete-case comparison is descriptive.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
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
                             m = 5, maxit = 3, seed = 42)
  # Example 1: pooled binary regression across imputations
  form_mi_regression(mi, adoption ~ area + advice, family = "binary",
                     accept_events = TRUE)
}
}
