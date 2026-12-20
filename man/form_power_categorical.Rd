\name{form_power_categorical}
\alias{form_power_categorical}
\title{Prospective power and sample size for categorical designs}
\usage{
form_power_categorical(design = c("two_proportions", "chisq", "logistic",
  "ordinal", "cluster_proportion"), effect, icc = NULL, cluster_size = NULL,
  deff = 1, nonresponse = 0, multiplicity = 1, alpha = 0.05, power = 0.80,
  seed = NULL, n = NULL, alternative = c("two.sided", "one.sided"),
  simulate = FALSE, B = 2000L, ...)
}
\arguments{
\item{design}{One of \code{"two_proportions"}, \code{"chisq"},
  \code{"logistic"}, \code{"ordinal"}, \code{"cluster_proportion"}.}
\item{effect}{Named list with the design-specific effect, always declared
  by the user. \code{two_proportions}/\code{cluster_proportion}:
  \code{list(p1, p2)} (optional \code{ratio = n2/n1}, two-proportions
  only). \code{chisq}: \code{list(w, df)} with Cohen's w stated explicitly,
  or \code{list(p_alt, p_null)} cell probabilities from which w is derived.
  \code{logistic}: binary predictor \code{list(p0, p1, prevalence)} or
  \code{list(p0, odds_ratio, prevalence)}; continuous predictor
  \code{list(p_event, odds_ratio, sd_x)} with optional \code{r2} (multiple
  correlation of the predictor with adjustment covariates, Hsieh et al.
  1998). \code{ordinal}: \code{list(odds_ratio, probs)} with anticipated
  average category probabilities, or \code{list(odds_ratio, probs_control)}
  (Whitehead 1993 proportional odds).}
\item{icc}{Intracluster correlation; required for
  \code{cluster_proportion}, ignored otherwise (declared, not assumed).}
\item{cluster_size}{Individuals per cluster; required for
  \code{cluster_proportion}.}
\item{deff}{Extra design effect multiplier (e.g. weighting), applied on top
  of any cluster design effect. Default 1 (no inflation).}
\item{nonresponse}{Anticipated nonresponse/loss proportion in [0, 1); the
  field sample is inflated by \code{1/(1 - nonresponse)}.}
\item{multiplicity}{Number of confirmatory tests; Bonferroni
  \code{alpha/multiplicity} is used and declared.}
\item{alpha}{Two-sided (default) significance level before multiplicity.}
\item{power}{Target power.}
\item{seed}{Seed for the optional simulation check; required when
  \code{simulate = TRUE}.}
\item{n}{Optional prospective total field sample size at which the MDE and
  achieved power are also reported. This is a planning quantity, never an
  observed sample: post hoc power is refused (see Details).}
\item{alternative}{\code{"two.sided"} (default) or \code{"one.sided"}.}
\item{simulate}{If \code{TRUE}, run a seeded simulation of achieved power
  at the analysable design as a conference check on the closed form.}
\item{B}{Simulation replicates when \code{simulate = TRUE}.}
\item{...}{Catches and refuses post hoc requests
  (\code{post_hoc}, \code{observed_power}, \code{observed_effect}).}
}
\description{Closed-form prospective sample size, power curve and minimum
detectable effect (MDE) for two proportions, chi-square association,
logistic regression, proportional-odds ordinal outcomes and two-arm cluster
designs with a binary outcome. An explicit, substantively justified
\code{effect} is required: no Cohen convention is ever substituted
silently. Post hoc ("observed") power is refused.}
\value{An \code{agri_power_categorical} object with \code{summary}
(required analysable and field n, clusters where relevant, achieved
power), \code{curve} (power by field n; never a single n without the
curve), \code{mde}, \code{estimand}, \code{assumptions},
\code{limitations}, \code{diagnostics}, \code{n}, \code{call} and
\code{seed}.}
\details{Approximations are normal/noncentral-chi-square planning
approximations, not exact tests: two proportions use the pooled-null /
unpooled-alternative standard errors; chi-square uses the noncentral
chi-square with \code{ncp = N w^2}; logistic uses Fisher-information
(Wald) variance, Hsieh-Bloch-Larsen (1998) for a continuous predictor;
ordinal uses Whitehead (1993) for proportional odds with equal
allocation; cluster inflates the individual-level size by
\code{1 + (cluster_size - 1) icc} and rounds up to whole clusters per
arm. Inflation order is declared in the object: multiplicity adjusts
alpha first, then the analysable n is multiplied by \code{deff} (and the
cluster design effect) and divided by \code{1 - nonresponse}.
\strong{Post hoc power is refused}: power computed from an observed
effect or observed p-value adds no information beyond the p-value
(Hoenig and Heisey 2001); report the estimate with its confidence
interval, or plan prospectively with \code{\link{form_power_simulation}}.}
\seealso{\code{\link{form_power_simulation}} for scenario simulation as a
conference check.}
\examples{
# Example 1: two proportions, adoption 30\% vs 45\%, with nonresponse
form_power_categorical("two_proportions", list(p1 = 0.30, p2 = 0.45),
                       nonresponse = 0.15)
# Example 2: cluster design, declared ICC and cluster size
form_power_categorical("cluster_proportion", list(p1 = 0.30, p2 = 0.45),
                       icc = 0.05, cluster_size = 20)
# Example 3: ordinal outcome (Whitehead) and MDE at a planned n
form_power_categorical("ordinal",
                       list(odds_ratio = 2, probs = c(0.3, 0.4, 0.3)),
                       n = 300)
}
