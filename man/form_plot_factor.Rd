\name{form_plot_factor}
\alias{form_plot_factor}
\title{Factor loadings, CFA diagram and parallel analysis plots}
\usage{
form_plot_factor(x,type=c("loadings","parallel","diagram"),language=c("en","pt-BR"))
}
\arguments{
\item{x}{An agri_form_efa or agri_form_cfa result.}
\item{type}{Loadings, parallel analysis (EFA) or simplified diagram (CFA).}
\item{language}{English or Brazilian Portuguese.}
}
\description{Factor loadings, CFA diagram and parallel analysis plots}
\value{Editable ggplot2 object.}
\details{The CFA diagram depicts standardized measurement loadings only; thresholds,
  residuals and factor covariances are omitted. The EFA loadings plot shows the pattern
  matrix. Parallel analysis plots the observed and permutation quantile of the reduced
  matrix eigenvalues.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
n <- 240
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("ggplot2", quietly = TRUE) &&
    requireNamespace("psych", quietly = TRUE)) {
  efa <- form_efa(items, paste0("q", 1:6), nfactors = 1,
                  correlation = "pearson", parallel_B = 10, seed = 42)
  # Example 1: loadings plot
  form_plot_factor(efa, "loadings")
  # Example 2: parallel analysis plot
  form_plot_factor(efa, "parallel")
  # Example 3: CFA diagram when lavaan is available
  if (requireNamespace("lavaan", quietly = TRUE)) {
    cfa <- form_cfa(items, list(Access = paste0("q", 1:3),
                                Usefulness = paste0("q", 4:6)),
                    validity = FALSE)
    form_plot_factor(cfa, "diagram")
  }
}
}
