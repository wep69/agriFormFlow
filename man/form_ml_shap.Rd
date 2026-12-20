\name{form_ml_shap}
\alias{form_ml_shap}
\title{Summarize tree SHAP contributions}
\usage{
form_ml_shap(fit, newdata)
}
\arguments{
\item{fit}{XGBoost binary tree fit.}
\item{newdata}{Complete predictor data.}
}
\description{Native SHAP on log-odds scale. Sum encoded columns within each original
  variable; not a group Shapley game.}
\value{An agri_ml_shap with aggregate and individual contributions.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("xgboost", quietly = TRUE)) {
  source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
  a <- case_data("farm_development"); b <- case_data("farm_validation")
  f <- form_ml_fit(a,"adoption",c("extension","area_ha"),"yes",
    engine="xgboost",params=list(nrounds=30L))
  form_ml_shap(f,b)
}
}
