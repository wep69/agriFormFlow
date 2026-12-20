\name{form_plot_irt}
\alias{form_plot_irt}
\title{Item characteristic and information curves}
\usage{
form_plot_irt(x, type=c("trace", "information", "test_information"), items=NULL,
  theta=seq(-4, 4, length.out=161), language=c("en", "pt-BR"))
}
\arguments{
\item{x}{A converged form_irt fit.}
\item{type}{Category probabilities, item information or test information.}
\item{items}{Optional selected item names; test information uses all items.}
\item{theta}{Strictly increasing finite latent grid on the fitted scale.}
\item{language}{Output language.}
}
\description{Item characteristic and information curves.}
\value{An editable ggplot object with curve data.}
\details{Unidimensional curves only; information assumes local independence. No
  standardization of the Rasch latent variance or confidence bands.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
set.seed(42)
n <- 300
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  # Example 1: item characteristic (trace) curves
  form_plot_irt(fit, "trace")
  # Example 2: item information
  form_plot_irt(fit, "information")
  # Example 3: test information in Portuguese
  form_plot_irt(fit, "test_information", language = "pt-BR")
}
}
