# Categorical power/sample size (prospective, closed form with optional seeded
# simulation check) and multiple-imputation diagnostics. Added in 0.4.0, phase 4.
# Base R only; mice is reached through the existing form_impute_multiple() object
# and, for overimputation, through form_impute_multiple() itself (Suggests).

.aff_pow_scalar <- function(x, name) {
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x))
    .aff_abort(sprintf("`%s` must be one finite number.", name))
  as.numeric(x)
}
.aff_pow_prob <- function(x, name) {
  x <- .aff_pow_scalar(x, name)
  if (x <= 0 || x >= 1) .aff_abort(sprintf("`%s` must lie in (0, 1).", name))
  x
}
.aff_pow_get <- function(effect, names, design) {
  for (nm in names) if (!is.null(effect[[nm]])) return(effect[[nm]])
  .aff_abort(sprintf(
    "Design '%s' requires effect$%s; no default effect size is assumed. ",
    design, names[1]),
    "Supply a substantively justified effect (pilot, literature or minimum ",
    "important difference); a silent Cohen convention is never substituted.")
}

# Normal-approximation power for two proportions at total analysable N.
.aff_pow_two_prop_power <- function(N, p1, p2, ratio, alpha, alternative) {
  n1 <- N / (1 + ratio); n2 <- ratio * n1
  pbar <- (n1 * p1 + n2 * p2) / N
  se0 <- sqrt(pbar * (1 - pbar) * (1 / n1 + 1 / n2))
  se1 <- sqrt(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2)
  d <- abs(p2 - p1)
  if (alternative == "two.sided") {
    z <- stats::qnorm(1 - alpha / 2)
    stats::pnorm((d - z * se0) / se1) + stats::pnorm((-d - z * se0) / se1)
  } else {
    z <- stats::qnorm(1 - alpha)
    stats::pnorm((d - z * se0) / se1)
  }
}

# Solve total analysable N for target power by monotone root finding.
.aff_pow_solve_n <- function(power_at, target) {
  f <- function(log_n) power_at(exp(log_n)) - target
  lo <- log(4); hi <- log(100)
  while (f(hi) < 0 && hi < log(1e8)) hi <- hi + log(4)
  if (f(hi) < 0) .aff_abort("Required sample size exceeds 1e8; check the effect.")
  exp(stats::uniroot(f, c(lo, hi), tol = 1e-10)$root)
}

# Seeded simulation of achieved power at the analysable design. This is a
# conference check on the closed form, in the spirit of form_power_simulation();
# it never replaces the declared closed-form calculation.
.aff_pow_simulate <- function(design, spec, n_analysable, clusters_per_arm,
                              cluster_size, alpha, alternative, B, seed) {
  crit_two <- if (alternative == "two.sided") stats::qnorm(1 - alpha / 2)
              else stats::qnorm(1 - alpha)
  reject <- .aff_ca_with_seed(seed, function() {
    if (design %in% c("two_proportions", "cluster_proportion") &&
        design == "two_proportions") {
      n1 <- round(n_analysable / (1 + spec$ratio)); n2 <- round(n_analysable - n1)
      x1 <- stats::rbinom(B, n1, spec$p1); x2 <- stats::rbinom(B, n2, spec$p2)
      pp <- (x1 + x2) / (n1 + n2)
      se <- sqrt(pp * (1 - pp) * (1 / n1 + 1 / n2))
      z <- (x2 / n2 - x1 / n1) / se; z[!is.finite(z)] <- 0
      if (alternative == "two.sided") abs(z) > crit_two else sign(spec$p2 - spec$p1) * z > crit_two
    } else if (design == "cluster_proportion") {
      k <- clusters_per_arm; m <- cluster_size; icc <- spec$icc
      draw <- function(p) {
        if (icc <= 0) return(matrix(stats::rbinom(B * k, m, p) / m, B, k))
        a <- p * (1 / icc - 1); b <- (1 - p) * (1 / icc - 1)
        pc <- matrix(stats::rbeta(B * k, a, b), B, k)
        matrix(stats::rbinom(B * k, m, as.vector(pc)) / m, B, k)
      }
      g1 <- draw(spec$p1); g2 <- draw(spec$p2)
      m1 <- rowMeans(g1); m2 <- rowMeans(g2)
      v1 <- apply(g1, 1, stats::var) / k; v2 <- apply(g2, 1, stats::var) / k
      tstat <- (m2 - m1) / sqrt(v1 + v2); tstat[!is.finite(tstat)] <- 0
      df <- (v1 + v2)^2 / (v1^2 / (k - 1) + v2^2 / (k - 1))
      if (alternative == "two.sided") abs(tstat) > stats::qt(1 - alpha / 2, df)
      else sign(spec$p2 - spec$p1) * tstat > stats::qt(1 - alpha, df)
    } else if (design == "chisq") {
      stats::rchisq(B, spec$df, ncp = n_analysable * spec$w^2) >
        stats::qchisq(1 - alpha, spec$df)
    } else if (design == "logistic" && spec$kind == "binary") {
      n <- round(n_analysable)
      n1 <- stats::rbinom(B, n, spec$prevalence); n0 <- n - n1
      x1 <- stats::rbinom(B, n1, spec$p1); x0 <- stats::rbinom(B, n0, spec$p0)
      a <- x1 + 0.5; b <- n1 - x1 + 0.5; cc <- x0 + 0.5; d <- n0 - x0 + 0.5
      lor <- log(a * d / (b * cc)); se <- sqrt(1 / a + 1 / b + 1 / cc + 1 / d)
      z <- lor / se
      if (alternative == "two.sided") abs(z) > crit_two else sign(spec$beta) * z > crit_two
    } else if (design == "logistic") {
      n <- round(n_analysable)
      vapply(seq_len(B), function(i) {
        x <- stats::rnorm(n, 0, spec$sd_x)
        # Intercept calibrated so E[P(y=1)] approx p_event (probit approx.).
        a <- stats::qlogis(spec$p_event) *
          sqrt(1 + (spec$beta * spec$sd_x)^2 / (pi^2 / 3))
        y <- stats::rbinom(n, 1, stats::plogis(a + spec$beta * x))
        fit <- suppressWarnings(stats::glm.fit(cbind(1, x), y,
                                               family = stats::binomial()))
        if (!fit$converged) return(FALSE)
        XtWX <- crossprod(cbind(1, x) * sqrt(fit$weights))
        se <- tryCatch(sqrt(solve(XtWX)[2, 2]), error = function(e) NA_real_)
        if (!is.finite(se)) return(FALSE)
        z <- fit$coefficients[2] / se
        if (alternative == "two.sided") abs(z) > crit_two
        else sign(spec$beta) * z > crit_two
      }, logical(1))
    } else if (design == "ordinal") {
      n1 <- round(n_analysable / 2); n2 <- round(n_analysable - n1)
      c1 <- stats::rmultinom(B, n1, spec$probs_control)
      c2 <- stats::rmultinom(B, n2, spec$probs_treatment)
      # Mann-Whitney U from category counts, tie-corrected normal approximation.
      K <- length(spec$probs_control)
      below <- rbind(0, apply(c1[-K, , drop = FALSE], 2, cumsum))
      U <- colSums(c2 * (below + 0.5 * c1))
      ties <- c1 + c2; N <- n1 + n2
      var_u <- n1 * n2 / 12 * ((N + 1) - colSums(ties^3 - ties) / (N * (N - 1)))
      z <- (U - n1 * n2 / 2) / sqrt(var_u); z[!is.finite(z)] <- 0
      if (alternative == "two.sided") abs(z) > crit_two
      else sign(spec$beta) * z > crit_two
    } else .aff_abort("Simulation unavailable for this specification.")
  })
  p <- mean(reject)
  list(power_simulated = p, B = B, mcse = sqrt(p * (1 - p) / B),
       note = paste("Seeded simulation at the analysable (post-inflation,",
                    "pre-nonresponse) design; conference check only."))
}

