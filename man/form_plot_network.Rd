\name{form_plot_network}
\alias{form_plot_network}
\title{Plot psychometric networks and their diagnostics}
\usage{
form_plot_network(x,type=c("network","centrality","intervals","stability","dimensions",
  "comembership"),language=c("en","pt-BR"),min_weight=0)
}
\arguments{
\item{x}{Network, EGA or corresponding bootstrap object.}
\item{type}{Network map, centrality, edge intervals, case stability, dimensions or
  co-membership.}
\item{language}{English or Brazilian Portuguese.}
\item{min_weight}{Nonnegative display-only edge magnitude threshold.}
}
\description{Plot psychometric networks and their diagnostics.}
\value{A ggplot object, suitable for form_export_figure.}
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

if (requireNamespace("ggplot2", quietly = TRUE)) {
  net <- form_network(d, names(d), model = "pcor")
  # Example 1: network plot
  form_plot_network(net, "network")
  # Example 2: centrality
  form_plot_network(net, "centrality")
  # Example 3: hide weak edges, Portuguese labels
  form_plot_network(net, "network", language = "pt-BR",
                    min_weight = 0.1)
}
}
