#!/usr/bin/env Rscript
# Exercise every optional-engine route backed by the 19 Suggests that were
# missing in the 0.2.0.9038 audit, with small teaching data. Each route must
# really run through the package adapter, not merely load the namespace.
# Connector routes (Qualtrics/REDCap/ODK/Kobo/LimeSurvey) cannot fetch live
# data without accounts and credentials; for those, the script verifies the
# backend symbol and formals and that form_import_connector() dispatches
# into the backend (which then rejects the missing credentials/arguments).
# A live fetch remains a MANUAL check with real credentials.
# Usage: Rscript tools/exercise_optional_engines.R
# Exit status 0 only if every route passes.

suppressPackageStartupMessages(library(agriFormFlow))
results <- list()
run <- function(engine, route, expr) {
  t0 <- proc.time()[["elapsed"]]
  out <- tryCatch({ v <- force(expr); list(ok = TRUE, detail = v) },
                  error = function(e) list(ok = FALSE,
                                           detail = conditionMessage(e)))
  el <- proc.time()[["elapsed"]] - t0
  cat(sprintf("[%s] %-14s %-34s %5.1fs  %s\n", if (out$ok) "PASS" else "FAIL",
              engine, route, el, out$detail))
  results[[length(results) + 1L]] <<- data.frame(
    engine = engine, route = route, ok = out$ok, seconds = el,
    detail = out$detail, stringsAsFactors = FALSE)
  invisible(out$ok)
}
fmt <- function(...) sprintf(...)

## Predictive engines -------------------------------------------------------
set.seed(11); n <- 200
ml <- data.frame(y = factor(rbinom(n, 1, .45), levels = 0:1,
                            labels = c("no", "yes")),
                 x = rnorm(n), z = rnorm(n))
ml$y <- factor(ifelse(rbinom(n, 1, plogis(ml$x - .5 * ml$z)) == 1, "yes", "no"),
               levels = c("no", "yes"))
run("ranger", "form_ml_fit/predict", {
  f <- form_ml_fit(ml, "y", c("x", "z"), "yes", engine = "ranger",
                   params = list(num.trees = 200))
  p <- form_ml_predict(f, ml)
  stopifnot(length(p) == n, all(p >= 0 & p <= 1))
  fmt("mean predicted prob %.3f (prevalence %.3f)", mean(p),
      mean(ml$y == "yes"))
})
run("xgboost", "form_ml_fit/predict/shap", {
  f <- form_ml_fit(ml, "y", c("x", "z"), "yes", engine = "xgboost",
                   params = list(nrounds = 30))
  p <- form_ml_predict(f, ml); s <- form_ml_shap(f, ml)
  stopifnot(length(p) == n, nrow(s$individual) == n)
  fmt("mean predicted prob %.3f; SHAP rows %d", mean(p), nrow(s$individual))
})

## Latent Markov (LMest): positive fit, not only the unbalanced rejection --
run("LMest", "form_latent_transition", {
  set.seed(2026); n <- 250L; T <- 4L
  state <- matrix(0L, n, T); state[, 1] <- rbinom(n, 1, .5)
  for (t in 2:T) state[, t] <- rbinom(n, 1, ifelse(state[, t - 1] == 1, .8, .2))
  d <- expand.grid(wave = seq_len(T), id = seq_len(n)); s <- as.vector(t(state))
  for (j in 1:4) d[[paste0("q", j)]] <- factor(
    rbinom(n * T, 1, ifelse(s == 1, .85, .15)), levels = 0:1)
  # LMest prints EM traces even with output=FALSE; keep the log readable.
  invisible(capture.output(
    f <- form_latent_transition(d, "id", "wave", 1:T, paste0("q", 1:4),
                                k = 2, ntry = 5)))
  tr <- f$transitions
  stay <- tr$probability[tr$from == tr$to]
  fmt("logLik %.1f; stay probabilities %s (truth .80)",
      f$criteria$logLik, paste(sprintf("%.3f", stay), collapse = "/"))
})

