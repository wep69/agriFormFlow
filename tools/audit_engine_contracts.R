#!/usr/bin/env Rscript
# Run at the source root. No installation, API login or statistical fit.
if (!file.exists("DESCRIPTION") || !file.exists("validation/engine_symbols_01B.csv"))
  stop("Run from the agriFormFlow source root.", call. = FALSE)
strict <- "--strict" %in% commandArgs(trailingOnly = TRUE)
plan <- utils::read.csv("validation/engine_symbols_01B.csv", stringsAsFactors = FALSE)
plan$version <- NA_character_
plan$exported <- NA
plan$formals <- NA_character_
plan$detail <- NA_character_
for (i in seq_len(nrow(plan))) {
  pkg <- plan$package[i]; sym <- plan$symbol[i]
  if (!requireNamespace(pkg, quietly = TRUE)) {
    plan$status[i] <- "MISSING_PACKAGE"; next
  }
  plan$version[i] <- as.character(utils::packageVersion(pkg))
  plan$exported[i] <- sym %in% getNamespaceExports(pkg)
  if (!plan$exported[i]) {
    plan$status[i] <- "MISSING_EXPORT"; next
  }
  obj <- tryCatch(getExportedValue(pkg, sym), error = identity)
  if (inherits(obj, "error")) {
    plan$status[i] <- "ERROR"; plan$detail[i] <- conditionMessage(obj); next
  }
  if (is.function(obj)) plan$formals[i] <- paste(names(formals(obj)), collapse = ";")
  plan$status[i] <- "EXPORTED"
}
utils::write.csv(plan, "validation/engine_contracts_local.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "validation/engine_contracts_session.txt")
print(table(plan$status))
cat("Export checks do not establish argument, result or numerical compatibility.\n")
if (any(plan$status %in% c("MISSING_EXPORT", "ERROR")) ||
    (strict && any(plan$status != "EXPORTED"))) quit(status = 1L)
