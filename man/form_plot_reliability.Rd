\name{form_plot_reliability}
\alias{form_plot_reliability}
\title{Plot reliability coefficients or corrected item-total correlations}
\usage{
form_plot_reliability(x,type=c("coefficients","items"),language=c("en","pt-BR"))
}
\arguments{
\item{x}{An agri_form_reliability object.}
\item{type}{Coefficients or items.}
\item{language}{English or Brazilian Portuguese.}
}
\description{Plot reliability coefficients or corrected item-total correlations}
\value{Editable ggplot object with data and alternate text attributes.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  set.seed(32)
  z <- rnorm(100)
  d <- as.data.frame(lapply(1:4,function(i) z+rnorm(100)))
  f <- form_reliability(d,names(d))
  form_plot_reliability(f,"items")
}
}
