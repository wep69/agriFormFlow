\name{form_choice}
\alias{form_choice}
\title{Fit choice models}
\usage{
form_choice(data, id, task, alternative, attributes, choice,
  model = c("conditional", "mixed", "latent_class"), random = NULL,
  classes = 2L, draws = 200L, seed = 123L, conf_level = .95)
}
\arguments{
\item{data}{Long data with available alternatives only.}
\item{id, task, alternative}{Distinct respondent, task and alternative column names.}
\item{attributes}{Explicit numeric attribute columns.}
\item{choice}{Logical or 0/1 choice column.}
\item{model}{Conditional, mixed or latent class logit.}
\item{random}{Named normal random coefficients, mixed logit only.}
\item{classes}{Number of latent classes.}
\item{draws}{Number of simulated draws.}
\item{seed}{Local seed; required for heterogeneous fits.}
\item{conf_level}{Confidence level for conditional Wald intervals.}
}
\description{Fit choice models.}
\value{Engine and diagnostics. Conditional logit uses respondent-cluster sandwich
  covariance. Heterogeneous models use gmnl and common alternative labels, and require
  local convergence assessment.}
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
  # Example 1: conditional logit choice model
  fit <- form_choice(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice",
                     model = "conditional")
  fit
  # Example 2: design audit before fitting
  form_choice_design(d, "id", "task", "alternative",
                     c("cost", "benefit"), "choice")
}
}
