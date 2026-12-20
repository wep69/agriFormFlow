\name{form_response_quality}
\alias{form_response_quality}
\title{Descriptive questionnaire response quality diagnostics}
\usage{form_response_quality(data, blocks, levels, agreement = list(),
  duration = NULL, duplicate_cols = NULL, rules = list(),
  thresholds = list(), min_items = 3L)}
\arguments{
\item{data}{Data frame or metadata-aware form.}
\item{blocks}{Named list of item names in actual presentation order, with common
  response anchors within each block.}
\item{levels}{Named list of ordered response labels for each block, including unobserved
  legitimate levels.}
\item{agreement}{Optional named list of raw agreement labels for agreement-format blocks.}
\item{duration}{Optional numeric duration column in seconds.}
\item{duplicate_cols}{Explicit columns for exact complete-response duplicate candidates.}
\item{rules}{Optional named consistency functions, as in \code{form_consistency()}.}
\item{thresholds}{Optional named thresholds: longstring_prop, irv_max (normalized SD),
  extreme_prop, agreement_prop, min_seconds (strict lower bound). No default
  classification thresholds.}
\item{min_items}{Minimum observed item count per block, at least two.}
}
\description{Compute complementary descriptive screening indicators without excluding
  respondents.}
\details{Semantic absences and passive categories are masked. Missing responses break
  runs. Longstring proportion uses observed count. IRV is sample SD of equally spaced
  raw codes, normalized by the scale range for thresholds. Extreme and agreement
  proportions use observed denominators; neither is trait-adjusted. Floor and ceiling
  are item-level response proportions. Identical complete records may be genuine. No
  survey inference. Review thresholds are not validated classifiers. Individual tables
  require explicit opt-in when exported with form_table().}
\value{An agri_response_quality object with metrics, items, flags, review, summary,
  overview, duration and settings.}
\examples{
d <- data.frame(a=c(1,2,3),b=c(1,3,2),c=c(1,2,1))
form_response_quality(d,list(scale=c("a","b","c")),
  list(scale=1:3),thresholds=list(longstring_prop=1))
}
\references{Ward, M. K. and Meade, A. W. (2023). Dealing with careless responding in
  survey data: prevention, identification, and recommended best practices. Annual Review
  of Psychology, 74, 577-596. \doi{10.1146/annurev-psych-040422-045007}.}
