# agriFormFlow vignette organization — version 0.2.0

The pedagogical documentation is organized as **15 substantial, non-overlapping vignettes**. The sequence moves from questionnaire semantics and method planning to categorical inference, correspondence geometry, survey design, advanced multivariate methods, reporting, and software validation. Synthetic teaching datasets are used unless explicitly stated otherwise. The 0.2.0 documentation revision follows the long-form tutorial standard used by the Scientific Package Builder: thematic vignettes target at least 3,000 words, while the overview, integrated case-study, and validation vignettes target at least 6,000 words.

| Vignette | Main purpose | Principal functions |
|---|---|---|
| `v00-overview.Rmd` | End-to-end orientation | `form_plan()`, `form_analysis()`, core `assoc_*`, `mca_fit()` |
| `v01-form-data.Rmd` | Import, dictionary, provenance, explicit recoding | `form_data()`, `form_import()`, `form_dictionary()`, `form_prepare()`, `form_import_connector()` |
| `v02-data-audit.Rmd` | Audit, semantic missingness, sparse planning, schema evolution | `form_audit()`, `form_missing()`, `form_plan()`, `form_schema_diff()` |
| `v03-contingency-tables.Rmd` | Two-way, ordinal, paired, stratified and multiway categorical inference | `assoc_table()`, `assoc_test()`, `assoc_ordinal()`, `assoc_paired()`, `assoc_stratified()`, `assoc_mosaic()`, `assoc_loglinear()` |
| `v04-effect-sizes.Rmd` | Residuals, effect sizes, directional effects and uncertainty | `assoc_residuals()`, `assoc_effect()`, `assoc_matrix()`, `drill_down()` |
| `v05-complex-surveys.Rmd` | Complex designs, calibration, weights, domains and replicates | `form_design()`, `form_survey_summary()`, `form_survey_calibrate()`, `form_weight_diagnostics()`, `form_domain()`, `form_replicate_design()` |
| `v06-correspondence-analysis.Rmd` | CA geometry, diagnostics, inference and stability | `ca_fit()`, `ca_diagnostics()`, `ca_permute()`, `ca_stability()` |
| `v07-mca.Rmd` | Indicator/adjusted MCA, dimension description and stability | `mca_fit()`, `mca_diagnostics()`, `mca_dimdesc()`, `mca_permute()`, `mca_stability()` |
| `v08-advanced-mca.Rmd` | JCA, specific/passive MCA, subset CA, ordered and between-class MCA | `mca_fit()`, `subset_ca()`, `mca_ordered()`, `mca_between()` |
| `v09-mixed-data.Rmd` | Qualitative and quantitative variables together | `mixed_fit()`, `mfa_fit()` |
| `v10-farmer-typologies.Rmd` | Exploratory farmer/farm segmentation | `form_typology()` |
| `v11-missing-multiselect-likert.Rmd` | Semantic nonresponse, MCA imputation, checkbox inference, sparse levels and Likert matrices | `form_missing()`, `form_impute_mca()`, `form_multiselect()`, `form_multiselect_assoc()`, `form_sparse_categories()`, `form_likert()`, `form_scale()` |
| `v12-agronomic-case-studies.Rmd` | Integrated agronomic applications | Main workflow functions in realistic combinations |
| `v13-reporting-interface.Rmd` | Deterministic interpretation, advanced reports, connectors and GUI | `interpret()`, `report_text()`, `form_report()`, `run_form_app()`, `form_import_connector()` |
| `v14-validation.Rmd` | Numerical identities and backend cross-checks | CA/MCA, categorical, MRCV, survey, reporting and interface validation |

## Recommended reading paths

**First applied analysis:** `v00` → `v01` → `v02` → `v03`, then `v05` for probability surveys or `v06`/`v07` for correspondence methods.

**Categorical-data teaching sequence:** `v00` through `v08`, with `v11` for special questionnaire structures and `v14` for software-validation principles.

**Applied agronomic research:** start with `v12`, then read the method-specific vignette for each selected analysis and use `v14` to understand the corresponding software cross-checks.

## Documentation policy

* Every exported function must have at least **three realistic manual example calls**.
* Every exported function must appear in at least one pedagogical vignette.
* Optional-backend chunks use `requireNamespace()` or explicit non-evaluation when external services/credentials are required.
* Vignettes explain interpretation and method limitations, not only function syntax.
* New functionality is incorporated into the most relevant existing vignette unless a truly distinct pedagogical block is needed.

## Release 0.2.0 documentation audit

* **15/15** vignettes meet the long-form editorial target (>=3,000 words for thematic chapters; >=6,000 words for `v00`, `v12`, and `v14`).
* Final vignette corpus: **54,557 words** after executable-example corrections.
* Every vignette includes learning objectives, interpretive guidance, reporting/decision support, a final perspective, and a shared bibliography.
* **21 bibliographic records** are maintained in `vignettes/references.bib`; metadata verification is documented in `REFERENCE_METADATA_AUDIT.md` using two sources whenever feasible.
* **0 unresolved citation keys** in the vignette sources.
* **55 exported functions** audited.
* **55/55** have at least three manual example calls.
* **55/55** appear in the vignette set.
* **15/15** vignettes render successfully against an isolated installation of version 0.2.0 after the long-form rewrite.
* Full regression suite after the rewrite: **139/139 expectations passed**.
* Machine-readable pedagogical metrics are stored in `validation/VIGNETTE_PEDAGOGICAL_AUDIT.csv`.
