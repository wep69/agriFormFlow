\name{form_impute_multiple}
\alias{form_impute_multiple}
\title{Multiple imputation of a declared substantive block}
\usage{
form_impute_multiple(data,variables,m=20L,maxit=20L,predictor_matrix=NULL,seed=123L,
  delta=NULL,bounds=list())
}
\arguments{
\item{data}{Data frame or metadata-aware form without a survey design.}
\item{variables}{Explicit columns for targets and predictors.}
\item{m}{Number of imputations (at least two).}
\item{maxit}{Number of FCS iterations.}
\item{predictor_matrix}{Optional named square binary predictor matrix.}
\item{seed}{Optional nonnegative integer seed.}
\item{delta}{Named numeric offsets for incomplete continuous variables, in original
  units; NULL assumes MAR for the imputation model.}
\item{bounds}{Optional named list of numeric lower and upper bounds, checked but never
  enforced by clipping.}
}
\description{Multiple imputation of a declared substantive block.}
\value{agri_form_mi containing mids, original form, diagnostics and settings. Contains
  respondent data; do not share without review.}
\details{Protected cells in selected columns block the entire analysis. Other columns
  are untouched. No inference about MAR from observed patterns. Delta uses NARFCS normal
  imputation within each iteration; it changes the imputation model relative to PMM. For
  a matched zero-delta baseline specify zero for the same variables. Only independent
  respondents supported. Review logged events and convergence before pooling.}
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
  # Example 1: multiple imputation of the declared block (small m
  # and maxit here; use m >= 20 for reporting)
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 3, maxit = 3, seed = 42)
  mi
  # Example 2: imputation diagnostics
  form_missing_diagnostics(d, c("area", "advice"))
}
}
