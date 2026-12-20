\name{form_ega_compare}
\alias{form_ega_compare}
\title{Compare EGA and EFA item allocations descriptively}
\usage{
form_ega_compare(ega,efa)
}
\arguments{
\item{ega}{A form_ega result.}
\item{efa}{A form_efa result fitted to the same substantive sample and items.}
}
\description{Compare EGA and EFA item allocations descriptively.}
\value{An agri_network_compare with allocations and adjusted Rand index for assigned
  items.}
\details{Requires same item set and complete-case count but cannot verify identical
  respondents; analyst must confirm. EFA uses largest absolute pattern loading, with
  ties unassigned. Does not select a superior method.}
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

if (requireNamespace("EGAnet", quietly = TRUE) &&
    requireNamespace("psych", quietly = TRUE)) {
  ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
  efa <- form_efa(d, names(d), nfactors = 2, correlation = "pearson")
  # Example 1: descriptive comparison of item allocations
  form_ega_compare(ega, efa)
}
}
