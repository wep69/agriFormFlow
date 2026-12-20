\name{form_quality_sensitivity}
\alias{form_quality_sensitivity}
\title{Compare full and explicitly reviewed subsets}
\usage{form_quality_sensitivity(data, exclude, analysis, reason)}
\arguments{
\item{data}{Data frame or metadata-aware form without attached survey design.}
\item{exclude}{Explicit aligned logical vector, TRUE for reviewed exclusions in the
  sensitivity analysis only.}
\item{analysis}{Function receiving the same input type and returning an analysis result.}
\item{reason}{Nonempty explanation for reviewed exclusions.}
}
\description{Run a user-supplied analysis on the full data and a reviewed subset without
  altering input.}
\details{Metadata and missingness are retained for form objects. Survey designs are
  rejected. Stochastic callbacks should control their own seeds. No automatic filtering
  based on flags.}
\value{List containing full and sensitivity results, counts, excluded row positions and
  reason.}
\examples{
d <- data.frame(y=1:4)
form_quality_sensitivity(d,c(FALSE,FALSE,FALSE,TRUE),
 function(d) mean(d$y),"Illustrative reviewed exclusion")
}