#' Prospective power and sample size for categorical designs
#'
#' Closed-form prospective sample size, power curve and minimum detectable
#' effect (MDE) for two proportions, chi-square association, logistic
#' regression, proportional-odds ordinal outcomes and two-arm cluster designs
#' with a binary outcome. An explicit, substantively justified \code{effect}
#' is required: no Cohen convention is ever substituted silently. Post hoc
#' ("observed") power is refused.
#'
#' @param design One of \code{"two_proportions"}, \code{"chisq"},
#'   \code{"logistic"}, \code{"ordinal"}, \code{"cluster_proportion"}.
#' @param effect Named list with the design-specific effect, always declared
#'   by the user. \code{two_proportions}/\code{cluster_proportion}:
#'   \code{list(p1, p2)} (optional \code{ratio = n2/n1}, two-proportions
#'   only). \code{chisq}: \code{list(w, df)} with Cohen's w stated explicitly,
#'   or \code{list(p_alt, p_null)} cell probabilities from which w is derived.
#'   \code{logistic}: binary predictor \code{list(p0, p1, prevalence)} or
#'   \code{list(p0, odds_ratio, prevalence)}; continuous predictor
#'   \code{list(p_event, odds_ratio, sd_x)} with optional \code{r2} (multiple
#'   correlation of the predictor with adjustment covariates, Hsieh et al.
#'   1998). \code{ordinal}: \code{list(odds_ratio, probs)} with anticipated
#'   average category probabilities, or \code{list(odds_ratio, probs_control)}
#'   (Whitehead 1993 proportional odds).
#' @param icc Intracluster correlation; required for
#'   \code{cluster_proportion}, ignored otherwise (declared, not assumed).
#' @param cluster_size Individuals per cluster; required for
#'   \code{cluster_proportion}.
#' @param deff Extra design effect multiplier (e.g. weighting), applied on top
#'   of any cluster design effect. Default 1 (no inflation).
#' @param nonresponse Anticipated nonresponse/loss proportion in [0, 1); the
#'   field sample is inflated by \code{1/(1 - nonresponse)}.
#' @param multiplicity Number of confirmatory tests; Bonferroni
#'   \code{alpha/multiplicity} is used and declared.
#' @param alpha Two-sided (default) significance level before multiplicity.
#' @param power Target power.
#' @param seed Seed for the optional simulation check; required when
#'   \code{simulate = TRUE}.
#' @param n Optional prospective total field sample size at which the MDE and
#'   achieved power are also reported. This is a planning quantity, never an
#'   observed sample: post hoc power is refused (see Details).
#' @param alternative \code{"two.sided"} (default) or \code{"one.sided"}.
#' @param simulate If \code{TRUE}, run a seeded simulation of achieved power
#'   at the analysable design as a conference check on the closed form.
#' @param B Simulation replicates when \code{simulate = TRUE}.
#' @param ... Catches and refuses post hoc requests
#'   (\code{post_hoc}, \code{observed_power}, \code{observed_effect}).
#' @return An \code{agri_power_categorical} object with \code{summary}
#'   (required analysable and field n, clusters where relevant, achieved
#'   power), \code{curve} (power by field n; never a single n without the
#'   curve), \code{mde}, \code{estimand}, \code{assumptions},
#'   \code{limitations}, \code{diagnostics}, \code{n}, \code{call} and
#'   \code{seed}.
#' @details Approximations are normal/noncentral-chi-square planning
#'   approximations, not exact tests: two proportions use the pooled-null /
#'   unpooled-alternative standard errors; chi-square uses the noncentral
#'   chi-square with \code{ncp = N w^2}; logistic uses Fisher-information
#'   (Wald) variance, Hsieh-Bloch-Larsen (1998) for a continuous predictor;
#'   ordinal uses Whitehead (1993) for proportional odds with equal
#'   allocation; cluster inflates the individual-level size by
#'   \code{1 + (cluster_size - 1) icc} and rounds up to whole clusters per
#'   arm. Inflation order is declared in the object: multiplicity adjusts
#'   alpha first, then the analysable n is multiplied by \code{deff} (and the
#'   cluster design effect) and divided by \code{1 - nonresponse}.
#'   \strong{Post hoc power is refused}: power computed from an observed
#'   effect or observed p-value adds no information beyond the p-value
#'   (Hoenig and Heisey 2001); report the estimate with its confidence
#'   interval, or plan prospectively with \code{\link{form_power_simulation}}.
#' @export
#' @examples
#' # Example 1: two proportions, adoption 30% vs 45%, with nonresponse
#' form_power_categorical("two_proportions", list(p1 = 0.30, p2 = 0.45),
#'                        nonresponse = 0.15)
#' # Example 2: cluster design, declared ICC and cluster size
#' form_power_categorical("cluster_proportion", list(p1 = 0.30, p2 = 0.45),
#'                        icc = 0.05, cluster_size = 20)
#' # Example 3: ordinal outcome (Whitehead) and MDE at a planned n
#' form_power_categorical("ordinal",
#'                        list(odds_ratio = 2, probs = c(0.3, 0.4, 0.3)),
#'                        n = 300)
form_power_categorical <- function(design = c("two_proportions", "chisq",
                                              "logistic", "ordinal",
                                              "cluster_proportion"),
                                   effect, icc = NULL, cluster_size = NULL,
                                   deff = 1, nonresponse = 0,
                                   multiplicity = 1, alpha = 0.05,
                                   power = 0.80, seed = NULL, n = NULL,
                                   alternative = c("two.sided", "one.sided"),
                                   simulate = FALSE, B = 2000L, ...) {
  call <- match.call()
  design <- match.arg(design); alternative <- match.arg(alternative)
  dots <- list(...)
  if (length(dots)) {
    bad <- intersect(names(dots), c("post_hoc", "observed_power",
                                    "observed_effect", "observed_p"))
    if (length(bad) || isTRUE(dots$post_hoc))
      .aff_abort("Post hoc (observed) power is refused: it is a monotone ",
                 "re-expression of the observed p-value and adds no ",
                 "information (Hoenig & Heisey 2001). Report the estimate ",
                 "with its confidence interval, or specify a prospective ",
                 "effect worth detecting.")
    .aff_abort("Unused argument(s): ", paste(names(dots), collapse = ", "))
  }
  if (missing(effect) || is.null(effect) ||
      !(is.list(effect) || (is.numeric(effect) && design == "two_proportions")))
    .aff_abort("Supply an explicit `effect` list justified by pilot data, ",
               "literature or a minimum important difference. No default ",
               "('medium') effect size is assumed.")
  if (is.list(effect) && (isTRUE(effect$post_hoc) ||
                          !is.null(effect$observed_effect) ||
                          !is.null(effect$observed_p)))
    .aff_abort("Post hoc (observed) power is refused: specify a prospective ",
               "effect worth detecting, not the observed estimate.")
  if (is.numeric(effect)) {
    if (length(effect) != 2L) .aff_abort("Numeric `effect` must be c(p1, p2).")
    effect <- list(p1 = effect[1], p2 = effect[2])
  }
  alpha <- .aff_pow_prob(alpha, "alpha"); power <- .aff_pow_prob(power, "power")
  if (power <= alpha) .aff_abort("Target `power` must exceed `alpha`.")
  deff <- .aff_pow_scalar(deff, "deff")
  if (deff < 1) .aff_abort("`deff` must be >= 1 (it is an inflation factor).")
  nonresponse <- .aff_pow_scalar(nonresponse, "nonresponse")
  if (nonresponse < 0 || nonresponse >= 1)
    .aff_abort("`nonresponse` must lie in [0, 1).")
  multiplicity <- .aff_ca_resample_int(multiplicity, "multiplicity", 1L)
  alpha_adj <- alpha / multiplicity
  if (!is.logical(simulate) || length(simulate) != 1L || is.na(simulate))
    .aff_abort("`simulate` must be TRUE or FALSE.")
  if (simulate) {
    if (is.null(seed))
      .aff_abort("Supply `seed` for the simulation check (reproducibility).")
    seed <- .aff_ca_resample_int(seed, "seed", 0L)
    B <- .aff_ca_resample_int(B, "B", 100L)
  } else if (!is.null(seed)) seed <- .aff_ca_resample_int(seed, "seed", 0L)
  if (!is.null(n)) n <- .aff_ca_resample_int(n, "n", 4L)

  spec <- list(); estimand <- ""; assumptions <- character()
  power_at <- NULL; mde_at <- NULL
  z_a <- if (alternative == "two.sided") stats::qnorm(1 - alpha_adj / 2)
         else stats::qnorm(1 - alpha_adj)

  if (design %in% c("two_proportions", "cluster_proportion")) {
    p1 <- .aff_pow_prob(.aff_pow_get(effect, "p1", design), "effect$p1")
    p2 <- .aff_pow_prob(.aff_pow_get(effect, "p2", design), "effect$p2")
    if (p1 == p2) .aff_abort("p1 == p2 is the null; power is alpha by definition.")
    ratio <- if (is.null(effect$ratio)) 1 else .aff_pow_scalar(effect$ratio, "effect$ratio")
    if (ratio <= 0) .aff_abort("`effect$ratio` must be positive.")
    spec <- list(p1 = p1, p2 = p2, ratio = ratio)
    estimand <- sprintf("Difference in proportions p2 - p1 = %.4f (p1 = %.4f, p2 = %.4f)",
                        p2 - p1, p1, p2)
    assumptions <- c(assumptions,
      "Independent Bernoulli outcomes within arms (before cluster inflation).",
      "Normal approximation: pooled SE under H0, unpooled SE under H1.")
    if (design == "cluster_proportion") {
      if (is.null(icc) || is.null(cluster_size))
        .aff_abort("Cluster design requires declared `icc` and `cluster_size`; ",
                   "neither is assumed.")
      icc <- .aff_pow_scalar(icc, "icc")
      if (icc < 0 || icc >= 1) .aff_abort("`icc` must lie in [0, 1).")
      cluster_size <- .aff_ca_resample_int(cluster_size, "cluster_size", 1L)
      if (ratio != 1) .aff_abort("Cluster design assumes equal arms (ratio = 1).")
      spec$icc <- icc
      assumptions <- c(assumptions, sprintf(
        "Constant cluster size %d and ICC %.4f; cluster DEFF = 1 + (m - 1) ICC.",
        cluster_size, icc),
        "Equal numbers of clusters per arm; few-cluster corrections not included.")
    } else if (!is.null(icc) || !is.null(cluster_size)) {
      assumptions <- c(assumptions,
        "icc/cluster_size supplied but design is not clustered; ignored.")
    }
    power_at <- function(N) .aff_pow_two_prop_power(N, p1, p2, ratio,
                                                    alpha_adj, alternative)
    mde_at <- function(N) {
      sgn <- sign(p2 - p1)
      f <- function(d) .aff_pow_two_prop_power(N, p1, p1 + sgn * d, ratio,
                                               alpha_adj, alternative) - power
      hi <- if (sgn > 0) 0.999 - p1 else p1 - 0.001
      if (f(hi) < 0) return(list(mde = NA_real_, scale = "difference in proportions",
                                 note = "Target power unreachable at this n."))
      d <- stats::uniroot(f, c(1e-6, hi), tol = 1e-10)$root
      list(mde = sgn * d, p2_mde = p1 + sgn * d,
           scale = "difference in proportions (p2 - p1, p1 fixed)")
    }
  } else if (design == "chisq") {
    df <- .aff_pow_get(effect, "df", design)
    df <- .aff_ca_resample_int(df, "effect$df", 1L)
    if (!is.null(effect$p_alt)) {
      p_alt <- as.numeric(effect$p_alt)
      if (any(!is.finite(p_alt)) || any(p_alt < 0) || sum(p_alt) <= 0)
        .aff_abort("`effect$p_alt` must be nonnegative cell probabilities.")
      p_alt <- p_alt / sum(p_alt)
      p_null <- if (is.null(effect$p_null)) rep(1 / length(p_alt), length(p_alt))
                else as.numeric(effect$p_null)
      if (length(p_null) != length(p_alt) || any(p_null <= 0))
        .aff_abort("`effect$p_null` must match `p_alt` and be positive.")
      p_null <- p_null / sum(p_null)
      w <- sqrt(sum((p_alt - p_null)^2 / p_null))
      spec <- list(w = w, df = df, p_alt = p_alt, p_null = p_null)
      assumptions <- c(assumptions,
        "Cohen w derived from the declared alternative/null cell probabilities.")
    } else {
      w <- .aff_pow_scalar(.aff_pow_get(effect, "w", design), "effect$w")
      if (w <= 0) .aff_abort("`effect$w` must be positive.")
      spec <- list(w = w, df = df)
      assumptions <- c(assumptions,
        "Cohen w supplied explicitly by the user (never defaulted).")
    }
    estimand <- sprintf("Chi-square association, Cohen w = %.4f, df = %d", spec$w, df)
    assumptions <- c(assumptions,
      "Noncentral chi-square approximation, ncp = N w^2; expected counts must still be checked at analysis.")
    crit <- stats::qchisq(1 - alpha_adj, df)
    power_at <- function(N) 1 - stats::pchisq(crit, df, ncp = N * spec$w^2)
    mde_at <- function(N) {
      f <- function(w) 1 - stats::pchisq(crit, df, ncp = N * w^2) - power
      list(mde = stats::uniroot(f, c(1e-6, 3), tol = 1e-10)$root,
           scale = "Cohen w")
    }
  } else if (design == "logistic") {
    if (!is.null(effect$prevalence) || !is.null(effect$p0)) {
      p0 <- .aff_pow_prob(.aff_pow_get(effect, "p0", design), "effect$p0")
      prev <- .aff_pow_prob(.aff_pow_get(effect, "prevalence", design),
                            "effect$prevalence")
      if (!is.null(effect$p1)) {
        p1 <- .aff_pow_prob(effect$p1, "effect$p1")
      } else {
        or <- .aff_pow_scalar(.aff_pow_get(effect, "odds_ratio", design),
                              "effect$odds_ratio")
        if (or <= 0 || or == 1) .aff_abort("`effect$odds_ratio` must be positive and != 1.")
        p1 <- or * p0 / (1 - p0 + or * p0)
      }
      if (p1 == p0) .aff_abort("p1 == p0 is the null.")
      beta <- log(p1 / (1 - p1)) - log(p0 / (1 - p0))
      v1 <- 1 / (prev * p1 * (1 - p1)) + 1 / ((1 - prev) * p0 * (1 - p0))
      spec <- list(kind = "binary", p0 = p0, p1 = p1, prevalence = prev,
                   beta = beta, odds_ratio = exp(beta), v1 = v1)
      estimand <- sprintf("Log odds ratio %.4f (OR = %.3f), binary predictor prevalence %.3f",
                          beta, exp(beta), prev)
      assumptions <- c(assumptions,
        "Wald/Fisher-information variance of the log-OR in a 2x2 table; no separation, no covariate adjustment.")
    } else {
      p_event <- .aff_pow_prob(.aff_pow_get(effect, "p_event", design),
                               "effect$p_event")
      or <- .aff_pow_scalar(.aff_pow_get(effect, "odds_ratio", design),
                            "effect$odds_ratio")
      if (or <= 0 || or == 1) .aff_abort("`effect$odds_ratio` must be positive and != 1.")
      sd_x <- .aff_pow_scalar(.aff_pow_get(effect, "sd_x", design), "effect$sd_x")
      if (sd_x <= 0) .aff_abort("`effect$sd_x` must be positive.")
      r2 <- if (is.null(effect$r2)) 0 else .aff_pow_scalar(effect$r2, "effect$r2")
      if (r2 < 0 || r2 >= 1) .aff_abort("`effect$r2` must lie in [0, 1).")
      beta <- log(or)
      v1 <- 1 / (p_event * (1 - p_event) * sd_x^2 * (1 - r2))
      spec <- list(kind = "continuous", p_event = p_event, odds_ratio = or,
                   sd_x = sd_x, r2 = r2, beta = beta, v1 = v1)
      estimand <- sprintf("Log odds ratio %.4f per unit x (OR = %.3f), event rate %.3f",
                          beta, or, p_event)
      assumptions <- c(assumptions,
        "Hsieh-Bloch-Larsen (1998) Fisher-information approximation; p_event at the predictor mean, linear logit, adjustment only through r2.")
    }
    power_at <- function(N) {
      z <- abs(spec$beta) / sqrt(spec$v1 / N)
      if (alternative == "two.sided") stats::pnorm(z - z_a) + stats::pnorm(-z - z_a)
      else stats::pnorm(z - z_a)
    }
    mde_at <- function(N) {
      f <- function(b) {
        z <- b / sqrt(spec$v1 / N)
        (if (alternative == "two.sided") stats::pnorm(z - z_a) + stats::pnorm(-z - z_a)
         else stats::pnorm(z - z_a)) - power
      }
      b <- stats::uniroot(f, c(1e-6, 10), tol = 1e-10)$root
      list(mde = sign(spec$beta) * b, odds_ratio_mde = exp(sign(spec$beta) * b),
           scale = "log odds ratio")
    }
  } else if (design == "ordinal") {
    or <- .aff_pow_scalar(.aff_pow_get(effect, "odds_ratio", design),
                          "effect$odds_ratio")
    if (or <= 0 || or == 1) .aff_abort("`effect$odds_ratio` must be positive and != 1.")
    beta <- log(or)
    check_probs <- function(p, nm) {
      p <- as.numeric(p)
      if (length(p) < 3L || any(!is.finite(p)) || any(p <= 0) ||
          abs(sum(p) - 1) > 1e-6)
        .aff_abort(sprintf("`effect$%s` must be >= 3 positive category probabilities summing to 1.", nm))
      p
    }
    shift_probs <- function(p_control, beta) {
      cum <- cumsum(p_control)[-length(p_control)]
      cum_t <- stats::plogis(stats::qlogis(cum) - beta)
      diff(c(0, cum_t, 1))
    }
    if (!is.null(effect$probs_control)) {
      pc <- check_probs(effect$probs_control, "probs_control")
      pt <- shift_probs(pc, beta); pbar <- (pc + pt) / 2
    } else {
      pbar <- check_probs(.aff_pow_get(effect, "probs", design), "probs")
      # Recover control/treatment pair averaging to pbar under proportional
      # odds (for simulation only): solve control cumulative logits.
      K <- length(pbar); cum_bar <- cumsum(pbar)[-K]
      pc_cum <- vapply(cum_bar, function(cb) {
        f <- function(g) (stats::plogis(g) + stats::plogis(g - beta)) / 2 - cb
        stats::plogis(stats::uniroot(f, c(-30, 30))$root)
      }, numeric(1))
      pc <- diff(c(0, pc_cum, 1)); pt <- shift_probs(pc, beta)
    }
    spec <- list(odds_ratio = or, beta = beta, probs = pbar,
                 probs_control = pc, probs_treatment = pt,
                 tie_factor = 1 - sum(pbar^3))
    estimand <- sprintf("Proportional-odds ratio %.3f (log OR %.4f), %d categories",
                        or, beta, length(pbar))
    assumptions <- c(assumptions,
      "Whitehead (1993) proportional-odds approximation, equal allocation;",
      "category probabilities are the anticipated average across arms.")
    power_at <- function(N) {
      z <- sqrt((N / 2) * beta^2 * spec$tie_factor / 6)
      if (alternative == "two.sided") stats::pnorm(z - z_a) + stats::pnorm(-z - z_a)
      else stats::pnorm(z - z_a)
    }
    mde_at <- function(N) {
      f <- function(b) {
        z <- sqrt((N / 2) * b^2 * spec$tie_factor / 6)
        (if (alternative == "two.sided") stats::pnorm(z - z_a) + stats::pnorm(-z - z_a)
         else stats::pnorm(z - z_a)) - power
      }
      b <- stats::uniroot(f, c(1e-6, 10), tol = 1e-10)$root
      list(mde = sign(beta) * b, odds_ratio_mde = exp(sign(beta) * b),
           scale = "log proportional-odds ratio")
    }
  }

  n_exact <- .aff_pow_solve_n(power_at, power)
  cluster_deff <- if (design == "cluster_proportion")
    1 + (cluster_size - 1) * spec$icc else 1
  inflation <- cluster_deff * deff / (1 - nonresponse)
  clusters_per_arm <- NA_integer_; n_field <- NA_integer_
  if (design == "cluster_proportion") {
    # Analysable individuals per arm after deff/nonresponse, in whole clusters.
    per_arm <- (n_exact / 2) * cluster_deff * deff / (1 - nonresponse)
    clusters_per_arm <- as.integer(ceiling(per_arm / cluster_size))
    n_field <- as.integer(2L * clusters_per_arm * cluster_size)
  } else {
    n_field <- as.integer(ceiling(n_exact * inflation))
  }
  n_analysable <- n_field * (1 - nonresponse) / (cluster_deff * deff)
  achieved <- power_at(n_analysable)

  # Power curve over field n (never a single n without the curve).
  frac <- c(0.4, 0.55, 0.7, 0.85, 1, 1.15, 1.3, 1.5)
  grid_field <- sort(unique(pmax(4L, round(n_field * frac))))
  if (!is.null(n)) grid_field <- sort(unique(c(grid_field, n)))
  curve <- data.frame(
    n_field = grid_field,
    n_analysable = grid_field * (1 - nonresponse) / (cluster_deff * deff),
    stringsAsFactors = FALSE)
  curve$power <- vapply(curve$n_analysable, power_at, numeric(1))
  if (design == "cluster_proportion")
    curve$clusters_total <- ceiling(curve$n_field / cluster_size)

  mde_ref_n <- if (!is.null(n)) n else n_field
  mde <- mde_at(mde_ref_n * (1 - nonresponse) / (cluster_deff * deff))
  mde$at_n_field <- mde_ref_n
  mde$target_power <- power

  sim <- NULL
  if (simulate)
    sim <- .aff_pow_simulate(design, spec, n_analysable,
                             if (design == "cluster_proportion") clusters_per_arm else NA,
                             if (design == "cluster_proportion") cluster_size else NA,
                             alpha_adj, alternative, B, seed)

  summary <- data.frame(
    design = design, alpha = alpha, alpha_adjusted = alpha_adj,
    multiplicity = multiplicity, target_power = power,
    achieved_power = achieved,
    n_analysable_required = ceiling(n_exact),
    n_field_required = n_field,
    clusters_per_arm = clusters_per_arm,
    clusters_total = if (design == "cluster_proportion") 2L * clusters_per_arm else NA_integer_,
    cluster_size = if (design == "cluster_proportion") cluster_size else NA_integer_,
    cluster_deff = cluster_deff, deff = deff, nonresponse = nonresponse,
    inflation_factor = inflation,
    power_simulated = if (is.null(sim)) NA_real_ else sim$power_simulated,
    simulation_mcse = if (is.null(sim)) NA_real_ else sim$mcse,
    stringsAsFactors = FALSE)

  diagnostics <- list(
    inflation_order = paste("alpha/multiplicity first; analysable n x cluster",
                            "DEFF x deff / (1 - nonresponse); clusters rounded",
                            "up to whole clusters per arm."),
    curve_points = nrow(curve),
    simulation = sim,
    planned_n = n,
    power_at_planned_n = if (is.null(n)) NA_real_
      else power_at(n * (1 - nonresponse) / (cluster_deff * deff)))
  limitations <- c(
    "Planning approximations (normal / noncentral chi-square / Fisher information / Whitehead); exact or simulated power can differ, especially with rare events, sparse cells or few clusters.",
    "Effect, ICC, DEFF and nonresponse are user declarations; wrong declarations give wrong n. Sensitivity over a grid (curve and MDE) is part of the result.",
    "Nonresponse inflation preserves n only if nonresponse is unrelated to outcome given design; it does not remove nonresponse bias.",
    "Bonferroni multiplicity is conservative; other error-rate control needs its own justification.",
    "Validation (phase 4, simulation): noncentral chi-square was conservative at N = 50 (simulated 0.841 vs formula 0.807) and the cluster normal approximation optimistic with 16 clusters/arm analysed by Welch t (0.784 vs 0.804); add clusters or simulate when either applies.",
    "Post hoc (observed) power is refused by design; see Details.")
  structure(list(summary = summary, curve = curve, mde = mde, spec = spec,
                 design = design, estimand = estimand,
                 assumptions = assumptions, limitations = limitations,
                 diagnostics = diagnostics, n = n_field,
                 n_eff = n_analysable, call = call, seed = seed),
            class = "agri_power_categorical")
}

