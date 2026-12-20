\name{form_table}
\alias{form_table}
\title{Prepare scientific publication tables from existing results}
\usage{
form_table(x, tables = NULL, language = c("en", "pt-BR"), digits = 3L,
  decimal_mark = NULL, top_n = 10L, adjusted_inertia = TRUE,
  include_individuals = FALSE, columns = NULL, metadata = NULL)
}
\arguments{
\item{x}{Fitted CA or MCA, their diagnostics, MCA inertia, native dimension description,
  metric or coordinate bootstrap, association table/test/effect, permutation result,
  response quality or consistency diagnostics, reliability, EFA, CFA, invariance or IRT
  results.}
\item{tables}{NULL for all available nonprivate tables, or selected table identifiers.}
\item{language}{Language for captions and general methodological notes.}
\item{digits}{Decimal places for display, from 0 to 12.}
\item{decimal_mark}{NULL for locale default, or a period or comma.}
\item{top_n}{Ranking size when diagnostics are constructed from a fit; stored
  diagnostics preserve their original filters.}
\item{adjusted_inertia}{Include adjusted inertia for eligible ordinary MCA fits.}
\item{include_individuals}{Explicit permission to include respondent-level tables, which
  may disclose identities.}
\item{columns}{Optional named list of column identifiers to retain in selected tables.}
\item{metadata}{Optional `agri_survey_metadata` object from
\code{\link{form_survey_metadata}}. When supplied, a `survey_metadata`
field/value table is appended (raw values language-independent;
unreported fields stay `NA`), the rendered
\code{\link{form_metadata_block}} is stored in
`metadata$survey_metadata_block` for footnote use, and completeness and
consistency flags enter the notes. When `NULL` (default) the notes
declare that survey metadata were not reported. `x` itself may be an
`agri_survey_metadata` object.}
}
\value{An \code{agri_form_tables} object with named raw and display data frames,
  captions, methodological notes and metadata.}
\description{Standardize scientific tables while preserving underlying numeric results.}
\details{Technical identifiers are preserved across languages. Empty tables remain empty
  and unavailable values are not replaced by zero. Very small finite values are
  displayed in scientific notation. Thresholds are descriptive. No new inferential model
  is fitted; ordinary adjusted MCA inertia may require an additional SVD. External raw
  bootstrap and dimension-description outputs are not automatically converted.}
\examples{
f <- ca_fit(matrix(c(30,10,12,28),2),backend="native")
t <- form_table(f,language="pt-BR",digits=3)
t$raw$eigen
}
