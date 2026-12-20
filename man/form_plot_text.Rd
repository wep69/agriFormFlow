\name{form_plot_text}
\alias{form_plot_text}
\title{Plot aggregate text analysis results}
\usage{
form_plot_text(x,type=c("auto","frequency","network","topics","groups","clusters",
  "map"),language=c("en","pt-BR"),interactive=FALSE)
}
\arguments{
\item{x}{Text summary, lexical CA, cluster or topic result.}
\item{type}{Plot type: auto, frequency, network, topics, groups, clusters, or map.}
\item{language}{English or Brazilian Portuguese.}
\item{interactive}{Return a plotly widget instead of ggplot.}
}
\description{Plot aggregate text analysis results.}
\value{A ggplot or plotly object. Review labels for sensitive content before export.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
  the diagnostics; some chunks require optional packages or prior chunks.}
\examples{
set.seed(42)
topics <- list(
  c("soil", "fertility", "lime", "organic", "matter"),
  c("water", "irrigation", "drought", "rain", "well"),
  c("credit", "market", "price", "cooperative", "transport"))
d <- data.frame(
  region = factor(rep(c("dry", "humid"), each = 30)),
  response = vapply(1:60, function(i) {
    tp <- topics[[sample(3, 1)]]
    paste(sample(tp, 6, TRUE), collapse = " ")
  }, character(1)))

if (requireNamespace("quanteda", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  s <- form_text_summary(x, top_n = 10, min_cooccur = 2)
  # Example 1: term frequencies
  form_plot_text(s, "frequency")
  # Example 2: cooccurrence network in Portuguese
  form_plot_text(s, "network", language = "pt-BR")
  # Example 3: lexical map by region
  form_plot_text(form_text_ca(x, d$region, min_group = 5), "map")
}
}