print.agri_power_categorical <- function(x, ...) {
  s <- x$summary
  cat("Prospective categorical power:", s$design, "\n")
  cat("Estimand:", x$estimand, "\n")
  cat(sprintf("alpha = %.4f (adjusted %.4f, multiplicity %d); target power %.2f, achieved %.3f\n",
              s$alpha, s$alpha_adjusted, s$multiplicity, s$target_power,
              s$achieved_power))
  cat(sprintf("n analysable required: %d; n field required: %d (inflation x%.3f)\n",
              s$n_analysable_required, s$n_field_required, s$inflation_factor))
  if (!is.na(s$clusters_total))
    cat(sprintf("Clusters: %d per arm, %d total, size %d (cluster DEFF %.3f)\n",
                s$clusters_per_arm, s$clusters_total, s$cluster_size,
                s$cluster_deff))
  cat(sprintf("MDE at n_field = %d: %s = %.4f (target power %.2f)\n",
              x$mde$at_n_field, x$mde$scale,
              if (is.null(x$mde$mde)) NA_real_ else x$mde$mde,
              x$mde$target_power))
  if (is.finite(s$power_simulated))
    cat(sprintf("Simulated power check: %.3f (MCSE %.3f)\n",
                s$power_simulated, s$simulation_mcse))
  cat("Power curve (field n -> power):\n")
  print(x$curve, row.names = FALSE)
  invisible(x)
}

