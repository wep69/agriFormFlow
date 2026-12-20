# Changelog

## agriFormFlow 0.3.0

Consolidation of the 0.2.0.9038–0.2.0.9040 development line for GitHub
release. No API breakage: 145 exports and 122 S3 methods, 152 Rd pages,
15 vignettes.

- Blocking fixes with root causes: latent-class models without
  covariates no longer abort on the poLCA `coeff = NA` sentinel;
  longitudinal GEE recodes binary factor responses and accepts the
  data.frame coefficients geepack returns; composite reliability adapted
  to the semTools 0.5.10 return format; ordinal CFA exposes named
  coefficients via `parameterTable()`; MCA dimension description
  restored; vignette chunks guard optional Suggests; non-ASCII source
  converted to `\uXXXX` escapes.
- All 77 Suggests installed and every optional adapter route executed;
  test suite FAIL 0 (PASS 1438, SKIP 3 in the full environment).
- Executed examples on all 152 Rd pages; vignette `eval=FALSE` audited
  (38 chunks converted, 51 declared); dynamic `inst/CITATION`.
- Confirmatory simulation with known truth (LCA, MCA, ordinal CFA, GEE,
  reliability, IRT, CA): good recovery and nominal GEE/CFA coverage;
  declared percentile-bootstrap undercoverage for MCA/CA eigenvalues and
  alpha/omega (0.89–0.92).
- Windows validation remains MANUAL.

## agriFormFlow 0.2.0.9040

