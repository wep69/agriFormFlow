# Windows validation guide — agriFormFlow (Phase 2 update)

Status: **MANUAL — not yet executed on Windows.** There is no Windows
machine in the current validation environment (Linux, R 4.6.2). This guide
supersedes the state description in `release/VALIDACAO_LOCAL_11C.md`
(written for 0.2.0.9038, when no R test had been executed anywhere); the
command sequence there remains usable. Everything below marked MANUAL
still has to be run on Windows 11 and the logs reviewed by a human.

## Current state (Linux, 2026-12-20)

- 0.2.0.9039 (Phase 1): `R CMD check --as-cran --no-manual` 2 NOTEs
  (CRAN incoming; Rd line widths), tests FAIL 0 / PASS 1322 / SKIP 30.
- Phase 2 working copy (to become 0.2.0.9040 at consolidation): all 77
  Suggests installed, including the 19 previously missing (ranger,
  xgboost, LMest, PlackettLuce, qgraph, bootnet, mgm, EGAnet, quanteda,
  topicmodels, stm, nonprobsvy, mirt, qualtRics, REDCapR, robotoolbox,
  limonaid, ruODK, vdiffr); every corresponding adapter route executed
  (`tools/exercise_optional_engines.R`, 19/19); confirmatory simulation
  executed (`tools/simulate_confirmatory_fase2.R`,
  `validation/FASE2_SIMULATION.csv` / `.md`).
- Linux caveat that does **not** apply to Windows: the PPM Linux binary
  of topicmodels needs the system library `libgsl.so.27`, absent in the
  Linux validation container; it was built locally from GSL 2.7.1
  sources. On Windows, CRAN/PPM binaries bundle their DLLs, so no
  equivalent step is expected — verify topicmodels loads (step 4).

## MANUAL steps on Windows 11

Prerequisites: current R (package minimum 4.2.0; optional engines may
need newer), Rtools matching the R version (only if a Suggests package
must compile from source), Pandoc (standalone or via RStudio), and a TeX
distribution if the full check with manual is wanted. Short path, e.g.
`C:\R\agriFormFlow`; no administrator rights needed.

1. Extract the source tree and open a terminal at the root containing
   `DESCRIPTION`. Confirm `Rscript --version` (full path to
   `Rscript.exe` if R is not on PATH).
2. Dependency inspection, installing nothing:

   ```powershell
   Rscript --vanilla tools/install_dependencies_11C.R --report-only --all
   ```

3. Install dependencies explicitly (CRAN + rOpenSci R-universe for
   ruODK; binary availability depends on the R version):

   ```powershell
   Rscript --vanilla tools/install_dependencies_11C.R --all
   ```

   Review `validation/dependency_status_11C.csv`: every Suggests entry
   should read AVAILABLE. Record any that do not, with the installer
   error verbatim — do not silently continue.
4. Engine routes (the Phase 2 exercise; ~30 s on Linux):

   ```powershell
   Rscript --vanilla tools/exercise_optional_engines.R
   ```

   Expect `19/19 routes passed` and exit code 0. The five connector
   routes (Qualtrics, REDCap, ODK, KoboToolbox, LimeSurvey) only verify
   dispatch into the backend, which rejects missing credentials; a live
   fetch with real credentials remains MANUAL and optional — never paste
   real tokens into logs. The vdiffr route records and compares a
   snapshot in a temp directory; accepting visual baselines for the
   package's own CA/MCA snapshot tests (`AFF_REVIEW_CA_SNAPSHOTS=1`,
   `AFF_REVIEW_MCA_SNAPSHOTS=1`) is a human MANUAL review.
5. Full test suite. Set `NOT_CRAN=true` so vdiffr snapshot tests are not
   skipped as "On CRAN", and `AGRIFORMFLOW_TEST_PSOCK=true` to include
   the PSOCK parallel test:

   ```powershell
   $env:NOT_CRAN = "true"; $env:AGRIFORMFLOW_TEST_PSOCK = "true"
   Rscript --vanilla -e "library(testthat); library(agriFormFlow); test_dir('tests/testthat', reporter='summary')"
   ```

   (Install the package first: `R CMD INSTALL .`.) Linux reference with
   all Suggests present: FAIL 0, SKIP 3 (PSOCK opt-in + two vdiffr
   baseline reviews) without those env vars; the PSOCK test passes with
   the env var set. On Windows, any FAIL, or SKIP beyond the two vdiffr
   baseline reviews, must be investigated, not counted as approval.
6. Build and check:

   ```powershell
   R CMD build .
   R CMD check --as-cran agriFormFlow_<version>.tar.gz
   ```

   Without TeX, add `--no-manual`. Acceptance: no ERROR, no WARNING;
   NOTEs reviewed individually (expected: CRAN incoming for a new
   submission and Rd line widths until Phase 3). `Status: OK` alone
   does not certify scientific validity.
7. Optional, longer: confirmatory simulation (~minutes) and the 09P
   protocol smoke run:

   ```powershell
   Rscript --vanilla tools/simulate_confirmatory_fase2.R --out=validation/FASE2_SIMULATION_windows.csv
   Rscript --vanilla tools/run_validation_09P.R --out=validation/local_smoke_09P
   ```

   Compare the Windows simulation CSV with the Linux one qualitatively
   (same seeds, so numbers should be very close; BLAS/threading
   differences in compiled engines can move last digits).
8. Visual/manual review: open the built vignettes and any HTML exports;
   inspect figures, legends, equations and the Shiny app
   (`run_form_app()`) interactively. No automatic snapshot approval.

## Acceptance criteria

- Steps 2–6 executed on Windows 11 with logs saved; dependency status
  all AVAILABLE or each exception explained.
- Engine exercise 19/19; test suite FAIL 0 with skips only as declared
  above; check without ERROR/WARNING.
- Any Windows-only failure (path handling, DLL load, encoding, parallel
  PSOCK) reported with the exact error before any release decision.
- Until this guide is executed and reviewed, Windows validation remains
  **pending** and must be declared as such in release notes.
