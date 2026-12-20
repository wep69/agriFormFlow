\name{form_bws}
\alias{form_bws}
\title{Object-case best-worst scaling}
\usage{
form_bws(data, id, task, item, best, worst, fit = TRUE, max_pairs = 1000000L)
}
\arguments{
\item{data}{Long data with one row per displayed item.}
\item{id, task, item}{Respondent, task and displayed item columns.}
\item{best, worst}{Separate logical or 0/1 markers.}
\item{fit}{Fit paired MaxDiff in addition to counts.}
\item{max_pairs}{Maximum expanded ordered pairs.}
}
\description{Object-case best-worst scaling.}
\value{Exposure-adjusted counts and optional paired MaxDiff model. Not sequential
  best-worst or profile-case BWS.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
d <- data.frame(id=rep(1:2,each=3), task=1,
  item=rep(c("a","b","c"),2), best=c(1,0,0,0,1,0),
  worst=c(0,0,1,0,0,1))
form_bws(d,"id","task","item","best","worst",fit=FALSE)$scores
}
