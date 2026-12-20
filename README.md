# agriFormFlow

**Guided, auditable analysis of form, questionnaire, categorical, and complex-survey data for agricultural sciences**

`agriFormFlow` 0.4.0 is an R package for reproducible analysis of questionnaires, farm surveys, extension studies, technology-adoption surveys, and structured field assessments. Its central design principle is to preserve questionnaire semantics and sampling design while orchestrating mature R backends through a consistent, interpretation-oriented API.

## Installation

```r
# install.packages("remotes")
remotes::install_github("wep69/agriFormFlow")
```

Imports are base R only; the 77 optional backends live in Suggests and
are never installed or activated silently. Use `form_capabilities()` to
see which are available locally.

## What 0.4.0 adds

Version 0.4.0 closes the design -> response quality -> nonresponse ->
reporting loop, additively (157 exports, 136 S3 methods, no new
Suggests; `survey` and `mice` were already declared):

1. **Design audit and per-estimate precision**; `form_design_audit()`
   names the assumption at risk for lonely/singleton PSUs and extreme
   weights without repairing anything silently, `form_design_deff()`
   reports design DEFF, Kish DEFF and effective n per estimate (now also
   carried by every `form_survey_summary()` row), and
   `form_domain_contrast()` gives percentage-point domain contrasts with
   design-based intervals and the odds ratio alongside.
2. **Response-quality screening with declared thresholds**;
   `form_quality_indices()` (even-odd, declared synonym/antonym pairs,
   robustified Mahalanobis, relative speeding, near-duplicates, declared
   open-text signals), `form_quality_rules()` (combined rule, flagged
   for review, no built-in cut-offs, no automatic exclusion) and
   `form_quality_sensitivity_design()` (design-based displacement with
   interval).
3. **Nonresponse representativeness and disclosure**;
   `form_nonresponse_audit()` and `form_r_indicator()` (R-indicator with
   unconditional/conditional partials locating under-represented groups),
   plus `form_survey_metadata()`/`form_metadata_block()`: an AAPOR-style
   disclosure object consumed by `form_report()` and `form_table()`,
   with absence declared rather than filled by guessing.
4. **Categorical power planning and MI diagnostics**;
   `form_power_categorical()` (two proportions, chi-squared, logistic,
   ordinal, cluster; declared effect required, post hoc power refused,
   DEFF/nonresponse/multiplicity inflation, power curve and MDE, never a
   single n) and `form_mi_diagnostics()` (trace/R-hat, plausibility,
   FMI and recommended m, overimputation).

Declared limits measured in known-truth validation: a single-sample
DEFF is noisy (median absolute relative error 13.7% against a 10%
target), the two-signal quality rule is conservative (specificity
0.989, sensitivity about 0.50 in planted mixtures), and a high
R-indicator does not guarantee absence of bias (R = 0.979 coexisted with
about 0.47 SD bias under planted MNAR). See NEWS and vignette
`v15-design-quality-nonresponse`.

Version 0.3.0 consolidated the 0.2.0.9038–0.2.0.9040 development line: blocking defects fixed with root causes (latent-class sentinel handling, longitudinal GEE, semTools/lavaan API drift), all 77 optional Suggests engines installed and exercised, executed examples on all 152 Rd pages, vignette `eval=FALSE` audited and declared, dynamic CITATION, and a confirmatory simulation with known truth (declared percentile-bootstrap undercoverage for MCA/CA eigenvalues and alpha/omega, 0.89–0.92). Version 0.2.0 expanded the original workflow in three directions:

1. **Advanced categorical association**; stratified CMH/Breslow-Day analysis, paired/repeated categorical tests, ordinal association coefficients, and multiple-response inference that preserves within-respondent dependence.
2. **Advanced survey and multivariate workflows**; survey calibration, weight diagnostics, domain analysis, replicate-weight designs, ordered MCA, between-class MCA, MCA dimension description, explicit sparse-category handling, and questionnaire schema comparison.
3. **Integrated interpretation and reporting**; ordinal/directional effects in `assoc_effect()`, bootstrap-region parameters for CA/MCA, matrix-style Likert blocks, KoboToolbox and LimeSurvey connectors, deterministic interpretation for the new result classes, advanced report sections, and expanded Shiny workflows.

## Current quick-reference guides

