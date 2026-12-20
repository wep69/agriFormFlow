# agriFormFlow

**Guided, auditable analysis of form, questionnaire, categorical, and
complex-survey data for agricultural sciences**

`agriFormFlow` 0.3.0 is an R package for reproducible analysis of
questionnaires, farm surveys, extension studies, technology-adoption
surveys, and structured field assessments. Its central design principle
is to preserve questionnaire semantics and sampling design while
orchestrating mature R backends through a consistent,
interpretation-oriented API.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("wep69/agriFormFlow")
```

Imports are base R only; the 77 optional backends live in Suggests and
are never installed or activated silently. Use
[`form_capabilities()`](https://wep69.github.io/agriFormFlow/reference/form_capabilities.md)
to see which are available locally.

## What 0.3.0 adds

Version 0.3.0 consolidates the 0.2.0.9038–0.2.0.9040 development line:
blocking defects fixed with root causes (latent-class sentinel handling,
longitudinal GEE, semTools/lavaan API drift), all 77 optional Suggests
engines installed and exercised, executed examples on all 152 Rd pages,
vignette `eval=FALSE` audited and declared, dynamic CITATION, and a
confirmatory simulation with known truth (declared percentile-bootstrap
undercoverage for MCA/CA eigenvalues and alpha/omega, 0.89–0.92).
Version 0.2.0 expanded the original workflow in three directions:

1.  **Advanced categorical association**; stratified CMH/Breslow-Day
    analysis, paired/repeated categorical tests, ordinal association
    coefficients, and multiple-response inference that preserves
    within-respondent dependence.
2.  **Advanced survey and multivariate workflows**; survey calibration,
    weight diagnostics, domain analysis, replicate-weight designs,
    ordered MCA, between-class MCA, MCA dimension description, explicit
    sparse-category handling, and questionnaire schema comparison.
3.  **Integrated interpretation and reporting**; ordinal/directional
    effects in
    [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md),
    bootstrap-region parameters for CA/MCA, matrix-style Likert blocks,
    KoboToolbox and LimeSurvey connectors, deterministic interpretation
    for the new result classes, advanced report sections, and expanded
    Shiny workflows.

## Current quick-reference guides

- [English PDF
  guide](https://wep69.github.io/agriFormFlow/cheatsheets/current/agriFormFlow_guide_en.pdf)
  and [offline
  HTML](https://wep69.github.io/agriFormFlow/cheatsheets/current/agriFormFlow_guide_en.md).
- [Guia em português brasileiro
  (PDF)](https://wep69.github.io/agriFormFlow/cheatsheets/current/agriFormFlow_guia_pt-BR.pdf)
  e [HTML
  offline](https://wep69.github.io/agriFormFlow/cheatsheets/current/agriFormFlow_guia_pt-BR.md).
- [Bilingual API
  index](https://wep69.github.io/agriFormFlow/cheatsheets/current/api_index_11B.csv)
  and [guide
  inventory](https://wep69.github.io/agriFormFlow/cheatsheets/README.md).

These guides cover all 145 exports; the bilingual API index was
re-verified against the current `NAMESPACE` in Phase 3 (145/145, no
missing or extra functions). The two older 0.2.0 PDFs are retained for
historical reference only.

## Local candidate validation

See the phase records in `validation/` (`FASE2_ENGINES.md`,
`FASE2_SIMULATION.md`, `EVAL_FALSE_AUDIT.md`, `FASE3_TRIPLE_CHECK.md`).
Windows validation remains MANUAL (`validation/WINDOWS_VALIDATION.md`).

## Declared limitations

- Windows 11 validation is manual and outstanding; live connector
  fetches (Google Sheets/Qualtrics/REDCap/ODK/Kobo/LimeSurvey) require
  the user’s own credentials and were exercised only up to dispatch.
- Percentile-bootstrap intervals undercover for MCA/CA eigenvalues and
  alpha/omega in the confirmatory simulation (0.89–0.92 against nominal
  0.95); treat them as stability regions, not calibrated intervals.
- 51 vignette chunks remain `eval=FALSE` by declared reason
  (credentials/network, file-writing reports, placeholders, recursive
  build, or measured build time).
- Bundled datasets are synthetic teaching data, not empirical evidence.

## Worked examples

Six self-contained examples, executed against the bundled synthetic
teaching data (Examples 1–3 and 5) or against seeded simulations with
known truth (Examples 4 and 6). Numbers below are the executed output;
the generation script is kept with the project records. Bundled data are
synthetic: they teach the workflow, they are not empirical evidence.

### Example 1 – Audit and categorical association

``` r

