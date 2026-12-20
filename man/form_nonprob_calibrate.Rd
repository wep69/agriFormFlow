\name{form_nonprob_calibrate}
\alias{form_nonprob_calibrate}
\title{Calibrate voluntary survey weights to known auxiliary totals}
\usage{
form_nonprob_calibrate(data,outcome,formula,population,method=c("raking","linear"),
  caps=NULL,tolerance=1e-6)
}
\arguments{
\item{data}{Voluntary form or data frame.}
\item{outcome}{Numeric outcome column (0/1 for a proportion).}
\item{formula}{One-sided calibration formula of named covariates.}
\item{population}{Named numeric totals of model-matrix columns, including intercept.}
\item{method}{Calibration distance, raking or linear.}
\item{caps}{Optional quantile caps for descriptive weight sensitivity.}
\item{tolerance}{Relative tolerance for checking reproduced totals.}
}
\description{Calibrate voluntary survey weights to known auxiliary totals.}
\value{An agri_nonprob object; point estimates only.}
\details{Uses survey::calibrate with unit starting weights solely as a computational
  device. It does not turn voluntary data into a probability sample. Negative, zero or
  nonconverged weights are rejected. No design standard errors are reported.}
\seealso{Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("survey", quietly = TRUE)) {
  d <- data.frame(adoption=c(0,0,1,1), region=factor(c("A","A","A","B")))
  form_nonprob_calibrate(d,"adoption",~region,
    c("(Intercept)"=100,regionB=70),method="raking")
}
}
