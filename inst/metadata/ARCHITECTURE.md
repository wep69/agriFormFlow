# agriFormFlow architecture — version 0.2.0

## Design objective

`agriFormFlow` is an orchestration, diagnostics, and interpretation layer for agricultural questionnaire and survey data. Mature statistical engines remain responsible for specialized estimators; the package standardizes questionnaire semantics, survey-design handling, method selection, returned objects, interpretation, reporting, and validation.

A core invariant is **no silent inferential substitution**. If an optional backend or data structure cannot support the requested method, the wrapper reports the limitation and requires an explicit scientifically justified alternative.

## Layers

1. **Data and metadata** — `form_data()`, `form_import()`, `form_dictionary()`, `form_prepare()`, `form_missing()`, `form_schema_diff()`.
2. **Audit and sparse structure** — `form_audit()`, `form_plan()`, `form_sparse_categories()`, `form_capabilities()`.
3. **Multiple-response and ordinal blocks** — `form_multiselect()`, `form_multiselect_assoc()`, `form_likert()`, `form_scale()`.
4. **Association core** — `assoc_table()`, `assoc_test()`, `assoc_residuals()`, `assoc_effect()`, `assoc_matrix()`, `drill_down()`, `assoc_mosaic()`, `assoc_loglinear()`.
5. **Advanced categorical association** — `assoc_stratified()`, `assoc_paired()`, `assoc_ordinal()`.
6. **Sampling design** — `form_design()`, `form_survey_summary()`, `form_survey_calibrate()`, `form_weight_diagnostics()`, `form_domain()`, `form_replicate_design()` and design-aware association/effect uncertainty.
7. **Correspondence analysis** — `ca_fit()`, `ca_diagnostics()`, `subset_ca()`, `ca_permute()`, `ca_stability()`.
8. **Multiple correspondence methods** — `mca_fit()`, `mca_diagnostics()`, `mca_dimdesc()`, `mca_ordered()`, `mca_between()`, `mca_permute()`, `mca_stability()`, `form_impute_mca()`.
9. **Mixed and grouped multivariate data** — `mixed_fit()`, `mfa_fit()`.
10. **Exploratory typologies** — `form_typology()`.
11. **Integrated orchestration** — `form_analysis()`, deterministic `interpret()`, and `report_text()`.
12. **Outputs and interface** — `autoplot_form()`, `form_report()`, `run_form_app()`.
13. **Optional connectors** — `form_import_connector()` for Sheets, Qualtrics, REDCap, ODK Central, KoboToolbox, and LimeSurvey.

## Backend policy

* **Base R / package-native code**: transparent contingency-table quantities, native ordinary CA SVD, deterministic orchestration, explicit schema/sparsity audits, bootstrap alignment/region summaries.
* **`ca`**: MCA/JCA and subset correspondence-analysis geometry.
* **`GDAtools`**: specific MCA, between-class MCA, and compatible dimension-description workflows.
* **`MCAvariants`**: ordered MCA through a deliberately conservative adapter.
* **`MRCV`**: multiple-response categorical inference retaining within-respondent dependence.
* **`survey`**: complex survey design, Rao-Scott inference, calibration, domains, replicate weights, and design-aware summaries.
* **`DescTools` / `vcdExtra` / `coin`**: ordinal, stratified, paired, exact, and categorical inference where their specialized implementations are appropriate.
* **`FactoMineR` / `PCAmixdata`**: FAMD, MFA, and mixed categorical/quantitative geometry.
* **`missMDA`**: regularized MCA imputation when scientifically defensible.
* **`cabootcrs`**: specialized CA/MCA bootstrap confidence-region workflows; native resampling remains separately available.
* **`psych`**: reliability diagnostics for scales specified a priori.
* **Connector packages**: `googlesheets4`, `qualtRics`, `REDCapR`, `ruODK`, `robotoolbox`, and `limonaid`.

## Object invariants

* Statistical result objects store backend provenance and the quantities needed for deterministic interpretation.
* Survey wrappers retain the underlying design object while exposing domain/calibrated data consistently.
* Sparse-category collapsing is never automatic.
* Ordered MCA requires explicitly ordered factors and refuses unsupported configurations rather than converting them silently.
* Bootstrap stability aligns axis signs to a reference solution before summarizing draws.
* Reports are generated from stored package result objects rather than by reimplementing statistical tests in templates or Shiny code.

## Validation architecture

Validation is layered:

1. unit/invariant tests for package-native quantities;
2. direct numerical cross-checks with mature backends;
3. explicit failure-path tests for unsupported configurations;
4. complete regression tests across old and new workflows;
5. isolated-package vignette rendering;
6. immutable source-tarball `R CMD check`.

The project source retains machine-readable validation logs and an exported-function example matrix so documentation drift can be detected before packaging.
