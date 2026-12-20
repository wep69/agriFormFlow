#!/usr/bin/env Rscript
# Confirmatory simulation (Phase 2): known-truth recovery, bias, RMSE and
# interval coverage for the package's central estimands, executed through
# the public form_*/mca_*/ca_* adapters. Complements PROTOCOL_09P (whose
# R runner was never executed); scale is minutes, not the 09P full mode
# (2000 outer x 999 inner). Results are scenario-specific and do not
# certify the package. Usage:
#   Rscript tools/simulate_confirmatory_fase2.R [--out=validation/FASE2_SIMULATION.csv]
# Failures are counted, never silently dropped from the denominator report.

suppressPackageStartupMessages(library(agriFormFlow))
args <- commandArgs(trailingOnly = TRUE)
out <- sub("^--out=", "", grep("^--out=", args, value = TRUE)[1])
if (is.na(out)) out <- "validation/FASE2_SIMULATION.csv"
set.seed(20261220)

rows <- list()
record <- function(scenario, estimand, truth, est, cover = NULL,
                   failures = 0L, note = "") {
  est <- est[is.finite(est)]; B <- length(est)
  cov <- if (is.null(cover)) NA_real_ else mean(cover, na.rm = TRUE)
  rows[[length(rows) + 1L]] <<- data.frame(
    scenario = scenario, estimand = estimand, truth = truth, B = B,
    failures = failures, mean_estimate = mean(est),
    bias = mean(est) - truth, mcse_bias = sd(est) / sqrt(B),
    rmse = sqrt(mean((est - truth)^2)), empirical_sd = sd(est),
    coverage_95 = cov,
    mcse_coverage = if (is.na(cov)) NA_real_
                    else sqrt(cov * (1 - cov) / sum(!is.na(cover))),
    note = note, stringsAsFactors = FALSE)
  cat(sprintf("%-12s %-28s truth %7.3f  bias %+7.3f (MCSE %.3f)  RMSE %.3f  coverage %s  B=%d fail=%d\n",
              scenario, estimand, truth, mean(est) - truth,
              sd(est) / sqrt(B), sqrt(mean((est - truth)^2)),
              if (is.na(cov)) "  -- " else sprintf("%.3f", cov), B, failures))
}

## 1. LCA: two classes, five binary items ----------------------------------
pi_true <- 0.4
p1 <- c(.80, .75, .70, .65, .60); p2 <- c(.20, .25, .30, .35, .40)
B <- 200; n <- 500
pi_hat <- acc <- numeric(B); prof_err <- numeric(B); fail <- 0L
for (b in seq_len(B)) {
  cl <- rbinom(n, 1, pi_true)
  d <- as.data.frame(lapply(1:5, function(j)
    ordered(rbinom(n, 1, ifelse(cl == 1, p1[j], p2[j])), levels = 0:1)))
  names(d) <- paste0("q", 1:5)
  f <- tryCatch(form_lca(d, names(d), k = 2, nrep = 5, seed = 1000 + b),
                error = function(e) NULL)
  if (is.null(f)) { fail <- fail + 1L; pi_hat[b] <- acc[b] <- prof_err[b] <- NA; next }
  pr <- f$profiles[f$profiles$category == "1", ]
  hi <- pr$class[pr$item == "q1"][which.max(pr$probability[pr$item == "q1"])]
  pi_hat[b] <- f$classes$proportion[f$classes$class == hi]
  est_p1 <- pr$probability[pr$class == hi][order(pr$item[pr$class == hi])]
  prof_err[b] <- mean(abs(est_p1 - p1))
  modal <- f$classification$class[order(f$classification$position)]
  acc[b] <- max(mean((modal == hi) == (cl == 1)),
                mean((modal == hi) != (cl == 1)))
}
record("lca", "class proportion (high class)", pi_true, pi_hat, failures = fail)
record("lca", "mean |item prob error| (high)", 0, prof_err, failures = fail,
       note = "mean absolute error, truth 0 by construction")
record("lca", "classification accuracy", NA_real_, acc, failures = fail,
       note = "no fixed truth; overlap bounds accuracy below 1")

