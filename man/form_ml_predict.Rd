\name{form_ml_predict}
\alias{form_ml_predict}
\title{Predict event probabilities}
\usage{
form_ml_predict(fit, newdata)
}
\arguments{
\item{fit}{Prediction fit.}
\item{newdata}{New complete predictor data.}
}
\description{Apply the fixed training schema.}
\value{Numeric probabilities in input row order.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
a <- case_data("farm_development"); b <- case_data("farm_validation")
f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes")
head(form_ml_predict(f,b))
}
