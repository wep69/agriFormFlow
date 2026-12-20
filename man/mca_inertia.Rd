\name{mca_inertia}
\alias{mca_inertia}
\title{Full ordinary MCA spectrum and adjusted inertia}
\usage{mca_inertia(x, target = 80, storage = c("auto", "dense", "sparse"), max_mb = 512)}
\arguments{
\item{x}{An ordinary indicator, Burt or adjusted \code{agri_mca} fit without passive
  categories or weights.}
\item{target}{Descriptive cumulative percentage target, strictly above zero and at most
  100.}
\item{storage}{Indicator spectrum storage: auto, dense or sparse.}
\item{max_mb}{Estimated working allocation budget in MiB, not a peak-memory guarantee.}
}
\value{A list with class \code{agri_mca_inertia}, compatible with \code{interpret()}. A
  list with full spectrum table, denominators and descriptive dimension criteria.}
\description{Compare full ordinary indicator and Burt inertia with Benzecri and
  Greenacre adjustments.}
\details{Uses the active indicator geometry independently of the number of retained
  axes. Corrections are not applied to JCA, specific MCA or ordered MCA. Greenacre
  percentages need not sum to 100. Undefined percentages are NA. Criteria are
  descriptive, not tests. Coordinates are not changed.}
\references{Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC Press.}
\seealso{Worked usage in \code{vignette("v08-advanced-mca")} ,
  \code{vignette("v09-mixed-data")}. Follow the prerequisites and inspect the
  diagnostics; some chunks require optional packages or prior chunks.}
\examples{
data(soil_practices)
fit <- mca_fit(soil_practices,
               active = c("soil_testing", "fertilizer_plan", "liming",
                          "cover_crop", "no_till"),
               method = "indicator")
# Example 1: full spectrum and adjusted inertia
mca_inertia(fit)
# Example 2: descriptive cumulative target
mca_inertia(fit, target = 60)
# Example 3: sparse storage route
mca_inertia(fit, storage = "sparse")
}