## 2. MCA first eigenvalue: two-class mixture, exact population value ------
# Population indicator-MCA eigenvalue from the exact joint law (16 patterns).
pat <- as.matrix(expand.grid(rep(list(0:1), 4)))
prob <- apply(pat, 1, function(v)
  .5 * prod(ifelse(v == 1, .8, .2)) + .5 * prod(ifelse(v == 1, .2, .8)))
Z <- do.call(cbind, lapply(1:4, function(j) cbind(1 - pat[, j], pat[, j])))
P <- Z * prob / 4                       # correspondence matrix (rows sum 1/4)
r <- rowSums(P); cc <- colSums(P)
S <- diag(1 / sqrt(r)) %*% (P - outer(r, cc)) %*% diag(1 / sqrt(cc))
lam_pop <- svd(S)$d[1]^2
B <- 300; n <- 400; lam <- numeric(B); fail <- 0L
for (b in seq_len(B)) {
  cl <- rbinom(n, 1, .5)
  d <- as.data.frame(lapply(1:4, function(j)
    factor(rbinom(n, 1, ifelse(cl == 1, .8, .2)))))
  names(d) <- paste0("v", 1:4)
  f <- tryCatch(mca_fit(d, active = names(d), method = "indicator", nd = 2),
                error = function(e) NULL)
  if (is.null(f)) { fail <- fail + 1L; lam[b] <- NA; next }
  lam[b] <- f$eigen[1]
}
record("mca", "first eigenvalue (indicator)", lam_pop, lam, failures = fail)
# Percentile bootstrap coverage from mca_stability eigen draws.
B <- 100; cover <- logical(B); fail <- 0L
for (b in seq_len(B)) {
  cl <- rbinom(n, 1, .5)
  d <- as.data.frame(lapply(1:4, function(j)
    factor(rbinom(n, 1, ifelse(cl == 1, .8, .2)))))
  names(d) <- paste0("v", 1:4)
  f <- tryCatch(mca_fit(d, active = names(d), method = "indicator", nd = 2),
                error = function(e) NULL)
  s <- if (is.null(f)) NULL else
    tryCatch(mca_stability(f, B = 99, seed = 2000 + b),
             error = function(e) NULL)
  if (is.null(s)) { fail <- fail + 1L; cover[b] <- NA; next }
  ci <- quantile(s$eigen_draws[, 1], c(.025, .975), na.rm = TRUE)
  cover[b] <- ci[1] <= lam_pop && lam_pop <= ci[2]
}
record("mca", "eigenvalue percentile CI", lam_pop, rep(lam_pop, B),
       cover = cover, failures = fail,
       note = "coverage only; inner B=99, CI from eigen_draws quantiles")

## 3. Ordinal CFA (WLSMV): standardized loadings and factor correlation ---
lam_true <- 0.7; rho_true <- 0.3; B <- 200; n <- 500
loads <- matrix(NA_real_, B, 6); cov_load <- matrix(NA, B, 6)
rho_hat <- numeric(B); fail <- 0L
for (b in seq_len(B)) {
  f1 <- rnorm(n); f2 <- rho_true * f1 + sqrt(1 - rho_true^2) * rnorm(n)
  z <- as.data.frame(lapply(1:6, function(j)
    lam_true * (if (j <= 3) f1 else f2) + sqrt(1 - lam_true^2) * rnorm(n)))
  names(z) <- paste0("q", 1:6)
  z[] <- lapply(z, function(v) cut(v, c(-Inf, -.9, 0, .9, Inf),
                                   ordered_result = TRUE))
  f <- tryCatch(form_cfa(z, list(F1 = paste0("q", 1:3),
                                 F2 = paste0("q", 4:6)), validity = FALSE),
                error = function(e) NULL)
  if (is.null(f) || !isTRUE(f$metadata$converged)) {
    fail <- fail + 1L; rho_hat[b] <- NA; next }
  pe <- f$parameters[f$parameters$op == "=~", ]
  pe <- pe[order(pe$rhs), ]
  loads[b, ] <- pe$est.std
  cov_load[b, ] <- pe$ci.lower <= lam_true & lam_true <= pe$ci.upper
  fc <- f$factor_correlations
  rho_hat[b] <- fc$estimate[fc$construct1 != fc$construct2][1]
}
record("cfa", "standardized loading (mean of 6)", lam_true,
       rowMeans(loads, na.rm = TRUE),
       cover = rowMeans(cov_load, na.rm = TRUE) == 1, failures = fail,
       note = "coverage = all six loading CIs cover; per-loading rate in note file")
