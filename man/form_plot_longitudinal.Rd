\name{form_plot_longitudinal}
\alias{form_plot_longitudinal}
\title{Plot longitudinal summaries}
\usage{
form_plot_longitudinal(x, language = c("en", "pt-BR"))
}
\arguments{
\item{x}{Panel audit, observed/latent transitions, Markov scenario or longitudinal
  regression object.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Plot longitudinal summaries.}
\value{Editable ggplot object with aggregate results.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  set.seed(42)
  d <- data.frame(id = rep(1:40, each = 3), wave = rep(1:3, 40),
                  state = factor(sample(c("no", "yes"), 120, TRUE),
                         levels = c("no", "yes")))
  tr <- form_transitions(d, "id", "wave", 1:3, "state")
  # Example 1: transition summary plot
  form_plot_longitudinal(tr)
  # Example 2: Portuguese labels
  form_plot_longitudinal(tr, language = "pt-BR")
}
}
