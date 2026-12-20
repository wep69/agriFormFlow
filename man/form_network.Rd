\name{form_network}
\alias{form_network}
\title{Fit a psychometric conditional association network}
\usage{
form_network(data,items,model=c("glasso","pcor","ising","mgm"),correlation=c("pearson",
  "polychoric","tetrachoric"),levels=list(),reverse=character(),types=NULL,gamma=.5,
  npd=c("error","smooth"),correct=.5,rule=c("AND","OR"),seed=123L,redundancy=.85)
}
\arguments{
\item{data}{Data frame or metadata-aware form, independent respondents only.}
\item{items}{Distinct item names.}
\item{model}{Partial correlations, EBIC graphical lasso, Ising or mixed graphical model.}
\item{correlation}{Pearson, polychoric or tetrachoric for Gaussian networks; leave
  Pearson for Ising and MGM. Polychoric scoring requires the same number of declared
  categories per item.}
\item{levels}{Named ordered levels for scoring; ordered factors retain levels.}
\item{reverse}{Explicit reverse-scored items, never automatic.}
\item{types}{Named MGM variable types g (Gaussian), c (factor) or p (Poisson).}
\item{gamma}{EBIC tuning parameter, not a significance level.}
\item{npd}{Error or explicitly authorize correlation smoothing.}
\item{correct}{Nonnegative continuity correction for ordinal correlations.}
\item{rule}{AND or OR rule for nodewise Ising/MGM estimation.}
\item{seed}{Optional local seed.}
\item{redundancy}{Absolute marginal correlation screening threshold.}
}
\description{Fit a psychometric conditional association network.}
\value{An agri_form_network with adjacency, edge/node metrics and metadata; retains
  private scored cases for refitting.}
\details{Complete cases; protected values masked. GGM on ordinal correlations concerns
  latent responses. MGM uses unsigned aggregate edge magnitudes; expected influence is
  unavailable. Edges are conditional associations, not causal effects or tests. No
  automatic deletion or minimum sample size recommendation.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

# Example 1: partial-correlation network (no optional package needed)
net <- form_network(d, names(d), model = "pcor")
net
# Example 2: glasso network when qgraph is available
if (requireNamespace("qgraph", quietly = TRUE)) {
  form_network(d, names(d), model = "glasso")
}
# Example 3: stronger EBIC penalty
if (requireNamespace("qgraph", quietly = TRUE)) {
  form_network(d, names(d), model = "glasso", gamma = 0.25)
}
}
