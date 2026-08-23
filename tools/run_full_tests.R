#!/usr/bin/env Rscript
# run_full_tests.R - Run the full test suite for agriFormFlow
# Usage: Rscript tools/run_full_tests.R

cat("=== agriFormFlow Full Test Suite ===\n")
cat("Start time:", format(Sys.time()), "\n\n")

# Load package
cat("Loading package...\n")
devtools::load_all(".", quiet = TRUE)

# Run tests
cat("\nRunning testthat suite...\n")
test_results <- testthat::test_dir(
  "tests/testthat",
  reporter = "summary",
  stop_on_failure = FALSE,
  stop_on_warning = FALSE
)

# Summary
cat("\n=== Test Summary ===\n")
cat("End time:", format(Sys.time()), "\n")

# Count results
n_tests <- length(test_results)
n_passed <- sum(sapply(test_results, function(x) inherits(x, "expectation_success")))
n_failed <- sum(sapply(test_results, function(x) inherits(x, "expectation_failure")))
n_skipped <- sum(sapply(test_results, function(x) inherits(x, "expectation_skip")))

cat(sprintf("Tests: %d total, %d passed, %d failed, %d skipped\n", 
            n_tests, n_passed, n_failed, n_skipped))

if (n_failed > 0) {
  cat("\n*** FAILED TESTS ***\n")
  for (i in seq_along(test_results)) {
    if (inherits(test_results[[i]], "expectation_failure")) {
      cat(sprintf("- %s\n", test_results[[i]]$test))
    }
  }
  quit(status = 1)
} else {
  cat("\nAll tests passed!\n")
}
