\name{form_text_summary}
\alias{form_text_summary}
\title{Summarize term frequencies and document cooccurrences}
\usage{
form_text_summary(x,top_n=30L,min_cooccur=2L)
}
\arguments{
\item{x}{A form_text result.}
\item{top_n}{Number of features used in the summary and cooccurrence network.}
\item{min_cooccur}{Minimum number of shared documents per edge.}
}
\description{Summarize term frequencies and document cooccurrences.}
\value{An agri_text_summary with term counts, document frequency, mean TF-IDF and edges
  (document presence, not a window).}
\details{TF-IDF uses quanteda defaults, count TF and log10 inverse document frequency.
  Jaccard is shared documents divided by union. Terms and edges may disclose sensitive
  information. No significance tests are made.}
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

if (requireNamespace("quanteda", quietly = TRUE)) {
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  # Example 1: term frequencies and cooccurrences
  form_text_summary(x, top_n = 10, min_cooccur = 2)
  # Example 2: top five terms
  form_text_summary(x, top_n = 5, min_cooccur = 3)
}
}
