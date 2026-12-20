\name{form_ega}
\alias{form_ega}
\title{Exploratory graph analysis with explicit correlation estimation}
\usage{
form_ega(data,items,levels=list(),reverse=character(),correlation=c("polychoric",
  "tetrachoric","pearson"),model=c("glasso","TMFG"),algorithm=c("walktrap","louvain"),
  npd=c("error","smooth"),correct=.5,seed=123L)
}
\arguments{
\item{data}{Data frame or metadata-aware form, independent cases.}
\item{items}{Distinct item names.}
\item{levels}{Named ordered levels.}
\item{reverse}{Explicit reverse keys.}
\item{correlation}{Pearson, polychoric or tetrachoric. Polychoric scoring requires the
  same number of declared categories per item.}
\item{model}{glasso or TMFG as implemented by EGAnet.}
\item{algorithm}{Walktrap or Louvain community detection.}
\item{npd}{Error or explicitly smooth non-positive definite matrices.}
\item{correct}{Nonnegative ordinal continuity correction.}
\item{seed}{Optional local seed.}
}
\description{Exploratory graph analysis with explicit correlation estimation.}
\value{An agri_form_ega with memberships, network, metadata and private scored data.}
\details{Uses complete cases and
  EGAnet's leading-eigenvector unidimensional check. Disconnected nodes retain NA
    membership. No automatic item deletion or equivalence to latent factors.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

if (requireNamespace("EGAnet", quietly = TRUE)) {
  # Example 1: exploratory graph analysis, Pearson correlations
  ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
  ega
  # Example 2: TMFG model
  form_ega(d, names(d), correlation = "pearson", model = "TMFG",
           seed = 42)
}
}
