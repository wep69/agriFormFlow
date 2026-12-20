\name{form_power_simulation}
\alias{form_power_simulation}
\title{Prospective simulation of precision, rejection, coverage and recovery}
\usage{
form_power_simulation(n_grid, generate, analyse, truth, B = 1000L,
  alpha = .05, seed = 123L, accept_warnings = FALSE,
  min_success = .80, keep_draws = FALSE)
}
\arguments{
\item{n_grid}{Positive integer sample sizes.}
\item{generate}{Function of n returning a simulated dataset; must generate independent
  replicates under the specified scenario.}
\item{analyse}{Named list of functions of the simulated data, returning a list with
  finite scalar estimate, optional lower and upper, p_value and recovery (0 to 1).}
\item{truth}{Known scalar estimand shared by methods.}
\item{B}{Replicates per sample size, at least two.}
\item{alpha}{Significance threshold for rejection summaries.}
\item{seed}{Required nonnegative seed for reproducible independent streams.}
\item{accept_warnings}{Whether fits with warnings may enter summaries; default FALSE.}
\item{min_success}{Descriptive threshold for flagging low success, not filtering
  summaries.}
\item{keep_draws}{Retain per-replicate results.}
}
\description{Prospective simulation of precision, rejection, coverage and recovery.}
\value{agri_power_simulation with summary, logs and optionally draws.}
\details{Prospective scenario-specific study (ADEMP). Methods receive the same simulated
  data per replicate. Rejection is power only under a specified alternative; at a true
  null it is type I error. Conditional performance uses valid estimates; unconditional
  success-and-reject counts failures in the denominator and is not a power estimate;
  unavailable when no valid tests exist. Recovery is a user-defined bounded score, not
  automatically comparable across methods. Callback validity is the
  analyst's responsibility. Serial execution.}
\seealso{Worked usage in \code{vignette("v14-validation")}. Follow the prerequisites and
  inspect the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
generate <- function(n) data.frame(y = rnorm(n, mean = 0.5))
analyse <- list(t_test = function(d) {
  tt <- t.test(d$y)
  list(estimate = unname(tt$estimate), p_value = tt$p.value,
       lower = tt$conf.int[1], upper = tt$conf.int[2])
})
# Example 1: precision and rejection rate over a sample-size grid
sim <- form_power_simulation(c(10, 30), generate, analyse, truth = 0.5,
                             B = 50, seed = 42)
sim
# Example 2: keep the replicate draws
form_power_simulation(20, generate, analyse, truth = 0.5, B = 20,
                      seed = 42, keep_draws = TRUE)
# Example 3: null scenario (type-I behaviour)
form_power_simulation(20, function(n) data.frame(y = rnorm(n)), analyse,
                      truth = 0, B = 50, seed = 42)
}
