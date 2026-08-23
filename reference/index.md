# Package index

## Data Import and Preparation

Functions for importing, preparing, and auditing form data

- [`form_data()`](https://wep69.github.io/agriFormFlow/reference/form_data.md)
  : Create a metadata-aware agricultural form object
- [`form_import()`](https://wep69.github.io/agriFormFlow/reference/form_import.md)
  : Import questionnaire or form data
- [`form_import_connector()`](https://wep69.github.io/agriFormFlow/reference/form_import_connector.md)
  : Import form data from supported online services
- [`form_dictionary()`](https://wep69.github.io/agriFormFlow/reference/form_dictionary.md)
  : Build or update a data dictionary
- [`form_prepare()`](https://wep69.github.io/agriFormFlow/reference/form_prepare.md)
  : Prepare variable classes and explicit recodes
- [`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md)
  : Audit form-data quality before analysis
- [`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md)
  : Treat semantic missing categories explicitly
- [`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
  : Compare questionnaire schemas across versions or waves
- [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
  : Flag or explicitly collapse sparse categorical levels

## Analysis Planning

Functions for planning and orchestrating analyses

- [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
  : Build an auditable analysis plan for form data
- [`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md)
  : Run an integrated analysis of agricultural form data
- [`form_capabilities()`](https://wep69.github.io/agriFormFlow/reference/form_capabilities.md)
  : Inspect backend capabilities

## Categorical Association

Functions for contingency tables, tests, and effect sizes

- [`assoc_table()`](https://wep69.github.io/agriFormFlow/reference/assoc_table.md)
  : Build a contingency table with diagnostic cell statistics
- [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md)
  : Test association between two questionnaire variables
- [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md)
  : Association effect sizes with bootstrap confidence intervals
- [`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md)
  : Post-hoc cell residuals after a contingency-table test
- [`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md)
  : Pairwise association map for a whole form
- [`assoc_mosaic()`](https://wep69.github.io/agriFormFlow/reference/assoc_mosaic.md)
  : Mosaic plot using the vcd categorical-data engine
- [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md)
  : Ordinal association measures and trend inference
- [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md)
  : Analyze paired or repeated categorical responses
- [`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md)
  : Stratified association analysis
- [`assoc_loglinear()`](https://wep69.github.io/agriFormFlow/reference/assoc_loglinear.md)
  : Fit hierarchical log-linear models to multiway categorical tables
- [`drill_down()`](https://wep69.github.io/agriFormFlow/reference/drill_down.md)
  : Drill down from an association map to one pair

## Correspondence Analysis

Functions for simple and multiple correspondence analysis

- [`ca_fit()`](https://wep69.github.io/agriFormFlow/reference/ca_fit.md)
  : Correspondence analysis with explicit Greenacre-style diagnostics
- [`ca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/ca_diagnostics.md)
  : Diagnostics and interpretation quantities for correspondence
  analysis
- [`ca_permute()`](https://wep69.github.io/agriFormFlow/reference/ca_permute.md)
  : Permutation inference for CA inertia
- [`ca_stability()`](https://wep69.github.io/agriFormFlow/reference/ca_stability.md)
  : Bootstrap stability of CA coordinates
- [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md)
  : Multiple, adjusted, joint, and specific correspondence analysis
- [`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md)
  : Diagnose an MCA solution
- [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
  : Describe MCA dimensions with variables and categories
- [`mca_permute()`](https://wep69.github.io/agriFormFlow/reference/mca_permute.md)
  : Permutation test for MCA association structure
- [`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md)
  : Bootstrap MCA category-coordinate stability
- [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md)
  : Ordered multiple correspondence analysis
- [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md)
  : Between-class multiple correspondence analysis
- [`subset_ca()`](https://wep69.github.io/agriFormFlow/reference/subset_ca.md)
  : Subset correspondence analysis

## Mixed Data Methods

Functions for mixed-data factor analysis and typologies

- [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md)
  : Factor analysis for mixed questionnaire data
- [`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md)
  : Multiple factor analysis for thematic questionnaire blocks
- [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
  : Create exploratory farmer or farm typologies

## Survey Design

Functions for complex survey designs and calibration

- [`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md)
  : Define a complex survey design
- [`form_survey_summary()`](https://wep69.github.io/agriFormFlow/reference/form_survey_summary.md)
  : Design-aware summaries for complex agricultural surveys
- [`form_survey_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_survey_calibrate.md)
  : Calibrate complex-survey weights
- [`form_weight_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_weight_diagnostics.md)
  : Diagnose complex-survey weights and effective sample size
- [`form_domain()`](https://wep69.github.io/agriFormFlow/reference/form_domain.md)
  : Define a valid survey-analysis domain (subpopulation)
- [`form_replicate_design()`](https://wep69.github.io/agriFormFlow/reference/form_replicate_design.md)
  : Convert a survey design to replicate weights

## Multiple Response and Likert

Functions for multiple-response items and Likert scales

- [`form_multiselect()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect.md)
  : Parse multiple-response or checkbox questions
- [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
  : Association tests for multiple-response questions
- [`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md)
  : Analyze an ordinal or Likert-style questionnaire block
- [`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
  : Internal-consistency diagnostics for a planned questionnaire scale
- [`form_impute_mca()`](https://wep69.github.io/agriFormFlow/reference/form_impute_mca.md)
  : Impute incomplete categorical questionnaire data by regularized MCA

## Reporting and Interface

Functions for reports and interactive applications

- [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
  : Interpret an agriFormFlow result using deterministic rules
- [`report_text()`](https://wep69.github.io/agriFormFlow/reference/report_text.md)
  : Produce publication-oriented text from a result
- [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
  : Generate an automated reproducible form-analysis report
- [`form_summary()`](https://wep69.github.io/agriFormFlow/reference/form_summary.md)
  : Summarize form variables
- [`run_form_app()`](https://wep69.github.io/agriFormFlow/reference/run_form_app.md)
  : Launch the interactive agriFormFlow application
- [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md)
  : Autoplot agriFormFlow result objects
- [`print(`*`<agri_form_analysis>`*`)`](https://wep69.github.io/agriFormFlow/reference/print.agri_form_analysis.md)
  : Print integrated form analysis

## Datasets

Example datasets for teaching and validation

- [`farmer_adoption`](https://wep69.github.io/agriFormFlow/reference/farmer_adoption.md)
  : Farmer technology-adoption questionnaire
- [`soil_practices`](https://wep69.github.io/agriFormFlow/reference/soil_practices.md)
  : Soil-management questionnaire
- [`mixed_farm_survey`](https://wep69.github.io/agriFormFlow/reference/mixed_farm_survey.md)
  : Mixed qualitative and quantitative farm survey
- [`weighted_extension`](https://wep69.github.io/agriFormFlow/reference/weighted_extension.md)
  : Weighted agricultural-extension survey
- [`missing_questionnaire`](https://wep69.github.io/agriFormFlow/reference/missing_questionnaire.md)
  : Questionnaire with semantic nonresponse
