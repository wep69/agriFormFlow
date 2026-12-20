\name{form_quality_rules}
\alias{form_quality_rules}
\alias{print.agri_quality_rules}
\alias{form_quality_sensitivity_design}
\alias{print.agri_quality_sensitivity_design}
\title{Combined pre-specified review rule over quality signals}
\usage{
form_quality_rules(indices, thresholds, min_signals = 2L, quality = NULL)

form_quality_sensitivity_design(design, flagged, outcome, reason,
  conf_level = 0.95)
}
\arguments{
\item{indices}{An \code{agri_quality_indices} object.}
\item{thresholds}{Named list of declared signal thresholds. Allowed names:
\code{even_odd_r_below}, \code{even_odd_mad_above},
\code{synonym_mad_above}, \code{antonym_mad_above},
\code{mahalanobis_p_below}, \code{speeding_ratio_below},
\code{block_speeding_ratio_below}, \code{near_duplicate} (must be
\code{TRUE}; uses the \code{hamming_k} declared in
\code{form_quality_indices()}), \code{text_empty_prop_at_least},
\code{text_generic_prop_above}, \code{text_duplicate_prop_above},
\code{longstring_prop_at_least}, \code{irv_normalized_at_most}. Declaring a
threshold for an index that was not computed (for example speeding without
a duration column) is an error, not a silent pass.}
\item{min_signals}{Minimum number of simultaneous signals required to flag
a respondent for review (default 2). Signals that could not be assessed
(\code{NA}) never count as present or absent: a respondent is \code{NA}
(indeterminate) when the unassessed signals could still change the
verdict.}
\item{quality}{Optional \code{agri_response_quality} object on the same
respondents; each configured flag column becomes an additional signal named
\code{quality::<flag>}.}
\item{design}{An \code{agri_form_design}, \code{survey.design} or
\code{svyrep.design} object.}
\item{flagged}{Aligned logical vector; \code{TRUE} marks a respondent
flagged for review whose removal defines the sensitivity domain. \code{NA}
is not accepted: resolve indeterminate cases explicitly before calling.}
\item{outcome}{Name of one outcome column in the design variables.}
\item{reason}{Nonempty explanation of the reviewed flagging rule.}
\item{conf_level}{Confidence level for the reported intervals.}
}
\description{
\code{form_quality_rules()} applies analyst-declared thresholds to the
indices from \code{\link{form_quality_indices}} (optionally merged with the
flags of a \code{\link{form_response_quality}} object) and flags
respondents who accumulate at least \code{min_signals} signals
\emph{for review}. The rule is a transparent counting device chosen before
looking at outcomes, not a validated classifier: no threshold is embedded
in the package, no respondent is excluded automatically, and a flag is not
evidence about any individual's honesty or effort.

\code{form_quality_sensitivity_design()} is the design-based counterpart of
\code{\link{form_quality_sensitivity}}: it estimates a survey mean (numeric
outcome) or category proportions (factor/character outcome) on the full
design and on the domain retained after removing respondents flagged for
review, and reports the displacement with a confidence interval that
accounts for the overlap between the two estimates (influence functions for
Taylor designs, replicate weights for replicate designs, via the
\pkg{survey} package). The retained-domain estimate answers a different
estimand than the full estimate; the displacement is a sensitivity
diagnostic, not a bias correction, and weights are not recalibrated.
}
\details{
Because signals are correlated (a constant responder triggers longstring,
low IRV and often near-duplicate status together), the overlap matrix is
part of the result: \code{min_signals = 2} does not mean two independent
pieces of evidence. Report the rule, the thresholds and the flagged share
alongside any sensitivity analysis.

For \code{form_quality_sensitivity_design()}, the flagged set is treated as
fixed: uncertainty in the flagging rule itself is not propagated.
Respondents with a missing outcome are outside both estimates and are
counted in \code{diagnostics}. Degrees of freedom come from
\code{survey::degf()}; intervals use the corresponding t quantile.
}
\value{
\code{form_quality_rules()} returns an \code{agri_quality_rules} object
with the logical \code{signals} matrix, per-respondent \code{review}
table, \code{flagged} row positions, per-signal \code{summary}, the
co-occurrence \code{overlap} matrix of signals, the distribution of signal
counts, and the invariant fields \code{estimand}, \code{assumptions},
\code{limitations}, \code{diagnostics}, \code{n} and \code{call}.

\code{form_quality_sensitivity_design()} returns an
\code{agri_quality_sensitivity_design} object with an \code{estimates}
table (full, retained and displacement, each with SE and interval), Kish
effective sample sizes, and the invariant fields \code{estimand},
\code{assumptions}, \code{limitations}, \code{diagnostics}, \code{n},
\code{n_eff} and \code{call}.
}
\examples{
set.seed(41)
n <- 60; theta <- rnorm(n)
mk <- function(loc, sign = 1) as.integer(cut(
  sign * theta - loc + rlogis(n), c(-Inf, -1.5, -.5, .5, 1.5, Inf)))
d <- data.frame(q1 = mk(-1), q2 = mk(0), q3 = mk(1), q4 = mk(-.5),
                q5 = mk(-1), q6 = mk(0), q7 = mk(1, -1), q8 = mk(-.5, -1),
                seconds = round(rlnorm(n, log(240), .4)))
d[1, paste0("q", 1:8)] <- 5L; d$seconds[1] <- 18
idx <- form_quality_indices(d, list(scale = paste0("q", 1:8)),
  list(scale = 1:5), synonyms = list(c("q1", "q5"), c("q2", "q6")),
  antonyms = list(c("q3", "q7"), c("q4", "q8")), duration = "seconds")
rules <- form_quality_rules(idx, thresholds = list(
  antonym_mad_above = .375, speeding_ratio_below = .4,
  longstring_prop_at_least = .9, irv_normalized_at_most = .05))
rules$flagged

## Merge flags from form_response_quality() as additional signals
q <- form_response_quality(d, list(scale = paste0("q", 1:8)),
  list(scale = 1:5), thresholds = list(longstring_prop = 1))
form_quality_rules(idx, thresholds = list(speeding_ratio_below = .4),
                   quality = q)$summary

## Signal overlap: correlated signals are not independent evidence
rules$overlap

## Design-based sensitivity (needs the survey package)
if (requireNamespace("survey", quietly = TRUE)) {
  set.seed(7)
  d <- data.frame(y = rnorm(120, 10, 2), w = runif(120, .5, 2),
                  stratum = rep(1:4, each = 30), psu = rep(1:24, each = 5))
  d$y[1:6] <- 25
  des <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
  flagged <- seq_len(120) \%in\% 1:6
  form_quality_sensitivity_design(des, flagged, "y",
    "Illustrative reviewed flags")$estimates

  ## Category proportions
  d$adopted <- factor(ifelse(d$y > 10, "yes", "no"))
  des2 <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
  form_quality_sensitivity_design(des2, flagged, "adopted",
    "Illustrative reviewed flags")$estimates

  ## Replicate design
  rep_des <- survey::as.svrepdesign(des$survey_design, type = "JKn")
  form_quality_sensitivity_design(rep_des, flagged, "y",
    "Illustrative reviewed flags")$estimates
}
}
\references{
Ward, M. K. and Meade, A. W. (2023). Dealing with careless responding in
survey data: prevention, identification, and recommended best practices.
Annual Review of Psychology, 74, 577-596.
\doi{10.1146/annurev-psych-040422-045007}.
}
\seealso{
\code{\link{form_quality_indices}}, \code{\link{form_response_quality}},
\code{\link{form_quality_sensitivity}}
}
