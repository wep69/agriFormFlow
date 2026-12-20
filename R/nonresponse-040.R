# Nonresponse representativity (R-indicators) and AAPOR-style survey
# metadata, added in 0.4.0 (Phase 3). Base R for the propensity model;
# the survey package (already in Suggests) is used only when frame
# weights are supplied and it is available. No respondent is excluded,
# imputed or reweighted by these functions: they audit and report.

.aff_nr_wmean <- function(x, w) sum(w * x) / sum(w)
.aff_nr_wsd <- function(x, w) {
  m <- .aff_nr_wmean(x, w)
  sqrt(sum(w * (x - m)^2) / sum(w))
}
.aff_nr_check_scalar_text <- function(v, nm) {
  if (is.null(v)) return(NULL)
  if (!is.character(v) || length(v) != 1L || is.na(v) || !nzchar(trimws(v)))
    .aff_abort("`", nm, "` must be a single non-empty string or NULL (not reported).")
  trimws(v)
}

# Fit the response-propensity model on a prepared data frame with columns
# .responded (0/1), .weight and the auxiliaries. Returns fitted values,
# a coefficient table and the engine actually used.
.aff_nr_fit <- function(d, auxiliaries, use_weights) {
  f <- stats::as.formula(paste(".responded ~",
                               paste(sprintf("`%s`", auxiliaries), collapse = " + ")))
  engine <- "glm (base R)"
  fit <- NULL; warn <- character()
  if (use_weights && requireNamespace("survey", quietly = TRUE)) {
    engine <- "survey::svyglm (quasibinomial, ids = ~1)"
    des <- survey::svydesign(ids = ~1, weights = ~.weight, data = d)
    fit <- withCallingHandlers(
      survey::svyglm(f, design = des, family = stats::quasibinomial()),
      warning = function(w) { warn <<- c(warn, conditionMessage(w))
                              invokeRestart("muffleWarning") })
  } else {
    if (use_weights)
      engine <- "glm with case weights (survey unavailable; design-based SEs not used)"
    fit <- withCallingHandlers(
      stats::glm(f, data = d, family = stats::binomial(),
                 weights = if (use_weights) d$.weight else NULL),
      warning = function(w) { warn <<- c(warn, conditionMessage(w))
                              invokeRestart("muffleWarning") })
  }
  co <- summary(fit)$coefficients
  coef_tab <- data.frame(term = rownames(co), estimate = co[, 1L],
                         std_error = co[, 2L], statistic = co[, 3L],
                         p_value = co[, 4L], row.names = NULL,
                         stringsAsFactors = FALSE)
  list(fitted = as.numeric(stats::fitted(fit)), coefficients = coef_tab,
       engine = engine, warnings = unique(warn),
       converged = isTRUE(fit$converged),
       deviance = fit$deviance, null_deviance = fit$null.deviance,
       df_residual = fit$df.residual)
}

