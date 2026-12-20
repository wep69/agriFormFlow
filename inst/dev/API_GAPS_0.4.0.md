# agriFormFlow 0.4.0 — exports × gaps inventory (Phase 0, updated Phase 1)

Recorded 2026-12-20 against the 0.3.0 source (145 exports,
`inst/dev/API_INVENTORY_0.3.0.csv`). 0.4.0 closes gaps; it is not
greenfield. Already present in 0.3.0 and reused, not duplicated:
`form_design`, `form_domain`, `form_replicate_design`,
`form_survey_calibrate`, `form_survey_summary`, `form_weight_diagnostics`,
`form_effective_n` (Kish), `form_response_quality`,
`form_quality_sensitivity`, `form_power_simulation`,
`form_sample_adequacy`, MI (`form_impute_multiple`, `form_mi_regression`,
`form_missing_sensitivity`), `form_report`/`form_table`,
`form_invariance`, `form_dif`, `form_nonprob*`.

## Gaps by phase

| # | Gap (verified absent in 0.3.0) | Phase | Status |
|---|---|---|---|
| 1 | Declared-design audit (lonely/singleton PSU, extreme weights) | 1 | `form_design_audit` implemented |
| 2 | Design DEFF per estimate + `n_eff` per estimate/domain (not only Kish) | 1 | `form_design_deff` implemented |
| 3 | Named domain contrast with design variance (pp + OR) | 1 | `form_domain_contrast` implemented |
| 4 | `form_survey_summary` carrying DEFF/`n_eff` per row | 1 | **open** — touches `R/mixed-typology.R`, outside the Phase 1 file scope assigned in parallel work; additive columns, do in consolidation or a follow-up |
| 5 | Vignette extension (v05-complex-surveys) executed | 1 | **open** — vignettes outside assigned Phase 1 file scope |
| 6 | Quality indices: even-odd, synonyms/antonyms, Mahalanobis, relative speeding, near-duplicates, combined ≥2-signal rule | 2 | pending |
| 7 | R-indicators (overall/partial) + weighting-effect diagnostic | 3 | pending |
| 8 | AAPOR survey metadata consumed by `form_report`/`form_table` | 3 | pending |
| 9 | Closed-form categorical power with DEFF/nonresponse/multiplicity inflation | 4 | pending |
| 10 | MI diagnostics (convergence, plausibility, FMI→m, overimputation) | 4 | pending |

## Suggests audit (Phase 0, primary CRAN pages, checked 2026-12-20)

No new Suggests in 0.4.0. Engines the phases touch, reconfirmed on the
canonical CRAN package pages (mirror copies crawled 2026-12-20):

| Package | CRAN version | Published | License | Maintainer | In DESCRIPTION |
|---|---|---|---|---|---|
| survey | 4.5 | 2026-02-24 | GPL-2 \| GPL-3 | Thomas Lumley | Suggests, no version floor |
| mice | 3.20.0 | 2026-11-30 | GPL-2 \| GPL-3 [expanded from GPL (≥ 2)] | Stef van Buuren | Suggests `mice (>= 3.16.0)` |
| nonprobsvy | 0.3.0 | 2026-09-23 | MIT + file LICENSE | Maciej Beręsewicz | Suggests `nonprobsvy (>= 0.3.0)` |

Canonical URLs: https://CRAN.R-project.org/package=survey ,
https://CRAN.R-project.org/package=mice ,
https://CRAN.R-project.org/package=nonprobsvy .
Mirror divergence observed: some mirrors still serve mice 3.19.0
(2025-12-10) and nonprobsvy 0.2.3 (2025-08-20); the versions above are the
current canonical ones and match the locally installed survey 4.5 /
mice 3.20.0. No minimum-version change for `survey` is required by the
Phase 1 functions (only long-stable `svydesign`/`svymean`/`svyvar`/
`svyglm`/`degf` are used), so DESCRIPTION is left untouched in Phase 1.

## Consolidation notes (Phase 5)

- NAMESPACE must gain exports `form_design_audit`, `form_design_deff`,
  `form_domain_contrast` and S3 methods `print.agri_design_audit`,
  `print.agri_design_deff`, `print.agri_domain_contrast` (roxygen tags
  already present in `R/design-040.R`). Until then `print()` dispatch for
  the new classes only works after registration; the Phase 1 test run
  registers them explicitly to simulate consolidation.
- Rd pages for the three functions were written by hand to match the
  roxygen blocks; regenerate and diff at consolidation.

## Phase 5 consolidation (2026-12-20, not published)

- NAMESPACE extended by hand in the existing appended-block style (not
  regenerated, to avoid churn): +12 exports (145 -> 157), +14 S3 methods
  (122 -> 136), diff additions only. Inventory regenerated as
  `inst/dev/API_INVENTORY_0.4.0.csv`.
- Pending integrations done: `form_survey_summary()` carries
  DEFF/n_eff per row; `form_report()`/`form_table()` consume
  `form_survey_metadata()` via `form_metadata_block()` with absence
  declared. Root-cause fix: factor DEFFs in `form_design_deff()` were
  `NA` because `svyvar(~factor(v))` does not expand level indicators;
  explicit 0/1 indicators are used now.
- Executed vignette `v15-design-quality-nonresponse` added (16 total;
  51 declared `eval=FALSE` chunks unchanged). PDF/HTML quick-reference
  guides still cover the 145 exports of 0.3.0 (declared gap in
  `cheatsheets/README.md`); bilingual API index updated to 157.
