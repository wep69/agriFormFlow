\name{form_composite_reliability}
\alias{form_composite_reliability}
\title{Composite reliability from an already fitted CFA model}
\usage{
form_composite_reliability(fit,ordinal_scale=TRUE)
}
\arguments{
\item{fit}{Converged admissible single-level single-group lavaan CFA fit.}
\item{ordinal_scale}{Use observed ordinal response scale (TRUE) or latent response scale
  (FALSE).}
}
\description{Composite reliability from an already fitted CFA model}
\value{An agri_composite_reliability object. No model is fitted or modified.}
\details{Uses semTools compRelSEM with congeneric loadings; validity and suitability of
  the CFA must be assessed separately. Mixed indicator types within a factor are not
  supported by the ordinal correction.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("lavaan", quietly = TRUE) && requireNamespace("semTools", quietly = TRUE)) {
  source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
  d <- case_data("scale_confirmation")
  f <- form_cfa(d,case_constructs,reverse=c("q4","q8"),validity=FALSE)
  form_composite_reliability(f$fit,ordinal_scale=TRUE)
}
}