record("cfa", "factor correlation", rho_true, rho_hat, failures = fail)
cat(sprintf("cfa per-loading CI coverage: %.3f\n", mean(cov_load, na.rm = TRUE)))

## 4. Longitudinal GEE: marginal log-OR with exact marginal model ---------
beta_true <- 0.8; B <- 500; n_id <- 120; waves <- 4
est <- numeric(B); cover <- logical(B); fail <- 0L
for (b in seq_len(B)) {
  x <- rep(rbinom(n_id, 1, .5), each = waves)
  wave <- rep(1:waves, n_id); id <- rep(1:n_id, each = waves)
  u <- pnorm(sqrt(.5) * rep(rnorm(n_id), each = waves) +
             sqrt(.5) * rnorm(n_id * waves))
  y <- factor(as.integer(u < plogis(-0.5 + beta_true * x + 0.3 * wave)),
              levels = 0:1)
  d <- data.frame(id = id, wave = wave, x = x, y = y)
  f <- tryCatch(form_longitudinal_fit(d, "id", "wave", 1:waves, y ~ x + wave),
                error = function(e) NULL)
  if (is.null(f)) { fail <- fail + 1L; est[b] <- NA; cover[b] <- NA; next }
  co <- f$coefficients[f$coefficients$term == "x", ]
  est[b] <- co$estimate
  cover[b] <- co$lower <= beta_true && beta_true <= co$upper
}
record("gee", "marginal log-OR for x (Wald CI)", beta_true, est,
       cover = cover, failures = fail,
       note = "Gaussian-copula dependence rho=.5; marginal logit exact")

## 5. Reliability: alpha / omega against population values -----------------
k <- 6; lam <- 0.7; rbar <- lam^2
alpha_pop <- k * rbar / (1 + (k - 1) * rbar)
omega_pop <- (k * lam)^2 / ((k * lam)^2 + k * (1 - lam^2))
B <- 500; n <- 300
a_hat <- o_hat <- numeric(B); fail <- 0L
for (b in seq_len(B)) {
  th <- rnorm(n)
  z <- as.data.frame(lapply(1:k, function(j)
    lam * th + sqrt(1 - lam^2) * rnorm(n)))
  names(z) <- paste0("q", 1:k)
  f <- tryCatch(form_reliability(z, names(z), correlation = "pearson",
                                 omega = TRUE, B = 0),
                error = function(e) NULL)
  if (is.null(f)) { fail <- fail + 1L; a_hat[b] <- o_hat[b] <- NA; next }
  co <- f$coefficients
  a_hat[b] <- co$estimate[co$metric == "alpha_standardized"]
  o_hat[b] <- co$estimate[co$metric == "omega_standardized"]
}
record("reliability", "alpha standardized", alpha_pop, a_hat, failures = fail)
record("reliability", "omega standardized", omega_pop, o_hat, failures = fail)
B <- 100; cov_a <- cov_o <- logical(B); fail <- 0L
for (b in seq_len(B)) {
  th <- rnorm(n)
  z <- as.data.frame(lapply(1:k, function(j)
    lam * th + sqrt(1 - lam^2) * rnorm(n)))
  names(z) <- paste0("q", 1:k)
  f <- tryCatch(form_reliability(z, names(z), correlation = "pearson",
                                 omega = TRUE, B = 199, seed = 3000 + b),
                error = function(e) NULL)
  if (is.null(f)) { fail <- fail + 1L; cov_a[b] <- cov_o[b] <- NA; next }
  co <- f$coefficients
  ra <- co[co$metric == "alpha_standardized", ]
  ro <- co[co$metric == "omega_standardized", ]
  cov_a[b] <- ra$conf_low <= alpha_pop && alpha_pop <= ra$conf_high
  cov_o[b] <- ro$conf_low <= omega_pop && omega_pop <= ro$conf_high
}
record("reliability", "alpha bootstrap CI", alpha_pop, rep(alpha_pop, B),
       cover = cov_a, failures = fail, note = "coverage only; inner B=199")
