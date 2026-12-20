\name{form_ml_folds}
\alias{form_ml_folds}
\title{Construct assessment folds}
\usage{
form_ml_folds(outcome, k = 5L, groups = NULL, seed = 123L)
}
\arguments{
\item{outcome}{Complete binary factor.}
\item{k}{Fold count.}
\item{groups}{Optional grouping IDs.}
\item{seed}{Random seed.}
}
\description{Stratify independent rows or keep whole groups together. Grouped folds
  balance row counts, not class prevalence.}
\value{Integer fold for each row.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
y <- factor(rep(c("no","yes"),10))
form_ml_folds(y,k=5,seed=123)
}