- [English PDF guide](cheatsheets/current/agriFormFlow_guide_en.pdf) and [offline HTML](cheatsheets/current/agriFormFlow_guide_en.html).
- [Guia em português brasileiro (PDF)](cheatsheets/current/agriFormFlow_guia_pt-BR.pdf) e [HTML offline](cheatsheets/current/agriFormFlow_guia_pt-BR.html).
- [Bilingual API index](cheatsheets/current/api_index_11B.csv) and [guide inventory](cheatsheets/README.md).

Declared gap: these guides still cover the 145 exports of 0.3.0 and were not regenerated in the 0.4.0 consolidation (see `cheatsheets/README.md`); the bilingual API index was updated against the current `NAMESPACE` (157/157, the 12 new functions with blank page pending guide regeneration). The two older 0.2.0 PDFs are retained for historical reference only.

## Local candidate validation

See the phase records in `validation/` (`FASE2_ENGINES.md`, `FASE2_SIMULATION.md`, `EVAL_FALSE_AUDIT.md`, `FASE3_TRIPLE_CHECK.md`). Windows validation remains MANUAL (`validation/WINDOWS_VALIDATION.md`).

## Declared limitations

- Windows 11 validation is manual and outstanding; live connector
  fetches (Google Sheets/Qualtrics/REDCap/ODK/Kobo/LimeSurvey) require
  the user's own credentials and were exercised only up to dispatch.
- Percentile-bootstrap intervals undercover for MCA/CA eigenvalues and
  alpha/omega in the confirmatory simulation (0.89–0.92 against nominal
  0.95); treat them as stability regions, not calibrated intervals.
- 51 vignette chunks remain `eval=FALSE` by declared reason
  (credentials/network, file-writing reports, placeholders, recursive
  build, or measured build time).
- A single-sample DEFF is a noisy estimate (median absolute relative
  error 13.7% in validation); the two-signal response-quality rule is
  conservative (sensitivity about 0.50, specificity 0.989 in planted
  mixtures); a high R-indicator does not guarantee absence of
  nonresponse bias under MNAR. Power formulas are planning
  approximations, optimistic for few-cluster designs.
- Bundled datasets are synthetic teaching data, not empirical evidence.

## Worked examples

Fifteen self-contained examples, executed against the bundled synthetic
teaching data (Examples 1--3, 5, 7 and 11) or against seeded simulations
with known truth (Examples 4, 6, 8--10 and 12--15). Examples 7--15
cover the 0.4.0 modules (design-based inference, response quality,
nonresponse, categorical power and MI diagnostics). Numbers below are the executed output;
the generation script is kept with the project records. Bundled data are
synthetic: they teach the workflow, they are not empirical evidence.

### Example 1 -- Audit and categorical association

```r
library(agriFormFlow)
data(farmer_adoption)          # 240 farms, 8 variables
form_audit(farmer_adoption)    # 0 missing, 0 duplicate rows
assoc_test(farmer_adoption, "extension", "adoption")
assoc_test(farmer_adoption, "soil_test", "adoption")
assoc_effect(table(farmer_adoption$soil_test, farmer_adoption$adoption))
```

| association | chi2 | df | p_value | cramers_v | v_lower | v_upper |
|---|---|---|---|---|---|---|
| extension x adoption | 1.456 | 3 | 0.692 | 0.000 | 0.000 | 0.195 |
| soil_test x adoption | 7.992 | 1 | 0.005 | 0.171 | 0.000 | 0.302 |

![Adoption by extension source](man/figures/ex1-association.svg)

Adoption rates are similar across extension sources (47--58%), and the
bias-corrected Cramer's V is 0.000: in this teaching data the extension
channel carries no detectable association with adoption. Soil testing
does (V = 0.171, p = 0.005), a small-to-moderate association. The audit
runs first by design: semantic missingness and rare categories are
declared before any test, never silently dropped. *Unofficial
frequentist equivalence:* `assoc_test()` delegates to the classical
Pearson chi-square (`stats::chisq.test`) when expected counts allow;
the added value is the declared reason, the effect size with bootstrap
interval, and the audit trail -- not a different p-value.

### Example 2 -- Multiple correspondence analysis

```r
mca <- mca_fit(farmer_adoption,
               active = c("region", "farm_size", "extension", "adoption",
                          "soil_test", "irrigation"),
               method = "adjusted")
mca_dimdesc(mca)
```

Adjusted inertia: Dim 1 = 47.7%, Dim 2 = 19.1%.

