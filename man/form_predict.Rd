\name{form_predict}
\alias{form_predict}
\title{Predict categorical response probabilities}
\usage{
form_predict(x,newdata,mixed=c("error","conditional","zero_random"))
}
\arguments{
\item{x}{Regression fit.}
\item{newdata}{Explicit prediction data frame or metadata-aware form.}
\item{mixed}{Explicit conditional or zero-random-effect prediction for binary mixed
  models.}
}
\description{Predict categorical response probabilities.}
\value{agri_form_prediction; row positions, probabilities and aggregate mean
  probabilities. No intervals.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
a <- case_data("farm_development"); b <- case_data("farm_validation")
f <- form_regression(a,adoption~extension+area_ha)
head(form_predict(f,b)$probabilities)
}
