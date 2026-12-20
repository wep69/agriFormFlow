\name{form_longitudinal_invariance}
\alias{form_longitudinal_invariance}
\title{Stagewise ordinal longitudinal invariance}
\usage{
form_longitudinal_invariance(data, occasion_items,
  stage = c("configural", "thresholds", "loadings", "intercepts", "residuals"),
  fit = FALSE)
}
\arguments{
\item{data}{Wide data with one row per independent respondent.}
\item{occasion_items}{Named list of corresponding ordered indicators in matching order
  at each occasion.}
\item{stage}{Cumulative equality-constraint stage.}
\item{fit}{Fit the generated syntax if TRUE; otherwise only generate syntax.}
}
\description{Stagewise ordinal longitudinal invariance.}
\value{Generated syntax, item mapping, optional fit indices and admissibility audit.
  Wu-Estabrook identification, theta parameterization and WLSMV. Complete ordered items
  with at least three categories; no automatic decision.}
\seealso{Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("lavaan", quietly = TRUE) && requireNamespace("semTools", quietly = TRUE)) {
  set.seed(18)
  d <- as.data.frame(matrix(sample(1:3,600,TRUE),100,6))
  names(d) <- letters[1:6]; d[] <- lapply(d,ordered,levels=1:3)
  form_longitudinal_invariance(d,list(t1=letters[1:3],t2=letters[4:6]),
    stage="thresholds",fit=FALSE)$syntax
}
}
