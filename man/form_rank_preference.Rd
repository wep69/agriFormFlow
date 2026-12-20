\name{form_rank_preference}
\alias{form_rank_preference}
\title{Bradley-Terry and Plackett-Luce preferences}
\usage{
form_rank_preference(rankings, model = c("plackett_luce", "bradley_terry"), npseudo = 0)
}
\arguments{
\item{rankings}{Numeric matrix of independent rankings; zero means item not
  offered/ranked in the subset; positive integer ranks may tie.}
\item{model}{Plackett-Luce or strict paired Bradley-Terry.}
\item{npseudo}{Nonnegative pseudo-ranking weight; default zero.}
}
\description{Bradley-Terry and Plackett-Luce preferences.}
\value{Engine and normalized worths conditional on model. Not top-k censoring; no
  repeated respondent adjustment.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("PlackettLuce", quietly = TRUE)) {
  r <- rbind(c(1,2,0),c(2,1,0),c(1,0,2),c(2,0,1),c(0,1,2),c(0,2,1))
  colnames(r) <- c("a","b","c")
  form_rank_preference(r,"bradley_terry")$worth
}
}
