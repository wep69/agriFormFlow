# agriFormFlow 0.2.0

## New exported workflows

* Added `assoc_stratified()` for generalized CMH analysis with Mantel-Haenszel common odds ratios and Breslow-Day homogeneity diagnostics for 2 x 2 x K tables.
* Added `assoc_paired()` for McNemar, exact McNemar, Stuart-Maxwell, Bowker symmetry, and Cochran's Q workflows.
* Added `assoc_ordinal()` with Goodman-Kruskal gamma, directional Somers' D, Kendall tau-b, Stuart tau-c, and ordered linear-by-linear inference.
* Added `form_multiselect_assoc()` using the `MRCV` backend for dependence-aware inference in multiple-response questions.
* Added `form_survey_calibrate()`, `form_weight_diagnostics()`, `form_domain()`, and `form_replicate_design()` for advanced complex-survey workflows.
* Added `mca_dimdesc()`, `mca_ordered()`, and `mca_between()` for dimension characterization, ordered MCA, and predefined between-class MCA.
* Added `form_sparse_categories()` with explicit-only collapsing and `form_schema_diff()` for questionnaire-version audits.

## Existing workflows extended

* `assoc_effect()` can append ordinal and directional association measures while preserving the existing Cramer's V interface.
* `ca_stability()` and `mca_stability()` now return native two-dimensional bootstrap-region parameters when available.
* `form_likert()` now supports named matrix-question blocks and block-level descriptive summaries.
* `form_import_connector()` now includes KoboToolbox through `robotoolbox` and LimeSurvey through `limonaid`.
* `interpret()` now supports the new result classes.
* `form_report()` accepts `extras=` for specialized advanced analyses and automatically adds MCA dimension descriptions when possible.
* `run_form_app()` exposes ordinal, paired, stratified, ordered-MCA, and between-class MCA workflows.
* `form_capabilities()` reports the new advanced and connector backends.

## Safety and statistical design decisions

* No unsupported advanced backend is silently replaced after failure.
* `mca_ordered()` conservatively rejects configurations not validated against the current `MCAvariants` backend.
* Sparse categories are flagged by default and collapsed only when the user provides an explicit mapping.
* Weight trimming diagnostics never modify survey weights.
* Domain analysis preserves survey-design semantics rather than rebuilding a naive filtered design.

## Documentation and validation

* Rebuilt all 15 pedagogical vignettes as long-form instructional chapters following the package-builder reference tutorial standard: >=3,000 words for thematic vignettes and >=6,000 for the overview, integrated case studies, and validation tutorial.
* The final vignette corpus contains 54,557 words and adds learning objectives, agronomic decision exercises, tables/figures, interpretation guidance, limitations, reporting checklists, reproducibility prompts, and integrated workflows without duplicating method chapters.
* Added a shared 21-record bibliography (`vignettes/references.bib`) and `REFERENCE_METADATA_AUDIT.md`; bibliographic metadata are checked against two independent sources whenever feasible.
* Expanded the 15 pedagogical vignettes to cover all new workflows without creating redundant short documents.
* All 55 exported functions have at least three manual example calls and at least one vignette occurrence.
* Full regression suite: 139/139 expectations passed.
* Vignette validation: 15/15 rendered successfully against an isolated installation of 0.2.0.

# agriFormFlow 0.1.0

* Initial development release.
* Added metadata-aware form preparation and semantic nonresponse handling.
* Added contingency tables, diagnostic residuals, automatic association tests, effect sizes and design-aware intervals.
* Added CA, MCA/JCA, specific/subset analyses, bootstrap stability and permutation inference.
* Added FAMD/PCAmix, MFA, typologies, Likert summaries and log-linear models.
* Added automated Markdown/HTML/DOCX/PDF reports and a Shiny application.