interpret.agri_power_categorical <- function(x, ..., language = c("en", "pt-BR")) {
  .aff_tr(.aff_language(language),
    "Prospective planning only: the required n is conditional on the declared effect, ICC/DEFF and nonresponse. Read the curve and MDE, not only the single n; observed (post hoc) power is not reported.",
    "Planejamento prospectivo apenas: o n requerido depende do efeito, ICC/DEFF e nao-resposta declarados. Leia a curva e o efeito minimo detectavel, nao apenas o n unico; poder post hoc nao e reportado.")
}

# ---- Multiple-imputation diagnostics ---------------------------------------

.aff_mid_rhat <- function(chains) {
  # chains: iterations x chains matrix of a trace statistic.
  if (is.null(chains) || nrow(chains) < 2L || ncol(chains) < 2L ||
      any(!is.finite(chains))) return(NA_real_)
  Tt <- nrow(chains)
  W <- mean(apply(chains, 2, stats::var))
  B <- Tt * stats::var(colMeans(chains))
  if (!is.finite(W) || W <= 0) return(NA_real_)
  sqrt(((1 - 1 / Tt) * W + B / Tt) / W)
}

.aff_mid_rubin <- function(q, u) {
  m <- length(q); qbar <- mean(q); ubar <- mean(u); b <- stats::var(q)
  total <- ubar + (1 + 1 / m) * b
  fmi <- if (total > 0) (b + b / m) / total else NA_real_
  list(estimate = qbar, within = ubar, between = b, total = total,
       fmi = fmi, relative_efficiency = 1 / (1 + fmi / m),
       m_recommended_fmi = if (is.finite(fmi)) max(2L, ceiling(100 * fmi)) else NA_integer_,
       m_recommended_mc = if (is.finite(total) && total > 0)
         max(2L, ceiling(b / (0.01 * total))) else NA_integer_)
}

