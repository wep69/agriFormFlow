\name{form_plot_sample}
\alias{form_plot_sample}
\title{Plot scenario-specific simulation performance}
\usage{
form_plot_sample(x,
  metric = c("rejection_rate", "coverage", "success_rate", "bias", "rmse",
    "mean_recovery"),
  language = c("en", "pt-BR"))
}
\arguments{
\item{x}{Simulation result.}
\item{metric}{Summary metric to display.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Plot scenario-specific simulation performance.}
\value{ggplot object. Intervals quantify Monte Carlo uncertainty (exact binomial for
  rates, normal approximation for means), not parameter confidence intervals.}
\seealso{Worked usage in \code{vignette("v14-validation")}. Follow the prerequisites and
  inspect the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  generate <- function(n) data.frame(y = rnorm(n, mean = 0.5))
  analyse <- list(t_test = function(d) {
    tt <- t.test(d$y)
    list(estimate = unname(tt$estimate), p_value = tt$p.value,
         lower = tt$conf.int[1], upper = tt$conf.int[2])
  })
  sim <- form_power_simulation(c(10, 30), generate, analyse, truth = 0.5,
                               B = 50, seed = 42)
  # Example 1: rejection rate by sample size
  form_plot_sample(sim, "rejection_rate")
  # Example 2: interval coverage
  form_plot_sample(sim, "coverage")
  # Example 3: bias in Portuguese
  form_plot_sample(sim, "bias", language = "pt-BR")
}
}
