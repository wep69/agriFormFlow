#!/usr/bin/env Rscript
# Run from the source root. Test failures and warnings must produce a nonzero exit.
if (!file.exists("DESCRIPTION") || !dir.exists("tests/testthat")) {
  stop("Run from the agriFormFlow source root.", call. = FALSE)
}
for (pkg in c("testthat", "pkgload")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Install the validation dependency: ", pkg, call. = FALSE)
  }
}
dir.create("validation", showWarnings = FALSE)
cat("Start:", format(Sys.time()), "\n")
pkgload::load_all(".", quiet = TRUE)
results <- testthat::test_dir("tests/testthat", reporter = "summary",
                             stop_on_failure = FALSE, stop_on_warning = FALSE)
summary <- as.data.frame(results)
utils::write.csv(summary[, setdiff(names(summary), "result"), drop = FALSE],
                 "validation/testthat_results.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "validation/testthat_session.txt")
required <- c("failed", "error", "warning", "skipped")
if (!nrow(summary) || !all(required %in% names(summary))) {
  stop("Empty or unrecognized testthat summary. Cannot certify the run.", call. = FALSE)
}
if (anyNA(summary[, required, drop = FALSE])) {
  stop("Incomplete test summary. Cannot certify the run.", call. = FALSE)
}
print(colSums(summary[, required, drop = FALSE]))
if (any(summary$failed > 0 | summary$error | summary$warning > 0)) {
  stop("Test failures, errors or warnings detected; see validation/testthat_results.csv.", call. = FALSE)
}
if (all(summary$skipped)) stop("All test blocks skipped.", call. = FALSE)
cat("Executed tests completed without recorded failures, errors or warnings. Skips are not passes.\n")
