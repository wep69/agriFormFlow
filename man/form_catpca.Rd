\name{form_catpca}
\alias{form_catpca}
\title{Categorical PCA by optimal scaling}
\usage{form_catpca(data, active = NULL, nd = 2, itmax = 1000, eps = 1e-6)}
\arguments{
\item{data}{Data frame or \code{agri_form_data}.}
\item{active}{Active variable names; defaults to categorical variables.}
\item{nd}{Positive number of dimensions.}
\item{itmax}{Positive maximum iterations.}
\item{eps}{Positive convergence tolerance.}
}
\value{A list with class \code{agri_form_catpca}, compatible with \code{interpret()}. A
  list preserving the Gifi PRINCALS fit, variable scales, scores and iteration
  diagnostics.}
\description{Fit categorical PCA through the optional Gifi engine.}
\details{Ordered factors are ordinal, unordered factors are nominal, and explicitly
  selected numeric variables are metric. Missing values, protected semantic missingness,
  passive categories and survey designs are rejected. This is CATPCA, not ordered MCA.
  No automatic method fallback.}
\seealso{Worked usage in \code{vignette("v08-advanced-mca")}. Follow the prerequisites
  and inspect the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
z <- rnorm(120)
d <- data.frame(
  a = ordered(cut(z + rnorm(120, sd = 0.6), 3)),
  b = ordered(cut(z + rnorm(120, sd = 0.6), 3)),
  c = ordered(cut(z + rnorm(120, sd = 0.8), 4)),
  e = ordered(cut(rnorm(120), 3)))
# Example 1: categorical PCA by optimal scaling
fit <- form_catpca(d, nd = 2)
fit
# Example 2: category quantifications
fit$quantifications
# Example 3: one-dimensional solution
form_catpca(d, nd = 1)
}