#' Audit unit nonresponse with a response-propensity model
#'
#' @param frame Data frame with one row per sampled/frame unit (respondents
#'   and nonrespondents), or \code{NULL} for the margins-only plug-in route.
#' @param responded Response indicator: name of a column in \code{frame} or a
#'   vector aligned with its rows; logical or numeric 0/1. \code{NA} rows are
#'   counted and excluded from the model, never imputed.
#' @param auxiliaries Character vector of auxiliary columns in \code{frame},
#'   known for respondents and nonrespondents alike (frame/register variables).
#' @param weights Optional frame/design weights: column name or numeric vector
#'   aligned with \code{frame}. When supplied and the \pkg{survey} package is
#'   available, the propensity model is \code{survey::svyglm} with
#'   \code{ids = ~1}; otherwise a weighted base-R \code{glm} is used and the
#'   substitution is declared in the object. Weights must be finite and
#'   positive.
#' @param margins Margins-only plug-in route (alternative to \code{frame}):
#'   data frame with columns \code{variable}, \code{category},
#'   \code{pop_share} and \code{resp_share} (population and respondent shares
#'   within each variable, each summing to 1), together with
#'   \code{response_rate}. Category propensities are approximated as
#'   \code{response_rate * resp_share / pop_share}; this is an approximation
#'   that cannot see joint distributions or continuous auxiliaries.
#' @param response_rate Overall response proportion in (0, 1]; required for
#'   the margins-only route, ignored otherwise.
#' @return An \code{agri_nonresponse_audit} object with the propensity
#'   distribution, predictive-power diagnostics (AUC, McFadden pseudo
#'   R-squared, Brier score), coefficient table, the analysis data actually
#'   used, and \code{estimand}, \code{assumptions}, \code{limitations},
#'   \code{diagnostics}, \code{n}, \code{n_eff} and \code{call}.
#' @details The estimand is the distribution of estimated response
#'   propensities over the frame/sample, given the declared auxiliaries. Weak
#'   auxiliaries produce propensities close to the overall response rate and
#'   therefore a reassuring-looking representativity picture even when
#'   nonresponse is strongly related to unobserved variables; the predictive
#'   power is reported precisely so that this cannot be read silently. Rows
#'   with missing auxiliaries or missing response status are excluded from
#'   the model and counted; nothing is imputed and no weight is changed.
#' @export
#' @seealso \code{\link{form_r_indicator}}, \code{\link{form_survey_metadata}}
#' @examples
#' # Example 1: MAR frame, response depends on region and farm size
#' set.seed(1)
#' n <- 800
#' fr <- data.frame(region = factor(sample(c("North", "South"), n, TRUE)),
#'                  size_ha = round(rlnorm(n, 3, 0.7), 1))
#' eta <- -0.4 + 0.9 * (fr$region == "South") + 0.02 * fr$size_ha
#' fr$responded <- rbinom(n, 1, plogis(eta))
#' aud <- form_nonresponse_audit(fr, "responded", c("region", "size_ha"))
#' aud
#' # Example 2: frame weights supplied (survey::svyglm when available)
#' fr$w <- ifelse(fr$region == "South", 1.4, 0.8)
#' form_nonresponse_audit(fr, "responded", c("region", "size_ha"),
#'                        weights = "w")$summary
#' # Example 3: margins-only plug-in (no unit-level frame)
#' mg <- data.frame(variable = "region", category = c("North", "South"),
#'                  pop_share = c(0.5, 0.5), resp_share = c(0.38, 0.62))
#' form_nonresponse_audit(margins = mg, response_rate = 0.62)$propensities
form_nonresponse_audit <- function(frame = NULL, responded = NULL,
                                   auxiliaries = NULL, weights = NULL,
                                   margins = NULL, response_rate = NULL) {
  call <- match.call()
  if (!is.null(margins)) {
    if (!is.null(frame) || !is.null(responded) || !is.null(auxiliaries) ||
        !is.null(weights))
      .aff_abort("Supply either `frame`/`responded`/`auxiliaries` or `margins`, not both.")
    return(.aff_nr_audit_margins(margins, response_rate, call))
  }
  if (!is.data.frame(frame) || !nrow(frame))
    .aff_abort("`frame` must be a data frame with one row per sampled unit.")
  if (is.null(auxiliaries) || !is.character(auxiliaries) ||
      !length(auxiliaries) || anyNA(auxiliaries) ||
      anyDuplicated(auxiliaries))
    .aff_abort("`auxiliaries` must be a character vector of distinct column names.")
  absent <- setdiff(auxiliaries, names(frame))
  if (length(absent))
    .aff_abort("Auxiliary column(s) not in `frame`: ",
               paste(absent, collapse = ", "), ".")
  if (is.character(responded) && length(responded) == 1L) {
    if (!responded %in% names(frame))
      .aff_abort("`responded` column not in `frame`: ", responded, ".")
    resp_name <- responded; resp <- frame[[responded]]
  } else {
    resp_name <- NA_character_; resp <- responded
  }
  if (is.logical(resp)) resp <- as.numeric(resp)
  if (!is.numeric(resp) || !is.null(dim(resp)) || length(resp) != nrow(frame) ||
      any(!is.na(resp) & !resp %in% c(0, 1)))
    .aff_abort("`responded` must be logical or numeric 0/1 aligned with `frame` rows.")
  if (!is.null(weights)) {
    if (is.character(weights) && length(weights) == 1L) {
      if (!weights %in% names(frame))
        .aff_abort("`weights` column not in `frame`: ", weights, ".")
      w <- frame[[weights]]
    } else w <- weights
    if (!is.numeric(w) || length(w) != nrow(frame) ||
        any(!is.na(w) & (!is.finite(w) | w <= 0)))
      .aff_abort("`weights` must be finite positive numbers aligned with `frame` rows.")
  } else w <- rep(1, nrow(frame))
  d <- frame[, auxiliaries, drop = FALSE]
  for (v in auxiliaries) {
    a <- d[[v]]
    if (is.character(a)) d[[v]] <- factor(a)
    else if (is.logical(a)) d[[v]] <- factor(a)
    else if (!is.numeric(a) && !is.factor(a))
      .aff_abort("Auxiliary `", v, "` must be numeric, factor, character or logical.")
    if (is.numeric(d[[v]])) d[[v]][!is.finite(d[[v]])] <- NA
    if (is.factor(d[[v]])) d[[v]] <- droplevels(d[[v]])
    if (length(unique(stats::na.omit(d[[v]]))) < 2L)
      .aff_abort("Auxiliary `", v, "` has fewer than two observed values; ",
                 "it cannot explain response.")
  }
  ok <- stats::complete.cases(d) & !is.na(resp) & !is.na(w)
  n_excl_aux <- sum(!stats::complete.cases(d))
  n_excl_resp <- sum(is.na(resp)); n_excl_w <- sum(is.na(w))
  if (sum(ok) < 10L)
    .aff_abort("Fewer than 10 complete frame rows; propensity model not fitted.")
  if (length(unique(resp[ok])) < 2L)
    .aff_abort("All complete rows have the same response status; ",
               "there is no nonresponse variation to audit.")
  dd <- d[ok, , drop = FALSE]
  dd$.responded <- resp[ok]; dd$.weight <- w[ok]
  rownames(dd) <- NULL
  use_w <- !is.null(weights)
  fit <- .aff_nr_fit(dd, auxiliaries, use_w)
  rho <- pmin(pmax(fit$fitted, 0), 1)
  y <- dd$.responded; ww <- dd$.weight
  # AUC by the rank (Mann-Whitney) identity, unweighted: declared as such.
  r <- rank(rho); n1 <- sum(y == 1); n0 <- sum(y == 0)
  auc <- (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
  brier <- .aff_nr_wmean((y - rho)^2, ww)
  brier0 <- .aff_nr_wmean((y - .aff_nr_wmean(y, ww))^2, ww)
  qs <- stats::quantile(rho, c(0, .1, .25, .5, .75, .9, 1), names = FALSE)
  summary_tab <- data.frame(
    n_frame = nrow(frame), n_used = sum(ok),
    n_respondents = n1, n_nonrespondents = n0,
    response_rate = n1 / sum(ok),
    weighted_response_rate = .aff_nr_wmean(y, ww),
    mean_propensity = .aff_nr_wmean(rho, ww),
    sd_propensity = .aff_nr_wsd(rho, ww),
    min_propensity = qs[1L], q10 = qs[2L], q25 = qs[3L], median = qs[4L],
    q75 = qs[5L], q90 = qs[6L], max_propensity = qs[7L],
    auc = auc,
    mcfadden_r2 = if (is.finite(fit$null_deviance) && fit$null_deviance > 0)
      1 - fit$deviance / fit$null_deviance else NA_real_,
    brier = brier, brier_null = brier0,
    engine = fit$engine, stringsAsFactors = FALSE)
  kish <- if (use_w) (sum(ww)^2) / sum(ww^2) else sum(ok)
  structure(list(
    summary = summary_tab,
    propensities = data.frame(row = which(ok), responded = y,
                              propensity = rho, weight = ww),
    coefficients = fit$coefficients,
    data = dd, auxiliaries = auxiliaries, responded = resp_name,
    weighted = use_w, margins_only = FALSE,
    estimand = paste0("Distribution of estimated response propensities over ",
                      "the frame/sample, conditional on the declared auxiliaries (",
                      paste(auxiliaries, collapse = ", "), ")."),
    assumptions = c(
      "Auxiliaries are known for respondents and nonrespondents and measured without differential error.",
      "The logistic propensity model is an adequate summary of response given the auxiliaries.",
      if (use_w) "Supplied weights are the frame/design weights; variance uses ids = ~1 (no strata/PSU declared here)."
      else "Unweighted frame: every sampled unit counts equally."),
    limitations = c(
      "Propensities only reflect the declared auxiliaries: nonresponse related to unobserved variables (MNAR) is invisible to this audit.",
      "Weak auxiliaries shrink propensities towards the overall response rate and can create false reassurance; inspect AUC / McFadden R2.",
      "Rows with missing auxiliaries or response status are excluded from the model (counted in diagnostics), never imputed."),
    diagnostics = list(
      n_excluded_missing_auxiliaries = n_excl_aux,
      n_excluded_missing_responded = n_excl_resp,
      n_excluded_missing_weights = n_excl_w,
      converged = fit$converged, model_warnings = fit$warnings,
      separation_suspected = any(rho < 1e-6 | rho > 1 - 1e-6),
      auc_note = "AUC is the unweighted rank statistic even when weights are supplied."),
    n = list(n_frame = nrow(frame), n_used = sum(ok),
             n_respondents = n1, n_nonrespondents = n0),
    n_eff = kish, call = call),
    class = "agri_nonresponse_audit")
}

.aff_nr_audit_margins <- function(margins, response_rate, call) {
  if (!is.data.frame(margins) ||
      !all(c("variable", "category", "pop_share", "resp_share") %in% names(margins)) ||
      !nrow(margins))
    .aff_abort("`margins` must be a data frame with columns variable, category, pop_share, resp_share.")
  if (!is.numeric(response_rate) || length(response_rate) != 1L ||
      !is.finite(response_rate) || response_rate <= 0 || response_rate > 1)
    .aff_abort("`response_rate` must be a single proportion in (0, 1] for the margins route.")
  mg <- margins
  mg$variable <- as.character(mg$variable); mg$category <- as.character(mg$category)
  if (anyNA(mg$variable) || anyNA(mg$category) ||
      !is.numeric(mg$pop_share) || !is.numeric(mg$resp_share) ||
      any(!is.finite(mg$pop_share)) || any(!is.finite(mg$resp_share)) ||
      any(mg$pop_share <= 0) || any(mg$resp_share < 0))
    .aff_abort("Margin shares must be finite, pop_share > 0 and resp_share >= 0.")
  for (v in unique(mg$variable)) {
    s <- mg[mg$variable == v, ]
    if (nrow(s) < 2L)
      .aff_abort("Margin variable `", v, "` needs at least two categories.")
    if (abs(sum(s$pop_share) - 1) > 1e-6 || abs(sum(s$resp_share) - 1) > 1e-6)
      .aff_abort("pop_share and resp_share must each sum to 1 within variable `", v, "`.")
  }
  mg$propensity <- response_rate * mg$resp_share / mg$pop_share
  if (any(mg$propensity > 1))
    .aff_warn("Plug-in category propensity above 1: margins and response_rate ",
              "are mutually inconsistent; values are reported untruncated.")
  structure(list(
    summary = data.frame(n_frame = NA_integer_, n_used = NA_integer_,
                         n_respondents = NA_integer_,
                         n_nonrespondents = NA_integer_,
                         response_rate = response_rate,
                         weighted_response_rate = response_rate,
                         mean_propensity = NA_real_, sd_propensity = NA_real_,
                         auc = NA_real_, mcfadden_r2 = NA_real_,
                         engine = "margins plug-in (approximation)",
                         stringsAsFactors = FALSE),
    propensities = mg, coefficients = NULL, data = NULL,
    auxiliaries = unique(mg$variable), responded = NA_character_,
    weighted = FALSE, margins_only = TRUE, response_rate = response_rate,
    estimand = paste0("Plug-in category response propensities approximated from ",
                      "population and respondent margins only."),
    assumptions = c("Population and respondent shares refer to the same target population and field period.",
                    "Within-category response is homogeneous (untestable from margins)."),
    limitations = c("Margins-only plug-in: joint distributions, interactions and continuous auxiliaries are invisible; treat as an approximation, not a propensity model.",
                    "No predictive-power diagnostic is available without unit-level data."),
    diagnostics = list(margins_only = TRUE,
                       propensity_above_1 = any(mg$propensity > 1)),
    n = list(n_frame = NA_integer_, n_used = NA_integer_,
             n_respondents = NA_integer_, n_nonrespondents = NA_integer_),
    n_eff = NA_real_, call = call),
    class = "agri_nonresponse_audit")
}

#' @export
print.agri_nonresponse_audit <- function(x, ...) {
  cat("Nonresponse audit (response-propensity model)\n")
  print(x$summary, row.names = FALSE)
  cat("Estimand:", x$estimand, "\n")
  cat("Limitation:", x$limitations[1L], "\n")
  invisible(x)
}

# Category table for one auxiliary: categorical as-is; numeric split into
# quartile bins (declared) purely to localise under/over-representation.
.aff_nr_categories <- function(a) {
  if (is.factor(a)) return(list(cat = a, binned = FALSE))
  br <- unique(stats::quantile(a, c(0, .25, .5, .75, 1), names = FALSE))
  if (length(br) < 3L)
    return(list(cat = factor(a), binned = FALSE))
  list(cat = cut(a, breaks = br, include.lowest = TRUE), binned = TRUE)
}

#' R-indicator of representativity with partial indicators
#'
#' @param audit Object from \code{\link{form_nonresponse_audit}}.
#' @param partial Partial indicators to compute: \code{"none"},
#'   \code{"unconditional"}, \code{"conditional"} or \code{"both"}.
#'   Unconditional partials measure how much of the propensity spread a
#'   variable accounts for on its own (standard deviation of category mean
#'   propensities; for a numeric auxiliary, of its linear projection, with
#'   quartile bins used only to localise categories). Conditional partials
#'   refit the propensity model without the variable and report
#'   \eqn{\sqrt{\max(0, Var(\rho) - Var(\rho_{-z}))}}, its contribution given
#'   the remaining auxiliaries. Category rows are signed
#'   \eqn{\sqrt{share}\,(\bar\rho_k - \bar\rho)} (unconditional) so that
#'   negative values flag under-represented groups.
#' @param outcome_sd Optional standard deviation of a study outcome, used to
#'   turn the standardised bias bound into outcome units.
#' @param adjusted_weights Optional post-adjustment (e.g. calibrated) weights
#'   for respondents, in the order of respondents in \code{audit$data};
#'   compared side by side with the base weights (Kish design effect,
#'   effective n, and the respondent-weighted propensity spread).
#' @param outcome Optional respondent outcome aligned with
#'   \code{adjusted_weights}; base-weighted and adjusted-weighted respondent
#'   means are reported side by side. No adjustment is performed here.
#' @return An \code{agri_r_indicator} object with \code{summary}
#'   (R = 1 - 2*SD(propensities), coefficient of variation, bias bounds),
#'   partial-indicator tables when requested, the optional weighting
#'   comparison, and \code{estimand}, \code{assumptions},
#'   \code{limitations}, \code{diagnostics}, \code{n}, \code{n_eff},
#'   \code{call}. The SD is the (weighted) population SD over the frame,
#'   \eqn{\sqrt{\sum w(\rho-\bar\rho)^2/\sum w}}.
#' @details R close to 1 means estimated propensities are similar across the
#'   frame \emph{given the auxiliaries in the model}; it is not evidence of
#'   absence of nonresponse bias. The bias of a respondent mean is
#'   approximately \eqn{Cov(\rho, y)/\bar\rho}, bounded in absolute value by
#'   \eqn{CV(\rho)\,SD(y)}; the standardised bound \eqn{CV(\rho)} (and
#'   \eqn{CV(\rho)/2} for a proportion) is reported as an upper bound, not
#'   an estimate of the bias. If the outcome is unrelated to the auxiliaries
#'   but related to unobserved drivers of response, R can be near 1 while
#'   the respondent mean is badly biased; this limitation is printed with
#'   every object. For a margins-only audit, R and unconditional partials
#'   are computed per margin variable from the plug-in category
#'   propensities and conditional partials are unavailable.
#' @export
#' @seealso \code{\link{form_nonresponse_audit}}, \code{\link{form_survey_metadata}}
#' @examples
#' # Example 1: R and unconditional partials locate the planted group
#' set.seed(2)
#' n <- 1000
#' fr <- data.frame(region = factor(sample(c("North", "South"), n, TRUE)),
#'                  tenure = factor(sample(c("owner", "tenant"), n, TRUE,
#'                                         c(0.7, 0.3))))
#' fr$responded <- rbinom(n, 1, plogis(0.6 - 1.4 * (fr$tenure == "tenant")))
#' aud <- form_nonresponse_audit(fr, "responded", c("region", "tenure"))
#' form_r_indicator(aud, partial = "unconditional")
#' # Example 2: conditional partials and a bias bound in outcome units
#' form_r_indicator(aud, partial = "conditional", outcome_sd = 2.5)$summary
#' # Example 3: margins-only plug-in R (declared approximation)
#' mg <- data.frame(variable = "region", category = c("North", "South"),
#'                  pop_share = c(0.5, 0.5), resp_share = c(0.38, 0.62))
#' form_r_indicator(form_nonresponse_audit(margins = mg,
#'                                         response_rate = 0.62),
#'                  partial = "unconditional")
form_r_indicator <- function(audit,
                             partial = c("none", "unconditional",
                                         "conditional", "both"),
                             outcome_sd = NULL, adjusted_weights = NULL,
                             outcome = NULL) {
  call <- match.call()
  if (!inherits(audit, "agri_nonresponse_audit"))
    .aff_abort("`audit` must be created by form_nonresponse_audit().")
  partial <- match.arg(partial)
  if (!is.null(outcome_sd) &&
      (!is.numeric(outcome_sd) || length(outcome_sd) != 1L ||
       !is.finite(outcome_sd) || outcome_sd < 0))
    .aff_abort("`outcome_sd` must be a single nonnegative number or NULL.")
  want_u <- partial %in% c("unconditional", "both")
  want_c <- partial %in% c("conditional", "both")
  if (isTRUE(audit$margins_only)) {
    if (want_c)
      .aff_warn("Conditional partials need unit-level data; unavailable for ",
                "a margins-only audit and reported as NULL.")
    if (!is.null(adjusted_weights) || !is.null(outcome))
      .aff_abort("`adjusted_weights`/`outcome` need a unit-level audit.")
    mg <- audit$propensities
    rows <- lapply(split(mg, mg$variable), function(s) {
      m <- .aff_nr_wmean(s$propensity, s$pop_share)
      sdv <- .aff_nr_wsd(s$propensity, s$pop_share)
      data.frame(variable = s$variable[1L], mean_propensity = m,
                 sd_propensity = sdv, cv = sdv / m, r_indicator = 1 - 2 * sdv,
                 bias_bound_standardised = sdv / m,
                 bias_bound_proportion_max = sdv / m / 2,
                 bias_bound_outcome = if (is.null(outcome_sd)) NA_real_
                                      else sdv / m * outcome_sd,
                 stringsAsFactors = FALSE)
    })
    summary_tab <- do.call(rbind, rows); rownames(summary_tab) <- NULL
    pu <- if (want_u) {
      z <- do.call(rbind, lapply(split(mg, mg$variable), function(s) {
        m <- .aff_nr_wmean(s$propensity, s$pop_share)
        data.frame(variable = s$variable, category = s$category,
                   share = s$pop_share, mean_propensity = s$propensity,
                   partial_category = sqrt(s$pop_share) * (s$propensity - m),
                   direction = ifelse(s$propensity < m, "under-represented",
                                      "over-represented"),
                   stringsAsFactors = FALSE)
      })); rownames(z) <- NULL; z
    } else NULL
    pu_var <- if (want_u) data.frame(
      variable = summary_tab$variable,
      partial_unconditional = summary_tab$sd_propensity,
      stringsAsFactors = FALSE) else NULL
    return(structure(list(
      summary = summary_tab, partial_unconditional = pu_var,
      partial_unconditional_categories = pu, partial_conditional = NULL,
      partial_conditional_categories = NULL, weighting = NULL,
      margins_only = TRUE,
      estimand = "Plug-in R-indicator per margin variable from population/respondent shares (approximation).",
      assumptions = audit$assumptions,
      limitations = c(audit$limitations,
        "A high R does not guarantee absence of nonresponse bias: it only says propensities are similar given the declared margins."),
      diagnostics = list(margins_only = TRUE,
                         conditional_available = FALSE),
      n = audit$n, n_eff = audit$n_eff, call = call),
      class = "agri_r_indicator"))
  }
  rho <- audit$propensities$propensity
  ww <- audit$propensities$weight
  y <- audit$propensities$responded
  m <- .aff_nr_wmean(rho, ww); sdv <- .aff_nr_wsd(rho, ww); cv <- sdv / m
  summary_tab <- data.frame(
    mean_propensity = m, sd_propensity = sdv, cv = cv,
    r_indicator = 1 - 2 * sdv,
    response_rate = mean(y),
    bias_bound_standardised = cv,
    bias_bound_proportion_max = cv / 2,
    bias_bound_outcome = if (is.null(outcome_sd)) NA_real_ else cv * outcome_sd,
    stringsAsFactors = FALSE)
  d <- audit$data
  pu_var <- pu_cat <- pc_var <- pc_cat <- NULL
  if (want_u || want_c) {
    var_rows <- list(); cat_rows <- list()
    cvar_rows <- list(); ccat_rows <- list()
    for (v in audit$auxiliaries) {
      a <- d[[v]]; cc <- .aff_nr_categories(a); catv <- cc$cat
      shares <- tapply(ww, catv, sum) / sum(ww)
      means <- tapply(ww * rho, catv, sum) / tapply(ww, catv, sum)
      if (want_u) {
        pu <- if (is.factor(a)) sqrt(sum(shares * (means - m)^2))
              else abs(stats::cov.wt(cbind(rho, a), wt = ww)$cov[1L, 2L]) /
                     .aff_nr_wsd(a, ww)
        var_rows[[v]] <- data.frame(
          variable = v, type = if (is.factor(a)) "categorical" else "numeric",
          partial_unconditional = pu,
          share_of_sd = if (sdv > 0) pu / sdv else NA_real_,
          stringsAsFactors = FALSE)
        cat_rows[[v]] <- data.frame(
          variable = v, category = names(means),
          category_basis = if (cc$binned) "quartile bins" else "levels",
          share = as.numeric(shares), mean_propensity = as.numeric(means),
          partial_category = as.numeric(sqrt(shares) * (means - m)),
          direction = ifelse(means < m, "under-represented",
                             "over-represented"),
          stringsAsFactors = FALSE)
      }
      if (want_c) {
        rest <- setdiff(audit$auxiliaries, v)
        if (!length(rest)) {
          rho_red <- rep(m, length(rho))
        } else {
          rho_red <- .aff_nr_fit(d, rest, audit$weighted)$fitted
        }
        pc <- sqrt(max(0, sdv^2 - .aff_nr_wsd(rho_red, ww)^2))
        cvar_rows[[v]] <- data.frame(
          variable = v,
          type = if (is.factor(a)) "categorical" else "numeric",
          partial_conditional = pc,
          share_of_sd = if (sdv > 0) pc / sdv else NA_real_,
          stringsAsFactors = FALSE)
        diff_rho <- rho - rho_red
        dmeans <- tapply(ww * diff_rho, catv, sum) / tapply(ww, catv, sum)
        ccat_rows[[v]] <- data.frame(
          variable = v, category = names(dmeans),
          category_basis = if (cc$binned) "quartile bins" else "levels",
          share = as.numeric(shares),
          mean_propensity = as.numeric(means),
          partial_category_conditional =
            as.numeric(sqrt(shares) * dmeans),
          direction = ifelse(means < m, "under-represented",
                             "over-represented"),
          stringsAsFactors = FALSE)
      }
    }
    if (want_u) {
      pu_var <- do.call(rbind, var_rows); rownames(pu_var) <- NULL
      pu_cat <- do.call(rbind, cat_rows); rownames(pu_cat) <- NULL
      pu_cat <- pu_cat[order(pu_cat$partial_category), ]
      rownames(pu_cat) <- NULL
    }
    if (want_c) {
      pc_var <- do.call(rbind, cvar_rows); rownames(pc_var) <- NULL
      pc_cat <- do.call(rbind, ccat_rows); rownames(pc_cat) <- NULL
      pc_cat <- pc_cat[order(pc_cat$partial_category_conditional), ]
      rownames(pc_cat) <- NULL
    }
  }
  weighting <- NULL
  if (!is.null(adjusted_weights) || !is.null(outcome)) {
    ix <- y == 1
    if (is.null(adjusted_weights))
      .aff_abort("`outcome` comparison needs `adjusted_weights`.")
    if (!is.numeric(adjusted_weights) ||
        length(adjusted_weights) != sum(ix) ||
        any(!is.finite(adjusted_weights)) || any(adjusted_weights < 0) ||
        !any(adjusted_weights > 0))
      .aff_abort("`adjusted_weights` must be finite nonnegative weights for the ",
                 sum(ix), " respondents, in audit order.")
    if (!is.null(outcome) &&
        (!is.numeric(outcome) || length(outcome) != sum(ix) ||
         any(!is.finite(outcome))))
      .aff_abort("`outcome` must be finite numeric values for the respondents.")
    base_w <- ww[ix]; rho_r <- rho[ix]
    kish <- function(w) sum(w)^2 / sum(w^2)
    weighting <- data.frame(
      stage = c("base", "adjusted"),
      n_respondents = sum(ix),
      kish_deff = c(sum(ix) / kish(base_w), sum(ix) / kish(adjusted_weights)),
      n_eff = c(kish(base_w), kish(adjusted_weights)),
      respondent_r = c(1 - 2 * .aff_nr_wsd(rho_r, base_w),
                       1 - 2 * .aff_nr_wsd(rho_r, adjusted_weights)),
      outcome_mean = if (is.null(outcome)) NA_real_
                     else c(.aff_nr_wmean(outcome, base_w),
                            .aff_nr_wmean(outcome, adjusted_weights)),
      stringsAsFactors = FALSE)
  }
  structure(list(
    summary = summary_tab,
    partial_unconditional = pu_var,
    partial_unconditional_categories = pu_cat,
    partial_conditional = pc_var,
    partial_conditional_categories = pc_cat,
    weighting = weighting, margins_only = FALSE,
    estimand = paste0("R-indicator of representativity of the respondent set ",
                      "with respect to the declared auxiliaries (",
                      paste(audit$auxiliaries, collapse = ", "),
                      "): R = 1 - 2*SD(estimated propensities)."),
    assumptions = audit$assumptions,
    limitations = c(
      "A high R does not guarantee absence of nonresponse bias: it only says estimated propensities are similar given the declared auxiliaries. If the outcome is related to unobserved drivers of response, bias can be large at R near 1.",
      "The bias bound CV(propensity)*SD(outcome) is an upper bound under the propensity model, not an estimate of the actual bias.",
      "Partials localise imbalance on observed auxiliaries only; conditional partials depend on the other auxiliaries in the model.",
      if (!is.null(weighting))
        "respondent_r in the weighting table is the propensity spread among respondents under each weighting, a descriptive comparison, not a population R-indicator."),
    diagnostics = list(
      auc = audit$summary$auc, mcfadden_r2 = audit$summary$mcfadden_r2,
      weak_auxiliaries = isTRUE(audit$summary$auc < 0.6),
      separation_suspected = audit$diagnostics$separation_suspected),
    n = audit$n, n_eff = audit$n_eff, call = call),
    class = "agri_r_indicator")
}

#' @export
print.agri_r_indicator <- function(x, ...) {
  cat("R-indicator of representativity\n")
  print(x$summary, row.names = FALSE)
  if (!is.null(x$partial_unconditional_categories)) {
    cat("Most under-represented categories (unconditional partial):\n")
    print(utils::head(x$partial_unconditional_categories, 5L),
          row.names = FALSE)
  }
  if (!is.null(x$weighting)) {
    cat("Weighting comparison (base vs adjusted):\n")
    print(x$weighting, row.names = FALSE)
  }
  cat("Limitation:", x$limitations[1L], "\n")
  invisible(x)
}

#' AAPOR-style survey metadata for reporting
#'
#' @param target_population,frame,mode,weighting,margin_source,ai_use,coders,sponsor,questionnaire
#'   Single strings describing, respectively, the target population, sampling
#'   frame, data-collection mode(s), weighting procedure, source of population
#'   margins, any AI use in collection/coding, human coders, sponsor and
#'   questionnaire/instrument. \code{NULL} means \emph{not reported}: the
#'   absence is declared in the object and in rendered blocks, never filled
#'   by guessing.
#' @param design_type One of \code{"probability"}, \code{"nonprobability"},
#'   \code{"census"}, \code{"unknown"} (default; declared as not reported).
#' @param field_start,field_end Field-period dates (\code{Date} or ISO
#'   \code{"YYYY-MM-DD"} strings) or \code{NULL}.
#' @param n_invited,n_respondents Gross invited/eligible and respondent
#'   counts (nonnegative integers) or \code{NULL}.
#' @param n_by_subgroup Optional named numeric vector of respondent counts by
#'   subgroup, or a data frame with columns \code{subgroup} and \code{n}.
#' @param response_rate Response proportion in [0, 1] as declared by the
#'   analyst, or \code{NULL}. It is never computed from the counts, because
#'   the denominator definition (eligibility, partials) is part of the
#'   disclosure; inconsistencies with the counts are flagged instead.
#' @param response_rate_definition Definition used (e.g. an AAPOR RR code and
#'   how partials/eligibility were handled) or \code{NULL}.
#' @param deff,n_eff Optional design effect and effective sample size for the
#'   headline estimates, as reported alongside tables.
#' @return An \code{agri_survey_metadata} object with \code{fields} (named
#'   list, \code{NA} where not reported), \code{missing_fields},
#'   \code{completeness} (share of core fields reported), \code{diagnostics}
#'   (consistency flags), and \code{estimand}, \code{assumptions},
#'   \code{limitations}, \code{n}, \code{n_eff}, \code{call}. Render it with
#'   \code{\link{form_metadata_block}}; integration into
#'   \code{form_report()}/\code{form_table()} consumes that block.
#' @details This is a disclosure object, not an estimator: it records what
#'   was declared and names what is missing, following AAPOR transparency
#'   practice (population, frame, probability vs nonprobability design,
#'   mode, dates, gross and subgroup n, response rate and its definition,
#'   weighting and margin source, AI/coder use). Nothing is inferred from
#'   the data.
#' @export
#' @seealso \code{\link{form_metadata_block}},
#'   \code{\link{form_nonresponse_audit}}
#' @examples
#' # Example 1: complete disclosure
#' md <- form_survey_metadata(
#'   target_population = "Family farms in the Zona da Mata, PB",
#'   frame = "State rural registry extract, 2026",
#'   design_type = "probability", mode = "face-to-face",
#'   field_start = "2026-03-02", field_end = "2026-04-17",
#'   n_invited = 1200, n_respondents = 864,
#'   response_rate = 0.72,
#'   response_rate_definition = "AAPOR RR3; partials counted as responses",
#'   weighting = "Raking to registry margins (region x farm size)",
#'   margin_source = "State rural registry totals, 2026",
#'   ai_use = "None", coders = "Two trained coders, 10% double-coded")
#' md
#' # Example 2: partial disclosure - absences are declared, not guessed
#' form_survey_metadata(mode = "web", n_respondents = 412)$missing_fields
#' # Example 3: subgroup counts and design summaries for table footnotes
#' form_survey_metadata(
#'   design_type = "probability", n_respondents = 864,
#'   n_by_subgroup = c(North = 402, South = 462),
#'   deff = 1.38, n_eff = 626)$fields$n_by_subgroup
form_survey_metadata <- function(target_population = NULL, frame = NULL,
                                 design_type = c("unknown", "probability",
                                                 "nonprobability", "census"),
                                 mode = NULL, field_start = NULL,
                                 field_end = NULL, n_invited = NULL,
                                 n_respondents = NULL, n_by_subgroup = NULL,
                                 response_rate = NULL,
                                 response_rate_definition = NULL,
                                 weighting = NULL, margin_source = NULL,
                                 ai_use = NULL, coders = NULL,
                                 sponsor = NULL, questionnaire = NULL,
                                 deff = NULL, n_eff = NULL) {
  call <- match.call()
  design_type <- match.arg(design_type)
  txt <- list(target_population = target_population, frame = frame,
              mode = mode, response_rate_definition = response_rate_definition,
              weighting = weighting, margin_source = margin_source,
              ai_use = ai_use, coders = coders, sponsor = sponsor,
              questionnaire = questionnaire)
  txt <- Map(.aff_nr_check_scalar_text, txt, names(txt))
  as_date <- function(v, nm) {
    if (is.null(v)) return(NULL)
    if (inherits(v, "Date") && length(v) == 1L && !is.na(v)) return(v)
    if (is.character(v) && length(v) == 1L && !is.na(v)) {
      z <- suppressWarnings(as.Date(v))
      if (!is.na(z) && format(z, "%Y-%m-%d") == v) return(z)
    }
    .aff_abort("`", nm, "` must be a Date or ISO 'YYYY-MM-DD' string, or NULL.")
  }
  field_start <- as_date(field_start, "field_start")
  field_end <- as_date(field_end, "field_end")
  if (!is.null(field_start) && !is.null(field_end) && field_end < field_start)
    .aff_abort("`field_end` is before `field_start`.")
  count <- function(v, nm) {
    if (is.null(v)) return(NULL)
    if (!is.numeric(v) || length(v) != 1L || !is.finite(v) || v < 0 ||
        v != floor(v))
      .aff_abort("`", nm, "` must be a single nonnegative integer or NULL.")
    as.integer(v)
  }
  n_invited <- count(n_invited, "n_invited")
  n_respondents <- count(n_respondents, "n_respondents")
  if (!is.null(n_by_subgroup)) {
    if (is.data.frame(n_by_subgroup)) {
      if (!all(c("subgroup", "n") %in% names(n_by_subgroup)) ||
          !nrow(n_by_subgroup))
        .aff_abort("`n_by_subgroup` data frame needs columns subgroup and n.")
      sg <- data.frame(subgroup = as.character(n_by_subgroup$subgroup),
                       n = n_by_subgroup$n, stringsAsFactors = FALSE)
    } else if (is.numeric(n_by_subgroup) && length(n_by_subgroup) &&
               !is.null(names(n_by_subgroup)) &&
               all(nzchar(names(n_by_subgroup)))) {
      sg <- data.frame(subgroup = names(n_by_subgroup),
                       n = as.numeric(n_by_subgroup),
                       stringsAsFactors = FALSE)
    } else .aff_abort("`n_by_subgroup` must be a named numeric vector or a ",
                      "data frame with subgroup/n columns.")
    if (anyNA(sg$subgroup) || any(!is.finite(sg$n)) || any(sg$n < 0) ||
        any(sg$n != floor(sg$n)) || anyDuplicated(sg$subgroup))
      .aff_abort("Subgroup counts must be nonnegative integers with distinct names.")
    sg$n <- as.integer(sg$n); n_by_subgroup <- sg
  }
  if (!is.null(response_rate) &&
      (!is.numeric(response_rate) || length(response_rate) != 1L ||
       !is.finite(response_rate) || response_rate < 0 || response_rate > 1))
    .aff_abort("`response_rate` must be a proportion in [0, 1] (not a ",
               "percentage) or NULL.")
  pos_num <- function(v, nm) {
    if (is.null(v)) return(NULL)
    if (!is.numeric(v) || length(v) != 1L || !is.finite(v) || v <= 0)
      .aff_abort("`", nm, "` must be a single positive number or NULL.")
    v
  }
  deff <- pos_num(deff, "deff"); n_eff <- pos_num(n_eff, "n_eff")
  fields <- list(
    target_population = txt$target_population, frame = txt$frame,
    design_type = if (design_type == "unknown") NA_character_ else design_type,
    mode = txt$mode,
    field_start = if (is.null(field_start)) as.Date(NA) else field_start,
    field_end = if (is.null(field_end)) as.Date(NA) else field_end,
    n_invited = if (is.null(n_invited)) NA_integer_ else n_invited,
    n_respondents = if (is.null(n_respondents)) NA_integer_ else n_respondents,
    n_by_subgroup = n_by_subgroup,
    response_rate = if (is.null(response_rate)) NA_real_ else response_rate,
    response_rate_definition = txt$response_rate_definition,
    weighting = txt$weighting, margin_source = txt$margin_source,
    ai_use = txt$ai_use, coders = txt$coders, sponsor = txt$sponsor,
    questionnaire = txt$questionnaire,
    deff = if (is.null(deff)) NA_real_ else deff,
    n_eff = if (is.null(n_eff)) NA_real_ else n_eff)
  for (nm in names(txt)) if (is.null(fields[[nm]])) fields[[nm]] <- NA_character_
  core <- c("target_population", "frame", "design_type", "mode",
            "field_start", "field_end", "n_invited", "n_respondents",
            "response_rate", "response_rate_definition", "weighting",
            "margin_source", "ai_use", "coders")
  is_missing <- function(nm) {
    v <- fields[[nm]]
    is.null(v) || (length(v) == 1L && isTRUE(is.na(v)))
  }
  missing_fields <- core[vapply(core, is_missing, logical(1))]
  flags <- character()
  if (!is.null(n_invited) && !is.null(n_respondents) &&
      n_respondents > n_invited)
    flags <- c(flags, "n_respondents exceeds n_invited")
  if (!is.null(response_rate) && !is.null(n_invited) &&
      !is.null(n_respondents) && n_invited > 0 &&
      abs(response_rate - n_respondents / n_invited) > 0.02)
    flags <- c(flags, paste0(
      "declared response_rate differs from n_respondents/n_invited by more ",
      "than 0.02 (eligibility/partial definitions may explain this; ",
      "the definition field should say so)"))
  if (!is.null(n_by_subgroup) && !is.null(n_respondents) &&
      sum(n_by_subgroup$n) != n_respondents)
    flags <- c(flags, "subgroup counts do not sum to n_respondents")
  if (!is.null(response_rate) && is.null(txt$response_rate_definition))
    flags <- c(flags, "response_rate declared without its definition")
  if (design_type == "nonprobability" && !is.null(response_rate))
    flags <- c(flags, paste0(
      "a response rate for a nonprobability design needs an explicit ",
      "denominator definition; AAPOR advises against presenting it as a ",
      "probability-sample response rate"))
  structure(list(
    fields = fields, missing_fields = missing_fields,
    completeness = 1 - length(missing_fields) / length(core),
    estimand = "Disclosure record for the survey design and fieldwork (AAPOR-style transparency); not an estimator.",
    assumptions = "Declared values are taken as reported by the analyst; nothing is inferred from response data.",
    limitations = c("Missing fields are declared as not reported, never imputed or guessed.",
                    "Consistency flags are arithmetic checks only; they cannot verify that declarations match the fieldwork."),
    diagnostics = list(core_fields = core, consistency_flags = flags),
    n = list(n_invited = fields$n_invited,
             n_respondents = fields$n_respondents),
    n_eff = fields$n_eff, call = call),
    class = "agri_survey_metadata")
}

#' Render survey metadata as a Markdown block
#'
#' @param metadata Object from \code{\link{form_survey_metadata}}.
#' @param language \code{"en"} (default) or \code{"pt-BR"}.
#' @param heading_level Markdown heading level for the block title (1--6),
#'   or \code{0} for no heading.
#' @return Character vector of Markdown lines (a two-column table) ready to
#'   embed in \code{form_report()} output or as a \code{form_table()}
#'   footnote block. Not-reported fields are rendered explicitly as
#'   "Not reported" / "Nao informado", never omitted silently.
#' @export
#' @seealso \code{\link{form_survey_metadata}}
#' @examples
#' # Example 1: English block with declared absences
#' md <- form_survey_metadata(mode = "web", n_respondents = 412,
#'                            response_rate = 0.34,
#'                            response_rate_definition = "AAPOR RR2")
#' cat(form_metadata_block(md), sep = "\n")
#' # Example 2: Portuguese block, no heading (table footnote use)
#' cat(form_metadata_block(md, language = "pt-BR", heading_level = 0),
#'     sep = "\n")
#' # Example 3: subgroup counts, DEFF and effective n in the block
#' md2 <- form_survey_metadata(
#'   design_type = "probability", n_respondents = 864,
#'   n_by_subgroup = c(North = 402, South = 462), deff = 1.38, n_eff = 626)
#' cat(form_metadata_block(md2), sep = "\n")
form_metadata_block <- function(metadata, language = c("en", "pt-BR"),
                                heading_level = 2L) {
  if (!inherits(metadata, "agri_survey_metadata"))
    .aff_abort("`metadata` must be created by form_survey_metadata().")
  language <- match.arg(language)
  if (!is.numeric(heading_level) || length(heading_level) != 1L ||
      !is.finite(heading_level) || heading_level != floor(heading_level) ||
      heading_level < 0 || heading_level > 6)
    .aff_abort("`heading_level` must be an integer from 0 to 6.")
  pt <- language == "pt-BR"
  tr <- function(en, ptbr) if (pt) ptbr else en
  f <- metadata$fields
  nr <- tr("Not reported", "N\u00e3o informado")
  esc <- function(v) gsub("|", "\\|", gsub("[\r\n]+", " ", v), fixed = TRUE)
  show <- function(v) {
    if (is.null(v) || (length(v) == 1L && isTRUE(is.na(v)))) return(nr)
    esc(as.character(v))
  }
  pct <- function(v) if (isTRUE(is.na(v))) nr else sprintf("%.1f%%", 100 * v)
  num <- function(v, d = 2L)
    if (isTRUE(is.na(v))) nr else format(round(v, d), nsmall = d)
  period <- if (!is.na(f$field_start) || !is.na(f$field_end))
    paste(show(f$field_start), tr("to", "a"), show(f$field_end)) else nr
  subgroups <- if (is.null(f$n_by_subgroup)) nr else
    esc(paste(sprintf("%s: %d", f$n_by_subgroup$subgroup, f$n_by_subgroup$n),
              collapse = "; "))
  rows <- rbind(
    c(tr("Target population", "Popula\u00e7\u00e3o-alvo"), show(f$target_population)),
    c(tr("Sampling frame", "Cadastro/frame"), show(f$frame)),
    c(tr("Design", "Desenho"), show(f$design_type)),
    c(tr("Mode", "Modo de coleta"), show(f$mode)),
    c(tr("Field period", "Per\u00edodo de campo"), period),
    c(tr("Invited/eligible (gross n)", "Convidados/eleg\u00edveis (n bruto)"),
      show(f$n_invited)),
    c(tr("Respondents (n)", "Respondentes (n)"), show(f$n_respondents)),
    c(tr("Respondents by subgroup", "Respondentes por subgrupo"), subgroups),
    c(tr("Response rate", "Taxa de resposta"), pct(f$response_rate)),
    c(tr("Response-rate definition", "Defini\u00e7\u00e3o da taxa de resposta"),
      show(f$response_rate_definition)),
    c(tr("Weighting", "Pondera\u00e7\u00e3o"), show(f$weighting)),
    c(tr("Margin source", "Fonte das margens"), show(f$margin_source)),
    c(tr("AI use", "Uso de IA"), show(f$ai_use)),
    c(tr("Coders", "Codificadores"), show(f$coders)),
    c(tr("Sponsor", "Patrocinador"), show(f$sponsor)),
    c(tr("Questionnaire", "Question\u00e1rio"), show(f$questionnaire)),
    c("DEFF", num(f$deff)),
    c(tr("Effective n", "n efetivo"), num(f$n_eff, 0L)))
  lines <- c(if (heading_level > 0)
               paste0(strrep("#", heading_level), " ",
                      tr("Survey metadata", "Metadados da pesquisa")),
             paste0("| ", tr("Field", "Campo"), " | ",
                    tr("Value", "Valor"), " |"),
             "| --- | --- |",
             sprintf("| %s | %s |", rows[, 1L], rows[, 2L]))
  if (length(metadata$diagnostics$consistency_flags))
    lines <- c(lines, "",
               paste0("_", tr("Consistency notes", "Notas de consist\u00eancia"),
                      ": ",
                      paste(metadata$diagnostics$consistency_flags,
                            collapse = "; "), "._"))
  lines
}

#' @export
format.agri_survey_metadata <- function(x, ...) form_metadata_block(x, ...)

#' @export
print.agri_survey_metadata <- function(x, ...) {
  cat(form_metadata_block(x), sep = "\n")
  cat(sprintf("\nCore-field completeness: %.0f%% (%d of %d reported)\n",
              100 * x$completeness,
              length(x$diagnostics$core_fields) - length(x$missing_fields),
              length(x$diagnostics$core_fields)))
  invisible(x)
}
