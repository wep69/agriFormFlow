\name{form_ml_importance}
\alias{form_ml_importance}
\title{Held-out permutation importance}
\usage{
form_ml_importance(fit, newdata, B = 50L, seed = 123L)
}
\arguments{
\item{fit}{Prediction fit.}
\item{newdata}{Independent assessment rows including outcome.}
\item{B}{Permutations per predictor.}
\item{seed}{Random seed.}
}
\description{Permute original variables on independent assessment rows. Correlation
  complicates interpretation. No causal meaning.}
\value{An agri_ml_importance.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
a <- case_data("farm_development"); b <- case_data("farm_validation")
f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes")
form_ml_importance(f,b,B=50,seed=123)
}
