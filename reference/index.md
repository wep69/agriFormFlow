# Package index

## Import and data quality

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

## Analysis planning

- [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
  : Build an auditable analysis plan for form data
- [`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md)
  : Run an integrated analysis of agricultural form data
- [`form_capabilities()`](https://wep69.github.io/agriFormFlow/reference/form_capabilities.md)
  : Inspect backend capabilities

## Categorical associations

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
- [`form_assoc_batch()`](https://wep69.github.io/agriFormFlow/reference/form_assoc_batch.md)
  : Batch nominal association with a declared multiplicity family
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

## Correspondence analysis (CA)

- [`ca_fit()`](https://wep69.github.io/agriFormFlow/reference/ca_fit.md)
  : Correspondence analysis with explicit Greenacre-style diagnostics
- [`ca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/ca_diagnostics.md)
  : Diagnostics and interpretation quantities for correspondence
  analysis
- [`ca_permute()`](https://wep69.github.io/agriFormFlow/reference/ca_permute.md)
  : Permutation inference for CA inertia
- [`ca_stability()`](https://wep69.github.io/agriFormFlow/reference/ca_stability.md)
  : Bootstrap stability of CA coordinates
- [`form_boot_metrics()`](https://wep69.github.io/agriFormFlow/reference/form_boot_metrics.md)
  : Bootstrap uncertainty of correspondence-analysis metrics
- [`form_arch()`](https://wep69.github.io/agriFormFlow/reference/form_arch.md)
  : Descriptive arch diagnostic for correspondence maps
- [`subset_ca()`](https://wep69.github.io/agriFormFlow/reference/subset_ca.md)
  : Subset correspondence analysis

## Multiple correspondence analysis (MCA)

- [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md)
  : Multiple, adjusted, joint, and specific correspondence analysis
- [`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md)
  : Diagnose an MCA solution
- [`mca_inertia()`](https://wep69.github.io/agriFormFlow/reference/mca_inertia.md)
  : Full ordinary MCA spectrum and adjusted inertia
- [`form_indicator()`](https://wep69.github.io/agriFormFlow/reference/form_indicator.md)
  : Sparse or dense indicator matrix for complete categorical blocks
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

## Mixed data and latent classes

- [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md)
  : Factor analysis for mixed questionnaire data
- [`form_catpca()`](https://wep69.github.io/agriFormFlow/reference/form_catpca.md)
  : Categorical PCA by optimal scaling
- [`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md)
  : Multiple factor analysis for thematic questionnaire blocks
- [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
  : Create exploratory farmer or farm typologies
- [`form_lca()`](https://wep69.github.io/agriFormFlow/reference/form_lca.md)
  : Fit nominal latent class or latent class regression models
- [`form_lca_compare()`](https://wep69.github.io/agriFormFlow/reference/form_lca_compare.md)
  : Compare latent class counts on identical respondents
- [`form_lca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_lca_diagnostics.md)
  : Descriptive local independence and classification diagnostics
- [`form_lca_boot()`](https://wep69.github.io/agriFormFlow/reference/form_lca_boot.md)
  : Bootstrap a fixed latent class solution
- [`form_lca_typology()`](https://wep69.github.io/agriFormFlow/reference/form_lca_typology.md)
  : Compare modal LCA classification with explicitly aligned typologies
- [`form_plot_lca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_lca.md)
  : Plot latent class profiles, selection criteria or bootstrap
  uncertainty

## Probability survey designs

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

## Voluntary and nonprobability samples

- [`form_nonprob_poststrat()`](https://wep69.github.io/agriFormFlow/reference/form_nonprob_poststrat.md)
  : Post-stratify voluntary survey responses to known cell totals
- [`form_nonprob_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_nonprob_calibrate.md)
  : Calibrate voluntary survey weights to known auxiliary totals
- [`form_nonprob()`](https://wep69.github.io/agriFormFlow/reference/form_nonprob.md)
  : Integrate a voluntary sample with a probability reference survey
- [`form_plot_nonprob()`](https://wep69.github.io/agriFormFlow/reference/form_plot_nonprob.md)
  : Plot voluntary-sample adjustment diagnostics

## Small samples and simulation

- [`form_effective_n()`](https://wep69.github.io/agriFormFlow/reference/form_effective_n.md)
  : Kish effective sample size from nonnegative weights
- [`form_sample_adequacy()`](https://wep69.github.io/agriFormFlow/reference/form_sample_adequacy.md)
  : Screen sample information for a declared analysis block
- [`form_small_exact()`](https://wep69.github.io/agriFormFlow/reference/form_small_exact.md)
  : Conditional exact or Monte Carlo independence test for integer
  counts
- [`form_power_simulation()`](https://wep69.github.io/agriFormFlow/reference/form_power_simulation.md)
  : Prospective simulation of precision, rejection, coverage and
  recovery
- [`form_plot_sample()`](https://wep69.github.io/agriFormFlow/reference/form_plot_sample.md)
  : Plot scenario-specific simulation performance

## Missingness and multiple imputation

- [`form_missing_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_missing_diagnostics.md)
  : Describe observed and protected missingness
- [`form_impute_multiple()`](https://wep69.github.io/agriFormFlow/reference/form_impute_multiple.md)
  : Multiple imputation of a declared substantive block
- [`form_mi_complete()`](https://wep69.github.io/agriFormFlow/reference/form_mi_complete.md)
  : Recover a completed dataset without changing protected or unselected
  cells
- [`form_mi_regression()`](https://wep69.github.io/agriFormFlow/reference/form_mi_regression.md)
  : Pool independent categorical ML regression estimates across
  imputations
- [`form_missing_sensitivity()`](https://wep69.github.io/agriFormFlow/reference/form_missing_sensitivity.md)
  : Evaluate matched continuous delta sensitivity scenarios
- [`form_plot_missing()`](https://wep69.github.io/agriFormFlow/reference/form_plot_missing.md)
  : Plot missingness, chain traces or delta sensitivity
- [`form_impute_mca()`](https://wep69.github.io/agriFormFlow/reference/form_impute_mca.md)
  : Impute incomplete categorical questionnaire data by regularized MCA

## Multiple responses and scale quality

- [`form_multiselect()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect.md)
  : Parse multiple-response or checkbox questions
- [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
  : Association tests for multiple-response questions
- [`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md)
  : Analyze an ordinal or Likert-style questionnaire block
- [`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
  : Internal-consistency diagnostics for a planned questionnaire scale
- [`form_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_reliability.md)
  : Reliability diagnostics for explicitly scored questionnaire scales
- [`form_composite_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_composite_reliability.md)
  : Composite reliability from an already fitted CFA model
- [`form_plot_reliability()`](https://wep69.github.io/agriFormFlow/reference/form_plot_reliability.md)
  : Plot reliability coefficients or corrected item-total correlations
- [`form_response_quality()`](https://wep69.github.io/agriFormFlow/reference/form_response_quality.md)
  : Descriptive questionnaire response quality diagnostics
- [`form_response_style()`](https://wep69.github.io/agriFormFlow/reference/form_response_style.md)
  : Describe raw agreement and extreme response styles
- [`form_consistency()`](https://wep69.github.io/agriFormFlow/reference/form_consistency.md)
  : Evaluate explicitly declared logical consistency rules
- [`form_quality_sensitivity()`](https://wep69.github.io/agriFormFlow/reference/form_quality_sensitivity.md)
  : Compare full and explicitly reviewed subsets

## Factor analysis and item response theory

- [`form_efa()`](https://wep69.github.io/agriFormFlow/reference/form_efa.md)
  : Exploratory factor analysis and permutation parallel analysis
- [`form_cfa()`](https://wep69.github.io/agriFormFlow/reference/form_cfa.md)
  : Confirmatory factor analysis for explicitly ordered indicators
- [`form_invariance()`](https://wep69.github.io/agriFormFlow/reference/form_invariance.md)
  : Sequential ordinal measurement invariance
- [`form_plot_factor()`](https://wep69.github.io/agriFormFlow/reference/form_plot_factor.md)
  : Factor loadings, CFA diagram and parallel analysis plots
- [`form_irt()`](https://wep69.github.io/agriFormFlow/reference/form_irt.md)
  : Fit item response theory models
- [`form_rasch()`](https://wep69.github.io/agriFormFlow/reference/form_rasch.md)
  : Rasch or partial credit model convenience interface
- [`form_itemfit()`](https://wep69.github.io/agriFormFlow/reference/form_itemfit.md)
  : IRT item fit and local dependence diagnostics
- [`form_irt_scores()`](https://wep69.github.io/agriFormFlow/reference/form_irt_scores.md)
  : Latent trait scores and conditional uncertainty
- [`form_dif()`](https://wep69.github.io/agriFormFlow/reference/form_dif.md)
  : Differential item functioning with explicit anchors
- [`form_plot_irt()`](https://wep69.github.io/agriFormFlow/reference/form_plot_irt.md)
  : Item characteristic and information curves

## Open response text analysis

- [`form_text()`](https://wep69.github.io/agriFormFlow/reference/form_text.md)
  : Prepare a sparse document-feature matrix from open responses
- [`form_text_summary()`](https://wep69.github.io/agriFormFlow/reference/form_text_summary.md)
  : Summarize term frequencies and document cooccurrences
- [`form_text_ca()`](https://wep69.github.io/agriFormFlow/reference/form_text_ca.md)
  : Explore lexical correspondence between respondent groups
- [`form_text_cluster()`](https://wep69.github.io/agriFormFlow/reference/form_text_cluster.md)
  : Cluster documents using cosine distance and average linkage
- [`form_text_topics()`](https://wep69.github.io/agriFormFlow/reference/form_text_topics.md)
  : Fit exploratory latent topics with LDA or STM
- [`form_plot_text()`](https://wep69.github.io/agriFormFlow/reference/form_plot_text.md)
  : Plot aggregate text analysis results

## Psychometric networks and EGA

- [`form_network()`](https://wep69.github.io/agriFormFlow/reference/form_network.md)
  : Fit a psychometric conditional association network
- [`form_network_boot()`](https://wep69.github.io/agriFormFlow/reference/form_network_boot.md)
  : Bootstrap edge accuracy and case-deletion centrality stability
- [`form_ega()`](https://wep69.github.io/agriFormFlow/reference/form_ega.md)
  : Exploratory graph analysis with explicit correlation estimation
- [`form_ega_boot()`](https://wep69.github.io/agriFormFlow/reference/form_ega_boot.md)
  : Assess EGA dimensional stability with respondent bootstrap
- [`form_ega_compare()`](https://wep69.github.io/agriFormFlow/reference/form_ega_compare.md)
  : Compare EGA and EFA item allocations descriptively
- [`form_plot_network()`](https://wep69.github.io/agriFormFlow/reference/form_plot_network.md)
  : Plot psychometric networks and their diagnostics

## Categorical regression

- [`form_regression()`](https://wep69.github.io/agriFormFlow/reference/form_regression.md)
  : Fit categorical questionnaire regression models
- [`form_predict()`](https://wep69.github.io/agriFormFlow/reference/form_predict.md)
  : Predict categorical response probabilities
- [`form_marginal_effects()`](https://wep69.github.io/agriFormFlow/reference/form_marginal_effects.md)
  : Average discrete probability contrasts between explicit paired
  scenarios
- [`form_regression_validate()`](https://wep69.github.io/agriFormFlow/reference/form_regression_validate.md)
  : Evaluate probabilities on explicitly supplied assessment data
- [`form_plot_regression()`](https://wep69.github.io/agriFormFlow/reference/form_plot_regression.md)
  : Plot regression calibration or scenario contrasts

## Discrete choice and preferences

- [`form_choice_design()`](https://wep69.github.io/agriFormFlow/reference/form_choice_design.md)
  : Audit a discrete choice design
- [`form_choice()`](https://wep69.github.io/agriFormFlow/reference/form_choice.md)
  : Fit choice models
- [`form_choice_predict()`](https://wep69.github.io/agriFormFlow/reference/form_choice_predict.md)
  : Conditional scenario probabilities
- [`form_choice_value()`](https://wep69.github.io/agriFormFlow/reference/form_choice_value.md)
  : Willingness to pay and utility range importance
- [`form_bws()`](https://wep69.github.io/agriFormFlow/reference/form_bws.md)
  : Object-case best-worst scaling
- [`form_rank_preference()`](https://wep69.github.io/agriFormFlow/reference/form_rank_preference.md)
  : Bradley-Terry and Plackett-Luce preferences
- [`form_plot_preference()`](https://wep69.github.io/agriFormFlow/reference/form_plot_preference.md)
  : Preference plots

## Longitudinal questionnaires

- [`form_longitudinal_audit()`](https://wep69.github.io/agriFormFlow/reference/form_longitudinal_audit.md)
  : Audit repeated questionnaire visits
- [`form_transitions()`](https://wep69.github.io/agriFormFlow/reference/form_transitions.md)
  : Observed adjacent-wave transitions
- [`form_markov()`](https://wep69.github.io/agriFormFlow/reference/form_markov.md)
  : Homogeneous first-order Markov scenario
- [`form_longitudinal_fit()`](https://wep69.github.io/agriFormFlow/reference/form_longitudinal_fit.md)
  : Longitudinal marginal and mixed regression
- [`form_latent_transition()`](https://wep69.github.io/agriFormFlow/reference/form_latent_transition.md)
  : Basic categorical latent Markov model
- [`form_longitudinal_invariance()`](https://wep69.github.io/agriFormFlow/reference/form_longitudinal_invariance.md)
  : Stagewise ordinal longitudinal invariance
- [`form_plot_longitudinal()`](https://wep69.github.io/agriFormFlow/reference/form_plot_longitudinal.md)
  : Plot longitudinal summaries

## Prediction and machine learning

- [`form_ml_fit()`](https://wep69.github.io/agriFormFlow/reference/form_ml_fit.md)
  : Fit binary prediction models
- [`form_ml_predict()`](https://wep69.github.io/agriFormFlow/reference/form_ml_predict.md)
  : Predict event probabilities
- [`form_ml_validate()`](https://wep69.github.io/agriFormFlow/reference/form_ml_validate.md)
  : Assess binary predictions
- [`form_ml_folds()`](https://wep69.github.io/agriFormFlow/reference/form_ml_folds.md)
  : Construct assessment folds
- [`form_ml_cv()`](https://wep69.github.io/agriFormFlow/reference/form_ml_cv.md)
  : Compare fixed or nested prediction procedures
- [`form_ml_importance()`](https://wep69.github.io/agriFormFlow/reference/form_ml_importance.md)
  : Held-out permutation importance
- [`form_ml_shap()`](https://wep69.github.io/agriFormFlow/reference/form_ml_shap.md)
  : Summarize tree SHAP contributions
- [`form_plot_ml()`](https://wep69.github.io/agriFormFlow/reference/form_plot_ml.md)
  : Visualize predictive assessment

## Reporting and visualization

- [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
  : Interpret an agriFormFlow result using deterministic rules
- [`report_text()`](https://wep69.github.io/agriFormFlow/reference/report_text.md)
  : Produce publication-oriented text from a result
- [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
  : Generate an automated reproducible form-analysis report
- [`form_table()`](https://wep69.github.io/agriFormFlow/reference/form_table.md)
  : Prepare scientific publication tables from existing results
- [`form_export_table()`](https://wep69.github.io/agriFormFlow/reference/form_export_table.md)
  : Export standardized scientific tables
- [`form_summary()`](https://wep69.github.io/agriFormFlow/reference/form_summary.md)
  : Summarize form variables
- [`run_form_app()`](https://wep69.github.io/agriFormFlow/reference/run_form_app.md)
  : Launch the interactive agriFormFlow application
- [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md)
  : Autoplot agriFormFlow result objects
- [`form_plot_ca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_ca.md)
  : Publication graphics for correspondence analysis
- [`form_plot_mca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_mca.md)
  : Publication graphics for multiple correspondence analysis
- [`form_export_figure()`](https://wep69.github.io/agriFormFlow/reference/form_export_figure.md)
  : Export a publication figure
- [`form_plot_interactive()`](https://wep69.github.io/agriFormFlow/reference/form_plot_interactive.md)
  : Interactive CA and MCA graphics with a static alternative
- [`form_export_html()`](https://wep69.github.io/agriFormFlow/reference/form_export_html.md)
  : Save an interactive plot as a self-contained HTML file

## Documented S3 methods

- [`print(`*`<agri_form_analysis>`*`)`](https://wep69.github.io/agriFormFlow/reference/print.agri_form_analysis.md)
  : Print integrated form analysis

## Datasets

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
