\name{form_arch}
\alias{form_arch}
\title{Descriptive arch diagnostic for correspondence maps}
\usage{form_arch(x, cloud = NULL, axes = c(1L, 2L))}
\arguments{
\item{x}{An \code{agri_ca} or \code{agri_mca} fit with two retained dimensions.}
\item{cloud}{Categories or individuals for MCA; rows or columns for CA.}
\item{axes}{Two distinct retained axis indices.}
}
\value{A list with class \code{agri_form_arch}, compatible with \code{interpret()}. A
  list of weighted linear and quadratic R squared, incremental R squared, and fitted
  points.}
\description{Explore curvature in a correspondence map.}
\details{Active points only, weighted by masses (CA or MCA categories) or descriptive
  respondent weights. No p-values, automatic detrending or claim of unidimensionality.
  At least five distinct first-axis values are required. Subset CA and JCA are not
  supported.}
\seealso{Worked usage in \code{vignette("v08-advanced-mca")} ,
  \code{vignette("v13-reporting-interface")}. Follow the prerequisites and inspect the
  diagnostics; some chunks require optional packages or prior chunks.}
\examples{
data(soil_practices)
fit <- mca_fit(soil_practices,
               active = c("soil_testing", "fertilizer_plan", "liming",
                          "cover_crop", "no_till"))
# Example 1: arch diagnostic for MCA categories
form_arch(fit, cloud = "categories")
# Example 2: arch diagnostic for MCA individuals
form_arch(fit, cloud = "individuals")
# Example 3: arch diagnostic on a CA map
tab <- matrix(c(20, 12, 6, 3, 2, 1, 4, 10, 14, 8, 3, 2,
                1, 3, 7, 12, 16, 9), nrow = 6,
              dimnames = list(paste0("region", 1:6),
                              c("never", "occasional", "regular")))
form_arch(ca_fit(tab))
}
