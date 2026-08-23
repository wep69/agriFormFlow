# Changelog

## agriFormFlow 0.2.0

### New exported workflows

- Added
  [`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md)
  for generalized CMH analysis with Mantel-Haenszel common odds ratios
  and Breslow-Day homogeneity diagnostics for 2 x 2 x K tables.
- Added
  [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md)
  for McNemar, exact McNemar, Stuart-Maxwell, Bowker symmetry, and
  Cochran’s Q workflows.
- Added
  [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md)
  with Goodman-Kruskal gamma, directional Somers’ D, Kendall tau-b,
  Stuart tau-c, and ordered linear-by-linear inference.
- Added
  [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
  using the `MRCV` backend for dependence-aware inference in
  multiple-response questions.
- Added
  [`form_survey_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_survey_calibrate.md),
  [`form_weight_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_weight_diagnostics.md),
  [`form_domain()`](https://wep69.github.io/agriFormFlow/reference/form_domain.md),
  and
  [`form_replicate_design()`](https://wep69.github.io/agriFormFlow/reference/form_replicate_design.md)
  for advanced complex-survey workflows.
- Added
  [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md),
  [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md),
  and
  [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md)
  for dimension characterization, ordered MCA, and predefined
  between-class MCA.
- Added
  [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
  with explicit-only collapsing and
  [`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
  for questionnaire-version audits.

### Existing workflows extended

- [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md)
  can append ordinal and directional association measures while
  preserving the existing Cramer’s V interface.
- [`ca_stability()`](https://wep69.github.io/agriFormFlow/reference/ca_stability.md)
  and
  [`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md)
  now return native two-dimensional bootstrap-region parameters when
  available.
- [`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md)
  now supports named matrix-question blocks and block-level descriptive
  summaries.
- [`form_import_connector()`](https://wep69.github.io/agriFormFlow/reference/form_import_connector.md)
  now includes KoboToolbox through `robotoolbox` and LimeSurvey through
  `limonaid`.
- [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
  now supports the new result classes.
- [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
  accepts `extras=` for specialized advanced analyses and automatically
  adds MCA dimension descriptions when possible.
- [`run_form_app()`](https://wep69.github.io/agriFormFlow/reference/run_form_app.md)
  exposes ordinal, paired, stratified, ordered-MCA, and between-class
  MCA workflows.
- [`form_capabilities()`](https://wep69.github.io/agriFormFlow/reference/form_capabilities.md)
  reports the new advanced and connector backends.

### Safety and statistical design decisions

- No unsupported advanced backend is silently replaced after failure.
- [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md)
  conservatively rejects configurations not validated against the
  current `MCAvariants` backend.
- Sparse categories are flagged by default and collapsed only when the
  user provides an explicit mapping.
- Weight trimming diagnostics never modify survey weights.
- Domain analysis preserves survey-design semantics rather than
  rebuilding a naive filtered design.

### Documentation and validation

- Rebuilt all 15 pedagogical vignettes as long-form instructional
  chapters following the package-builder reference tutorial standard:
  \>=3,000 words for thematic vignettes and \>=6,000 for the overview,
  integrated case studies, and validation tutorial.
- The final vignette corpus contains 54,557 words and adds learning
  objectives, agronomic decision exercises, tables/figures,
  interpretation guidance, limitations, reporting checklists,
  reproducibility prompts, and integrated workflows without duplicating
  method chapters.
- Added a shared 21-record bibliography (`vignettes/references.bib`) and
  `REFERENCE_METADATA_AUDIT.md`; bibliographic metadata are checked
  against two independent sources whenever feasible.
- Expanded the 15 pedagogical vignettes to cover all new workflows
  without creating redundant short documents.
- All 55 exported functions have at least three manual example calls and
  at least one vignette occurrence.
- Full regression suite: 139/139 expectations passed.
- Vignette validation: 15/15 rendered successfully against an isolated
  installation of 0.2.0.

## agriFormFlow 0.1.0

- Initial development release.
- Added metadata-aware form preparation and semantic nonresponse
  handling.
- Added contingency tables, diagnostic residuals, automatic association
  tests, effect sizes and design-aware intervals.
- Added CA, MCA/JCA, specific/subset analyses, bootstrap stability and
  permutation inference.
- Added FAMD/PCAmix, MFA, typologies, Likert summaries and log-linear
  models.
- Added automated Markdown/HTML/DOCX/PDF reports and a Shiny
  application.