library(agriFormFlow)
data(farmer_adoption)          # 240 farms, 8 variables
form_audit(farmer_adoption)    # 0 missing, 0 duplicate rows
assoc_test(farmer_adoption, "extension", "adoption")
assoc_test(farmer_adoption, "soil_test", "adoption")
assoc_effect(table(farmer_adoption$soil_test, farmer_adoption$adoption))
```

| association          | chi2  | df  | p_value | cramers_v | v_lower | v_upper |
|----------------------|-------|-----|---------|-----------|---------|---------|
| extension x adoption | 1.456 | 3   | 0.692   | 0.000     | 0.000   | 0.195   |
| soil_test x adoption | 7.992 | 1   | 0.005   | 0.171     | 0.000   | 0.302   |

![Adoption by extension source](reference/figures/ex1-association.svg)

Adoption by extension source

Adoption rates are similar across extension sources (47–58%), and the
bias-corrected Cramer’s V is 0.000: in this teaching data the extension
channel carries no detectable association with adoption. Soil testing
does (V = 0.171, p = 0.005), a small-to-moderate association. The audit
runs first by design: semantic missingness and rare categories are
declared before any test, never silently dropped. *Unofficial
frequentist equivalence:*
[`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md)
delegates to the classical Pearson chi-square
([`stats::chisq.test`](https://rdrr.io/r/stats/chisq.test.html)) when
expected counts allow; the added value is the declared reason, the
effect size with bootstrap interval, and the audit trail – not a
different p-value.

### Example 2 – Multiple correspondence analysis

``` r

mca <- mca_fit(farmer_adoption,
               active = c("region", "farm_size", "extension", "adoption",
                          "soil_test", "irrigation"),
               method = "adjusted")
mca_dimdesc(mca)
```

Adjusted inertia: Dim 1 = 47.7%, Dim 2 = 19.1%.

| dimension | variable   | contribution | eta2  |
|-----------|------------|--------------|-------|
| 1         | soil_test  | 0.298        | 0.465 |
| 1         | extension  | 0.274        | 0.427 |
| 1         | farm_size  | 0.211        | 0.329 |
| 1         | adoption   | 0.136        | 0.212 |
| 1         | irrigation | 0.064        | 0.099 |
| 1         | region     | 0.017        | 0.026 |
| 2         | extension  | 0.387        | 0.524 |
| 2         | irrigation | 0.236        | 0.320 |
| 2         | region     | 0.192        | 0.261 |
| 2         | farm_size  | 0.149        | 0.202 |
| 2         | soil_test  | 0.034        | 0.046 |
| 2         | adoption   | 0.001        | 0.002 |

![MCA category map](reference/figures/ex2-mca.svg)

MCA category map

Dimension 1 is a technology-and-support gradient (soil test, extension,
farm size); dimension 2 separates extension channel and irrigation type,
with adoption almost absent from it (eta2 = 0.002). MCA is descriptive
geometry, not a causal model: proximity of categories is association in
the indicator space. Declared limitation: percentile bootstrap regions
for MCA eigenvalues undercover in the package’s confirmatory simulation
(0.89–0.92 against nominal 0.95), so
[`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md)
regions are stability regions, not calibrated intervals.

### Example 3 – Farmer typology on the MCA space

``` r

ty <- form_typology(mca, dims = 1:2, k = 3, method = "ward", seed = 701)
ty$profiles
```

| cluster | n   | adoption_yes | soil_test_yes | extension_none | farm_small |
|---------|-----|--------------|---------------|----------------|------------|
| 1       | 57  | 0.351        | 0.193         | 0.702          | 0.649      |
| 2       | 106 | 0.698        | 0.858         | 0.075          | 0.264      |
| 3       | 77  | 0.468        | 0.857         | 0.013          | 0.831      |

![Typology profiles](reference/figures/ex3-typology.svg)

Typology profiles

Mean silhouette is highest at k = 3 (0.391, against 0.313 at k = 2 and
0.360 at k = 4), but the package reports the whole candidate range
instead of auto-selecting. Cluster 2 (larger farms, soil testing,
adoption 70%) and cluster 1 (small farms, no extension, adoption 35%)
bracket cluster 3 (small farms that soil-test but adopt less). A
typology is an exploratory partition under declared choices; it does not
prove the population contains three true classes.

### Example 4 – Likert reliability and ordinal CFA (simulated, known loadings)

``` r

set.seed(42); n <- 300; f <- rnorm(n)
true_load <- c(.80, .75, .70, .65, .60)
mk <- function(l) ordered(cut(l * f + rnorm(n, 0, sqrt(1 - l^2)),
                              c(-Inf, -1.2, -.4, .4, 1.2, Inf), labels = 1:5))
lik <- as.data.frame(lapply(true_load, mk)); names(lik) <- paste0("q", 1:5)
form_reliability(lik, names(lik), correlation = "polychoric",
                 omega = TRUE, B = 199, seed = 42)
form_cfa(lik, list(attitude = names(lik)))   # WLSMV via lavaan
```

| coefficient               | estimate | lower | upper |
|---------------------------|----------|-------|-------|
| alpha_raw                 | 0.787    | 0.743 | 0.824 |
| alpha_standardized        | 0.788    | 0.745 | 0.824 |
| alpha_latent              | 0.811    | 0.771 | 0.845 |
| omega_latent_standardized | 0.815    | 0.777 | 0.848 |

![CFA loadings vs truth](reference/figures/ex4-loadings.svg)

CFA loadings vs truth

Ordinal CFA (scaled chi-square p = 0.585, CFI = 1.000, RMSEA = 0.000,
SRMR = 0.018) recovers loadings 0.77/0.73/0.71/0.67/0.52 against the
generating 0.80/0.75/0.70/0.65/0.60. Latent alpha and omega exceed raw
alpha because polychoric correlations do not attenuate ordinal items the
way Pearson correlations do. Declared limitation: percentile bootstrap
intervals for alpha/omega undercover in the confirmatory simulation
(about 0.92 against nominal 0.95).

### Example 5 – Form regression for adoption

``` r

reg <- form_regression(farmer_adoption,
                       adoption ~ extension + soil_test + farm_size,
                       family = "binary")
```

| term             | odds_ratio | lower | upper | p_value |
|------------------|------------|-------|-------|---------|
| (Intercept)      | 0.736      | 0.359 | 1.509 | 0.403   |
| extensionnone    | 1.038      | 0.452 | 2.383 | 0.931   |
| extensionprivate | 1.077      | 0.483 | 2.400 | 0.856   |
| extensionpublic  | 1.142      | 0.563 | 2.317 | 0.713   |
| soil_testyes     | 2.099      | 1.147 | 3.842 | 0.016   |
| farm_size.L      | 1.525      | 0.880 | 2.643 | 0.133   |
| farm_size.Q      | 1.010      | 0.612 | 1.666 | 0.970   |

![Odds ratios](reference/figures/ex5-regression.svg)

Odds ratios

Adjusting for the other variables, soil testing doubles the odds of
adoption (OR = 2.10, 95% CI 1.15–3.84), while extension source remains
undetectable – consistent with Example 1, now conditional. AIC = 334.3.
*Unofficial frequentist equivalence:* with `engine = "ML"` this is the
classical binomial `glm`; the package layer adds declared missing-data
handling, separation checks, and auditable coefficient tables. Odds
ratios are not risk ratios and not causal effects.

### Example 6 – Longitudinal GEE (simulated panel, known effect)

``` r

set.seed(7); np <- 120
panel <- data.frame(id = rep(1:np, each = 3), wave = rep(0:2, np),
                    treat = factor(rep(rbinom(np, 1, .5), each = 3),
                                   labels = c("control", "extension")))
eta <- -.8 + .5 * panel$wave + .45 * (panel$treat == "extension") * panel$wave +
  rep(rnorm(np, 0, .7), each = 3)
panel$adopt <- factor(ifelse(runif(nrow(panel)) < plogis(eta), "yes", "no"),
                      levels = c("no", "yes"))
form_longitudinal_fit(panel, "id", "wave", 0:2, adopt ~ wave * treat,
                      family = "binary", engine = "gee")
```

| term                | estimate | se    | lower  | upper  | p_value |
|---------------------|----------|-------|--------|--------|---------|
| (Intercept)         | -0.485   | 0.232 | -0.940 | -0.031 | 0.036   |
| wave                | 0.519    | 0.159 | 0.208  | 0.831  | 0.001   |
| treatextension      | -0.368   | 0.357 | -1.067 | 0.331  | 0.302   |
| wave:treatextension | 0.625    | 0.258 | 0.120  | 1.130  | 0.015   |

![Adoption trajectories](reference/figures/ex6-longitudinal.svg)

Adoption trajectories

The generating wave effect (0.50) and wave-by-arm interaction (0.45) are
recovered as 0.52 and 0.63, the latter with a wide interval: 120 farms
over 3 waves pin down the direction, not the exact size. GEE estimates
population-averaged effects with robust standard errors;
`engine = "mixed"` answers the subject-specific question instead, and
the package makes that choice explicit rather than interchangeable. Any
of these results can be rendered into the auditable HTML report with
[`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
and narrated deterministically with
[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md).

## Main workflow

``` r

library(agriFormFlow)
data(farmer_adoption)

plan <- form_plan(farmer_adoption, outcome = "adoption")
plan

analysis <- form_analysis(
  farmer_adoption,
  outcome = "adoption",
  mca_variables = c("region", "farm_size", "extension", "adoption",
                    "soil_test", "irrigation"),
  mca_method = "adjusted"
)
analysis
interpret(analysis)
```

## Advanced categorical association

``` r

# Stratified association
set.seed(1)
d <- data.frame(
  extension = factor(sample(c("yes","no"), 180, TRUE)),
  adoption  = factor(sample(c("yes","no"), 180, TRUE)),
  region    = factor(sample(c("North","South","Central"), 180, TRUE))
)
assoc_stratified(d, "extension", "adoption", "region")

# Paired categorical responses
paired <- matrix(c(42,12,5,41), 2, byrow = TRUE)
assoc_paired(paired)

# Ordered responses
lev <- c("low","medium","high")
od <- data.frame(
  constraint = ordered(sample(lev, 100, TRUE), levels = lev),
  adoption   = ordered(sample(lev, 100, TRUE), levels = lev)
)
assoc_ordinal(od, "constraint", "adoption")
```

For select-all-that-apply questions,
[`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
delegates dependence-aware inference to `MRCV` instead of treating
checkbox selections as independent observations.

## Complex survey designs

``` r

data(weighted_extension)
des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

form_weight_diagnostics(des)

pop <- data.frame(
  region = factor(c("Central","East","West"),
                  levels = levels(weighted_extension$region)),
  Freq = c(12000, 18000, 10000)
)
cal <- form_survey_calibrate(des, pop, method = "poststratify")
east <- form_domain(cal, ~ region == "East")
repdes <- form_replicate_design(des, type = "bootstrap", replicates = 30)
```

The package delegates design-based estimation to `survey`. Diagnostics
never trim or modify weights silently.

## CA and MCA

``` r

ca <- ca_fit(table(farmer_adoption$extension, farmer_adoption$adoption))
ca_diagnostics(ca)
ca_stability(ca, B = 199)

mca <- mca_fit(
  farmer_adoption,
  active = c("region", "farm_size", "extension", "adoption",
             "soil_test", "irrigation"),
  method = "adjusted"
)
mca_dimdesc(mca)
```

Advanced options include
[`subset_ca()`](https://wep69.github.io/agriFormFlow/reference/subset_ca.md),
JCA, specific MCA,
[`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md),
[`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md),
permutation inference, and bootstrap stability regions.
[`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md)
is deliberately conservative: unsupported ordered/nominal configurations
are rejected rather than silently replaced by nominal MCA.

## Data semantics and questionnaire evolution

[`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md)
distinguishes semantic nonresponse;
[`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
flags rare levels and collapses only through an explicit mapping; and
[`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md)
compares questionnaire versions before waves are pooled.

``` r

old <- data.frame(irrigation=factor(c("drip","rainfed")), area_ha=1:2)
new <- data.frame(irrigation=factor(c("drip","sprinkler")),
                  area_ha=as.character(1:2), digital_record=c("yes","no"))
form_schema_diff(old, new)
```

## Likert blocks and scale diagnostics

[`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md)
accepts either a vector of item names or a named list describing
matrix-question blocks. It preserves ordinal categories and does not
imply equal-interval measurement.
[`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
remains a separate reliability diagnostic for scales defined a priori.

[`form_response_quality()`](https://wep69.github.io/agriFormFlow/reference/form_response_quality.md)
screens explicitly declared common-anchor blocks with longstrings,
within-person variability, raw response styles, duration and duplicate
candidates.
[`form_consistency()`](https://wep69.github.io/agriFormFlow/reference/form_consistency.md)
evaluates analyst-defined rules;
[`form_quality_sensitivity()`](https://wep69.github.io/agriFormFlow/reference/form_quality_sensitivity.md)
compares a full analysis with an explicitly reviewed subset. No
automatic exclusion or universal screening thresholds.

## Reporting and interactive analysis

``` r

form_report(analysis, "farmer_survey_report.html", format = "html")
run_form_app(farmer_adoption)
```

`form_report(extras = ...)` can append specialized ordinal, stratified,
survey, and advanced MCA results to the same reproducible report.
[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
and
[`report_text()`](https://wep69.github.io/agriFormFlow/reference/report_text.md)
are deterministic and never infer causality from statistical
association.

## Optional connectors

[`form_import_connector()`](https://wep69.github.io/agriFormFlow/reference/form_import_connector.md)
can normalize data retrieved through mature source packages for Google
Sheets, Qualtrics, REDCap, ODK Central, KoboToolbox, and LimeSurvey.
Authentication remains the responsibility of the corresponding connector
package and should not be embedded in analysis scripts.

Use
[`form_capabilities()`](https://wep69.github.io/agriFormFlow/reference/form_capabilities.md)
to inspect which optional backends are available locally.

## Validation status for 0.3.0

The development validation for this release includes:

- 145 exported functions and 122 S3 methods, all documented (152 Rd
  pages);
- executed examples on every Rd page, with `requireNamespace` guards for
  optional backends;
- vignette coverage for every exported function;
- test suite passing with no failures in the Phase 2/3 environment (all
  77 Suggests installed);
- 15/15 long-form pedagogical vignettes rebuilt successfully;
  `eval=FALSE` chunks audited and declared in
  `validation/EVAL_FALSE_AUDIT.md`;
- 54,557 words across the final vignette corpus, with thematic chapters
  \>=3,000 words and integrative chapters \>=6,000 words;
- a shared 21-record bibliography with two-source metadata audit
  documented in `REFERENCE_METADATA_AUDIT.md`;
- numerical cross-checks against established backends including `ca`,
  `GDAtools`, `survey`, `DescTools`, `vcdExtra`, `MRCV`, and
  `MCAvariants`.

See `VIGNETTE_ORGANIZATION.md`, `FUNCTION_EXAMPLES_MATRIX.md`, and the
validation documents distributed with the project source for details.

## Synthetic teaching data

Bundled datasets are synthetic and intended for teaching and software
validation, not empirical inference:

- `farmer_adoption`
- `soil_practices`
- `mixed_farm_survey`
- `weighted_extension`
- `missing_questionnaire`