| dimension | variable | contribution | eta2 |
|---|---|---|---|
| 1 | soil_test | 0.298 | 0.465 |
| 1 | extension | 0.274 | 0.427 |
| 1 | farm_size | 0.211 | 0.329 |
| 1 | adoption | 0.136 | 0.212 |
| 1 | irrigation | 0.064 | 0.099 |
| 1 | region | 0.017 | 0.026 |
| 2 | extension | 0.387 | 0.524 |
| 2 | irrigation | 0.236 | 0.320 |
| 2 | region | 0.192 | 0.261 |
| 2 | farm_size | 0.149 | 0.202 |
| 2 | soil_test | 0.034 | 0.046 |
| 2 | adoption | 0.001 | 0.002 |

![MCA category map](man/figures/ex2-mca.svg)

Dimension 1 is a technology-and-support gradient (soil test, extension,
farm size); dimension 2 separates extension channel and irrigation
type, with adoption almost absent from it (eta2 = 0.002). MCA is
descriptive geometry, not a causal model: proximity of categories is
association in the indicator space. Declared limitation: percentile
bootstrap regions for MCA eigenvalues undercover in the package's
confirmatory simulation (0.89--0.92 against nominal 0.95), so
`mca_stability()` regions are stability regions, not calibrated
intervals.

### Example 3 -- Farmer typology on the MCA space

```r
ty <- form_typology(mca, dims = 1:2, k = 3, method = "ward", seed = 701)
ty$profiles
```

| cluster | n | adoption_yes | soil_test_yes | extension_none | farm_small |
|---|---|---|---|---|---|
| 1 | 57 | 0.351 | 0.193 | 0.702 | 0.649 |
| 2 | 106 | 0.698 | 0.858 | 0.075 | 0.264 |
| 3 | 77 | 0.468 | 0.857 | 0.013 | 0.831 |

![Typology profiles](man/figures/ex3-typology.svg)

Mean silhouette is highest at k = 3 (0.391, against 0.313 at k = 2 and
0.360 at k = 4), but the package reports the whole candidate range
instead of auto-selecting. Cluster 2 (larger farms, soil testing,
adoption 70%) and cluster 1 (small farms, no extension, adoption 35%)
bracket cluster 3 (small farms that soil-test but adopt less). A
typology is an exploratory partition under declared choices; it does
not prove the population contains three true classes.

### Example 4 -- Likert reliability and ordinal CFA (simulated, known loadings)

```r
set.seed(42); n <- 300; f <- rnorm(n)
true_load <- c(.80, .75, .70, .65, .60)
mk <- function(l) ordered(cut(l * f + rnorm(n, 0, sqrt(1 - l^2)),
                              c(-Inf, -1.2, -.4, .4, 1.2, Inf), labels = 1:5))
lik <- as.data.frame(lapply(true_load, mk)); names(lik) <- paste0("q", 1:5)
form_reliability(lik, names(lik), correlation = "polychoric",
                 omega = TRUE, B = 199, seed = 42)
form_cfa(lik, list(attitude = names(lik)))   # WLSMV via lavaan
```

| coefficient | estimate | lower | upper |
|---|---|---|---|
| alpha_raw | 0.787 | 0.743 | 0.824 |
| alpha_standardized | 0.788 | 0.745 | 0.824 |
| alpha_latent | 0.811 | 0.771 | 0.845 |
| omega_latent_standardized | 0.815 | 0.777 | 0.848 |

![CFA loadings vs truth](man/figures/ex4-loadings.svg)

Ordinal CFA (scaled chi-square p = 0.585, CFI = 1.000, RMSEA = 0.000,
SRMR = 0.018) recovers loadings 0.77/0.73/0.71/0.67/0.52 against the
generating 0.80/0.75/0.70/0.65/0.60. Latent alpha and omega exceed raw
alpha because polychoric correlations do not attenuate ordinal items
the way Pearson correlations do. Declared limitation: percentile
bootstrap intervals for alpha/omega undercover in the confirmatory
simulation (about 0.92 against nominal 0.95).

### Example 5 -- Form regression for adoption

```r
reg <- form_regression(farmer_adoption,
                       adoption ~ extension + soil_test + farm_size,
                       family = "binary")
```

