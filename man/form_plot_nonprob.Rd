\name{form_plot_nonprob}
\alias{form_plot_nonprob}
\title{Plot voluntary-sample adjustment diagnostics}
\usage{
form_plot_nonprob(x,type=c("estimates","balance","sensitivity"),language=c("en","pt-BR"))
}
\arguments{
\item{x}{agri_nonprob result.}
\item{type}{Estimate, standardized balance or weight-cap sensitivity.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Plot voluntary-sample adjustment diagnostics.}
\value{ggplot object.}
\seealso{Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  set.seed(42)
  d <- data.frame(cell = sample(c("a", "b"), 80, TRUE,
                                prob = c(0.7, 0.3)),
                  y = rbinom(80, 1, 0.4))
  fit <- form_nonprob_poststrat(d, "y", "cell", c(a = 300, b = 700),
                                caps = 0.9)
  # Example 1: estimate diagnostics
  form_plot_nonprob(fit, "estimates")
  # Example 2: covariate balance
  form_plot_nonprob(fit, "balance")
  # Example 3: cap sensitivity in Portuguese
  form_plot_nonprob(fit, "sensitivity", language = "pt-BR")
}
}