#' Diagnostics for a multiple-imputation result
#'
#' Convergence (chain traces and a Gelman-Rubin-style R-hat across the
#' \code{mice} chains), plausibility (imputed versus observed distributions),
#' fraction of missing information (FMI) with a recommended number of
#' imputations, and optional overimputation. Delta-adjustment MNAR sensitivity
#' already lives in \code{\link{form_missing_sensitivity}} and is referenced,
#' not duplicated.
#'
#' @param x An \code{agri_form_mi} from \code{\link{form_impute_multiple}}
#'   (or a raw \code{mice} \code{mids} object, with reduced metadata).
#' @param formula Optional analysis formula; when supplied, FMI is computed
#'   per pooled coefficient via \code{\link{form_mi_regression}}. Otherwise
#'   FMI refers to each incomplete variable's mean (numeric) or category
#'   proportions (factor), which is declared in the object.
#' @param family Regression family for \code{formula}, as in
#'   \code{\link{form_mi_regression}}.
#' @param accept_events Passed to \code{\link{form_mi_regression}}.
#' @param overimpute If \code{TRUE}, mask a seeded subset of observed cells,
#'   re-impute, and compare imputations with the held-out true values
#'   (bias/RMSE/coverage for numeric variables; accuracy/Brier for factors).
#' @param holdout Fraction of observed cells masked per incomplete variable.
#' @param m_over Imputations for the overimputation run.
#' @param seed Required when \code{overimpute = TRUE}.
#' @param rhat_threshold Review threshold for R-hat (default 1.1).
#' @return An \code{agri_mi_diagnostics} object with \code{trace},
#'   \code{plausibility}, \code{fmi}, \code{overimputation} (or \code{NULL}),
#'   \code{flags} (check/variable/value/threshold/status/message),
#'   \code{estimand}, \code{assumptions}, \code{limitations},
#'   \code{diagnostics}, \code{n}, \code{call} and \code{seed}.
#' @details R-hat here is a heuristic across FCS imputation chains, not a
#'   posterior MCMC guarantee: chains are imputations, iterations are FCS
#'   sweeps, and with \code{maxit} too short the trace cannot support any
#'   convergence claim, which is itself flagged. Imputed distributions may
#'   legitimately differ from observed ones under MAR when missingness depends
#'   on covariates; plausibility flags are for review, not automatic failure.
#'   Recommended \code{m} combines the White-Royston-Wood (2011) rule
#'   \code{m >= 100 x FMI} with a Monte Carlo criterion
#'   (simulation SE of the estimate at most 10\% of its standard error).
#'   Overimputation checks the imputation model on observed cells; it cannot
#'   validate MAR for the cells that are actually missing.
#' @export
#' @examples
#' set.seed(42)
#' n <- 160
#' d <- data.frame(area = rnorm(n, 10, 3),
#'                 advice = factor(sample(c("no", "yes"), n, TRUE),
#'                                 levels = c("no", "yes")))
#' d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
#'                                 0.8 * (d$advice == "yes")),
#'                             "yes", "no"), levels = c("no", "yes"))
#' d$area[sample(n, 16)] <- NA
#' d$advice[sample(n, 12)] <- NA
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
#'                              m = 5, maxit = 10, seed = 42)
#'   # Example 1: trace, plausibility and FMI for variable means
#'   form_mi_diagnostics(mi)
#'   # Example 2: FMI per pooled regression coefficient
#'   form_mi_diagnostics(mi, formula = adoption ~ area + advice,
#'                       accept_events = TRUE)
#'   # Example 3: seeded overimputation check
#'   form_mi_diagnostics(mi, overimpute = TRUE, seed = 7, m_over = 5)
#' }
form_mi_diagnostics <- function(x, formula = NULL,
                                family = c("binary", "multinomial", "ordinal"),
                                accept_events = FALSE, overimpute = FALSE,
                                holdout = 0.1, m_over = 10L, seed = NULL,
                                rhat_threshold = 1.1) {
  call <- match.call(); family <- match.arg(family)
  if (inherits(x, "agri_form_mi")) {
    mids <- x$mids; variables <- x$variables; where <- x$where
    original <- x$original$data[variables]
    m <- x$metadata$m; maxit <- x$metadata$maxit
    assumption <- x$metadata$assumption
  } else if (inherits(x, "mids")) {
    mids <- x; variables <- names(x$data); where <- x$where
    original <- x$data; m <- x$m; maxit <- x$iteration
    assumption <- "MAR working model (raw mids; metadata unavailable)"
  } else .aff_abort("Expected an agri_form_mi or mice mids object.")
  if (!is.logical(overimpute) || length(overimpute) != 1L || is.na(overimpute))
    .aff_abort("`overimpute` must be TRUE or FALSE.")
  if (overimpute) {
    if (is.null(seed)) .aff_abort("Supply `seed` for overimputation.")
    seed <- .aff_ca_resample_int(seed, "seed", 0L)
    holdout <- .aff_pow_prob(holdout, "holdout")
    m_over <- .aff_ca_resample_int(m_over, "m_over", 2L)
  }
  rhat_threshold <- .aff_pow_scalar(rhat_threshold, "rhat_threshold")
  incomplete <- variables[colSums(where) > 0]
  n <- nrow(original)

  completed <- lapply(seq_len(m), function(i) {
    z <- mice::complete(mids, action = i)
    z[variables]
  })

  flags <- list()
  add_flag <- function(check, variable, value, threshold, status, message)
    flags[[length(flags) + 1L]] <<- data.frame(
      check = check, variable = variable, value = value,
      threshold = threshold, status = status, message = message,
      stringsAsFactors = FALSE)

  # Trace / R-hat per incomplete variable.
  trace_rows <- lapply(incomplete, function(v) {
    cm <- if (!is.null(mids$chainMean) && v %in% dimnames(mids$chainMean)[[1]])
      mids$chainMean[v, , ] else NULL
    cv <- if (!is.null(mids$chainVar) && v %in% dimnames(mids$chainVar)[[1]])
      mids$chainVar[v, , ] else NULL
    if (!is.null(cm) && is.null(dim(cm))) cm <- matrix(cm, ncol = m)
    if (!is.null(cv) && is.null(dim(cv))) cv <- matrix(cv, ncol = m)
    rhat_mean <- .aff_mid_rhat(cm); rhat_var <- .aff_mid_rhat(cv)
    trend <- NA_real_
    if (!is.null(cm) && nrow(cm) >= 4L) {
      half <- floor(nrow(cm) / 2)
      first <- mean(cm[seq_len(half), ]); last <- mean(cm[(half + 1):nrow(cm), ])
      sdv <- stats::sd(cm)
      trend <- if (is.finite(sdv) && sdv > 0) (last - first) / sdv else NA_real_
    }
    data.frame(variable = v, iterations = if (is.null(cm)) NA_integer_ else nrow(cm),
               chains = m, rhat_mean = rhat_mean, rhat_var = rhat_var,
               trend_sd = trend, stringsAsFactors = FALSE)
  })
  trace <- if (length(trace_rows)) do.call(rbind, trace_rows) else NULL
  if (!is.null(trace)) for (i in seq_len(nrow(trace))) {
    v <- trace$variable[i]
    if (is.na(trace$iterations[i]) || trace$iterations[i] < 5L)
      add_flag("trace_length", v, trace$iterations[i], 5, "review",
               "Too few FCS iterations to assess convergence; increase maxit and inspect traces.")
    rh_vals <- c(trace$rhat_mean[i], trace$rhat_var[i])
    rh <- if (all(is.na(rh_vals))) NA_real_ else max(rh_vals, na.rm = TRUE)
    if (is.finite(rh) && rh > rhat_threshold)
      add_flag("rhat", v, rh, rhat_threshold, "review",
               "Chains disagree (R-hat above threshold): possible non-convergence; increase maxit, check predictors/separation.")
    else if (is.finite(rh))
      add_flag("rhat", v, rh, rhat_threshold, "ok",
               "No chain disagreement detected at this threshold (heuristic, not proof).")
    if (is.finite(trace$trend_sd[i]) && abs(trace$trend_sd[i]) > 1)
      add_flag("trace_trend", v, trace$trend_sd[i], 1, "review",
               "Chain means drift between first and second half of iterations.")
  }

  # Plausibility: imputed vs observed.
  plaus_rows <- lapply(incomplete, function(v) {
    obs <- original[[v]][!where[, v]]
    imp <- unlist(lapply(completed, function(z) {
      val <- z[[v]][where[, v]]
      if (is.factor(val)) as.character(val) else val
    }), use.names = FALSE)
    if (is.factor(obs)) obs <- as.character(obs)
    if (is.numeric(original[[v]])) {
      smd <- (mean(imp) - mean(obs)) /
        sqrt((stats::var(obs) + stats::var(imp)) / 2)
      data.frame(variable = v, type = "numeric", n_missing = sum(where[, v]),
                 obs_mean = mean(obs), imp_mean = mean(imp),
                 obs_sd = stats::sd(obs), imp_sd = stats::sd(imp),
                 smd = smd,
                 outside_range = mean(imp < min(obs) | imp > max(obs)),
                 max_prop_diff = NA_real_, stringsAsFactors = FALSE)
    } else {
      lv <- levels(factor(original[[v]]))
      po <- as.numeric(table(factor(obs, levels = lv))) / length(obs)
      pi_ <- as.numeric(table(factor(imp, levels = lv))) / length(imp)
      data.frame(variable = v, type = "factor", n_missing = sum(where[, v]),
                 obs_mean = NA_real_, imp_mean = NA_real_,
                 obs_sd = NA_real_, imp_sd = NA_real_, smd = NA_real_,
                 outside_range = NA_real_,
                 max_prop_diff = max(abs(pi_ - po)),
                 stringsAsFactors = FALSE)
    }
  })
  plausibility <- if (length(plaus_rows)) do.call(rbind, plaus_rows) else NULL
  if (!is.null(plausibility)) for (i in seq_len(nrow(plausibility))) {
    v <- plausibility$variable[i]
    if (is.finite(plausibility$smd[i]) && abs(plausibility$smd[i]) > 0.5)
      add_flag("plausibility_smd", v, plausibility$smd[i], 0.5, "review",
               "Imputed mean far from observed mean; legitimate under MAR only if missingness is explained by covariates - review.")
    if (is.finite(plausibility$outside_range[i]) &&
        plausibility$outside_range[i] > 0.05)
      add_flag("plausibility_range", v, plausibility$outside_range[i], 0.05,
               "review",
               "Many imputations outside the observed range; check bounds/method.")
    if (is.finite(plausibility$max_prop_diff[i]) &&
        plausibility$max_prop_diff[i] > 0.2)
      add_flag("plausibility_props", v, plausibility$max_prop_diff[i], 0.2,
               "review",
               "Imputed category proportions far from observed; review MAR plausibility.")
  }

  # FMI and recommended m.
  if (!is.null(formula)) {
    if (!inherits(x, "agri_form_mi"))
      .aff_abort("Coefficient FMI requires an agri_form_mi object.")
    reg <- form_mi_regression(x, formula, family = family,
                              accept_events = accept_events)
    fmi <- do.call(rbind, lapply(seq_len(nrow(reg$pooled)), function(i) {
      p <- reg$pooled[i, ]
      b <- p$between; total <- p$total_variance
      data.frame(estimand = paste(p$term, ifelse(is.na(p$category), "", p$category)),
                 estimate = p$estimate, fmi = p$fmi,
                 relative_efficiency = 1 / (1 + p$fmi / m),
                 m_recommended = max(2L, ceiling(100 * p$fmi),
                                     ceiling(b / (0.01 * total))),
                 stringsAsFactors = FALSE)
    }))
    fmi_scope <- "pooled regression coefficients (form_mi_regression)"
  } else {
    rows <- list()
    for (v in incomplete) {
      if (is.numeric(original[[v]])) {
        q <- vapply(completed, function(z) mean(z[[v]]), numeric(1))
        u <- vapply(completed, function(z) stats::var(z[[v]]) / n, numeric(1))
        r <- .aff_mid_rubin(q, u)
        rows[[length(rows) + 1L]] <- data.frame(
          estimand = paste0("mean(", v, ")"), estimate = r$estimate,
          fmi = r$fmi, relative_efficiency = r$relative_efficiency,
          m_recommended = max(r$m_recommended_fmi, r$m_recommended_mc),
          stringsAsFactors = FALSE)
      } else {
        lv <- levels(factor(original[[v]]))
        for (lev in lv) {
          q <- vapply(completed, function(z) mean(z[[v]] == lev), numeric(1))
          u <- q * (1 - q) / n
          r <- .aff_mid_rubin(q, u)
          rows[[length(rows) + 1L]] <- data.frame(
            estimand = sprintf("P(%s = %s)", v, lev), estimate = r$estimate,
            fmi = r$fmi, relative_efficiency = r$relative_efficiency,
            m_recommended = max(r$m_recommended_fmi, r$m_recommended_mc),
            stringsAsFactors = FALSE)
        }
      }
    }
    fmi <- if (length(rows)) do.call(rbind, rows) else NULL
    fmi_scope <- "variable means / category proportions (no formula supplied)"
  }
  m_recommended <- if (!is.null(fmi) && nrow(fmi)) max(fmi$m_recommended) else NA_integer_
  if (is.finite(m_recommended) && m < m_recommended)
    add_flag("m_recommended", NA_character_, m, m_recommended, "review",
             sprintf("Current m = %d below recommended m = %d for the largest FMI; Monte Carlo error may be non-negligible.",
                     m, m_recommended))
  else if (is.finite(m_recommended))
    add_flag("m_recommended", NA_character_, m, m_recommended, "ok",
             "Current m meets the FMI/Monte Carlo recommendation.")

  # Overimputation.
  over <- NULL
  if (overimpute) {
    masked <- original; truth <- list()
    .aff_ca_with_seed(seed, function() {
      for (v in incomplete) {
        obs_idx <- which(!where[, v])
        k <- max(1L, floor(holdout * length(obs_idx)))
        idx <- sample(obs_idx, k)
        tv <- original[[v]][idx]
        truth[[v]] <<- data.frame(row = idx,
                                  value = if (is.factor(tv)) as.character(tv) else tv,
                                  stringsAsFactors = FALSE)
        masked[[v]][idx] <<- NA
      }
    })
    cap <- .aff_ca_capture_draw(function()
      form_impute_multiple(masked, variables, m = m_over, maxit = maxit,
                           seed = seed))
    if (is.null(cap$value)) {
      over <- list(status = "unavailable", error = cap$error,
                   note = "Overimputation run failed; diagnostics above remain valid.")
      add_flag("overimputation", NA_character_, NA_real_, NA_real_,
               "unavailable", paste("Overimputation failed:", cap$error))
    } else {
      imp_over <- lapply(seq_len(m_over), function(i)
        mice::complete(cap$value$mids, action = i)[variables])
      rows <- lapply(incomplete, function(v) {
        tr <- truth[[v]]
        draws <- vapply(imp_over, function(z) {
          val <- z[[v]][tr$row]
          if (is.factor(val)) as.character(val) else val
        }, if (is.numeric(original[[v]])) numeric(nrow(tr))
           else character(nrow(tr)))
        if (is.null(dim(draws))) draws <- matrix(draws, ncol = m_over)
        if (is.numeric(original[[v]])) {
          est <- rowMeans(draws); sdv <- apply(draws, 1, stats::sd)
          data.frame(variable = v, type = "numeric", held_out = nrow(tr),
                     bias = mean(est - tr$value),
                     rmse = sqrt(mean((est - tr$value)^2)),
                     coverage_95 = mean(abs(tr$value - est) <= 1.96 * sdv),
                     accuracy = NA_real_, brier = NA_real_,
                     stringsAsFactors = FALSE)
        } else {
          lv <- levels(factor(original[[v]]))
          probs <- vapply(lv, function(lev) rowMeans(draws == lev),
                          numeric(nrow(tr)))
          if (is.null(dim(probs))) probs <- matrix(probs, ncol = length(lv))
          pred <- lv[max.col(probs)]
          y <- vapply(lv, function(lev) as.numeric(tr$value == lev),
                      numeric(nrow(tr)))
          data.frame(variable = v, type = "factor", held_out = nrow(tr),
                     bias = NA_real_, rmse = NA_real_, coverage_95 = NA_real_,
                     accuracy = mean(pred == tr$value),
                     brier = mean(rowSums((probs - y)^2)),
                     stringsAsFactors = FALSE)
        }
      })
      over <- list(status = "ok", summary = do.call(rbind, rows),
                   holdout = holdout, m_over = m_over,
                   note = paste("Observed cells masked and re-imputed;",
                                "checks the imputation model, not MAR."))
    }
  }

  flags <- if (length(flags)) do.call(rbind, flags) else
    data.frame(check = character(), variable = character(), value = numeric(),
               threshold = numeric(), status = character(),
               message = character(), stringsAsFactors = FALSE)
  structure(list(trace = trace, plausibility = plausibility, fmi = fmi,
                 overimputation = over, flags = flags,
                 estimand = sprintf("MI diagnostics under %s; FMI scope: %s",
                                    assumption, fmi_scope),
                 assumptions = c(
                   "Imputation model and MAR working assumption as declared in form_impute_multiple(); diagnostics do not test MAR.",
                   "R-hat is a heuristic across FCS chains (imputations), not a posterior convergence guarantee.",
                   "Plausibility differences can be legitimate under MAR; flags mean review, not failure."),
                 limitations = c(
                   "Short maxit makes trace/R-hat uninformative and is flagged rather than passed.",
                   "Overimputation validates prediction of observed cells only; MNAR departures need delta sensitivity (form_missing_sensitivity).",
                   "FMI for means/proportions need not equal FMI for a substantive coefficient; supply `formula` for the latter."),
                 diagnostics = list(m = m, maxit = maxit,
                                    m_recommended = m_recommended,
                                    incomplete_variables = incomplete,
                                    missing_cells = colSums(where),
                                    events = if (inherits(x, "agri_form_mi")) x$events else NULL,
                                    review_flags = sum(flags$status == "review")),
                 n = n, n_eff = sum(rowSums(where) == 0),
                 call = call, seed = seed),
            class = "agri_mi_diagnostics")
}