record("reliability", "omega bootstrap CI", omega_pop, rep(omega_pop, B),
       cover = cov_o, failures = fail, note = "coverage only; inner B=199")

## 6. IRT 2PL: discrimination and difficulty recovery ----------------------
a_true <- 1.2; b_true <- seq(-1, 1, length.out = 6); B <- 100; n <- 500
a_hat <- b_hat <- matrix(NA_real_, B, 6); fail <- 0L
for (b in seq_len(B)) {
  t <- rnorm(n)
  d <- as.data.frame(setNames(lapply(b_true, function(bb)
    ordered(rbinom(n, 1, plogis(a_true * (t - bb))), levels = 0:1)),
    paste0("q", 1:6)))
  f <- tryCatch(form_irt(d, names(d), seed = 4000 + b),
                error = function(e) NULL)
  if (is.null(f) || !isTRUE(f$metadata$converged)) { fail <- fail + 1L; next }
  pa <- f$parameters
  av <- pa$value[pa$name == "a1"]; dv <- pa$value[pa$name == "d"]
  a_hat[b, ] <- av; b_hat[b, ] <- -dv / av
}
record("irt", "discrimination a (mean of 6)", a_true,
       rowMeans(a_hat, na.rm = TRUE), failures = fail)
record("irt", "difficulty b (mean of 6)", mean(b_true),
       rowMeans(b_hat, na.rm = TRUE), failures = fail,
       note = sprintf("per-item bias range %s",
                      paste(sprintf("%+.3f", colMeans(b_hat, na.rm = TRUE) - b_true),
                            collapse = "/")))

## 7. CA first eigenvalue: point recovery and percentile coverage ----------
P_true <- matrix(c(.20, .05, .05,
                   .05, .20, .05,
                   .05, .05, .30), 3, byrow = TRUE)
r <- rowSums(P_true); cc <- colSums(P_true)
S <- diag(1 / sqrt(r)) %*% (P_true - outer(r, cc)) %*% diag(1 / sqrt(cc))
lam_ca <- svd(S)$d[1]^2
B <- 200; n <- 400; lam <- numeric(B); fail <- 0L
for (b in seq_len(B)) {
  cells <- expand.grid(row = paste0("r", 1:3), col = paste0("c", 1:3))
  long <- cells[rep(1:9, rmultinom(1, n, P_true)), ]
  f <- tryCatch(ca_fit(assoc_table(long, "row", "col"),
                       backend = "native", nd = 2),
                error = function(e) NULL)
  if (is.null(f)) { fail <- fail + 1L; lam[b] <- NA; next }
  lam[b] <- f$eigen[1]
}
record("ca", "first eigenvalue", lam_ca, lam, failures = fail)
B <- 100; cover <- logical(B); fail <- 0L
for (b in seq_len(B)) {
  cells <- expand.grid(row = paste0("r", 1:3), col = paste0("c", 1:3))
  long <- cells[rep(1:9, rmultinom(1, n, P_true)), ]
  f <- tryCatch(ca_fit(assoc_table(long, "row", "col"),
                       backend = "native", nd = 2),
                error = function(e) NULL)
  s <- if (is.null(f)) NULL else
    tryCatch(ca_stability(f, B = 199, seed = 5000 + b),
             error = function(e) NULL)
  if (is.null(s)) { fail <- fail + 1L; cover[b] <- NA; next }
  ci <- quantile(s$eigen_draws[, 1], c(.025, .975), na.rm = TRUE)
  cover[b] <- ci[1] <= lam_ca && lam_ca <= ci[2]
}
record("ca", "eigenvalue percentile CI", lam_ca, rep(lam_ca, B),
       cover = cover, failures = fail,
       note = "coverage only; inner B=199, CI from eigen_draws quantiles")

tab <- do.call(rbind, rows)
dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
write.csv(tab, out, row.names = FALSE)
cat("\nWrote", out, "\n")
print(sessionInfo())