## Rankings (PlackettLuce) --------------------------------------------------
run("PlackettLuce", "form_rank_preference", {
  r <- rbind(c(1,2,0), c(2,1,0), c(1,0,2), c(2,0,1), c(0,1,2), c(0,2,1))
  colnames(r) <- c("a", "b", "c")
  w <- form_rank_preference(r, "bradley_terry")$worth
  stopifnot(abs(sum(w$worth) - 1) < 1e-8)
  fmt("worths %s (symmetric truth 1/3 each)",
      paste(sprintf("%.3f", w$worth), collapse = "/"))
})

## Psychometric networks ----------------------------------------------------
set.seed(5); n <- 300; th <- rnorm(n)
net <- as.data.frame(lapply(1:6, function(j)
  .8 * th + rnorm(n, sd = .6) + if (j > 3) .5 * rnorm(n) else 0))
names(net) <- paste0("q", 1:6)
run("qgraph", "form_network(glasso)", {
  x <- form_network(net, names(net), model = "glasso")
  fmt("edges %d of 15; max |w| %.3f", sum(x$weights[upper.tri(x$weights)] != 0),
      max(abs(x$weights)))
})
bin <- as.data.frame(lapply(net, function(v)
  ordered(as.integer(v > median(v)), levels = 0:1)))
run("bootnet", "form_network(ising)", {
  x <- form_network(bin, names(bin), model = "ising")
  stopifnot(isTRUE(x$signed))
  fmt("edges %d of 15", sum(x$weights[upper.tri(x$weights)] != 0))
})
run("mgm", "form_network(mgm)", {
  d <- net; d$q1 <- factor(ifelse(d$q1 > 0, "yes", "no"))
  ty <- setNames(c("c", rep("g", 5)), names(d))
  x <- form_network(d, names(d), model = "mgm", types = ty)
  stopifnot(!x$signed, all(x$weights >= 0))
  fmt("edges %d of 15 (unsigned)", sum(x$weights[upper.tri(x$weights)] != 0))
})
run("EGAnet", "form_ega + form_ega_boot", {
  x <- form_ega(net, names(net), correlation = "pearson")
  b <- form_ega_boot(x, B = 10, min_success = .4)
  fmt("dimensions %s; boot success %d/10",
      paste(unique(x$membership$community), collapse = ","),
      sum(b$replicate_log$success))
})

## Open text ----------------------------------------------------------------
txt <- data.frame(
  text = rep(c("solo agua planta colheita", "agua irrigacao solo seco",
               "planta colheita mercado preco", "mercado preco venda colheita",
               "irrigacao agua planta verde", "venda mercado solo fertil"),
             each = 20),
  group = rep(c("A", "B"), each = 60), stringsAsFactors = FALSE)
run("quanteda", "form_text + summary + cluster", {
  x <- form_text(txt, "text", min_docfreq = 1, min_termfreq = 1)
  s <- form_text_summary(x, min_cooccur = 1)
  z <- form_text_cluster(x, k = 2)
  fmt("docs %d, features %d, top term %s, cluster sizes %s",
      nrow(x$dfm), ncol(x$dfm), s$terms$term[1],
      paste(table(z$assignments$cluster), collapse = "/"))
})
run("topicmodels", "form_text_topics(lda)", {
  x <- form_text(txt, "text", min_docfreq = 1, min_termfreq = 1)
  z <- form_text_topics(x, k = 2, engine = "lda", seed = 22)
  stopifnot(all(abs(rowSums(z$theta) - 1) < 1e-6))
  fmt("mean topic proportions %s",
      paste(sprintf("%.3f", z$prevalence$mean_proportion), collapse = "/"))
})
run("stm", "form_text_topics(stm, group)", {
  x <- form_text(txt, "text", min_docfreq = 1, min_termfreq = 1)
  z <- form_text_topics(x, k = 2, engine = "stm", group = txt$group,
                        min_group = 2, seed = 22)
  stopifnot(all(abs(rowSums(z$theta) - 1) < 1e-6), isTRUE(z$metadata$group_prevalence))
  fmt("group prevalence rows %d; converged %s", nrow(z$groups),
      z$metadata$engine_converged)
})