print.agri_mi_diagnostics <- function(x, ...) {
  cat("Multiple-imputation diagnostics\n")
  cat(x$estimand, "\n")
  cat(sprintf("n = %d (complete rows %d); m = %d, maxit = %d, recommended m = %s\n",
              x$n, x$n_eff, x$diagnostics$m, x$diagnostics$maxit,
              if (is.na(x$diagnostics$m_recommended)) "NA"
              else x$diagnostics$m_recommended))
  if (!is.null(x$trace)) { cat("Trace / R-hat:\n"); print(x$trace, row.names = FALSE) }
  if (!is.null(x$plausibility)) {
    cat("Plausibility (imputed vs observed):\n")
    print(x$plausibility, row.names = FALSE)
  }
  if (!is.null(x$fmi)) { cat("FMI:\n"); print(x$fmi, row.names = FALSE) }
  if (!is.null(x$overimputation) && identical(x$overimputation$status, "ok")) {
    cat("Overimputation:\n"); print(x$overimputation$summary, row.names = FALSE)
  }
  cat(sprintf("Flags: %d for review, %d ok, %d unavailable\n",
              sum(x$flags$status == "review"), sum(x$flags$status == "ok"),
              sum(x$flags$status == "unavailable")))
  rev <- x$flags[x$flags$status == "review", , drop = FALSE]
  if (nrow(rev)) print(rev, row.names = FALSE)
  invisible(x)
}

interpret.agri_mi_diagnostics <- function(x, ..., language = c("en", "pt-BR")) {
  .aff_tr(.aff_language(language),
    "Diagnostics flag chain disagreement, implausible imputations and insufficient m for review; none of them tests MAR. MNAR departures belong in delta sensitivity (form_missing_sensitivity).",
    "Os diagnosticos sinalizam discordancia entre cadeias, imputacoes implausiveis e m insuficiente para revisao; nenhum testa MAR. Desvios MNAR pertencem a sensibilidade delta (form_missing_sensitivity).")
}
