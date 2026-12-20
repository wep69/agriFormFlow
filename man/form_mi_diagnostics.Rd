\name{form_mi_diagnostics}
\alias{form_mi_diagnostics}
\title{Diagnostics for a multiple-imputation result}
\usage{
form_mi_diagnostics(x, formula = NULL,
  family = c("binary", "multinomial", "ordinal"), accept_events = FALSE,
  overimpute = FALSE, holdout = 0.1, m_over = 10L, seed = NULL,
  rhat_threshold = 1.1)
}
\arguments{
\item{x}{An \code{agri_form_mi} from \code{\link{form_impute_multiple}}
  (or a raw \code{mice} \code{mids} object, with reduced metadata).}
\item{formula}{Optional analysis formula; when supplied, FMI is computed
  per pooled coefficient via \code{\link{form_mi_regression}}. Otherwise
  FMI refers to each incomplete variable's mean (numeric) or category
  proportions (factor), which is declared in the object.}
\item{family}{Regression family for \code{formula}, as in
  \code{\link{form_mi_regression}}.}
\item{accept_events}{Passed to \code{\link{form_mi_regression}}.}
\item{overimpute}{If \code{TRUE}, mask a seeded subset of observed cells,
  re-impute, and compare imputations with the held-out true values
  (bias/RMSE/coverage for numeric variables; accuracy/Brier for factors).}
\item{holdout}{Fraction of observed cells masked per incomplete variable.}
\item{m_over}{Imputations for the overimputation run.}
\item{seed}{Required when \code{overimpute = TRUE}.}
\item{rhat_threshold}{Review threshold for R-hat (default 1.1).}
}
\description{Convergence (chain traces and a Gelman-Rubin-style R-hat
across the \code{mice} chains), plausibility (imputed versus observed
distributions), fraction of missing information (FMI) with a recommended
number of imputations, and optional overimputation. Delta-adjustment MNAR
sensitivity already lives in \code{\link{form_missing_sensitivity}} and
is referenced, not duplicated.}
\value{An \code{agri_mi_diagnostics} object with \code{trace},
\code{plausibility}, \code{fmi}, \code{overimputation} (or \code{NULL}),
\code{flags} (check/variable/value/threshold/status/message),
\code{estimand}, \code{assumptions}, \code{limitations},
\code{diagnostics}, \code{n}, \code{call} and \code{seed}.}
\details{R-hat here is a heuristic across FCS imputation chains, not a
posterior MCMC guarantee: chains are imputations, iterations are FCS
sweeps, and with \code{maxit} too short the trace cannot support any
convergence claim, which is itself flagged. Imputed distributions may
legitimately differ from observed ones under MAR when missingness depends
on covariates; plausibility flags are for review, not automatic failure.
Recommended \code{m} combines the White-Royston-Wood (2011) rule
\code{m >= 100 x FMI} with a Monte Carlo criterion
(simulation SE of the estimate at most 10\% of its standard error).
Overimputation checks the imputation model on observed cells; it cannot
validate MAR for the cells that are actually missing.}
\seealso{\code{\link{form_impute_multiple}},
\code{\link{form_mi_regression}}, \code{\link{form_missing_sensitivity}}}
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
                             m = 5, maxit = 10, seed = 42)
  # Example 1: trace, plausibility and FMI for variable means
  form_mi_diagnostics(mi)
  # Example 2: FMI per pooled regression coefficient
  form_mi_diagnostics(mi, formula = adoption ~ area + advice,
                      accept_events = TRUE)
  # Example 3: seeded overimputation check
  form_mi_diagnostics(mi, overimpute = TRUE, seed = 7, m_over = 5)
}
}
