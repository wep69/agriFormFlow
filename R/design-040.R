# Design-based audit, design effects and domain contrasts (0.4.0, Phase 1).
# Additive API on top of form_design()/form_replicate_design(); the survey
# engine stays in Suggests and is reached only via requireNamespace().

.aff_design040_unwrap <- function(design, allow_empty = FALSE) {
  .aff_require("survey", "design-based audit, DEFF and domain contrasts")
  if (inherits(design, "agri_form_design")) {
    if (is.null(design$survey_design)) {
      if (allow_empty) return(list(design = NULL, wrapper = design))
      .aff_abort("The agri_form_design does not contain a survey design. ",
                 "Define weights/strata/clusters first; without PSU/stratum ",
                 "information design-based variance is not identifiable.")
    }
    return(list(design = design$survey_design, wrapper = design))
  }
  if (inherits(design, c("survey.design", "survey.design2", "svyrep.design")))
    return(list(design = design, wrapper = NULL))
  .aff_abort("`design` must be an agri_form_design, survey.design, or ",
             "svyrep.design object.")
}

.aff_design040_weights <- function(des) {
  if (inherits(des, "svyrep.design")) return(as.numeric(des$pweights))
  as.numeric(stats::weights(des, type = "sampling"))
}

.aff_design040_meta <- function(estimand, assumptions, limitations,
                                diagnostics, n, n_eff, call) {
  list(estimand = estimand, assumptions = assumptions,
       limitations = limitations, diagnostics = diagnostics,
       n = n, n_eff = n_eff, call = call)
}

