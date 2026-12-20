\name{form_text_cluster}
\alias{form_text_cluster}
\title{Cluster documents using cosine distance and average linkage}
\usage{
form_text_cluster(x,k=2L,max_mb=128)
}
\arguments{
\item{x}{A form_text result.}
\item{k}{Number of clusters.}
\item{max_mb}{Maximum approximate dense pairwise matrix storage in MiB.}
}
\description{Cluster documents using cosine distance and average linkage.}
\value{An agri_text_cluster object with cluster sizes and private row assignments.}
\details{Uses count TF-IDF; documents with zero TF-IDF are rejected. No automatic
  cluster naming or validation of true classes.}
\seealso{Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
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
  # Example 1: cosine-distance document clusters
  form_text_cluster(x, k = 3)
  # Example 2: two clusters
  form_text_cluster(x, k = 2)
}
}
