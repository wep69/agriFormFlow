\name{form_choice_value}
\alias{form_choice_value}
\title{Willingness to pay and utility range importance}
\usage{
form_choice_value(x, cost, attributes = NULL, ranges = NULL, conf_level = .95)
}
\arguments{
\item{x}{Conditional choice fit.}
\item{cost}{Name of a negative cost coefficient.}
\item{attributes}{Non-cost coefficient names or NULL for all.}
\item{ranges}{Optional named numeric nonnegative ranges for explicitly coded columns.}
\item{conf_level}{Wald confidence level.}
}
\description{Willingness to pay and utility range importance.}
\value{WTP per unit and delta intervals, suppressed if cost interval reaches zero.
  Importance depends on supplied ranges, not an intrinsic measure of preference.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
d <- expand.grid(alternative = c("A", "B", "C"), task = 1:4, id = 1:60)
d$cost <- rep(c(100, 200, 300), 240) + rnorm(nrow(d), sd = 10)
d$benefit <- rep(c(1, 2, 4), 240)
utility <- -0.01 * d$cost + 0.6 * d$benefit +
  rnorm(nrow(d), sd = 0.5)
d$choice <- as.integer(utility == ave(utility, d$id, d$task,
                                      FUN = max))

if (requireNamespace("survival", quietly = TRUE)) {
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  # Example 1: willingness to pay for benefit
  form_choice_value(fit, "cost")
  # Example 2: utility range importance over declared ranges
  form_choice_value(fit, "cost", ranges = c(cost = 200, benefit = 3))
}
}
