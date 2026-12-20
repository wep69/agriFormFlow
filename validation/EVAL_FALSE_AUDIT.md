# eval=FALSE audit — Phase 3 (2026-12-20)

Baseline (0.2.0.9039): 89 of 437 vignette chunks (20.4%) had
`eval=FALSE` across the 15 vignettes. Every chunk was trial-executed
in the sequential context of its vignette (R 4.6.2, all Suggests
installed, 60 s per-chunk limit) and classified.

Result: **38 chunks converted to execution at build time** (with
`eval=requireNamespace(...)` guards where the chunk needs a Suggests
backend, so builds without those packages still pass), leaving
**51 of 437 chunks (11.7%)** at `eval=FALSE`, each declared below.

Converted: v03 complete-workflow; v04 full-workflow; v05
raking-example, complete-workflow, calibration-voluntary-11a; v06
ca-metric-bootstrap, full-workflow, caboot; v07 dimdesc-gda; v08
integrated-advanced, ordered-guard; v09 full-famd, full-mfa; v10
complete-workflow; v11 integrated, reliability-plot-11a, irt-09e,
mi-09h, text-09k; v12 regression-09g, preference-09M,
rankings-bws-11a, latent-panel-11a, longitudinal-invariance-11a,
held-out-prediction-11a, case10a-load, case10a-soil,
case10a-adoption, case10a-profiles, case10b-load, case10b-survey,
case10b-mi, case10b-text-network, case10b-preference-panel,
case10b-ml; v14 small-sample-screen, small-sample-simulation,
validate-ordered-fail. The two intentional-error chunks
(ordered-guard, validate-ordered-fail) execute with `error=TRUE` so
the guard message is shown, not hidden.

Three converted chunks needed body corrections found by the trial:
v04/v06 used the non-existent field `tab$observed` (the observed
table is `tab$table`; the v04 chunk silently printed `NULL`), v06
caboot passed a 3x2 table to a backend that requires at least 3x3
(now an explicit 4x4 teaching table), and v07 dimdesc-gda passed an
indicator MCA fit to the GDAtools engine, which requires a stored
specific MCA fit (now fitted inside the chunk). The trial also
exposed a real adapter defect: `mca_stability(backend="GDAtools")`
rejected the `X1`/`X2` coordinate columns returned by GDAtools
2.3.1 (it expected `x`/`y`); fixed in `R/mca.R` with a regression
test.

## Remaining eval=FALSE chunks, by reason

Reason codes: **A** placeholder/external objects the reader must
supply; **B** credentials or network service; **C** writes files,
reports or exports into the working directory; **D** interactive
application; **E** recursive build/check/system command; **F**
build time at the declared replication size (measured in the
trial); **G** complete starter/master script that duplicates
already-executed chunks and ends in a report file.

| Vignette | Chunk | Reason |
|---|---|---|
| v00-overview | report-example | C: writes HTML report |
| v00-overview | starter-script | G |
| v01-form-data | optional-local-import | A: reader's xlsx/sav/dta files |
| v01-form-data | connectors | B |
| v01-form-data | preparation-workflow | A: reader's raw file and metadata objects |
| v01-form-data | starter | A: reader's raw CSV path |
| v01-form-data | recode-exercise | A: `raw` from the starter workflow |
| v02-data-audit | audit-checkpoint | A+C: reads/writes derived RDS files |
| v02-data-audit | starter | A: `derived/prepared_form.rds` from v01 |
| v05-complex-surveys | nonprob-reference-09J | A: `voluntary`/`ref` placeholders |
| v06-correspondence-analysis | supplementary | A: `my_table` placeholder |
| v06-correspondence-analysis | ca-publication-07a | C+F: exports PDF/TIFF, B=999 stability |
| v07-mca | row-weights | A: `survey_data` placeholder |
| v07-mca | stability-backends | F: two B=999 backend bootstraps |
| v07-mca | full-workflow | F: 41 s in trial (B=999 permutation + stability) |
| v07-mca | mca-metric-bootstrap | F: 35 s in trial (B=999) |
| v07-mca | mca-publication-07b | C+F: exports SVG, B=999 metrics |
| v09-mixed-data | large-indicator | A: `d`/`fit` placeholders for large data |
| v09-mixed-data | large-batch | A: `d` placeholder for large data |
| v10-farmer-typologies | lca-09f | C+F: exports xlsx, B=199 LCA bootstrap |
| v11-missing-multiselect-likert | two-batteries | A: `survey` placeholder |
| v11-missing-multiselect-likert | factor-09d | F: 41 s in trial (parallel_B=199, CFA, invariance) |
| v11-missing-multiselect-likert | network-09L | F: 31 s in trial (two B=500 bootstraps) |
| v12-agronomic-case-studies | case8-report | C: writes HTML report |
| v12-agronomic-case-studies | master-script | G |
| v12-agronomic-case-studies | case10a-measurement | F: 98 s in trial (ordinal invariance) |
| v13-reporting-interface | report-md | C |
| v13-reporting-interface | report-html | C |
| v13-reporting-interface | report-docx | C |
| v13-reporting-interface | report-pdf | C |
| v13-reporting-interface | keep-md | C |
| v13-reporting-interface | extras-report | C |
| v13-reporting-interface | survey-extra | C |
| v13-reporting-interface | sheets | B |
| v13-reporting-interface | qualtrics | B |
| v13-reporting-interface | redcap | B |
| v13-reporting-interface | odk | B |
| v13-reporting-interface | kobo | B |
| v13-reporting-interface | limesurvey | B |
| v13-reporting-interface | app-launch | D: launches Shiny app |
| v13-reporting-interface | save-object | C: writes RDS/sessionInfo |
| v13-reporting-interface | complete-report | G |
| v13-reporting-interface | interpretation-04a | C: writes two .md reports |
| v13-reporting-interface | publication-exports-06A | C: exports html/tex/docx/xlsx |
| v13-reporting-interface | interactive-08a | C: exports HTML/PNG |
| v14-validation | testthat-command | E: runs the test suite |
| v14-validation | vignette-validation | E: re-renders all vignettes |
| v14-validation | build-command | E: R CMD build |
| v14-validation | check-command | E: R CMD check |
| v14-validation | hash-command | E: needs a built tarball |
| v14-validation | complete-validation | E: system2 validation runner |

No remaining chunk is disabled merely because a Suggests package
was missing: all 77 Suggests are installed in the Phase 2
environment, and converted chunks carry `requireNamespace` guards
for builds without them.