## Nonprobability inference -------------------------------------------------
run("nonprobsvy", "form_nonprob", {
  set.seed(3)
  pop <- data.frame(x = rnorm(4000), grp = factor(sample(c("a", "b"), 4000, TRUE)))
  pop$y <- 2 + pop$x + (pop$grp == "b") + rnorm(4000)
  refd <- pop[sample(4000, 400), ]; refd$w <- 10
  ref <- survey::svydesign(ids = ~1, weights = ~w, data = refd)
  vol <- pop[rbinom(4000, 1, plogis(-1 + .8 * pop$x)) == 1, ]
  f <- form_nonprob(vol, ref, outcome = "y", covariates = c("x", "grp"))
  est <- f$estimates
  fmt("truth %.3f; unweighted %.3f; adjusted %.3f (SE %.3f)",
      mean(pop$y), est$estimate[1], est$estimate[2], est$se[2])
})

## IRT (mirt) ---------------------------------------------------------------
run("mirt", "form_irt + itemfit + scores + rasch", {
  set.seed(418); t <- rnorm(500)
  d <- as.data.frame(setNames(lapply(seq(-1, 1, length.out = 6), function(b)
    ordered(rbinom(500, 1, plogis(t - b)), levels = 0:1)), paste0("q", 1:6)))
  f <- form_irt(d, names(d)); a <- form_itemfit(f); s <- form_irt_scores(f)
  r <- form_rasch(d, names(d))
  stopifnot(f$metadata$converged, nrow(a$local_dependence) == 15,
            nrow(s$scores) == 500, r$metadata$converged)
  fmt("2PL converged; Q3 pairs %d; scores %d; Rasch converged",
      nrow(a$local_dependence), nrow(s$scores))
})

## Connectors: dispatch into backend, live fetch is MANUAL ------------------
connector <- function(engine, source, symbol) {
  run(engine, paste0("form_import_connector(", source, ")"), {
    fn <- getExportedValue(engine, symbol)
    stopifnot(is.function(fn), length(formals(fn)) > 0)
    err <- tryCatch({ form_import_connector(source); "NO ERROR" },
                    error = function(e) conditionMessage(e))
    stopifnot(err != "NO ERROR",
              !grepl("there is no package|not an exported object", err))
    fmt("%s::%s formals %d; backend rejects missing credentials: %s",
        engine, symbol, length(formals(fn)), substr(err, 1, 90))
  })
}
connector("qualtRics", "qualtrics", "fetch_survey")
connector("REDCapR", "redcap", "redcap_read")
connector("ruODK", "odk", "odata_submission_get")
connector("robotoolbox", "kobo", "kobo_data")
connector("limonaid", "limesurvey", "limer_get_responses")

## Visual snapshots (vdiffr): record/compare in a temp testthat tree -------
run("vdiffr", "expect_doppelganger (temp snapshot)", {
  td <- tempfile("vdiffr-"); dir.create(file.path(td, "tests", "testthat"),
                                        recursive = TRUE)
  writeLines(c("library(testthat); library(ggplot2)",
               "test_that('smoke', { vdiffr::expect_doppelganger('smoke',",
               "  ggplot(mtcars, aes(mpg, wt)) + geom_point()) })"),
             file.path(td, "tests", "testthat", "test-smoke.R"))
  old <- Sys.getenv("NOT_CRAN"); Sys.setenv(NOT_CRAN = "true")
  on.exit(if (nzchar(old)) Sys.setenv(NOT_CRAN = old) else Sys.unsetenv("NOT_CRAN"))
  res <- as.data.frame(testthat::test_dir(file.path(td, "tests", "testthat"),
                                          reporter = "silent",
                                          stop_on_failure = FALSE))
  # First run records the snapshot (testthat reports a skip); a second run
  # must compare equal. Baseline acceptance stays a human MANUAL review.
  res2 <- as.data.frame(testthat::test_dir(file.path(td, "tests", "testthat"),
                                           reporter = "silent",
                                           stop_on_failure = FALSE))
  stopifnot(sum(res2$failed) == 0, sum(res2$passed) >= 1)
  fmt("snapshot recorded then compared equal (pass %d); baseline review MANUAL",
      sum(res2$passed))
})

tab <- do.call(rbind, results)
cat(sprintf("\n%d/%d routes passed\n", sum(tab$ok), nrow(tab)))
if (!all(tab$ok)) quit(status = 1L)