Phase 3: documentation conformity. Every Rd page now has executed
examples (72 pages completed, three labelled examples where the function
warrants it; the 10 former `\dontrun` examples and the two
[`interactive()`](https://rdrr.io/r/base/interactive.html) cabootcrs
examples now run behind `requireNamespace` guards). Vignette
`eval=FALSE` chunks audited in `validation/EVAL_FALSE_AUDIT.md`: 38 of
89 converted to build-time execution with Suggests guards, the remaining
51 declared by reason (credentials/network, file-writing reports,
placeholders, recursive build commands, or measured build time). Dynamic
`inst/CITATION` reading the version from `meta$Version`; Rd line widths
wrapped to at most 90 characters (NOTE eliminated). Triple check
recorded in `validation/FASE3_TRIPLE_CHECK.md`.

- `mca_stability(backend = "GDAtools")` accepts the `X1`/`X2` coordinate
  columns returned by GDAtools 2.3.1 (previously it expected `x`/`y` and
  aborted); draws are normalized to `x`/`y`.
- Documented dataset sizes corrected (`farmer_adoption` 240 rows,
  `soil_practices` 220, `mixed_farm_survey` 200, `weighted_extension`
  360, `missing_questionnaire` 180).
- Vignette chunks that used the non-existent `tab$observed` field now
  use `tab$table`; the cabootcrs and GDAtools dimension description
  chunks use inputs their backends accept.

Phase 2: optional engines, platforms and confirmatory simulation. All 77
Suggests installed and every adapter route for the 19 previously missing
engines executed (`tools/exercise_optional_engines.R`); Windows
validation guide updated (`validation/WINDOWS_VALIDATION.md`, still
MANUAL); confirmatory simulation with known truth for LCA, MCA, ordinal
CFA, GEE, reliability, IRT and CA
(`tools/simulate_confirmatory_fase2.R`,
`validation/FASE2_SIMULATION.md`).

- [`form_itemfit()`](https://wep69.github.io/agriFormFlow/reference/form_itemfit.md)
  Q3 local dependence and
  [`form_cfa()`](https://wep69.github.io/agriFormFlow/reference/form_cfa.md)
  residual covariances are no longer silently `NULL` when mirt/lavaan
  are not attached: the adapters call `mirt::residuals()` /
  `lavaan::residuals()` instead of the
  [`stats::residuals()`](https://rdrr.io/r/stats/residuals.html)
  generic, which cannot dispatch to those S4 methods unattached.
- [`form_text()`](https://wep69.github.io/agriFormFlow/reference/form_text.md)
  row positions are plain unnamed integers (quanteda docnames no longer
  leak into `rows`), and
  [`form_rank_preference()`](https://wep69.github.io/agriFormFlow/reference/form_rank_preference.md)
  worths are plain numerics (PlackettLuce `const`/`log`/`ref` attributes
  stripped).
- [`form_regression_validate()`](https://wep69.github.io/agriFormFlow/reference/form_regression_validate.md)
  no longer warns about recycling when the external assessment data have
  a different number of rows than the training data.

## agriFormFlow 0.2.0.9039

Phase 1: blocking corrections identified in the 0.2.0.9038 audit (goal:
`R CMD check` without ERROR/WARNING).

- Latent class analysis without a concomitant model (`q = 0`, including
  the one-class case) no longer aborts: the poLCA `coeff = NA` sentinel
  is recognised instead of being treated as a non-finite estimable
  coefficient. With covariates, the coefficient matrix is checked for
  finiteness and dimensions.
- Longitudinal GEE: binary factor responses are recoded 0/1 before
  [`geepack::geeglm()`](https://rdrr.io/pkg/geepack/man/geeglm.html)
  (which never recodes factors, unlike `glm`), and the data-frame
  coefficient table returned by geepack is accepted.
  `.aff_long_id`/`.aff_long_wave` declared via
  [`utils::globalVariables()`](https://rdrr.io/r/utils/globalVariables.html).
- Composite reliability accepts both semTools output formats (list of
  per-construct scalars since semTools 0.5.10, and the former named
  vector).
- [`form_cfa()`](https://wep69.github.io/agriFormFlow/reference/form_cfa.md)
  now exposes a named `coefficients` vector (free parameters via
  [`lavaan::parameterTable()`](https://rdrr.io/pkg/lavaan/man/parTable.html));
  fit-measure extraction no longer leaks lavaan robust-index warnings.
- [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
  restores the “MCA dimension description” section (eta-squared and
  v-test tables) for MCA fits.
- Vignette chunks that require optional Suggests evaluate only when
  those packages are available (`requireNamespace` guards), so
  `R CMD build` no longer fails without DescTools/ca/vcdExtra.
- Non-ASCII characters in R source converted to `\uXXXX` escapes
  (behaviour unchanged); `panel` declared via
  [`utils::globalVariables()`](https://rdrr.io/r/utils/globalVariables.html).

## agriFormFlow 0.2.0.9038 (11C candidate)

- Consolidated documentation, expanded dependency and engine
  inventories, and isolated local validation runner.
- Added `pkgload` to Suggests for development testing; no new required
  dependencies or statistical changes.
- Aligned pkgdown reference sections with the bilingual guide and
  excluded generated site and release material from package builds.
- R execution, CRAN checks and final scientific approval remain pending.

## agriFormFlow 0.2.0.9037 (11B)

- Add bilingual current quick-reference guides covering all 145 exports
  in 19 methodological families, with vector PDF/SVG, offline HTML,
  high-resolution PNG, a searchable API index, reproducible generation
  and static validation. Preserve historical reference PDFs and all R
  code, vignettes, tests and dependencies. R examples remain pending
  local execution.

## agriFormFlow 0.2.0.9036 (11A)

- Audit all 15 source vignettes, complete the public API code-example
  coverage, repair section numbering, add help-page examples and
  cross-references with synchronized roxygen comments, consolidate
  recent bibliographic records, and provide a documentation inventory
  and local validation protocol. No executable R algorithm or dependency
  changes. R execution remains pending.

## agriFormFlow 0.2.0.9035

- Adds advanced synthetic agronomic workflows (10B), fixed fixtures and
  local validation scripts. Existing statistical code and dependencies
  are unchanged.

## agriFormFlow 0.2.0.9034 (10A)

- Add four fixed synthetic agronomic fixtures, bilingual dictionaries, a
  reproducible local case-study runner, independent numerical reference
  calculations and six regression tests. Extend the integrated agronomic
  vignette without changing the public API or statistical engines. R
  execution remains pending.

## agriFormFlow 0.2.0.9033

- Add an integrated prospective ADEMP validation suite for CA/MCA,
  sparse categories, ordinal factor recovery, latent classes, binary
  regression and high-dimensional prediction. Include smoke/full modes,
  dependency and failure logs, and deterministic cross-engine tests. No
  estimator or public API changes. R execution remains pending.

## agriFormFlow 0.2.0.9032

- Add binary prediction with logistic, bias-reduced logistic, penalized
  logistic, conditional inference trees, probability forests and
  gradient boosting. Training-only encoding, fixed/grouped/nested CV,
  assessment log loss, ROC AUC, average precision, Brier and
  calibration, held-out permutation importance and native XGBoost SHAP.
  No automatic imputation, survey weights, or overall winner
  certification. Runtime validation pending.

## agriFormFlow 0.2.0.9031

- Add explicit-wave panel audit, observed adjacent transitions,
  homogeneous Markov scenarios, GEE and random-intercept regressions,
  optional balanced categorical latent Markov models, stagewise ordinal
  longitudinal invariance, and bilingual tables and plots. No automatic
  dropout diagnosis, no bridging missing waves, no complex survey
  inference. Runtime validation pending.

## agriFormFlow 0.2.0.9030

- Add long-format choice design audit, conditional logit with
  respondent-cluster variance, optional gmnl mixed and latent class
  routes, conditional scenario probabilities and WTP, object-case
  MaxDiff, independent Bradley-Terry/Plackett-Luce rankings and
  bilingual outputs. No automatic selection or convergence
  certification. Runtime validation pending.

## agriFormFlow 0.2.0.9029

- Add complete-case psychometric GGM, optional Ising and unsigned MGM,
  ordinal correlations, network and EGA resampling with failure logs,
  item co-membership and exact community recovery, descriptive
  comparison with EFA and bilingual output. No causal interpretation or
  formal CS coefficient. Runtime validation pending.

## agriFormFlow 0.2.0.9028

- Add optional quanteda sparse text processing, term and document
  frequencies, TF-IDF, document cooccurrences, descriptive lexical CA,
  cosine clustering, LDA and STM adapters, bilingual plots and
  publication tables. No automatic topic labels or token-level
  inferential tests. Runtime validation pending.

## agriFormFlow 0.2.0.9027

- Add voluntary-sample post-stratification and calibration point
  estimates, optional nonprobsvy \>= 0.3.0 reference-survey IPW, mass
  imputation and DR inference, overlap/balance, Kish ESS and descriptive
  weight-cap sensitivity. No automatic trimming or probability-sample SE
  for calibration. Runtime validation pending.

## agriFormFlow 0.2.0.9026

- Add Kish effective sample size, descriptive method-specific sample
  screening, explicit conditional Fisher tests and prospective
  paired-method simulation with failure logs, Monte Carlo uncertainty
  and bilingual figures/tables. No universal minimum N or automatic
  approval. Runtime validation pending.

## agriFormFlow 0.2.0.9025

- Add missingness diagnostics, protected-block multiple imputation with
  optional mice, metadata-preserving completion, Rubin pooling of
  independent categorical ML regression, continuous NARFCS delta
  scenarios and bilingual plots/tables. Runtime validation pending.

## agriFormFlow 0.2.0.9024

- Add explicit binary, multinomial and ordinal regression adapters,
  binary mean bias reduction and optional separation detection, partial
  proportional odds, random intercepts and survey binary/ordinal models.
  No silent fallback. Add probability predictions, descriptive paired
  scenario contrasts, assessment metrics, calibration plots and
  bilingual tables. Runtime validation pending.

## agriFormFlow 0.2.0.9023

- Add optional poLCA nominal latent class and concomitant regression
  models, logged starts, same-sample AIC/BIC/SABIC comparison, posterior
  classification, descriptive pairwise dependence and aligned fixed-k
  bootstrap. Compare explicitly aligned MCA/Ward/k-means partitions with
  ARI. Bilingual plots, tables and reports; individual tables opt-in.
  Runtime validation pending.

## agriFormFlow 0.2.0.9022

- Add optional mirt adapters for Rasch, 1PL, 2PL, 3PL, graded response,
  partial credit and generalized partial credit models; exploratory
  multidimensional 2PL, GRM and GPCM. Explicit ordinal scoring and
  complete-case category checks.
- Add S-X2, centered Q3, C2, conditional EAP/MAP scoring, item and
  instrument information curves, and joint DIF nested likelihood-ratio
  tests with explicit anchors. Bilingual tables and reports; individual
  scores excluded by default. Runtime validation pending.

## agriFormFlow 0.2.0.9021

- Add explicitly scored EFA with MINRES/ULS, orthogonal or oblique
  rotation, SMC-based permutation parallel analysis and logged failures.
  Add ordinal simple-structure CFA with DWLS/WLSMV and separate
  fit-index families, AVE and HTMT2 via semTools.
- Add ordinal multigroup invariance using Wu and Estabrook
  identification, sequential constraints and scaled nested comparisons
  when testable. Add bilingual tables, report integration and plots.
  Independent complete cases only; no automatic validity decisions.
  Runtime validation pending.

## agriFormFlow 0.2.0.9020

- Add explicit scoring and complete-case reliability diagnostics, raw
  and standardized alpha, latent ordinal alpha, one-factor standardized
  omega, item-total diagnostics, category sparsity and optional
  correlation smoothing with audit trail. Independent respondent
  percentile bootstrap with success thresholds and warning logs.
- Add composite reliability for supplied single-group, single-level CFA
  models via optional lavaan and semTools. Add bilingual tables,
  interpretation and plots. Preserve legacy form_scale. Runtime
  validation pending.

## agriFormFlow 0.2.0.9019

- Add descriptive response-quality and response-style diagnostics for
  explicitly ordered common-anchor blocks, missing-aware longstrings,
  within-person variability, extreme and raw agreement rates,
  floor/ceiling rates, optional duration and exact duplicate signals.
- Add explicit consistency rules with unavailable evaluations and
  reviewed-subset sensitivity callbacks. No automatic exclusion, default
  classification thresholds or survey inference. Aggregate bilingual
  reports and optional individual tables. Runtime validation pending.

## agriFormFlow 0.2.0.9018

- Add
  [`form_indicator()`](https://wep69.github.io/agriFormFlow/reference/form_indicator.md)
  with optional Matrix sparse storage, explicit category map and
  allocation estimates. Compute the full ordinary MCA spectrum using the
  smaller Gram matrix when sparse storage is selected; preserve the
  dense SVD route for small problems. The fitted MCA engines are
  unchanged.
- Add
  [`form_assoc_batch()`](https://wep69.github.io/agriFormFlow/reference/form_assoc_batch.md)
  for independent nominal pairs, explicit all/within/between
  multiplicity families, failure logs, memory and pair budgets, local
  seed and descriptive redundancy flags. No automatic deletion or survey
  inference.
- Validate thematic MFA groups and allow explicitly requested mixed
  blocks through FactoMineR. Reject unhandled missingness and
  unsupported survey designs. Matrix is optional. Runtime validation
  pending.

## agriFormFlow 0.2.0.9017

- Add interactive CA and MCA maps with explicit display-only filters,
  escaped hover text and a static alternative. Add conditional 3D
  category maps for ordinary indicator MCA.
- Add metric bootstrap interval and ranking views for both CA and MCA,
  and native bootstrap region overlays.
- Add self-contained HTML export using optional htmlwidgets and local
  Pandoc, without an external-resource fallback. Expand the Shiny app
  with axis selection, explicit bootstrap execution, stale-result checks
  and figure/table downloads. Runtime and browser validation pending.

## agriFormFlow 0.2.0.9016

- Add
  [`form_plot_mca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_mca.md)
  with method-specific scree spectra, category and respondent maps,
  eta-squared maps, diagnostic rankings and heatmaps, conditional
  bootstrap regions and intervals, ranking frequencies, curvature and
  variant comparison.
- Add equal-scale paired-axis panels and a descriptive 3D eligibility
  flag, not a 3D renderer. Respondent identifiers are hidden by default;
  group covariance ellipses are descriptive. Preserve undefined metrics
  and reject incompatible contracts.
- Route current MCA, native MCA stability and MCA metric bootstrap
  through the new interface. No additional dependencies; executable and
  visual validation pending.

## agriFormFlow 0.2.0.9015

- Add
  [`form_plot_ca()`](https://wep69.github.io/agriFormFlow/reference/form_plot_ca.md)
  for CA maps with explicit scaling, scree, contribution and cos2
  rankings, heatmaps and native bootstrap dispersion ellipses. Preserve
  data and alternate text on editable ggplot objects.
- Add
  [`form_export_figure()`](https://wep69.github.io/agriFormFlow/reference/form_export_figure.md)
  for vector and high-resolution raster exports. Optional svglite and
  vdiffr; runtime and visual baselines pending.
- Route CA autoplot calls to the publication interface; preserve other
  object dispatch.

## agriFormFlow 0.2.0.9014

- Add
  [`form_table()`](https://wep69.github.io/agriFormFlow/reference/form_table.md)
  and
  [`form_export_table()`](https://wep69.github.io/agriFormFlow/reference/form_export_table.md)
  for standardized raw and display tables, selected columns, bilingual
  captions and methodological notes, with HTML, LaTeX, editable Word and
  numeric Excel export.
- Retain source metadata and explicit diagnostic filters;
  respondent-level tables require opt-in. Small finite values use
  scientific notation rather than being displayed as zero. Optional
  officer and openxlsx engines; no new mandatory dependencies.
- Accept publication tables as report extras. Runtime and rendering
  validation pending.

## agriFormFlow 0.2.0.9013

- Add
  [`form_boot_metrics()`](https://wep69.github.io/agriFormFlow/reference/form_boot_metrics.md)
  for total-refit uncertainty of contributions, cos2, eta2, descriptive
  signed v-tests and inertia, with per-metric validity and ranking
  frequencies.
- Keep ordered eigenaxis metrics separate from rotated maps; report
  ambiguous axes and conditional percentile intervals. Include a fixed
  reference rare-category ranking filter.
- Add deterministic replicate streams and optional PSOCK execution, plus
  explicit unweighted strata/PSU resampling for MCA. Attached survey
  designs and weighted tables remain blocked. Runtime validation
  pending.

## agriFormFlow 0.2.0.9012

- Extend MCA resampling with total and indicator fixed-axis partial
  bootstrap, multiple axes, sign and weighted Procrustes alignment,
  failure logs and conditional summaries.
- Preserve active, passive and supplementary roles, method and design
  provenance. Block weighted and complex-design resampling and older
  fits lacking provenance.
- Correct permutation dimension handling, preserve fitted method and
  roles, report Holm-adjusted axis p-values and withhold inference if a
  draw fails.
- Make cabootcrs Burt geometry explicit and reject its experimental
  indicator procedure; preserve GDAtools raw two-axis bootstrap output.
  Runtime validation pending.

## agriFormFlow 0.2.0.9011

- Correct CA permutation dimension selection and preserve fitted engine.
  Record failures and withhold invalid p-values. Add Holm axis
  adjustment.
- Extend CA bootstrap to total and fixed-axis partial resampling, four
  sampling schemes, shared sign or Procrustes alignment, retained
  multidimensional draws, reproducible seed, failure logs and
  conditional percentile summaries.
- Pass explicit confidence level and sampling settings to cabootcrs;
  reject incompatible contracts. Preserve survey-weight provenance.
  Runtime validation remains pending.

## agriFormFlow 0.2.0.9010

- Add English and Brazilian Portuguese deterministic interpretations of
  fitted CA/MCA and stored contribution, inertia, curvature and CATPCA
  diagnostics. Keep engine-specific definitions, rare-point cautions,
  descriptive v-tests and tentative axis contrasts separate from
  inferential claims.
- Add optional `language`, `interpretation`, `top_n` and
  `adjusted_inertia` report controls. Retain technical identifiers and
  numerical tables. Do not include respondent identifiers in automatic
  contribution rankings.
- Preserve all existing public exports and English defaults. Runtime
  validation and rendering are pending.

## agriFormFlow 0.2.0.9009

- Add
  [`mca_inertia()`](https://wep69.github.io/agriFormFlow/reference/mca_inertia.md)
  for the full ordinary indicator spectrum, raw and Burt inertia,
  Benzecri and Greenacre corrections and descriptive retention criteria,
  independent of fitted dimension count.
- Add
  [`form_arch()`](https://wep69.github.io/agriFormFlow/reference/form_arch.md)
  for descriptive weighted curvature and
  [`form_catpca()`](https://wep69.github.io/agriFormFlow/reference/form_catpca.md)
  as an optional Gifi adapter with explicit scales and no fallback.
  Preserve ordered MCA and label its backend-specific inertia.
- R runtime, engine equivalence and vignette rendering remain pending.

## agriFormFlow 0.2.0.9008

- Extend MCA diagnostics with category, variable and individual tables,
  weighted eta2, descriptive v-tests, rare-category and
  selected-distance flags, rankings and method-specific metadata.
- Recover active category axis shares from stored coordinates and
  masses; compute full indicator/specific cloud cos2, rather than
  normalizing by retained axes. Keep JCA contributions unavailable and
  distinguish projected score-cloud shares for Burt/adjusted.
- Native dimension descriptions use the same metrics. Retain the legacy
  p_value column as NA; no confirmatory significance is claimed for
  data-selected axes. Unequal weights suppress v-tests. R validation
  remains pending.

## agriFormFlow 0.2.0.9007

- Extend CA diagnostics with full point inertia, selected-axis inertia
  shares, retained/selected cos2 and axis-side diagnostics, preserving
  existing fields.
- Add descriptive top-N rankings and filters without changing underlying
  quantities. Supplementary points are excluded from active rankings.
- Expose Pearson cell components and separate reference and subset
  shares; preserve fractional geometry without claiming count inference.
- Add regression tests against mathematical identities, ca and
  FactoMineR. R runtime validation remains pending.

## agriFormFlow 0.2.0.9006

- Preserve cumulative semantic missingness and allow explicit logical
  structural masks for existing NA cells. The legacy missing strategy
  now retains a generic protection flag instead of discarding
  eligibility information.
- Preserve classes, dictionary extensions and passive metadata; reject
  recodes that alter protected cells.
- Reject MCA imputation blocks containing protected cells, passive
  categories or attached designs before backend dispatch. Update only
  eligible NA cells, record provenance and preserve observed values.
- Audit protected cells separately from unlabelled NA. Multiple-response
  summaries preserve unknown checkbox values and report observed and
  pairwise denominators; MRCV masks protected cells and requires
  explicit binary coding. Materialized survey designs must be rebuilt
  after recoding. Runtime validation remains pending.

## agriFormFlow 0.2.0.9005

- Validate MCA variables, levels, missing values, dimensions and weights
  before dispatch. Never discard explicit weights or passivate an
  unknown category.
- Store category roles, numerical indicator rank, retained axes and
  weighting metadata. Preserve method-specific spectra and backend
  objects.
- Keep JCA global fit separate from ordinary per-axis percentages and
  standardized diagnostics. Unavailable diagnostics are NA.
- Reject unvalidated passive subsets in ca, mixed passive/supplementary
  solutions, unsupported supplementary variants and resampling that
  would silently change geometry. Specific MCA remains the explicit
  supported passive-category engine.
- Strengthen ordered and between-class adapter input contracts. Add
  reference-engine regression tests; R execution remains pending.

## agriFormFlow 0.2.0.9004

- Validate CA input, zero margins, numerical rank and retained axes;
  normalize fractional profiles correctly.
- Separate reference-table inertia from subset inertia; project
  supplementary points without active contributions. Native subset CA
  and combined subset/supplementary requests fail explicitly rather than
  silently changing the method.
- Report undefined zero-distance cos2 as NA and retain the full
  eigenvalue spectrum. Diagnostics default to available coordinates.
- Guard count-table resampling against fractional and nonordinary
  geometries; use retained dimensions in coordinate bootstrap. Advanced
  resampling validation remains pending.
- Add geometric invariants and optional reference-engine regression
  tests. R runtime validation remains pending.

## agriFormFlow 0.2.0.9003

- Consolidate the state-of-the-art review and comparative engine
  evidence.
- Add a prioritized implementation matrix with explicit acceptance
  gates, including small samples and nonprobability surveys.
- No statistical estimators, public API or dependencies changed. Runtime
  validation remains pending.

## agriFormFlow 0.2.0.9002

- Inventory public API contracts and optional engine symbols; add local
  export audit and numerical regression plan.
- Declare the standard tools package used in source. Statistical
  estimators and API unchanged.
- Runtime compatibility and numerical validation pending.

## agriFormFlow 0.2.0.9001

- Initial static source audit and validation-script hardening.
- Remove generated DESCRIPTION fields from development source.
- No statistical estimators or exported interfaces changed. Runtime
  validation pending.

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
