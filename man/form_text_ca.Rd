\name{form_text_ca}
\alias{form_text_ca}
\title{Explore lexical correspondence between respondent groups}
\usage{
form_text_ca(x,group,min_group=5L,nd=2L,max_mb=128)
}
\arguments{
\item{x}{A form_text result.}
\item{group}{Categorical vector aligned to original rows; mask protected group values
  before supplying it.}
\item{min_group}{Minimum retained documents per group.}
\item{nd}{Number of CA axes.}
\item{max_mb}{Maximum approximate dense group-feature table storage in MiB (not peak
  memory).}
}
\description{Explore lexical correspondence between respondent groups.}
\value{An agri_text_ca object with descriptive CA, group counts and metadata.}
\details{Uses aggregate token counts, not independent respondents. No chi-square
  p-values or bootstrap inference for tokens. Long responses contribute more tokens.}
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
  # Example 1: lexical correspondence between regions
  form_text_ca(x, d$region, min_group = 5)
}
}
