\name{form_text_topics}
\alias{form_text_topics}
\title{Fit exploratory latent topics with LDA or STM}
\usage{
form_text_topics(x,k=2L,engine=c("lda","stm"),group=NULL,min_group=5L,top_n=10L,seed=123L)
}
\arguments{
\item{x}{A form_text result with unweighted counts.}
\item{k}{Number of topics (chosen explicitly).}
\item{engine}{LDA (topicmodels VEM) or STM.}
\item{group}{Optional categorical covariate aligned to original rows, with protected
  values masked; STM uses it in prevalence, LDA only for descriptive summaries.}
\item{min_group}{Minimum retained documents per group.}
\item{top_n}{Number of terms per topic.}
\item{seed}{Nonnegative integer random seed.}
}
\description{Fit exploratory latent topics with LDA or STM.}
\value{An agri_text_topics result with top terms, topic prevalence, optional group
  summaries and private engine fit.}
\details{No automatic topic selection, causal claim or inferential group comparison.
  Inspect engine convergence and sensitivity to initialization and vocabulary. Group
  means are descriptive, not estimateEffect inference. Topic labels are not generated
  automatically.}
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

if (requireNamespace("quanteda", quietly = TRUE) &&
    requireNamespace("topicmodels", quietly = TRUE)) {
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  # Example 1: exploratory LDA topics
  form_text_topics(x, k = 3, engine = "lda", seed = 42)
}
}
