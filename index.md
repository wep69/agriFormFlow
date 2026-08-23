# agriFormFlow

**Guided, auditable analysis of form, questionnaire, categorical, and
complex-survey data for agricultural sciences**

`agriFormFlow` 0.2.0 is an R package for reproducible analysis of
questionnaires, farm surveys, extension studies, technology-adoption
surveys, and structured field assessments. Its central design principle
is to preserve questionnaire semantics and sampling design while
orchestrating mature R backends through a consistent,
interpretation-oriented API.

## What 0.2.0 adds

Version 0.2.0 expands the original workflow in three directions:

1.  **Advanced categorical association** — stratified CMH/Breslow-Day
    analysis, paired/repeated categorical tests, ordinal association
    coefficients, and multiple-response inference that preserves
    within-respondent dependence.
2.  **Advanced survey and multivariate workflows** — survey calibration,
    weight diagnostics, domain analysis, replicate-weight designs,
    ordered MCA, between-class MCA, MCA dimension description, explicit
    sparse-category handling, and questionnaire schema comparison.
3.  **Integrated interpretation and reporting** — ordinal/directional
    effects in
    [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md),
    bootstrap-region parameters for CA/MCA, matrix-style Likert blocks,
    KoboToolbox and LimeSurvey connectors, deterministic interpretation
    for the new result classes, advanced report sections, and expanded
    Shiny workflows.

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

## Validation status for 0.2.0

The development validation for this release includes:

- 55 exported functions;
- at least three manual example calls for every exported function;
- vignette coverage for every exported function;
- 139/139 package test expectations passing;
- 15/15 long-form pedagogical vignettes rendered successfully against an
  isolated installation of version 0.2.0;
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