| term | odds_ratio | lower | upper | p_value |
|---|---|---|---|---|
| (Intercept) | 0.736 | 0.359 | 1.509 | 0.403 |
| extensionnone | 1.038 | 0.452 | 2.383 | 0.931 |
| extensionprivate | 1.077 | 0.483 | 2.400 | 0.856 |
| extensionpublic | 1.142 | 0.563 | 2.317 | 0.713 |
| soil_testyes | 2.099 | 1.147 | 3.842 | 0.016 |
| farm_size.L | 1.525 | 0.880 | 2.643 | 0.133 |
| farm_size.Q | 1.010 | 0.612 | 1.666 | 0.970 |

![Odds ratios](man/figures/ex5-regression.svg)

Adjusting for the other variables, soil testing doubles the odds of
adoption (OR = 2.10, 95% CI 1.15--3.84), while extension source remains
undetectable -- consistent with Example 1, now conditional. AIC =
334.3. *Unofficial frequentist equivalence:* with `engine = "ML"` this
is the classical binomial `glm`; the package layer adds declared
missing-data handling, separation checks, and auditable coefficient
tables. Odds ratios are not risk ratios and not causal effects.

### Example 6 -- Longitudinal GEE (simulated panel, known effect)

```r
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

| term | estimate | se | lower | upper | p_value |
|---|---|---|---|---|---|
| (Intercept) | -0.485 | 0.232 | -0.940 | -0.031 | 0.036 |
| wave | 0.519 | 0.159 | 0.208 | 0.831 | 0.001 |
| treatextension | -0.368 | 0.357 | -1.067 | 0.331 | 0.302 |
| wave:treatextension | 0.625 | 0.258 | 0.120 | 1.130 | 0.015 |

![Adoption trajectories](man/figures/ex6-longitudinal.svg)

The generating wave effect (0.50) and wave-by-arm interaction (0.45)
are recovered as 0.52 and 0.63, the latter with a wide interval: 120
farms over 3 waves pin down the direction, not the exact size. GEE
estimates population-averaged effects with robust standard errors;
`engine = "mixed"` answers the subject-specific question instead, and
the package makes that choice explicit rather than interchangeable.
Any of these results can be rendered into the auditable HTML report
with `form_report()` and narrated deterministically with `interpret()`.

### Example 7 -- Design audit, DEFF/n_eff and domain contrast

```r
data(weighted_extension)
des <- form_design(weighted_extension, weights = "weight",
                   strata = "stratum", cluster = "psu")
form_design_audit(des)
form_survey_summary(des, c("adoption", "area_ha"))$summary
form_domain_contrast(des, "adoption", "soil_test")
```

The audit reports one informational finding (2 singleton PSUs) and no
lonely-PSU or weight pathology. Per-estimate precision disagrees with
the weights-only yardstick:

| variable | category | estimate | se | deff | kish_deff | n | n_eff |
|---|---|---|---|---|---|---|---|
| adoption | no | 0.502 | 0.032 | 1.458 | 1.103 | 360 | 246.8 |
| adoption | yes | 0.498 | 0.032 | 1.458 | 1.103 | 360 | 246.8 |
| area_ha | | 15.230 | 0.842 | 0.509 | 1.103 | 360 | 707.2 |

![Design effect per estimate](man/figures/ex7-design-deff.svg)

Clustering inflates the adoption proportion (DEFF 1.46, effective n
247 of 360), while stratification makes the area mean *more* precise
than simple random sampling (DEFF 0.51) -- a single "the DEFF" for the
survey would hide both facts. Adoption is 41.2% without soil testing
and 59.8% with it: a descriptive domain contrast of +18.5 percentage
points (95% CI 7.0--30.0; OR 2.12, 95% CI 1.32--3.41; domain effective
n 118 and 159), not a causal effect of testing. *Unofficial frequentist
equivalence:* estimation delegates to `survey` (Taylor linearisation);
the added value is the audit trail, per-estimate DEFF/n_eff and the
declared multiplicity handling.

### Example 8 -- Response-quality rule on planted careless responding (simulated)

```r
# 800 respondents, 12 ordinal items (q9--q12 reverse-worded), 10% planted
# careless: straightliners / random / speeders in equal thirds (seed
# 20261220; full generating code in the project records)
idx <- form_quality_indices(d, list(scale = paste0("q", 1:12)),
  list(scale = 1:5),
  synonyms = list(c("q1","q5"), c("q2","q6"), c("q3","q7"), c("q4","q8")),
  antonyms = list(c("q1","q9"), c("q2","q10"), c("q3","q11"), c("q4","q12")),
  duration = "seconds")
