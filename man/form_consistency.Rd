\name{form_consistency}
\alias{form_consistency}
\title{Evaluate explicitly declared logical consistency rules}
\usage{form_consistency(data, rules)}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{rules}{Named list of functions receiving the masked data frame and returning an
  aligned logical vector: TRUE violation, FALSE no violation, NA not assessed.}
}
\description{Evaluate analyst-specified consistency and applicability rules, without
  changing the source data.}
\details{Semantic absences and passive categories are masked. Applicability must be
  explicitly encoded by the analyst. Rule errors stop evaluation, not count as passing.}
\value{An agri_form_consistency object with flags, summary and n.}
\examples{
d <- data.frame(area=c(2,1,NA),irrigated=c(1,3,2))
form_consistency(d,list(area=function(d) d$irrigated>d$area))
}