#' Audit a declared complex survey design
#'
#' Inspects the design as declared -- singleton PSUs, strata with a single
#' PSU (lonely PSU), zero/negative/extreme weights, weight coefficient of
#' variation and max/min ratio, and design degrees of freedom -- and names
#' the assumption each finding puts at risk. It never modifies, collapses
#' or "fixes" the design silently: remedies (collapsing strata, certainty
#' PSUs, `options(survey.lonely.psu = ...)`, weight trimming) are decisions
#' for the analyst and are only suggested in the messages.
#'
#' @param design An `agri_form_design` (see [form_design()]), a
#'   `survey.design`, or an `svyrep.design` (see [form_replicate_design()]).
#'   An `agri_form_design` without design variables is audited as such:
#'   design-based variance is then declared not identifiable.
#' @param extreme_ratio Weight max/min ratio above which weights are flagged
#'   as extreme. A declared heuristic for review, not a validity threshold.
#' @param cv_flag Weight coefficient of variation above which unequal
#'   weighting is flagged. A declared heuristic for review.
#' @return An `agri_design_audit` object with `summary` (one row),
#'   `issues` (data frame with `check`, `severity`, `detail` and
#'   `assumption_at_risk`), `strata` (per-stratum PSU counts, when
#'   recoverable), and the standard 0.4.0 metadata fields `estimand`,
#'   `assumptions`, `limitations`, `diagnostics`, `n`, `n_eff` (Kish) and
#'   `call`.
#' @details The audit can only see the declared design. It cannot detect a
#'   wrongly declared design (wrong PSU/stratum/weight columns, undeclared
#'   clustering or nonresponse adjustments folded into the weights), and a
#'   clean audit does not imply representativeness. For replicate designs
#'   PSU/stratum structure is not recoverable from the object, so singleton
#'   and lonely-PSU checks are reported as not assessable rather than passed.
#' @export
#' @examples
#' # Example 1: a well-formed stratified cluster design
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(41)
#'   d <- data.frame(adopt = rbinom(120, 1, 0.45), w = runif(120, 0.6, 2.4),
#'                   stratum = rep(1:4, each = 30), psu = rep(1:24, each = 5))
#'   form_design_audit(form_design(d, weights = "w", strata = "stratum",
#'                                 cluster = "psu"))
#' }
#' # Example 2: lonely PSU and extreme weights are flagged, never fixed
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   d <- data.frame(adopt = c(1, 0, 1, 0, 1, 1, 0, 1),
#'                   w = c(1, 1, 1, 1, 1, 1, 1, 60),
#'                   stratum = c(1, 1, 1, 1, 2, 2, 2, 3),
#'                   psu = c(1, 1, 2, 2, 3, 3, 4, 5))
#'   form_design_audit(form_design(d, weights = "w", strata = "stratum",
#'                                 cluster = "psu"))$issues
#' }
#' # Example 3: no design declared -- variance declared not identifiable
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   d <- data.frame(adopt = c(1, 0, 1, 1), w = c(1, 2, 1, 2))
#'   form_design_audit(form_design(d))$issues
#' }
form_design_audit <- function(design, extreme_ratio = 10, cv_flag = 1) {
  cl <- match.call()
  if (!is.numeric(extreme_ratio) || length(extreme_ratio) != 1L ||
      !is.finite(extreme_ratio) || extreme_ratio <= 1)
    .aff_abort("`extreme_ratio` must be a single finite number > 1.")
  if (!is.numeric(cv_flag) || length(cv_flag) != 1L ||
      !is.finite(cv_flag) || cv_flag <= 0)
    .aff_abort("`cv_flag` must be a single finite positive number.")
  u <- .aff_design040_unwrap(design, allow_empty = TRUE)
  des <- u$design
  issues <- list()
  add_issue <- function(check, severity, detail, assumption) {
    issues[[length(issues) + 1L]] <<- data.frame(
      check = check, severity = severity, detail = detail,
      assumption_at_risk = assumption, stringsAsFactors = FALSE)
  }
  if (is.null(des)) {
    n <- nrow(u$wrapper$data)
    add_issue("no_design_declared", "error",
              paste("No weights/strata/cluster were declared, so no",
                    "survey.design exists."),
              paste("Design-based variance is not identifiable without",
                    "PSU/stratum/weight information; SRS formulas would",
                    "assume independent equal-probability sampling."))
    out <- c(list(summary = data.frame(
                    n = n, n_psu = NA_integer_, n_strata = NA_integer_,
                    design_df = NA_real_, weight_min = NA_real_,
                    weight_max = NA_real_, weight_ratio = NA_real_,
                    weight_cv = NA_real_, kish_n_eff = NA_real_,
                    lonely_psu_strata = NA_integer_,
                    singleton_psu = NA_integer_),
                  issues = do.call(rbind, issues), strata = NULL),
             .aff_design040_meta(
               estimand = "Declared-design diagnostics (no population estimand).",
               assumptions = "None: no design was declared.",
               limitations = paste("Variance estimation is impossible from",
                                   "the declared information alone."),
               diagnostics = list(assessable = FALSE),
               n = n, n_eff = NA_real_, call = cl))
    class(out) <- "agri_design_audit"
    return(out)
  }
  w <- .aff_design040_weights(des)
  n <- length(w)
  is_rep <- inherits(des, "svyrep.design")
  w_pos <- w[is.finite(w) & w > 0]
  n_zero <- sum(is.finite(w) & w == 0)
  n_neg <- sum(is.finite(w) & w < 0)
  n_nonfinite <- sum(!is.finite(w))
  ratio <- if (length(w_pos)) max(w_pos) / min(w_pos) else NA_real_
  cv <- if (length(w_pos) > 1L) stats::sd(w) / mean(w) else NA_real_
  kish <- if (length(w_pos) && n_zero + n_neg + n_nonfinite == 0L)
    form_effective_n(w)$summary$kish_ess else NA_real_
  if (n_nonfinite > 0L)
    add_issue("nonfinite_weights", "error",
              sprintf("%d weight(s) are NA/NaN/Inf.", n_nonfinite),
              "Every sampled unit needs a finite inverse-probability weight.")
  if (n_neg > 0L)
    add_issue("negative_weights", "error",
              sprintf("%d weight(s) are negative.", n_neg),
              paste("Sampling weights are inverse inclusion probabilities",
                    "and cannot be negative; check the weight column and",
                    "any calibration step."))
  if (n_zero > 0L)
    add_issue("zero_weights", "warning",
              sprintf("%d weight(s) are zero.", n_zero),
              paste("Zero-weight rows contribute nothing to estimates but",
                    "still occupy PSUs/strata; confirm they are deliberate",
                    "(e.g. domain placeholders), not missing weights."))
  if (is.finite(ratio) && ratio > extreme_ratio)
    add_issue("extreme_weights", "warning",
              sprintf("Weight max/min ratio is %.1f (> declared flag %.1f).",
                      ratio, extreme_ratio),
              paste("A few units dominate the estimate; variance and bias",
                    "become sensitive to those units. Trimming changes the",
                    "estimand and is not done here."))
  if (is.finite(cv) && cv > cv_flag)
    add_issue("weight_cv", "warning",
              sprintf("Weight CV is %.2f (> declared flag %.2f).", cv, cv_flag),
              paste("Strong unequal weighting inflates variance (Kish DEFF",
                    "approx. 1 + CV^2); check allocation/nonresponse",
                    "adjustments folded into the weights."))
  strata_tab <- NULL; n_psu <- NA_integer_; n_strata <- NA_integer_
  lonely <- NA_integer_; singleton <- NA_integer_
  if (is_rep) {
    add_issue("replicate_structure", "info",
              paste("Replicate design: PSU/stratum structure is not",
                    "recoverable from the object."),
              paste("Singleton-PSU and lonely-PSU checks are not assessable",
                    "here; audit the parent Taylor design before converting."))
  } else {
    psu <- des$cluster[[1L]]
    n_psu <- length(unique(psu))
    singleton <- sum(table(psu) == 1L)
    if (singleton > 0L)
      add_issue("singleton_psu", "info",
                sprintf("%d PSU(s) contain a single sampled unit.", singleton),
                paste("Singleton PSUs carry no within-PSU information;",
                      "harmless when genuine, a symptom when the PSU column",
                      "is actually a unit id."))
    if (isTRUE(des$has.strata)) {
      st <- des$strata[[1L]]
      per <- tapply(psu, st, function(z) length(unique(z)))
      n_strata <- length(per)
      lonely <- sum(per == 1L)
      strata_tab <- data.frame(stratum = names(per),
                               n_psu = as.integer(per),
                               n = as.integer(table(st)[names(per)]),
                               lonely_psu = per == 1L,
                               stringsAsFactors = FALSE)
      rownames(strata_tab) <- NULL
      if (lonely > 0L)
        add_issue("lonely_psu_strata", "error",
                  sprintf("%d stratum/strata contain a single PSU: %s.",
                          lonely,
                          paste(names(per)[per == 1L], collapse = ", ")),
                  paste("Taylor variance needs >= 2 PSUs per stratum;",
                        "survey.lonely.psu = 'fail' (the default) will",
                        "abort estimation. Collapsing strata or declaring",
                        "certainty PSUs is an analyst decision, not done",
                        "silently here."))
    } else {
      n_strata <- 1L
      add_issue("no_strata", "info",
                "No strata declared (single implicit stratum).",
                paste("Correct only if sampling was unstratified; undeclared",
                      "stratification usually overstates variance,",
                      "undeclared clustering understates it."))
    }
    if (n_psu == n)
      add_issue("psu_equals_unit", "warning",
                "Every row is its own PSU.",
                paste("If farms were sampled within villages/cooperatives,",
                      "the cluster column is missing and standard errors",
                      "will be too small."))
  }
  design_df <- tryCatch(as.numeric(survey::degf(des)),
                        error = function(e) NA_real_)
  if (is.finite(design_df) && design_df < 10)
    add_issue("low_design_df", "warning",
              sprintf("Design degrees of freedom = %.0f.", design_df),
              paste("Intervals rest on few PSUs; use t critical values with",
                    "design df (as form_domain_contrast does), not normal",
                    "quantiles."))
  if (!length(issues))
    add_issue("none", "ok", "No declared-design problems detected.",
              paste("A clean audit does not validate that the declared",
                    "design matches the sampling actually performed."))
  out <- c(list(summary = data.frame(
                  n = n, n_psu = n_psu, n_strata = n_strata,
                  design_df = design_df,
                  weight_min = if (length(w_pos)) min(w_pos) else NA_real_,
                  weight_max = if (length(w_pos)) max(w_pos) else NA_real_,
                  weight_ratio = ratio, weight_cv = cv,
                  kish_n_eff = kish, lonely_psu_strata = lonely,
                  singleton_psu = singleton),
                issues = do.call(rbind, issues), strata = strata_tab),
           .aff_design040_meta(
             estimand = "Declared-design diagnostics (no population estimand).",
             assumptions = paste("The declared PSU/stratum/weight columns",
                                 "are the ones actually used in sampling."),
             limitations = paste("Cannot detect a wrongly declared design;",
                                 "flags are declared heuristics for review,",
                                 "not validity thresholds; nothing is",
                                 "corrected automatically."),
             diagnostics = list(replicate = is_rep,
                                n_zero_weights = n_zero,
                                n_negative_weights = n_neg,
                                n_nonfinite_weights = n_nonfinite,
                                extreme_ratio_flag = extreme_ratio,
                                cv_flag = cv_flag),
             n = n, n_eff = kish, call = cl))
  class(out) <- "agri_design_audit"
  out
}

#' @export
print.agri_design_audit <- function(x, ...) {
  cat("Design audit (declared design only; nothing was corrected)\n")
  print(x$summary, row.names = FALSE)
  cat("\nIssues:\n")
  for (i in seq_len(nrow(x$issues)))
    cat(sprintf("- [%s] %s: %s\n", x$issues$severity[i], x$issues$check[i],
                x$issues$detail[i]))
  cat("\nLimitations:", x$limitations, "\n")
  invisible(x)
}

#' Design effect and effective sample size per estimate
#'
#' For each variable (overall and, optionally, within domains defined by
#' `by`), reports the design-based estimate, its standard error, the design
#' effect DEFF (ratio of the design variance to the simple-random-sampling
#' variance of the same-sized sample: denominator is the design-based
#' population-variance estimate, `survey::svyvar()`, divided by the
#' non-missing `n`; unlike `survey::svymean(..., deff = TRUE)` no
#' `(sum(w) - n)/sum(w)` factor is applied, so DEFF stays defined for
#' normalised weights summing to `n`), the Kish unequal-weighting effect
#' from [form_effective_n()], and the effective sample size
#' `n_eff = n / DEFF` for that estimate. Binary/factor variables contribute
#' one row per level (a proportion); numeric variables one row (a mean).
#'
#' @param design An `agri_form_design`, `survey.design`, or `svyrep.design`.
#'   With a replicate design the DEFF inherits the replicate variance.
#' @param variables Character vector of variable names in the design data.
#' @param by Optional single domain variable name; estimates are then also
#'   computed per domain level, using the full design structure (domain
#'   estimation, never row deletion before variance estimation in the
#'   parent design).
#' @param conf_level Confidence level for the reported intervals
#'   (t critical value with design degrees of freedom).
#' @return An `agri_design_deff` object with `table` (one row per
#'   estimate: `variable`, `category`, `domain`, `estimate`, `se`,
#'   `conf_low`, `conf_high`, `deff`, `deft`, `kish_deff`, `n`, `n_eff`,
#'   `design_df`) and the standard 0.4.0 metadata fields `estimand`,
#'   `assumptions`, `limitations`, `diagnostics`, `n`, `n_eff` (minimum
#'   per-estimate `n_eff`) and `call`.
#' @details DEFF is estimate-specific: it mixes clustering, stratification
#'   and unequal weighting for that variable and domain, and can be below 1
#'   under effective stratification. The Kish effect isolates unequal
#'   weighting only. `n_eff` is an interpretive yardstick ("the SRS size
#'   with the same variance"), not a count of independent observations, and
#'   neither quantity implies representativeness. Missing values are
#'   excluded per variable (`na.rm = TRUE`); the reported `n` is the
#'   non-missing count behind each estimate.
#' @export
#' @examples
#' # Example 1: DEFF per estimate under stratified cluster sampling
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(42)
#'   d <- data.frame(adopt = rbinom(240, 1, 0.45), area = rlnorm(240, 3, 0.6),
#'                   w = runif(240, 0.5, 3), stratum = rep(1:4, each = 60),
#'                   psu = rep(1:48, each = 5))
#'   form_design_deff(form_design(d, weights = "w", strata = "stratum",
#'                                cluster = "psu"),
#'                    c("adopt", "area"))$table
#' }
#' # Example 2: DEFF and n_eff within domains
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(43)
#'   d <- data.frame(adopt = rbinom(240, 1, 0.45),
#'                   system = rep(c("irrigated", "rainfed"), each = 120),
#'                   w = runif(240, 0.5, 3), stratum = rep(1:4, each = 60),
#'                   psu = rep(1:48, each = 5))
#'   form_design_deff(form_design(d, weights = "w", strata = "stratum",
#'                                cluster = "psu"),
#'                    "adopt", by = "system")$table
#' }
#' # Example 3: equal weights, no clustering -- DEFF near 1 by construction
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(44)
#'   d <- data.frame(area = rlnorm(200, 3, 0.6), w = 1)
#'   form_design_deff(form_design(d, weights = "w"), "area")$table
#' }
form_design_deff <- function(design, variables, by = NULL, conf_level = 0.95) {
  cl <- match.call()
  if (!is.numeric(conf_level) || length(conf_level) != 1L ||
      !is.finite(conf_level) || conf_level <= 0 || conf_level >= 1)
    .aff_abort("`conf_level` must be a single number in (0, 1).")
  u <- .aff_design040_unwrap(design)
  des <- u$design
  vars <- des$variables
  if (!is.character(variables) || !length(variables) ||
      any(!variables %in% names(vars)))
    .aff_abort("`variables` must name columns of the design data.")
  if (!is.null(by) && (!is.character(by) || length(by) != 1L ||
                       !by %in% names(vars)))
    .aff_abort("`by` must name one column of the design data.")
  w_all <- .aff_design040_weights(des)
  domains <- if (is.null(by)) list(overall = rep(TRUE, nrow(vars)))
             else {
               g <- factor(vars[[by]])
               stats::setNames(lapply(levels(g), function(lv)
                 !is.na(g) & g == lv), levels(g))
             }
  rows <- list()
  for (dn in names(domains)) {
    idx <- domains[[dn]]
    if (!any(idx)) next
    sub <- des[idx, ]
    w_sub <- w_all[idx]
    kish_deff <- if (all(is.finite(w_sub)) && all(w_sub >= 0) &&
                     any(w_sub > 0))
      length(w_sub) / form_effective_n(w_sub)$summary$kish_ess else NA_real_
    df <- tryCatch(as.numeric(survey::degf(sub)), error = function(e) NA_real_)
    crit <- if (is.finite(df) && df > 0)
      stats::qt(1 - (1 - conf_level) / 2, df = df)
    else stats::qnorm(1 - (1 - conf_level) / 2)
    for (v in variables) {
      x <- vars[[v]][idx]
      n_obs <- sum(!is.na(x))
      if (!n_obs) next
      fml <- if (is.numeric(x)) stats::as.formula(paste0("~", v))
             else stats::as.formula(paste0("~factor(", v, ")"))
      z <- survey::svymean(fml, sub, na.rm = TRUE)
      est <- unname(stats::coef(z)); se <- unname(survey::SE(z))
      sub_obs <- sub[!is.na(x), ]
      pop_var <- if (is.numeric(x)) {
        diag(as.matrix(survey::svyvar(fml, sub_obs, na.rm = TRUE)))
      } else {
        # svyvar(~factor(v)) does not expand level indicators (it returns a
        # single zero), so estimate each level's population variance from an
        # explicit 0/1 indicator column instead.
        x_obs <- x[!is.na(x)]
        vapply(levels(factor(x_obs)), function(lv) {
          sub_obs$variables$.aff_level_indicator <- as.numeric(x_obs == lv)
          unname(stats::coef(survey::svyvar(~.aff_level_indicator, sub_obs,
                                             na.rm = TRUE))[1L])
        }, numeric(1))
      }
      deff <- ifelse(is.finite(pop_var) & pop_var > 0,
                     se^2 / (pop_var / n_obs), NA_real_)
      cats <- if (is.numeric(x)) NA_character_
              else sub(paste0("^factor\\(", v, "\\)"), "", names(stats::coef(z)))
      for (j in seq_along(est)) {
        rows[[length(rows) + 1L]] <- data.frame(
          variable = v, category = cats[j],
          domain = if (is.null(by)) NA_character_ else dn,
          estimate = est[j], se = se[j],
          conf_low = est[j] - crit * se[j],
          conf_high = est[j] + crit * se[j],
          deff = deff[j], deft = sqrt(deff[j]), kish_deff = kish_deff,
          n = n_obs, n_eff = if (is.finite(deff[j]) && deff[j] > 0)
            n_obs / deff[j] else NA_real_,
          design_df = df, stringsAsFactors = FALSE)
      }
    }
  }
  if (!length(rows)) .aff_abort("No estimable variable/domain combination.")
  tab <- do.call(rbind, rows); rownames(tab) <- NULL
  out <- c(list(table = tab, conf_level = conf_level),
           .aff_design040_meta(
             estimand = paste("Population mean/proportion per variable",
                              if (is.null(by)) "(overall)."
                              else "within each domain level."),
             assumptions = paste("Declared design (PSU/strata/weights, or",
                                 "replicate weights) matches the sampling;",
                                 "missing values are missing completely at",
                                 "random within the estimation set."),
             limitations = paste("DEFF/n_eff are estimate-specific yardsticks,",
                                 "not independent-observation counts, and do",
                                 "not imply representativeness; Taylor variance",
                                 "uses the with-replacement approximation and",
                                 "is conservative under without-replacement",
                                 "PPS; lonely-PSU strata abort via survey",
                                 "defaults rather than being repaired here."),
             diagnostics = list(replicate = inherits(des, "svyrep.design"),
                                by = by, conf_level = conf_level),
             n = nrow(vars),
             n_eff = suppressWarnings(min(tab$n_eff, na.rm = TRUE)),
             call = cl))
  if (!is.finite(out$n_eff)) out$n_eff <- NA_real_
  class(out) <- "agri_design_deff"
  out
}

#' @export
print.agri_design_deff <- function(x, ...) {
  cat("Design effects per estimate (DEFF vs SRS of the same size)\n")
  print(x$table, row.names = FALSE)
  cat("\nLimitations:", x$limitations, "\n")
  invisible(x)
}

#' Contrast an outcome between two domains under the survey design
#'
#' Estimates the difference in population proportions (binary outcome,
#' reported in percentage points) or means (numeric outcome) between two
#' domains, with design-based standard error and confidence interval:
#' Taylor linearisation for a `survey.design`, replicate variance when the
#' design comes from [form_replicate_design()]. Estimation uses the full
#' design with a domain indicator (`survey::svyglm`), so the covariance
#' between domain estimates induced by shared PSUs/strata is retained --
#' the sample is never subsetted before variance estimation. For a binary
#' outcome the odds ratio from a quasibinomial design-based logit is
#' reported alongside, never instead of, the percentage-point difference.
#'
#' @param design An `agri_form_design`, `survey.design`, or `svyrep.design`.
#' @param outcome Name of the outcome column. Binary (0/1, logical, or
#'   two-level factor/character; the second level is the event) or numeric.
#' @param domain Name of the domain column with exactly two observed levels,
#'   or a logical vector aligned to the design rows (`TRUE` is the second
#'   domain). The contrast is second level minus first level.
#' @param conf_level Confidence level; t critical value with design
#'   degrees of freedom.
#' @param adjust Multiplicity adjustment declared by the analyst for a
#'   family of contrasts: `"none"` (default), `"bonferroni"` or `"holm"`.
#'   With `n_contrasts > 1` the interval level and p-value are adjusted
#'   accordingly (Holm uses the declared rank-1 bound for a single call;
#'   see Details). The adjustment actually applied is stored in the object.
#' @param n_contrasts Size of the contrast family the analyst declares.
#' @return An `agri_domain_contrast` object with `table` (one row:
#'   domain levels, per-domain estimate/n/n_eff, difference, SE, CI,
#'   statistic, p-value, and for binary outcomes `difference_pp` and
#'   `odds_ratio` with its CI), plus the standard 0.4.0 metadata fields
#'   `estimand`, `assumptions`, `limitations`, `diagnostics`, `n`,
#'   `n_eff` (smaller domain `n_eff`) and `call`.
#' @details This is a descriptive population contrast, not a causal effect:
#'   domains are observed subpopulations, and confounding is not addressed.
#'   Multiplicity is declared, not discovered: a single call cannot know the
#'   family, so `adjust`/`n_contrasts` must be supplied by the analyst;
#'   `"holm"` in a single call applies the most conservative (rank-1)
#'   Holm bound, equivalent to Bonferroni for that call. Odds ratios are
#'   non-collapsible and exaggerate relative differences when the outcome
#'   is common; the percentage-point difference is the primary estimand.
#'   Where replicate/bootstrap intervals are used elsewhere in the package,
#'   the known percentile-bootstrap undercoverage (0.89--0.92 in the 0.3.0
#'   confirmatory simulation) remains declared; this function uses
#'   design-df t intervals on the replicate/Taylor standard error, not
#'   percentile intervals.
#' @export
#' @examples
#' # Example 1: adoption difference between systems, in percentage points
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(45)
#'   d <- data.frame(
#'     adopt = rbinom(300, 1, rep(c(0.62, 0.41), each = 150)),
#'     system = factor(rep(c("irrigated", "rainfed"), each = 150)),
#'     w = runif(300, 0.5, 3), stratum = rep(1:5, each = 60),
#'     psu = rep(1:60, each = 5))
#'   form_domain_contrast(form_design(d, weights = "w", strata = "stratum",
#'                                    cluster = "psu"),
#'                        "adopt", "system")$table
#' }
#' # Example 2: mean difference for a numeric outcome
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(46)
#'   d <- data.frame(area = rlnorm(300, rep(c(3.4, 3.0), each = 150), 0.6),
#'                   system = factor(rep(c("irrigated", "rainfed"),
#'                                       each = 150)),
#'                   w = runif(300, 0.5, 3), stratum = rep(1:5, each = 60),
#'                   psu = rep(1:60, each = 5))
#'   form_domain_contrast(form_design(d, weights = "w", strata = "stratum",
#'                                    cluster = "psu"),
#'                        "area", "system")$table
#' }
#' # Example 3: replicate design + declared multiplicity family
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(47)
#'   d <- data.frame(
#'     adopt = rbinom(300, 1, rep(c(0.62, 0.41), each = 150)),
#'     system = factor(rep(c("irrigated", "rainfed"), each = 150)),
#'     w = runif(300, 0.5, 3), stratum = rep(1:5, each = 60),
#'     psu = rep(1:60, each = 5))
#'   des <- form_replicate_design(
#'     form_design(d, weights = "w", strata = "stratum", cluster = "psu"),
#'     type = "bootstrap", replicates = 100)
#'   form_domain_contrast(des, "adopt", "system", adjust = "bonferroni",
#'                        n_contrasts = 4)$table
#' }
form_domain_contrast <- function(design, outcome, domain, conf_level = 0.95,
                                 adjust = c("none", "bonferroni", "holm"),
                                 n_contrasts = 1L) {
  cl <- match.call()
  adjust <- match.arg(adjust)
  if (!is.numeric(conf_level) || length(conf_level) != 1L ||
      !is.finite(conf_level) || conf_level <= 0 || conf_level >= 1)
    .aff_abort("`conf_level` must be a single number in (0, 1).")
  if (!is.numeric(n_contrasts) || length(n_contrasts) != 1L ||
      !is.finite(n_contrasts) || n_contrasts < 1 ||
      n_contrasts != round(n_contrasts))
    .aff_abort("`n_contrasts` must be a positive integer (declared family size).")
  u <- .aff_design040_unwrap(design)
  des <- u$design
  vars <- des$variables
  if (!is.character(outcome) || length(outcome) != 1L ||
      !outcome %in% names(vars))
    .aff_abort("`outcome` must name one column of the design data.")
  if (is.logical(domain)) {
    if (length(domain) != nrow(vars))
      .aff_abort("A logical `domain` must align with the design rows.")
    dom <- factor(ifelse(domain, "domain_2", "domain_1"),
                  levels = c("domain_1", "domain_2"))
    dom[is.na(domain)] <- NA
  } else if (is.character(domain) && length(domain) == 1L &&
             domain %in% names(vars)) {
    dom <- factor(vars[[domain]])
  } else {
    .aff_abort("`domain` must name one column of the design data or be a ",
               "logical vector aligned to its rows.")
  }
  if (nlevels(droplevels(dom[!is.na(dom)])) != 2L)
    .aff_abort("`domain` must have exactly two observed levels.")
  dom <- droplevels(dom)
  y_raw <- vars[[outcome]]
  y_levels <- sort(unique(stats::na.omit(y_raw)))
  binary <- is.logical(y_raw) ||
    (is.numeric(y_raw) && all(y_levels %in% c(0, 1))) ||
    ((is.factor(y_raw) || is.character(y_raw)) && length(y_levels) == 2L)
  if (!binary && !is.numeric(y_raw))
    .aff_abort("`outcome` must be binary or numeric.")
  y <- if (binary) {
    if (is.logical(y_raw)) as.numeric(y_raw)
    else if (is.numeric(y_raw)) as.numeric(y_raw)
    else as.numeric(factor(y_raw, levels = y_levels)) - 1
  } else as.numeric(y_raw)
  work <- data.frame(.y = y, .dom = dom)
  des_work <- des
  des_work$variables <- cbind(vars, work)
  ok <- stats::complete.cases(work)
  if (sum(ok & dom == levels(dom)[1L]) < 2L ||
      sum(ok & dom == levels(dom)[2L]) < 2L)
    .aff_abort("Each domain needs at least two non-missing outcome values.")
  alpha <- 1 - conf_level
  alpha_adj <- if (adjust == "none" || n_contrasts == 1L) alpha
               else alpha / n_contrasts
  df <- tryCatch(as.numeric(survey::degf(des)), error = function(e) NA_real_)
  crit <- if (is.finite(df) && df > 0) stats::qt(1 - alpha_adj / 2, df = df)
          else stats::qnorm(1 - alpha_adj / 2)
  fit <- survey::svyglm(.y ~ .dom, design = des_work)
  cf <- summary(fit)$coefficients
  est1 <- unname(cf[1L, "Estimate"]); diff_est <- unname(cf[2L, "Estimate"])
  se_diff <- unname(cf[2L, "Std. Error"])
  stat <- diff_est / se_diff
  p_raw <- if (is.finite(df) && df > 0) 2 * stats::pt(-abs(stat), df = df)
           else 2 * stats::pnorm(-abs(stat))
  p_adj <- if (adjust == "none") p_raw else min(1, p_raw * n_contrasts)
  # Per-domain estimates and n_eff via the DEFF machinery on the same design.
  deff_tab <- form_design_deff(
    structure(list(metadata = list(), survey_design = des_work,
                   data = des_work$variables), class = "agri_form_design"),
    variables = ".y", by = ".dom", conf_level = conf_level)$table
  deff_tab <- deff_tab[match(levels(dom), deff_tab$domain), ]
  or_est <- or_low <- or_high <- NA_real_
  if (binary) {
    fit_or <- tryCatch(
      survey::svyglm(.y ~ .dom, design = des_work,
                     family = stats::quasibinomial()),
      error = function(e) NULL)
    if (!is.null(fit_or)) {
      co <- summary(fit_or)$coefficients
      or_est <- exp(unname(co[2L, "Estimate"]))
      or_low <- exp(unname(co[2L, "Estimate"]) -
                      crit * unname(co[2L, "Std. Error"]))
      or_high <- exp(unname(co[2L, "Estimate"]) +
                       crit * unname(co[2L, "Std. Error"]))
    }
  }
  tab <- data.frame(
    outcome = outcome, binary = binary,
    domain_1 = levels(dom)[1L], domain_2 = levels(dom)[2L],
    estimate_1 = deff_tab$estimate[1L], estimate_2 = deff_tab$estimate[2L],
    n_1 = deff_tab$n[1L], n_2 = deff_tab$n[2L],
    n_eff_1 = deff_tab$n_eff[1L], n_eff_2 = deff_tab$n_eff[2L],
    difference = diff_est,
    difference_pp = if (binary) 100 * diff_est else NA_real_,
    se = se_diff, conf_low = diff_est - crit * se_diff,
    conf_high = diff_est + crit * se_diff,
    conf_low_pp = if (binary) 100 * (diff_est - crit * se_diff) else NA_real_,
    conf_high_pp = if (binary) 100 * (diff_est + crit * se_diff) else NA_real_,
    statistic = stat, p_value = p_raw, p_adjusted = p_adj,
    odds_ratio = or_est, or_conf_low = or_low, or_conf_high = or_high,
    design_df = df, variance = if (inherits(des, "svyrep.design"))
      "replicate" else "Taylor",
    stringsAsFactors = FALSE)
  out <- c(list(table = tab, conf_level = conf_level, adjust = adjust,
                n_contrasts = as.integer(n_contrasts)),
           .aff_design040_meta(
             estimand = sprintf(
               paste("Population %s in domain '%s' minus domain '%s'%s"),
               if (binary) "proportion" else "mean",
               levels(dom)[2L], levels(dom)[1L],
               if (binary) " (primary: percentage points; OR alongside)."
               else "."),
             assumptions = paste("Declared design matches the sampling;",
                                 "domains are observed subpopulations;",
                                 "missing outcomes are MCAR within domain."),
             limitations = paste("Descriptive contrast, not a causal effect;",
                                 "multiplicity adjustment is as declared by",
                                 "the analyst (Holm = rank-1 bound in a",
                                 "single call); OR is non-collapsible and",
                                 "secondary to the pp difference."),
             diagnostics = list(replicate = inherits(des, "svyrep.design"),
                                alpha_adjusted = alpha_adj,
                                n_missing_outcome = sum(is.na(y)),
                                n_missing_domain = sum(is.na(dom))),
             n = sum(ok),
             n_eff = suppressWarnings(min(deff_tab$n_eff, na.rm = TRUE)),
             call = cl))
  if (!is.finite(out$n_eff)) out$n_eff <- NA_real_
  class(out) <- "agri_domain_contrast"
  out
}

#' @export
print.agri_domain_contrast <- function(x, ...) {
  cat("Domain contrast (design-based; descriptive, not causal)\n")
  print(x$table, row.names = FALSE)
  cat(sprintf("Multiplicity: adjust = %s, declared family = %d\n",
              x$adjust, x$n_contrasts))
  cat("\nLimitations:", x$limitations, "\n")
  invisible(x)
}