rules <- form_quality_rules(idx, thresholds = list(
  even_odd_mad_above = 0.5, synonym_mad_above = 0.625,
  antonym_mad_above = 0.625, mahalanobis_p_below = 0.001,
  speeding_ratio_below = 0.4, near_duplicate = TRUE,
  longstring_prop_at_least = 0.9, irv_normalized_at_most = 0.05),
  min_signals = 2)
```

| signal | flagged |
|---|---|
| even_odd_mad_above | 105 |
| speeding_ratio_below | 48 |
| antonym_mad_above | 42 |
| near_duplicate | 35 |
| longstring_prop_at_least | 27 |
| irv_normalized_at_most | 27 |
| synonym_mad_above | 16 |
| mahalanobis_p_below | 0 |

![Quality signals](man/figures/ex8-quality-signals.svg)

52 of 800 respondents accumulate at least two declared signals and are
flagged *for review*. Against the planted truth that is sensitivity
0.375 and specificity 0.969 in this single realisation: straightliners
are all caught (1.000), speeders partly (0.077), random responders
almost not at all (0.037) -- the structural weak point of a specific
two-signal rule, quantified across replicates in the validation record
(specificity 0.989, sensitivity about 0.50). No threshold is built into
the package and nobody is excluded automatically;
`form_quality_sensitivity_design()` reports how far a design-based
estimate moves if the reviewed set is removed.

### Example 9 -- Nonresponse R-indicator and AAPOR metadata (simulated frame)

```r
# Frame of 4,000 farms; response depends on tenure/region (MAR, seed
# 20261220): tenants respond much less. Realised response rate 60.5%.
aud <- form_nonresponse_audit(frame, responded, c("region", "tenure", "area"))
ri <- form_r_indicator(aud, partial = "both")
md <- form_survey_metadata(target_population = "Family farms in the study region",
  frame = "Extension registry", design_type = "probability",
  mode = "face-to-face", n_invited = 4000, n_respondents = 2420,
  response_rate = 0.605, response_rate_definition = "AAPOR RR2",
  weighting = "Base weights; nonresponse adjustment by tenure/region",
  deff = 1.38, n_eff = 1754)
form_report(analysis, "report.md", format = "md", metadata = md)
```

Propensity model AUC = 0.708 (McFadden pseudo-R2 0.113); R = 0.621,
standardised bias bound CV(propensity) = 0.313. The partials localise
the loss exactly where it was planted:

| variable | partial_unconditional | share_of_sd |
|---|---|---|
| tenure | 0.183 | 0.964 |
| region | 0.049 | 0.260 |
| area | 0.011 | 0.058 |

![Partial R-indicators](man/figures/ex9-r-indicator.svg)

Tenants are the under-represented category (mean propensity 0.326 vs
0.725 for owners). The metadata block rendered into the report declares
frame, mode, response rate *and its definition*, weighting, DEFF and
effective n, and prints "Not reported" for field period, margin source,
AI use and coders instead of omitting them. A high R would not by
itself guarantee absence of bias -- under planted MNAR in validation,
R = 0.979 coexisted with about 0.47 SD of bias; that limitation is
printed on the object.

### Example 10 -- Categorical power with design inflation, and MI diagnostics

```r
form_power_categorical("cluster_proportion", list(p1 = 0.30, p2 = 0.45),
                       icc = 0.05, cluster_size = 20, nonresponse = 0.15)
form_power_categorical("two_proportions", list(p1 = 0.30, p2 = 0.45),
                       nonresponse = 0.15)
form_power_categorical("ordinal", list(odds_ratio = 2, probs = c(.3, .4, .3)))
```

| design | n_field_required | clusters_total | achieved_power |
|---|---|---|---|
| cluster_proportion | 760 | 38 | 0.808 |
| two_proportions | 382 | | 0.800 |
| ordinal | 223 | | 0.801 |

![Power curve, cluster design](man/figures/ex10-power-curve.svg)

The cluster design needs 325 analysable farms, but ICC 0.05 with 20
farms per cluster (cluster DEFF 1.95) and 15% nonresponse inflate the
field requirement to 760 farms in 38 clusters -- reported with the
power-by-n curve and minimum detectable effect, never as a bare n. The
effect must be declared (no silent Cohen "medium") and post hoc power
is refused. The same planning honesty applies after data collection:
on a simulated MAR dataset (n = 300, 33.7% missing in `y`),
`form_mi_diagnostics()` on `form_impute_multiple(..., m = 20)` reports
FMI = 0.122 for mean(y) with recommended m = 13, and flags the
imputed-vs-observed plausibility gap (SMD 0.59) as *review* -- expected
under MAR, declared as such, not silently passed.


### Example 11 -- DEFF by domain and a multiplicity-aware contrast

```r
data(weighted_extension)
des <- form_design(weighted_extension, weights = "weight",
                   strata = "stratum", cluster = "psu")
