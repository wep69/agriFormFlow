\name{form_survey_metadata}
\alias{form_survey_metadata}
\alias{form_metadata_block}
\alias{print.agri_survey_metadata}
\alias{format.agri_survey_metadata}
\title{AAPOR-style survey metadata for reporting}
\usage{
form_survey_metadata(target_population = NULL, frame = NULL,
  design_type = c("unknown", "probability", "nonprobability", "census"),
  mode = NULL, field_start = NULL, field_end = NULL, n_invited = NULL,
  n_respondents = NULL, n_by_subgroup = NULL, response_rate = NULL,
  response_rate_definition = NULL, weighting = NULL, margin_source = NULL,
  ai_use = NULL, coders = NULL, sponsor = NULL, questionnaire = NULL,
  deff = NULL, n_eff = NULL)

form_metadata_block(metadata, language = c("en", "pt-BR"),
  heading_level = 2L)
}
\arguments{
\item{target_population, frame, mode, weighting, margin_source, ai_use,
  coders, sponsor, questionnaire}{Single strings describing, respectively,
  the target population, sampling
frame, data-collection mode(s), weighting procedure, source of population
margins, any AI use in collection/coding, human coders, sponsor and
questionnaire/instrument. \code{NULL} means \emph{not reported}: the
absence is declared in the object and in rendered blocks, never filled
by guessing.}
\item{design_type}{One of \code{"probability"}, \code{"nonprobability"},
\code{"census"}, \code{"unknown"} (default; declared as not reported).}
\item{field_start, field_end}{Field-period dates (\code{Date} or ISO
\code{"YYYY-MM-DD"} strings) or \code{NULL}.}
\item{n_invited, n_respondents}{Gross invited/eligible and respondent
counts (nonnegative integers) or \code{NULL}.}
\item{n_by_subgroup}{Optional named numeric vector of respondent counts by
subgroup, or a data frame with columns \code{subgroup} and \code{n}.}
\item{response_rate}{Response proportion in [0, 1] as declared by the
analyst, or \code{NULL}. It is never computed from the counts, because
the denominator definition (eligibility, partials) is part of the
disclosure; inconsistencies with the counts are flagged instead.}
\item{response_rate_definition}{Definition used (e.g. an AAPOR RR code and
how partials/eligibility were handled) or \code{NULL}.}
\item{deff, n_eff}{Optional design effect and effective sample size for the
headline estimates, as reported alongside tables.}
\item{metadata}{Object from \code{form_survey_metadata}.}
\item{language}{\code{"en"} (default) or \code{"pt-BR"}.}
\item{heading_level}{Markdown heading level for the block title (1--6),
or \code{0} for no heading.}
}
\value{
\code{form_survey_metadata} returns an \code{agri_survey_metadata} object
with \code{fields} (named list, \code{NA} where not reported),
\code{missing_fields}, \code{completeness} (share of core fields
reported), \code{diagnostics} (consistency flags), and \code{estimand},
\code{assumptions}, \code{limitations}, \code{n}, \code{n_eff},
\code{call}.

\code{form_metadata_block} returns a character vector of Markdown lines
(a two-column table) ready to embed in \code{form_report()} output or as
a \code{form_table()} footnote block; integration into those functions
consumes this block. Not-reported fields are rendered explicitly as
"Not reported" / "Nao informado", never omitted silently.
\code{format} on the metadata object is the same block.
}
\description{
Records AAPOR-style transparency metadata (population, frame, probability
vs nonprobability design, mode, field dates, gross and subgroup n,
response rate and its definition, weighting and margin source, AI/coder
use) and renders it as a Markdown block for reports and table footnotes.
}
\details{
This is a disclosure object, not an estimator: it records what was
declared and names what is missing. Nothing is inferred from the data,
and the response rate is never back-computed from the counts.
}
\seealso{
\code{\link{form_nonresponse_audit}}, \code{\link{form_r_indicator}}
}
\examples{
# Example 1: complete disclosure
md <- form_survey_metadata(
  target_population = "Family farms in the Zona da Mata, PB",
  frame = "State rural registry extract, 2026",
  design_type = "probability", mode = "face-to-face",
  field_start = "2026-03-02", field_end = "2026-04-17",
  n_invited = 1200, n_respondents = 864,
  response_rate = 0.72,
  response_rate_definition = "AAPOR RR3; partials counted as responses",
  weighting = "Raking to registry margins (region x farm size)",
  margin_source = "State rural registry totals, 2026",
  ai_use = "None", coders = "Two trained coders, 10\% double-coded")
md
# Example 2: partial disclosure - absences are declared, not guessed
form_survey_metadata(mode = "web", n_respondents = 412)$missing_fields
# Example 3: subgroup counts and design summaries, rendered as a block
md2 <- form_survey_metadata(
  design_type = "probability", n_respondents = 864,
  n_by_subgroup = c(North = 402, South = 462), deff = 1.38, n_eff = 626)
cat(form_metadata_block(md2), sep = "\n")
}
