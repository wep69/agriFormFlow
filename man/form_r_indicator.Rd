\name{form_r_indicator}
\alias{form_r_indicator}
\alias{print.agri_r_indicator}
\title{R-indicator of representativity with partial indicators}
\usage{
form_r_indicator(audit, partial = c("none", "unconditional", "conditional",
  "both"), outcome_sd = NULL, adjusted_weights = NULL, outcome = NULL)
}
\arguments{
\item{audit}{Object from \code{\link{form_nonresponse_audit}}.}
\item{partial}{Partial indicators to compute: \code{"none"},
\code{"unconditional"}, \code{"conditional"} or \code{"both"}.
Unconditional partials measure how much of the propensity spread a
variable accounts for on its own (standard deviation of category mean
propensities; for a numeric auxiliary, of its linear projection, with
quartile bins used only to localise categories). Conditional partials
refit the propensity model without the variable and report
\eqn{\sqrt{\max(0, Var(\rho) - Var(\rho_{-z}))}}, its contribution given
the remaining auxiliaries. Category rows are signed
\eqn{\sqrt{share}\,(\bar\rho_k - \bar\rho)} (unconditional) so that
negative values flag under-represented groups.}
\item{outcome_sd}{Optional standard deviation of a study outcome, used to
turn the standardised bias bound into outcome units.}
\item{adjusted_weights}{Optional post-adjustment (e.g. calibrated) weights
for respondents, in the order of respondents in \code{audit$data};
compared side by side with the base weights (Kish design effect,
effective n, and the respondent-weighted propensity spread).}
\item{outcome}{Optional respondent outcome aligned with
\code{adjusted_weights}; base-weighted and adjusted-weighted respondent
means are reported side by side. No adjustment is performed here.}
}
\value{
An \code{agri_r_indicator} object with \code{summary}
(R = 1 - 2*SD(propensities), coefficient of variation, bias bounds),
partial-indicator tables when requested, the optional weighting
comparison, and \code{estimand}, \code{assumptions},
\code{limitations}, \code{diagnostics}, \code{n}, \code{n_eff},
\code{call}. The SD is the (weighted) population SD over the frame,
\eqn{\sqrt{\sum w(\rho-\bar\rho)^2/\sum w}}.
}
\description{
Computes the R-indicator \eqn{R = 1 - 2\,SD(\hat\rho)} from an audit,
with unconditional/conditional partial indicators localising
under-represented groups, an upper bound for nonresponse bias, and an
optional side-by-side diagnostic of a weighting adjustment.
}
\details{
R close to 1 means estimated propensities are similar across the frame
\emph{given the auxiliaries in the model}; it is not evidence of absence
of nonresponse bias. The bias of a respondent mean is approximately
\eqn{Cov(\rho, y)/\bar\rho}, bounded in absolute value by
\eqn{CV(\rho)\,SD(y)}; the standardised bound \eqn{CV(\rho)} (and
\eqn{CV(\rho)/2} for a proportion) is reported as an upper bound, not an
estimate of the bias. If the outcome is unrelated to the auxiliaries but
related to unobserved drivers of response, R can be near 1 while the
respondent mean is badly biased; this limitation is printed with every
object. For a margins-only audit, R and unconditional partials are
computed per margin variable from the plug-in category propensities and
conditional partials are unavailable.
}
\seealso{
\code{\link{form_nonresponse_audit}}, \code{\link{form_survey_metadata}}
}
\examples{
# Example 1: R and unconditional partials locate the planted group
set.seed(2)
n <- 1000
fr <- data.frame(region = factor(sample(c("North", "South"), n, TRUE)),
                 tenure = factor(sample(c("owner", "tenant"), n, TRUE,
                                        c(0.7, 0.3))))
fr$responded <- rbinom(n, 1, plogis(0.6 - 1.4 * (fr$tenure == "tenant")))
aud <- form_nonresponse_audit(fr, "responded", c("region", "tenure"))
form_r_indicator(aud, partial = "unconditional")
# Example 2: conditional partials and a bias bound in outcome units
form_r_indicator(aud, partial = "conditional", outcome_sd = 2.5)$summary
# Example 3: margins-only plug-in R (declared approximation)
mg <- data.frame(variable = "region", category = c("North", "South"),
                 pop_share = c(0.5, 0.5), resp_share = c(0.38, 0.62))
form_r_indicator(form_nonresponse_audit(margins = mg,
                                        response_rate = 0.62),
                 partial = "unconditional")
}