form_design_deff(des, "adoption", by = "soil_test")$table
form_domain_contrast(des, "adoption", "extension_contact",
                     adjust = "holm", n_contrasts = 3)$table
```

| domain (soil_test) | adoption = yes | se | deff | n | n_eff |
|---|---|---|---|---|---|
| no | 0.412 | 0.045 | 1.618 | 191 | 118.1 |
| yes | 0.598 | 0.039 | 1.061 | 169 | 159.3 |

![DEFF by domain](man/figures/ex11-deff-domain.svg)

The same outcome carries very different precision in the two domains:
clustering costs far more among non-testers (DEFF 1.62, effective n
118 of 191) than among testers (DEFF 1.06). Reporting one survey-level
DEFF would misstate both. The extension-contact contrast is large and
survives the declared multiplicity handling: adoption 32.7% without
contact vs 62.0% with it, +29.4 percentage points (95% CI 13.4--45.3;
Holm-adjusted p = 0.0001 over a declared family of 3 contrasts; OR
3.37, 95% CI 1.65--6.86). It is still descriptive -- contact is not
randomised. Declared limitation: a single-sample DEFF is itself noisy
(median relative error 13.7% in the package's confirmatory simulation),
so treat n_eff as a yardstick, not a headcount.

### Example 12 -- Quality rule with design-based sensitivity (simulated)

```r
# 600 respondents, 12 ordinal items (q9--q12 reverse-worded), 60 PSUs,
# weights; 10% planted careless (straight / random / speeder), seed
# 20261221; full generating code in the project records
idx <- form_quality_indices(d, list(scale = paste0("q", 1:12)),
  list(scale = 1:5),
  synonyms = list(c("q1","q5"), c("q2","q6"), c("q3","q7"), c("q4","q8")),
  antonyms = list(c("q1","q9"), c("q2","q10"), c("q3","q11"), c("q4","q12")),
  duration = "seconds")
rules <- form_quality_rules(idx, thresholds = list(
  even_odd_mad_above = 0.5, synonym_mad_above = 0.625,
  antonym_mad_above = 0.625, mahalanobis_p_below = 0.001,
  speeding_ratio_below = 0.4, near_duplicate = TRUE,
  longstring_prop_at_least = 0.9, irv_normalized_at_most = 0.05),
  min_signals = 2)
flagged <- rules$review$flagged_for_review
desq <- form_design(d, weights = "weight", cluster = "psu")
form_quality_sensitivity_design(desq, flagged, "adopted",
  reason = ">=2 declared quality signals; review set")$estimates
```

| planted type | flagged for review |
|---|---|
| genuine | 0.020 |
| random | 0.000 |
| speeder | 0.200 |
| straight | 1.000 |

![Quality rule by planted type](man/figures/ex12-quality-sensitivity.svg)

35 of 600 respondents accumulate at least two declared signals. The
rule catches every straightliner and almost no genuine respondent, but
random responders pass through -- the declared weak point of a specific
two-signal rule. Nobody is excluded automatically; instead the
sensitivity object asks how far the headline estimate moves if the
reviewed set is removed: design-based adoption is 46.7% in the full
sample and 47.4% in the retained domain, a displacement of +0.71
percentage points (95% CI -0.28--1.69). The retained domain is a
different population, weights are not recalibrated, and flagging
uncertainty is not propagated -- all printed on the object. The
decision to exclude stays with the analyst, with the displacement on
record either way.

### Example 13 -- Partial R-indicators and the AAPOR metadata block (simulated)

```r
# Frame of 4,000 farms; response depends on tenure/region/area (MAR,
# seed 20261222). Realised response rate 61.1%.
aud <- form_nonresponse_audit(frame, responded, c("region", "tenure", "area"))
ri <- form_r_indicator(aud, partial = "both")
md <- form_survey_metadata(
  target_population = "Family farms in the study region",
  frame = "Extension registry", design_type = "probability",
  mode = "face-to-face", n_invited = 4000, n_respondents = 2442,
  response_rate = 0.611, response_rate_definition = "AAPOR RR2",
  weighting = "Base weights; nonresponse adjustment by tenure/region",
  deff = 1.38, n_eff = 1770)
