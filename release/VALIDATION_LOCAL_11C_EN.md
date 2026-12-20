# Local validation of the candidate

Version 0.2.0.9038 is a source-tree candidate, not a tested Windows binary or a CRAN-ready tarball. No R tests ran in the preparation environment.

From the extracted source root, run `Rscript --vanilla tools/install_dependencies_11C.R --report-only --all`. To explicitly install missing or outdated dependencies, run the same script with `--all` and without `--report-only`. Use an R version compatible with the optional engines; the declared minimum remains 4.2.0. Pandoc and a working TeX installation are required for full documentation checks. Rtools may be needed to compile dependencies on Windows.

Run `Rscript --vanilla tools/validate_release_11C.R --smoke` for initial diagnostics, or omit `--smoke` for a full candidate check. `--full-simulation` requests the expensive scientific simulation. The default full candidate check uses the small simulation smoke profile only. The runner creates an isolated source copy and library in a new sibling output directory, does not install dependencies automatically, and does not deploy pkgdown. `tools/validate_windows_11C.cmd` launches the same runner.

Review `status.csv`, the logs, package check NOTES, all skipped tests, scenario diagnostics, case-study warnings, rendered vignettes, static figures, offline HTML, and Shiny manually. Exit 1 is failure/blocking; exit 2 is review required, not release approval. No automatic certification is provided. See the Portuguese guide for detailed commands and criteria.
