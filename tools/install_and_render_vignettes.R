#!/usr/bin/env Rscript
# Run from the source root in a fresh R session with dependencies installed.
if (!file.exists("DESCRIPTION") || !dir.exists("vignettes")) {
  stop("Run from the agriFormFlow source root.", call. = FALSE)
}
if (!requireNamespace("rmarkdown", quietly = TRUE)) stop("Install rmarkdown first.")
if (!rmarkdown::pandoc_available()) stop("Pandoc is required for vignette rendering.")
if ("agriFormFlow" %in% loadedNamespaces()) stop("Use a fresh R session.")
root <- normalizePath(".", winslash = "/", mustWork = TRUE)
validation <- file.path(root, "validation")
dir.create(validation, showWarnings = FALSE)
lib <- tempfile("aff-validation-library-")
dir.create(lib)
.libPaths(c(lib, .libPaths()))
r <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "R.exe" else "R")
status <- system2(r, c("CMD", "INSTALL", "--library", shQuote(lib), shQuote(root)),
                  stdout = file.path(validation, "install.log"),
                  stderr = file.path(validation, "install.log"))
if (!identical(as.integer(status), 0L)) stop("Installation failed; inspect validation/install.log.")
library(agriFormFlow, lib.loc = lib)
files <- list.files(file.path(root, "vignettes"), pattern = "\\.Rmd$", full.names = TRUE)
if (!length(files)) stop("No vignettes found.")
output <- file.path(validation, "vignettes")
dir.create(output, showWarnings = FALSE)
results <- data.frame(vignette = basename(files), status = "NOT_RUN", message = "")
report <- file.path(validation, "vignette_results.csv")
utils::write.csv(results, report, row.names = FALSE)
for (i in seq_along(files)) {
  tryCatch({
    rendered <- rmarkdown::render(files[i], output_dir = output, quiet = TRUE,
                                  envir = new.env(parent = globalenv()))
    if (!file.exists(rendered)) stop("Rendered output missing.")
    results$status[i] <- "OK"
  }, error = function(e) {
    results$status[i] <<- "FAIL"
    results$message[i] <<- conditionMessage(e)
  })
  utils::write.csv(results, report, row.names = FALSE)
}
writeLines(capture.output(sessionInfo()), file.path(validation, "vignette_session.txt"))
print(results)
if (any(results$status != "OK")) stop("One or more vignettes did not render.")
