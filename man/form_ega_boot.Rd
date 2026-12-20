\name{form_ega_boot}
\alias{form_ega_boot}
\title{Assess EGA dimensional stability with respondent bootstrap}
\usage{
form_ega_boot(x,B=500L,min_success=.8,seed=123L)
}
\arguments{
\item{x}{A form_ega result.}
\item{B}{Number of bootstrap replicates.}
\item{min_success}{Minimum successful fraction for summaries.}
\item{seed}{Optional local seed.}
}
\description{Assess EGA dimensional stability with respondent bootstrap.}
\value{An agri_ega_boot with dimension frequencies, pair co-membership, exact community
  recovery and failure log.}
\details{Reestimates the same correlation and EGA on each nonparametric draw; not a call
  to bootEGA. Item neighborhood Jaccard includes the item itself, comparing its
  reference and draw communities; disconnected draws count as zero and disconnected
  reference items are NA. Disconnected nodes are not a common community. Exact recovery
  is invariant to class label permutations; frequencies condition on successful fits.
  Pair co-membership conditions additionally on both nodes being assigned. No item
  deletion.}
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

if (requireNamespace("EGAnet", quietly = TRUE)) {
  ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
  # Example 1: respondent bootstrap stability (small B here;
  # use B >= 500 for reporting)
  form_ega_boot(ega, B = 10, seed = 42)
}
}
