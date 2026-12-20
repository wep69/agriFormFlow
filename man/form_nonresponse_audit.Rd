\name{form_nonresponse_audit}
\alias{form_nonresponse_audit}
\alias{print.agri_nonresponse_audit}
\title{Audit unit nonresponse with a response-propensity model}
\usage{
form_nonresponse_audit(frame = NULL, responded = NULL, auxiliaries = NULL,
  weights = NULL, margins = NULL, response_rate = NULL)
}
\arguments{
\item{frame}{Data frame with one row per sampled/frame unit (respondents
and nonrespondents), or \code{NULL} for the margins-only plug-in route.}
\item{responded}{Response indicator: name of a column in \code{frame} or a
vector aligned with its rows; logical or numeric 0/1. \code{NA} rows are
counted and excluded from the model, never imputed.}
\item{auxiliaries}{Character vector of auxiliary columns in \code{frame},
known for respondents and nonrespondents alike (frame/register variables).}
\item{weights}{Optional frame/design weights: column name or numeric vector
aligned with \code{frame}. When supplied and the \pkg{survey} package is
available, the propensity model is \code{survey::svyglm} with
\code{ids = ~1}; otherwise a weighted base-R \code{glm} is used and the
substitution is declared in the object. Weights must be finite and
positive.}
\item{margins}{Margins-only plug-in route (alternative to \code{frame}):
data frame with columns \code{variable}, \code{category},
\code{pop_share} and \code{resp_share} (population and respondent shares
within each variable, each summing to 1), together with
\code{response_rate}. Category propensities are approximated as
\code{response_rate * resp_share / pop_share}; this is an approximation
that cannot see joint distributions or continuous auxiliaries.}
\item{response_rate}{Overall response proportion in (0, 1]; required for
the margins-only route, ignored otherwise.}
}
\value{
An \code{agri_nonresponse_audit} object with the propensity distribution,
predictive-power diagnostics (AUC, McFadden pseudo R-squared, Brier score),
coefficient table, the analysis data actually used, and \code{estimand},
\code{assumptions}, \code{limitations}, \code{diagnostics}, \code{n},
\code{n_eff} and \code{call}.
}
\description{
Fits a logistic response-propensity model on frame auxiliaries (or, with
only population/respondent margins, a declared plug-in approximation) and
reports how well response can be predicted and how propensities are
distributed. Feed the result to \code{\link{form_r_indicator}}.
}
\details{
The estimand is the distribution of estimated response propensities over
the frame/sample, given the declared auxiliaries. Weak auxiliaries produce
propensities close to the overall response rate and therefore a
reassuring-looking representativity picture even when nonresponse is
strongly related to unobserved variables; the predictive power is reported
precisely so that this cannot be read silently. Rows with missing
auxiliaries or missing response status are excluded from the model and
counted; nothing is imputed and no weight is changed.
}
\seealso{
\code{\link{form_r_indicator}}, \code{\link{form_survey_metadata}}
}
\examples{
# Example 1: MAR frame, response depends on region and farm size
set.seed(1)
n <- 800
fr <- data.frame(region = factor(sample(c("North", "South"), n, TRUE)),
                 size_ha = round(rlnorm(n, 3, 0.7), 1))
eta <- -0.4 + 0.9 * (fr$region == "South") + 0.02 * fr$size_ha
fr$responded <- rbinom(n, 1, plogis(eta))
aud <- form_nonresponse_audit(fr, "responded", c("region", "size_ha"))
aud
# Example 2: frame weights supplied (survey::svyglm when available)
fr$w <- ifelse(fr$region == "South", 1.4, 0.8)
form_nonresponse_audit(fr, "responded", c("region", "size_ha"),
                       weights = "w")$summary
# Example 3: margins-only plug-in (no unit-level frame)
mg <- data.frame(variable = "region", category = c("North", "South"),
                 pop_share = c(0.5, 0.5), resp_share = c(0.38, 0.62))
form_nonresponse_audit(margins = mg, response_rate = 0.62)$propensities
}
