\name{form_plot_preference}
\alias{form_plot_preference}
\title{Preference plots}
\usage{
form_plot_preference(x, language = c("en", "pt-BR"))
}
\arguments{
\item{x}{Choice fit, prediction, value, BWS or ranking object.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Preference plots.}
\value{Editable ggplot object. WTP intervals are available only for stable cost ratios.}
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

if (requireNamespace("survival", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  # Example 1: choice coefficients
  form_plot_preference(fit)
  # Example 2: Portuguese labels
  form_plot_preference(fit, language = "pt-BR")
}
}