form_metadata_block(md)   # markdown block for form_report()/form_table()
```

R = 0.617, standardised bias bound CV(propensity) = 0.313. The
partials localise the loss:

| variable | partial_unconditional | partial_conditional | share_of_sd |
|---|---|---|---|
| region | 0.041 | 0.045 | 0.216 |
| tenure | 0.185 | 0.186 | 0.967 |
| area | 0.020 | 0.021 | 0.103 |

![Partial R-indicators](man/figures/ex13-partial-r.svg)

Tenure carries 97% of the propensity spread: adjusting or weighting by
tenure is where representativeness is won or lost, and the conditional
partials confirm region and area add little once tenure is in. The
metadata block renders frame, mode, response rate *with its AAPOR
definition*, weighting, DEFF and effective n into the report, printing
"Not reported" for field period, margin source, AI use and coders
instead of omitting them -- absence is declared, never silently
dropped, and the rate is never recomputed from the n's. Declared
limitation: R only sees declared auxiliaries; under planted MNAR in
validation R = 0.979 coexisted with about 0.47 SD of bias.

### Example 14 -- Power: multiplicity and the inflation chain

```r
form_power_categorical("cluster_proportion", list(p1 = 0.30, p2 = 0.45),
                       icc = 0.05, cluster_size = 20, nonresponse = 0.15)
form_power_categorical("cluster_proportion", list(p1 = 0.30, p2 = 0.45),
                       icc = 0.05, cluster_size = 20, nonresponse = 0.15,
                       multiplicity = 3)
```

| multiplicity | alpha_adjusted | n_analysable | n_field | clusters | achieved_power |
|---|---|---|---|---|---|
| 1 | 0.050 | 325 | 760 | 38 | 0.808 |
| 3 | 0.017 | 434 | 1000 | 50 | 0.803 |

![Power curves by multiplicity](man/figures/ex14-power-multiplicity.svg)

Declaring three primary outcomes instead of one raises the field
requirement from 760 to 1,000 farms (38 to 50 clusters) at the same
effect, ICC and nonresponse -- multiplicity is a sample-size decision,
made before fieldwork, not a correction discovered afterwards. The
object also reports the minimum detectable effect at the planned n
(0.150 on the proportion-difference scale at n_field = 1,000) and the
full power-by-n curve. The effect must be declared, post hoc power is
refused, and the inflation chain (cluster DEFF 1.95, then nonresponse,
then multiplicity) is reported in declared order. Planning
approximations can mislead with few clusters or sparse cells; the
object says so and offers `simulate = TRUE` with a seed.

### Example 15 -- MI diagnostics under MAR (simulated)

```r
set.seed(20261223); n <- 300
sim <- data.frame(x = rnorm(n), grp = factor(sample(c("A", "B"), n, TRUE)))
sim$y <- 2 + 0.8 * sim$x + 0.6 * (sim$grp == "B") + rnorm(n)
sim$y[runif(n) < plogis(-0.6 + 0.9 * sim$x)] <- NA   # 36.3% missing, MAR
imp <- form_impute_multiple(sim, c("x", "grp", "y"), m = 20,
                            seed = 20261223)
dg <- form_mi_diagnostics(imp, overimpute = TRUE, seed = 20261223)
```

| diagnostic | value | reading |
|---|---|---|
| R-hat (mean / var) | 0.986 / 1.006 | no chain disagreement at threshold 1.1 |
| FMI for mean(y) | 0.141 | recommended m = 15; m = 20 used |
| observed vs imputed mean | 2.159 vs 2.785 (SMD 0.494) | expected under MAR, flagged for review |
| overimputation (19 held out) | bias -0.127, RMSE 1.025, coverage 1.00 | model predicts observed cells well |

![Observed vs imputed y](man/figures/ex15-mi-diagnostics.svg)

The imputed mean sits above the observed mean because missingness was
planted to increase with x, and y increases with x: under MAR that gap
is the correction working, not a failure -- the plausibility flag means
*review*, and the object declares why. Overimputation (masking observed
cells and re-imputing them) checks the imputation model, not MAR
itself; MNAR departures need the delta sensitivity in
`form_missing_sensitivity()`. FMI here refers to mean(y); supply
`formula` when the estimand is a substantive coefficient.


## Main workflow

```r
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

