\name{form_text}
\alias{form_text}
\title{Prepare a sparse document-feature matrix from open responses}
\usage{
form_text(data,text,language=c("pt","en"),stopwords=FALSE,remove_terms=character(),
  ngrams=1L,min_docfreq=2L,min_termfreq=2L)
}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{text}{One character response column.}
\item{language}{Token stopword language, pt or en.}
\item{stopwords}{Remove language stopwords explicitly (default FALSE).}
\item{remove_terms}{Additional literal tokens to remove.}
\item{ngrams}{Positive integer n-gram size. N-grams use the retained token sequence
  after punctuation removal and can cross punctuation; token removal is limited to
  unigrams.}
\item{min_docfreq}{Minimum number of documents containing a feature.}
\item{min_termfreq}{Minimum total token count.}
}
\description{Prepare a sparse document-feature matrix from open responses.}
\value{An agri_text object containing a sparse count matrix, aggregate audit and
  retained row positions. Treat it as potentially identifying.}
\details{No raw response text is returned. Token counts, row positions and model objects
  may still reveal the original text or identities; they are not anonymized. Protected,
  missing, blank and empty-after-processing rows are counted separately. Accents are
  preserved; URLs, punctuation and symbols are removed; numbers are kept. Review
  sensitive content before sharing any outputs. No stemming or translation is performed.
  Survey weights are not used.}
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
  # Example 1: sparse document-feature matrix from open responses
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  x
  # Example 2: bigrams
  form_text(d, "response", language = "en", ngrams = 2,
            min_docfreq = 2, min_termfreq = 2)
}
}
