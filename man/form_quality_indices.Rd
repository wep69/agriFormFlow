\name{form_quality_indices}
\alias{form_quality_indices}
\alias{print.agri_quality_indices}
\title{Additional per-respondent response-quality indices}
\usage{
form_quality_indices(data, blocks, levels, synonyms = list(),
  antonyms = list(), duration = NULL, block_durations = list(),
  text_cols = NULL, generic_text = character(), hamming_k = 1L,
  duplicate_cols = NULL, mahalanobis = TRUE, min_items = 3L,
  min_pairs = 3L)
}
\arguments{
\item{data}{Data frame or metadata-aware form. Semantic absences and passive
categories are masked exactly as in \code{\link{form_response_quality}}.}
\item{blocks}{Named list of item names in actual presentation order, with
common response anchors within each block.}
\item{levels}{Named list of ordered response labels for each block.}
\item{synonyms, antonyms}{Lists of declared item pairs, each
\code{c("item_a", "item_b")}, within a single block. Synonym pairs are
expected to receive similar answers; antonym pairs are expected to receive
mirrored answers on the block anchors. The package cannot infer which pairs
these are; undeclared pairs are not assessed.}
\item{duration}{Optional name of a numeric duration column in seconds. The
speeding index is \code{duration / median(duration)} over observed
durations, so values well below 1 mean much faster than the typical
respondent in this sample.}
\item{block_durations}{Optional named list mapping block names to duration
columns (paradata per block); the per-block ratio to that block's median is
reported and the minimum ratio is carried to the person level.}
\item{text_cols}{Optional character columns with open-text answers.}
\item{generic_text}{Character vector of analyst-declared generic answers
(compared after lower-casing, trimming and collapsing whitespace). No
generic phrase list is embedded in the package.}
\item{hamming_k}{Declared Hamming distance for near-duplicate candidates
(default 1). Records incomplete on the duplicate columns are not assessed
(\code{NA}).}
\item{duplicate_cols}{Columns for the near-duplicate search; default is all
declared block items.}
\item{mahalanobis}{Compute robustified Mahalanobis distances per block
(default \code{TRUE}).}
\item{min_items}{Minimum observed items per block for person metrics.}
\item{min_pairs}{Minimum complete even-odd pairs for the even-odd
correlation (the mean absolute half difference needs two pairs).}
}
\description{
Computes the screening indices that complement
\code{\link{form_response_quality}}: even-odd consistency, declared
synonym/antonym pair consistency, robustified Mahalanobis distance,
speeding relative to the sample median duration, Hamming near-duplicates
and open-text emptiness/genericness. Longstring proportion and normalized
intra-individual variability are carried over with the same definitions as
in \code{form_response_quality()} so that
\code{\link{form_quality_rules}} can combine all signals in one place. No
index is a classifier and no respondent is excluded.
}
\details{
Even-odd consistency pairs the 1st with the 2nd presented item, the 3rd
with the 4th, and so on within each block; it reports the intra-individual
Pearson correlation across pairs (minimum across blocks) and the normalized
mean absolute difference between halves (maximum across blocks). A constant
responder has zero variance in both halves, so the correlation is
\code{NA} (counted in \code{diagnostics}) while the mean absolute
difference is 0; such records are visible through longstring/IRV, not
through even-odd. Synonym/antonym indices are mean normalized absolute
deviations from the expected (mirrored) answer, in \code{[0, 1]}.
Mahalanobis distances use a median centre, a shrinkage covariance and one
reweighting step on complete cases per block; this is not an MCD estimator.
Ordinal codes are treated as equally spaced, ties are pervasive, and the
chi-square reference p-value is a rough ordering device only, especially
with few categories or few complete cases. Speeding is relative to this
sample's median, which itself shifts if many respondents are fast; it says
nothing about reading time in absolute terms. Near-duplicates and identical
open text can reflect genuinely homogeneous respondents (for example
consistent non-adopters answering the lowest anchor throughout) and shared
household or enumerator contexts; they are candidates for review, not
evidence about any individual. Empty text may be legitimate non-response to
an optional item.
}
\value{
An \code{agri_quality_indices} object with per-person \code{metrics},
per-block \code{by_block}, an index \code{summary}, \code{diagnostics},
\code{settings}, and the invariant fields \code{estimand},
\code{assumptions}, \code{limitations}, \code{n} and \code{call}.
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
idx$metrics[1, c("even_odd_r", "antonym_mad", "speeding_ratio")]

## Open text and near-duplicates (declared generic phrases only)
d$comment <- sample(c("uses cover crops", "no credit access", "", "ok"),
                    n, replace = TRUE)
idx2 <- form_quality_indices(d, list(scale = paste0("q", 1:8)),
  list(scale = 1:5), text_cols = "comment", generic_text = c("ok", "none"),
  hamming_k = 0L)
idx2$summary

## Two blocks with per-block paradata durations
d$t_scale <- d$seconds; d$t_other <- round(rlnorm(n, log(90), .4))
d$r1 <- mk(0); d$r2 <- mk(.5); d$r3 <- mk(-.5); d$r4 <- mk(0)
idx3 <- form_quality_indices(d,
  list(scale = paste0("q", 1:8), other = paste0("r", 1:4)),
  list(scale = 1:5, other = 1:5),
  block_durations = list(scale = "t_scale", other = "t_other"))
head(idx3$by_block)
}
\references{
Ward, M. K. and Meade, A. W. (2023). Dealing with careless responding in
survey data: prevention, identification, and recommended best practices.
Annual Review of Psychology, 74, 577-596.
\doi{10.1146/annurev-psych-040422-045007}.

Curran, P. G. (2016). Methods for the detection of carelessly invalid
responses in survey data. Journal of Experimental Social Psychology, 66,
4-19. \doi{10.1016/j.jesp.2015.07.006}.
}
\seealso{
\code{\link{form_response_quality}}, \code{\link{form_quality_rules}}
}
