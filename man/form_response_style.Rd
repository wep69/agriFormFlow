\name{form_response_style}
\alias{form_response_style}
\title{Describe raw agreement and extreme response styles}
\usage{form_response_style(data, blocks, levels, agreement = list(), min_items = 3L)}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{blocks}{Named list of items in presentation order with common response anchors.}
\item{levels}{Named list of response levels in declared order.}
\item{agreement}{Optional named list of raw agreement labels.}
\item{min_items}{Minimum observed items per block, at least two.}
}
\description{Return unadjusted descriptive response-style metrics without flags or
  reverse scoring.}
\value{An agri_response_quality object. Style measures are in metrics.}
\examples{
d <- data.frame(a=c(1,2),b=c(1,3),c=c(1,2))
form_response_style(d,list(s=names(d)),list(s=1:3),list(s=3))
}