```r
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

For select-all-that-apply questions, `form_multiselect_assoc()` delegates dependence-aware inference to `MRCV` instead of treating checkbox selections as independent observations.

## Complex survey designs

```r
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

The package delegates design-based estimation to `survey`. Diagnostics never trim or modify weights silently. Since 0.4.0, `form_design_audit()`, `form_design_deff()` and `form_domain_contrast()` add the audit/DEFF/contrast layer, and `form_survey_summary()` carries DEFF and effective n per row (Example 7).

## CA and MCA

```r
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

Advanced options include `subset_ca()`, JCA, specific MCA, `mca_ordered()`, `mca_between()`, permutation inference, and bootstrap stability regions. `mca_ordered()` is deliberately conservative: unsupported ordered/nominal configurations are rejected rather than silently replaced by nominal MCA.

## Data semantics and questionnaire evolution

`form_missing()` distinguishes semantic nonresponse; `form_sparse_categories()` flags rare levels and collapses only through an explicit mapping; and `form_schema_diff()` compares questionnaire versions before waves are pooled.

```r
old <- data.frame(irrigation=factor(c("drip","rainfed")), area_ha=1:2)
new <- data.frame(irrigation=factor(c("drip","sprinkler")),
                  area_ha=as.character(1:2), digital_record=c("yes","no"))
form_schema_diff(old, new)
```

## Likert blocks and scale diagnostics

`form_likert()` accepts either a vector of item names or a named list describing matrix-question blocks. It preserves ordinal categories and does not imply equal-interval measurement. `form_scale()` remains a separate reliability diagnostic for scales defined a priori.

`form_response_quality()` screens explicitly declared common-anchor blocks with longstrings, within-person variability, raw response styles, duration and duplicate candidates. `form_consistency()` evaluates analyst-defined rules; `form_quality_sensitivity()` compares a full analysis with an explicitly reviewed subset. No automatic exclusion or universal screening thresholds.

## Reporting and interactive analysis

```r
form_report(analysis, "farmer_survey_report.html", format = "html")
run_form_app(farmer_adoption)
```

`form_report(extras = ...)` can append specialized ordinal, stratified, survey, and advanced MCA results to the same reproducible report, and `form_report(metadata = ...)` / `form_table(metadata = ...)` render the AAPOR-style disclosure block from `form_survey_metadata()` (absence declared when not supplied). `interpret()` and `report_text()` are deterministic and never infer causality from statistical association.

## Optional connectors

`form_import_connector()` can normalize data retrieved through mature source packages for Google Sheets, Qualtrics, REDCap, ODK Central, KoboToolbox, and LimeSurvey. Authentication remains the responsibility of the corresponding connector package and should not be embedded in analysis scripts.

Use `form_capabilities()` to inspect which optional backends are available locally.

## Validation status for 0.4.0

The development validation for this release includes:

- 157 exported functions and 136 S3 methods, all documented (162 Rd pages);
- executed examples on every Rd page, with `requireNamespace` guards for optional backends;
- vignette coverage for every exported function;
- test suite FAIL 0 / PASS 1718 (WARN 6, SKIP 4) with all 77 Suggests installed; `R CMD check --as-cran --no-manual` Status: 3 NOTEs, the same declared NOTEs as 0.3.0 (CRAN incoming/ruODK, dependencies-in-R-code bus message, two examples over 5s);
- 16/16 vignettes rebuilt successfully (new executed `v15-design-quality-nonresponse`); the 51 declared `eval=FALSE` chunks of 0.3.0 are unchanged (`validation/EVAL_FALSE_AUDIT.md`);
- about 68,149 words across the vignette corpus (Rmd source count);
- a shared 21-record bibliography with two-source metadata audit documented in `REFERENCE_METADATA_AUDIT.md`;
- numerical cross-checks against established backends including `ca`, `GDAtools`, `survey`, `DescTools`, `vcdExtra`, `MRCV`, and `MCAvariants`.

See `VIGNETTE_ORGANIZATION.md`, `FUNCTION_EXAMPLES_MATRIX.md`, and the validation documents distributed with the project source for details.

## Synthetic teaching data

Bundled datasets are synthetic and intended for teaching and software validation, not empirical inference:

- `farmer_adoption`
- `soil_practices`
- `mixed_farm_survey`
- `weighted_extension`
- `missing_questionnaire`
