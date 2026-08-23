#!/usr/bin/env Rscript
# install_and_render_vignettes.R - Install package and render all vignettes
# Usage: Rscript tools/install_and_render_vignettes.R

cat("=== agriFormFlow Vignette Rendering ===\n")
cat("Start time:", format(Sys.time()), "\n\n")

# Install package locally
cat("Installing package locally...\n")
install.packages(".", repos = NULL, type = "source", dependencies = TRUE)

# Load package
cat("\nLoading package...\n")
library(agriFormFlow)

# Get vignette files
vignette_files <- list.files("vignettes", pattern = "\\.Rmd$", full.names = TRUE)
cat(sprintf("\nFound %d vignettes to render\n", length(vignette_files)))

# Create output directory
dir.create("vignette_output", showWarnings = FALSE)

# Render each vignette
results <- data.frame(
  vignette = character(length(vignette_files)),
  status = character(length(vignette_files)),
  stringsAsFactors = FALSE
)

for (i in seq_along(vignette_files)) {
  vignette_name <- basename(vignette_files[i])
  cat(sprintf("\n[%d/%d] Rendering %s...\n", i, length(vignette_files), vignette_name))
  
  tryCatch({
    rmarkdown::render(
      vignette_files[i],
      output_dir = "vignette_output",
      quiet = TRUE
    )
    results$vignette[i] <- vignette_name
    results$status[i] <- "OK"
    cat("  ✓ Success\n")
  }, error = function(e) {
    results$vignette[i] <- vignette_name
    results$status[i] <- "FAIL"
    cat(sprintf("  ✗ Failed: %s\n", conditionMessage(e)))
  })
}

# Summary
cat("\n=== Vignette Rendering Summary ===\n")
cat("End time:", format(Sys.time()), "\n")

n_total <- nrow(results)
n_ok <- sum(results$status == "OK")
n_fail <- sum(results$status == "FAIL")

cat(sprintf("TOTAL %d OK %d FAIL %d\n", n_total, n_ok, n_fail))

if (n_fail > 0) {
  cat("\nFailed vignettes:\n")
  failed <- results[results$status == "FAIL", ]
  for (i in seq_len(nrow(failed))) {
    cat(sprintf("- %s\n", failed$vignette[i]))
  }
  quit(status = 1)
} else {
  cat("\nAll vignettes rendered successfully!\n")
}

# Save results
write.csv(results, "VIGNETTE_VALIDATION.csv", row.names = FALSE)
cat("\nResults saved to VIGNETTE_VALIDATION.csv\n")
