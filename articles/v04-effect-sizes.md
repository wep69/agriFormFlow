# Effect Sizes, Post-Hoc Residuals, Directional Measures, and Uncertainty

## 1. Why significance is not a scientific interpretation

A global chi-squared test answers a narrow question: are the observed
counts compatible with independence under the selected reference model?
It does not tell the reader whether the association is weak or strong,
which combinations of categories create the pattern, whether the
direction is meaningful for ordered variables, or how uncertain the
estimated magnitude is.

This distinction becomes increasingly important as sample size grows.
With enough observations, small discrepancies from independence can
produce small p-values even when the practical relationship is modest.
Conversely, a moderate effect in a small survey can have a wide interval
and fail to reach a conventional significance threshold. Statistical
significance and effect magnitude therefore answer different questions
([Agresti 2018](#ref-agresti2018)).

`agriFormFlow` deliberately separates:

- [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md)
  for global inferential evidence;
- [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md)
  for effect magnitude and uncertainty;
- [`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md)
  for cell-level departures;
- [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md)
  for residual/contribution visualization;
- [`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md)
  for an exploratory map across many variable types;
- [`drill_down()`](https://wep69.github.io/agriFormFlow/reference/drill_down.md)
  for returning from an exploratory map to a transparent pairwise
  analysis.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  explain why a p-value cannot replace an effect-size estimate;
2.  interpret Cramer’s V, phi, and odds ratios without overclaiming
    causality;
3.  use bootstrap intervals reproducibly;
4.  distinguish adjusted residuals from raw cell deviations;
5.  control multiplicity when many cells are interpreted post hoc;
6.  connect cell chi-squared contributions with the global statistic;
7.  add ordinal and directional coefficients when variable order is
    meaningful;
8.  understand why survey-weighted uncertainty requires design-aware
    resampling;
9.  use heterogeneous measures in
    [`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md)
    without pretending that all cells share one scale;
10. turn a questionnaire-wide association screen into a focused,
    reportable analysis.

## 3. Start from a complete table, not a coefficient

``` r

data(soil_practices)

tab <- assoc_table(
  soil_practices,
  "soil_testing",
  "fertilizer_plan"
)

test <- assoc_test(tab, method = "auto")
tab
#> Contingency table: soil_testing x fertilizer_plan (n = 220.0)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial                 40         68
#>   rare_or_never                      67         45
#> Expected counts: min 52.53; 0.0% below 5
test
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 11.426, df = 1, p-value = 0.0007244
```

Before computing any effect size, inspect the observed and expected
patterns.

``` r

tab$table
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial                 40         68
#>   rare_or_never                      67         45
round(tab$expected, 2)
#>                    fixed_or_empirical soil_based
#> annual_or_biennial              52.53      55.47
#> rare_or_never                   54.47      57.53
round(tab$row_percent, 3)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial              0.370      0.630
#>   rare_or_never                   0.598      0.402
```

The effect estimate will summarize this table. It cannot restore
information that was lost by inappropriate category coding or pooling.

## 4. Cramer’s V as a general nominal effect size

``` r

eff <- assoc_effect(
  tab,
  B = 499,
  seed = 52
)
eff
#> Cramer's V = 0.218 (95.0% CI 0.077 to 0.346; multinomial bootstrap)
#> Odds ratio = 0.397
cat(paste(interpret(eff), collapse = "\n"))
#> Bias-corrected Cramer's V is 0.218 with a 95% interval from 0.077 to 0.346.
#> For this 2 x 2 table, the odds ratio is 0.397; its meaning depends on the row/column reference coding.
#> Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
```

Cramer’s V is a standardized measure derived from the Pearson
chi-squared statistic. It is bounded between 0 and 1, but the scientific
interpretation of a value such as 0.15 or 0.35 depends on table
dimensions, measurement reliability, context, and substantive
consequences.

Avoid a mechanical universal scale such as “0.1 small, 0.3 medium, 0.5
large” unless the field has independently justified those thresholds. A
difference that looks numerically small can be important in a large
extension program, while a numerically larger association may be
operationally irrelevant.

## 5. Confidence intervals matter

Point estimates hide sampling uncertainty.

``` r

eff$cramers_v_confint
#> [1] 0.07650926 0.34560451
```

A useful interpretation reports both magnitude and uncertainty. For
example:

> The estimated association was modest, with a bootstrap interval that
> remained compatible with effects ranging from weak to moderate.

The exact wording should reflect the numerical output rather than impose
a fixed verbal category.

## 6. Reproducible bootstrap uncertainty

[`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md)
uses a seed so that resampling uncertainty can be reproduced.

``` r

a <- assoc_effect(tab, B = 199, seed = 1001)
b <- assoc_effect(tab, B = 199, seed = 1001)

a$cramers_v_confint
#> [1] 0.07865104 0.35849574
b$cramers_v_confint
#> [1] 0.07865104 0.35849574
identical(a$cramers_v_confint, b$cramers_v_confint)
#> [1] TRUE
```

For teaching, a small `B` keeps vignettes fast. For a final analysis,
increase the number of resamples enough that Monte Carlo variation in
interval endpoints is negligible relative to the scientific precision
required.

## 7. Why bootstrap bias correction is explicit

The argument `bias_correct` makes the interval strategy visible.

``` r

uncorrected <- assoc_effect(
  tab,
  B = 199,
  seed = 1001,
  bias_correct = FALSE
)

corrected <- assoc_effect(
  tab,
  B = 199,
  seed = 1001,
  bias_correct = TRUE
)

uncorrected$cramers_v_confint
#> [1] 0.1035577 0.3640035
corrected$cramers_v_confint
#> [1] 0.07865104 0.35849574
```

The purpose of this comparison is not to select the interval that
supports a preferred conclusion. It is a sensitivity check on
finite-sample bootstrap behavior.

## 8. Adjusted residuals identify local departures

``` r

res <- assoc_residuals(
  tab,
  type = "adjusted",
  p_adjust = "BH"
)
res
#>                  row             column observed expected residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -3.38017
#> 2      rare_or_never fixed_or_empirical       67 54.47273  3.38017
#> 3 annual_or_biennial         soil_based       68 55.47273  3.38017
#> 4      rare_or_never         soil_based       45 57.52727 -3.38017
#>   contribution_chisq      p_value   p_adjusted      direction
#> 1           2.987640 0.0007244099 0.0007244099 below expected
#> 2           2.880938 0.0007244099 0.0007244099 above expected
#> 3           2.829004 0.0007244099 0.0007244099 above expected
#> 4           2.727968 0.0007244099 0.0007244099 below expected
```

Sort cells by absolute residual magnitude:

``` r

res[order(abs(res$residual), decreasing = TRUE), ]
#>                  row             column observed expected residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -3.38017
#> 2      rare_or_never fixed_or_empirical       67 54.47273  3.38017
#> 3 annual_or_biennial         soil_based       68 55.47273  3.38017
#> 4      rare_or_never         soil_based       45 57.52727 -3.38017
#>   contribution_chisq      p_value   p_adjusted      direction
#> 1           2.987640 0.0007244099 0.0007244099 below expected
#> 2           2.880938 0.0007244099 0.0007244099 above expected
#> 3           2.829004 0.0007244099 0.0007244099 above expected
#> 4           2.727968 0.0007244099 0.0007244099 below expected
```

A positive adjusted residual indicates that the observed count is larger
than expected under independence. A negative residual indicates fewer
observations than expected.

The sign is local. It does not mean that one category “increases”
another in a causal sense.

## 9. Why adjust cell-wise p-values

After a significant global test, analysts often inspect every cell and
describe whichever standardized residual exceeds approximately 2 in
absolute value. If many cells are examined, this creates a
multiple-testing problem.

`assoc_residuals(..., p_adjust="BH")` provides multiplicity-adjusted
p-values so that post-hoc cell claims are not treated as if they were
preplanned independent tests.

Compare unadjusted and adjusted versions:

``` r

r_none <- assoc_residuals(
  tab,
  type = "adjusted",
  p_adjust = "none"
)

r_bh <- assoc_residuals(
  tab,
  type = "adjusted",
  p_adjust = "BH"
)

head(r_none)
#>                  row             column observed expected residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -3.38017
#> 2      rare_or_never fixed_or_empirical       67 54.47273  3.38017
#> 3 annual_or_biennial         soil_based       68 55.47273  3.38017
#> 4      rare_or_never         soil_based       45 57.52727 -3.38017
#>   contribution_chisq      p_value   p_adjusted      direction
#> 1           2.987640 0.0007244099 0.0007244099 below expected
#> 2           2.880938 0.0007244099 0.0007244099 above expected
#> 3           2.829004 0.0007244099 0.0007244099 above expected
#> 4           2.727968 0.0007244099 0.0007244099 below expected
head(r_bh)
#>                  row             column observed expected residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -3.38017
#> 2      rare_or_never fixed_or_empirical       67 54.47273  3.38017
#> 3 annual_or_biennial         soil_based       68 55.47273  3.38017
#> 4      rare_or_never         soil_based       45 57.52727 -3.38017
#>   contribution_chisq      p_value   p_adjusted      direction
#> 1           2.987640 0.0007244099 0.0007244099 below expected
#> 2           2.880938 0.0007244099 0.0007244099 above expected
#> 3           2.829004 0.0007244099 0.0007244099 above expected
#> 4           2.727968 0.0007244099 0.0007244099 below expected
```

For a small 2 x 2 table, multiplicity is limited; for a large table with
many cells, the distinction becomes much more consequential.

## 10. Pearson versus adjusted residuals

``` r

r_pearson <- assoc_residuals(
  tab,
  type = "pearson",
  p_adjust = "BH"
)

r_adjusted <- assoc_residuals(
  tab,
  type = "adjusted",
  p_adjust = "BH"
)

head(r_pearson)
#>                  row             column observed expected  residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -1.728479
#> 2      rare_or_never fixed_or_empirical       67 54.47273  1.697333
#> 3 annual_or_biennial         soil_based       68 55.47273  1.681964
#> 4      rare_or_never         soil_based       45 57.52727 -1.651656
#>   contribution_chisq    p_value p_adjusted      direction
#> 1           2.987640 0.08390238 0.09860467 below expected
#> 2           2.880938 0.08963378 0.09860467 above expected
#> 3           2.829004 0.09257576 0.09860467 above expected
#> 4           2.727968 0.09860467 0.09860467 below expected
head(r_adjusted)
#>                  row             column observed expected residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -3.38017
#> 2      rare_or_never fixed_or_empirical       67 54.47273  3.38017
#> 3 annual_or_biennial         soil_based       68 55.47273  3.38017
#> 4      rare_or_never         soil_based       45 57.52727 -3.38017
#>   contribution_chisq      p_value   p_adjusted      direction
#> 1           2.987640 0.0007244099 0.0007244099 below expected
#> 2           2.880938 0.0007244099 0.0007244099 above expected
#> 3           2.829004 0.0007244099 0.0007244099 above expected
#> 4           2.727968 0.0007244099 0.0007244099 below expected
```

Pearson residuals scale the raw discrepancy by the square root of the
expected count. Adjusted residuals additionally account for the row and
column marginal structure and are often convenient for approximate
cell-wise inference.

Use the residual type consistently in reporting.

## 11. Cell contribution and the global chi-squared statistic

Each cell contributes part of the total Pearson chi-squared statistic.
Large contributions show where much of the global discrepancy arises.

``` r

res_contrib <- assoc_residuals(
  tab,
  type = "pearson",
  p_adjust = "BH"
)

res_contrib[order(res_contrib$contribution, decreasing = TRUE), ]
#>                  row             column observed expected  residual
#> 1 annual_or_biennial fixed_or_empirical       40 52.52727 -1.728479
#> 2      rare_or_never fixed_or_empirical       67 54.47273  1.697333
#> 3 annual_or_biennial         soil_based       68 55.47273  1.681964
#> 4      rare_or_never         soil_based       45 57.52727 -1.651656
#>   contribution_chisq    p_value p_adjusted      direction
#> 1           2.987640 0.08390238 0.09860467 below expected
#> 2           2.880938 0.08963378 0.09860467 above expected
#> 3           2.829004 0.09257576 0.09860467 above expected
#> 4           2.727968 0.09860467 0.09860467 below expected
```

The contribution is not an effect size. A cell can contribute strongly
because it is far from expectation, but the global association magnitude
is summarized separately by a standardized coefficient such as Cramer’s
V.

## 12. Visualize residuals and contributions

``` r

autoplot_form(tab, type = "residual")
```

![](v04-effect-sizes_files/figure-html/residual-plot-1.png)

``` r

autoplot_form(tab, type = "contribution")
```

![](v04-effect-sizes_files/figure-html/contribution-plot-1.png)

A useful figure caption should state what color or size represents and
whether residuals are Pearson or adjusted. The numerical table remains
the authoritative source for exact values.

## 13. A 2 x 2 agricultural example

Use soil testing and technology adoption in `farmer_adoption`.

``` r

data(farmer_adoption)

t2 <- assoc_table(
  farmer_adoption,
  "soil_test",
  "adoption"
)

e2 <- assoc_effect(
  t2,
  B = 499,
  seed = 77
)

t2
#> Contingency table: soil_test x adoption (n = 240.0)
#>      uy
#> ux     no yes
#>   no   43  29
#>   yes  67 101
#> Expected counts: min 33.00; 0.0% below 5
e2
#> Cramer's V = 0.171 (95.0% CI 0.014 to 0.300; multinomial bootstrap)
#> Odds ratio = 2.228
cat(paste(interpret(e2), collapse = "\n"))
#> Bias-corrected Cramer's V is 0.171 with a 95% interval from 0.014 to 0.300.
#> For this 2 x 2 table, the odds ratio is 2.228; its meaning depends on the row/column reference coding.
#> Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
```

For an ordinary unweighted 2 x 2 table, the object can include phi and
an odds ratio in addition to Cramer’s V.

## 14. Phi and Cramer’s V coincide in 2 x 2 tables

For a 2 x 2 table, phi and Cramer’s V have the same magnitude under the
conventional definitions. Phi retains a possible sign only under
specific coding conventions; Cramer’s V is nonnegative and generalizes
naturally to larger tables.

When a manuscript mixes 2 x 2 and larger contingency tables, reporting
Cramer’s V consistently can simplify comparison. When the scientific
question concerns relative odds, the odds ratio adds a different and
often more interpretable effect scale.

## 15. Odds ratios depend on category orientation

Inspect the odds-ratio component:

``` r

e2$odds_ratio
#> [1] 2.227527
```

An odds ratio greater than 1 means that the odds of the column event
differ in the direction implied by the stored row and column reference
categories. If the event or reference level is reversed, the reciprocal
odds ratio is obtained.

Therefore, report the comparison explicitly, for example:

> The odds of adoption among farms using soil testing were compared with
> the odds among farms not using soil testing.

Do not report only “OR = 2.1” without identifying numerator,
denominator, outcome event, and reference category.

## 16. Demonstrate reference dependence

Reverse one variable’s factor levels and refit:

``` r

d_rev <- farmer_adoption
d_rev$soil_test <- factor(
  d_rev$soil_test,
  levels = rev(levels(d_rev$soil_test))
)

t2_rev <- assoc_table(
  d_rev,
  "soil_test",
  "adoption"
)

e2_rev <- assoc_effect(t2_rev, B = 0)

e2$odds_ratio
#> [1] 2.227527
e2_rev$odds_ratio
#> [1] 0.4489283
```

The underlying data have not changed. Only the orientation of the
comparison has changed. This is why interpretation must name the
reference categories.

## 17. Ordinal effects: magnitude plus direction

Nominal measures discard ordering. Create an ordered example:

``` r

set.seed(404)
lev1 <- c("low", "moderate", "high")
lev2 <- c("rare", "sometimes", "frequent")

d_ord <- data.frame(
  erosion_concern = ordered(
    rep(lev1, each = 50),
    levels = lev1
  ),
  conservation_frequency = ordered(
    c(
      sample(lev2, 50, TRUE, prob = c(.60, .30, .10)),
      sample(lev2, 50, TRUE, prob = c(.25, .50, .25)),
      sample(lev2, 50, TRUE, prob = c(.10, .30, .60))
    ),
    levels = lev2
  )
)
```

Build the table and request ordinal/directional additions:

``` r

ot <- assoc_table(
  d_ord,
  "erosion_concern",
  "conservation_frequency"
)

oe <- assoc_effect(
  ot,
  B = 199,
  seed = 404,
  include_ordinal = "yes",
  include_directional = TRUE
)

oe
#> Cramer's V = 0.303 (95.0% CI 0.211 to 0.424; multinomial bootstrap)

oe$ordinal_measures
#>                        estimate    lwr.ci    upr.ci
#> Kendall Tau-b         0.3802672 0.2507507 0.5097836
#> Goodman Kruskal Gamma 0.5459439 0.3774706 0.7144171
#> Stuart Tau-c          0.3786667 0.2492530 0.5080803
#> Somers D C|R          0.3786667 0.2492530 0.5080803
#> Somers D R|C          0.3818744 0.2520836 0.5116652
oe$directional_measures
#>                          estimate     lwr.ci    upr.ci
#> Lambda C|R             0.20879121 0.03009642 0.3874860
#> Lambda R|C             0.28000000 0.14085636 0.4191436
#> Lambda sym             0.24607330 0.10394787 0.3881987
#> Uncertainty Coeff. C|R 0.09423672 0.03044458 0.1580288
#> Uncertainty Coeff. R|C 0.09353188 0.02999534 0.1570684
#> Uncertainty Coeff. sym 0.09388298 0.03022483 0.1575411
#> Mutual Information     0.14824453         NA        NA
```

The nominal Cramer’s V and the ordinal coefficients answer different
questions. V summarizes departure from independence without direction.
Gamma, Somers’ D, tau-b, and related measures use category order and can
distinguish positive from negative concordance ([Agresti
2018](#ref-agresti2018)).

## 18. Directional effects are asymmetric by design

Somers’ D can change depending on which variable is treated as the
dependent/response ordering. This is not an inconsistency; it encodes
directionality.

Use
[`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md)
when the directional interpretation is central, because its
`somers_direction` argument makes the orientation explicit.

The practical lesson is:

> **A directional coefficient is only meaningful after the scientific
> direction and factor order are declared.**

## 19. Effect size under complex survey sampling

A multinomial bootstrap that resamples individual rows as if they were
IID is inappropriate when the sample is weighted, stratified, and
clustered. The survey design must be carried into uncertainty estimation
([Lumley 2004](#ref-lumley2004), [2010](#ref-lumley2010)).

``` r

data(weighted_extension)

des_svy <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

tab_svy <- assoc_table(
  des_svy,
  "extension_contact",
  "adoption"
)

eff_svy <- assoc_effect(
  tab_svy,
  B = 49,
  seed = 9
)

eff_svy
#> Cramer's V = 0.286 (95.0% CI 0.149 to 0.413; survey bootstrap replicate weights)
eff_svy$ci_method
#> [1] "survey bootstrap replicate weights"
```

The interval method records that design-aware replicate logic was used.
For a final report, increase the number of replicates as required by the
design and precision target.

## 20. Why unweighted and weighted effects can differ

The raw sample gives each sampled farm equal analytical weight. A
probability-weighted estimate represents the target population implied
by the survey design.

``` r

naive_tab <- assoc_table(
  weighted_extension,
  "extension_contact",
  "adoption"
)
naive_eff <- assoc_effect(naive_tab, B = 99, seed = 91)

survey_eff <- assoc_effect(tab_svy, B = 49, seed = 91)

naive_eff
#> Cramer's V = 0.262 (95.0% CI 0.168 to 0.357; multinomial bootstrap)
#> Odds ratio = 3.052
survey_eff
#> Cramer's V = 0.286 (95.0% CI 0.191 to 0.378; survey bootstrap replicate weights)
```

A difference between these estimates is not automatically evidence that
weighting is “distorting” the result. It can reflect unequal inclusion
probabilities, nonresponse adjustment, or population calibration.

## 21. Questionnaire-wide association screening

Large forms may contain many potentially related variables.
[`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md)
provides an exploratory map while selecting a measure appropriate to
each pair type.

``` r

am <- assoc_matrix(
  farmer_adoption,
  variables = c(
    "region", "farm_size", "extension", "soil_test",
    "adoption", "area_ha", "yield_t_ha"
  )
)
am
#> Pairwise association effect matrix
#>            region farm_size extension soil_test adoption area_ha yield_t_ha
#> region      1.000     0.029     0.066     0.000    0.000   0.120      0.133
#> farm_size   0.029     1.000     0.115     0.144    0.081   0.061      0.052
#> extension   0.066     0.115     1.000     0.313    0.000   0.132      0.115
#> soil_test   0.000     0.144     0.313     1.000    0.171   0.024      0.240
#> adoption    0.000     0.081     0.000     0.171    1.000   0.035      0.447
#> area_ha     0.120     0.061     0.132     0.024    0.035   1.000     -0.040
#> yield_t_ha  0.133     0.052     0.115     0.240    0.447  -0.040      1.000
```

Inspect the measure matrix:

``` r

am$measure
#>            region       farm_size    extension    soil_test    adoption    
#> region     "self"       "Cramer's V" "Cramer's V" "Cramer's V" "Cramer's V"
#> farm_size  "Cramer's V" "self"       "Cramer's V" "Cramer's V" "Cramer's V"
#> extension  "Cramer's V" "Cramer's V" "self"       "Cramer's V" "Cramer's V"
#> soil_test  "Cramer's V" "Cramer's V" "Cramer's V" "self"       "Cramer's V"
#> adoption   "Cramer's V" "Cramer's V" "Cramer's V" "Cramer's V" "self"      
#> area_ha    "eta"        "eta"        "eta"        "eta"        "eta"       
#> yield_t_ha "eta"        "eta"        "eta"        "eta"        "eta"       
#>            area_ha        yield_t_ha    
#> region     "eta"          "eta"         
#> farm_size  "eta"          "eta"         
#> extension  "eta"          "eta"         
#> soil_test  "eta"          "eta"         
#> adoption   "eta"          "eta"         
#> area_ha    "self"         "Spearman rho"
#> yield_t_ha "Spearman rho" "self"
```

This is critical. A matrix cell may contain:

- Cramer’s V for nominal-nominal pairs;
- an ordinal association for ordered pairs;
- an eta-type measure for categorical-quantitative relationships;
- a correlation measure for quantitative pairs.

These scales are not numerically interchangeable.

## 22. Do not rank heterogeneous measures as if they shared one meaning

A value of `0.35` for Cramer’s V cannot be mechanically declared
“stronger” than a Spearman correlation of `0.30` or an eta of `0.32`.
Their estimands differ.

Use
[`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md)
as a screening device to identify relationships that deserve closer
examination.

## 23. Drill down to a transparent pairwise analysis

``` r

drill_down(
  am,
  "extension",
  "adoption"
)
#> $table
#> Contingency table: extension x adoption (n = 240.0)
#>              uy
#> ux            no yes
#>   cooperative 24  30
#>   none        26  23
#>   private     23  27
#>   public      37  50
#> Expected counts: min 22.46; 0.0% below 5
#> 
#> $test
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 1.4563, df = 3, p-value = 0.6924
#> 
#> 
#> $effect
#> Cramer's V = 0.000 (95.0% CI 0.000 to 0.194; multinomial bootstrap)
#> 
#> $residuals
#>           row column observed expected    residual contribution_chisq   p_value
#> 1 cooperative     no       24 24.75000 -0.23267877       0.0227272727 0.8160109
#> 2        none     no       26 22.45833  1.13826086       0.5585188621 0.2550116
#> 3     private     no       23 22.91667  0.02658311       0.0003030303 0.9787922
#> 4      public     no       37 39.87500 -0.77478526       0.2072884013 0.4384666
#> 5 cooperative    yes       30 29.25000  0.23267877       0.0192307692 0.8160109
#> 6        none    yes       23 26.54167 -1.13826086       0.4725928833 0.2550116
#> 7     private    yes       27 27.08333 -0.02658311       0.0002564103 0.9787922
#> 8      public    yes       50 47.12500  0.77478526       0.1753978780 0.4384666
#>   p_adjusted      direction
#> 1  0.9787922 below expected
#> 2  0.8769331 above expected
#> 3  0.9787922 above expected
#> 4  0.8769331 below expected
#> 5  0.9787922 above expected
#> 6  0.8769331 below expected
#> 7  0.9787922 below expected
#> 8  0.8769331 above expected
```

The drill-down returns the pair to an explicit analysis where the table,
test, effect, and diagnostics can be reported in their proper context.

This “screen -\> drill down -\> report” workflow prevents a colorful
association heatmap from replacing actual inference.

## 24. A full effect-size workflow

``` r

library(agriFormFlow)
data(farmer_adoption)

# Focal pair.
tab <- assoc_table(
  farmer_adoption,
  "soil_test",
  "adoption"
)

# Global evidence.
test <- assoc_test(tab, method = "auto")

# Magnitude and uncertainty.
effect <- assoc_effect(
  tab,
  B = 1999,
  seed = 260822
)

# Local cells, multiplicity controlled.
residuals <- assoc_residuals(
  tab,
  type = "adjusted",
  p_adjust = "BH"
)

# Reproducible visualization.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p1 <- autoplot_form(tab, type = "residual")
  p2 <- autoplot_form(tab, type = "contribution")
  print(p1)
  print(p2)
}
```

![](v04-effect-sizes_files/figure-html/full-workflow-1.png)![](v04-effect-sizes_files/figure-html/full-workflow-2.png)

``` r


# Reporting text.
cat(report_text(test), "\n")
#> Method: chisq. Expected counts are adequate for the Pearson chi-square approximation. p = 0.0047. The association test was statistically significant at alpha = 0.05. Statistical association alone should not be interpreted as causation.
cat(report_text(effect), "\n")
#> Bias-corrected Cramer's V is 0.171 with a 95% interval from 0.000 to 0.301. For this 2 x 2 table, the odds ratio is 2.228; its meaning depends on the row/column reference coding. Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
```

## 25. How to write the result

A good result paragraph separates evidence and interpretation. A
template is:

> Soil-testing status and technology adoption were evaluated using a
> contingency-table analysis. The global test indicated \[evidence
> for/no clear evidence for\] departure from independence. The magnitude
> of association, summarized by Cramer’s V, was \[estimate\] with a
> \[interval type\] 95% interval of \[lower, upper\]. Adjusted residuals
> with multiplicity control indicated that the strongest local
> departures occurred in \[cells\]. Because the data were observational,
> the association was interpreted as descriptive/inferential evidence of
> co-occurrence rather than a causal effect.

Replace bracketed elements with actual output. Do not force qualitative
labels such as “small” or “large” if field-specific benchmarks are
unavailable.

## 26. Common mistakes

### 26.1 Interpreting significance as strength

A very small p-value can accompany a small effect in a large sample.

### 26.2 Reporting Cramer’s V without its table dimensions

Context matters. Report the variables and category structure.

### 26.3 Reporting an odds ratio without reference categories

The reciprocal represents the reversed comparison.

### 26.4 Interpreting every residual above 1.96 without multiplicity correction

Post-hoc inspection of many cells inflates false-positive risk.

### 26.5 Treating a bootstrap interval as design-aware when rows were sampled IID

Complex survey samples require survey-resampling logic.

### 26.6 Comparing heterogeneous association-matrix coefficients numerically

The matrix mixes measures by design. Always inspect `am$measure`.

### 26.7 Letting a large effect imply causality

Magnitude does not identify a causal mechanism.

## 27. Reporting checklist

For effect-size-centered categorical reporting, document:

table variables and category orientation;

global test and test-selection rationale;

effect-size definition;

confidence interval method;

bootstrap `B` and seed when applicable;

odds-ratio numerator, denominator, event, and reference categories;

ordinal category order when directional effects are used;

residual type and multiplicity adjustment;

design-aware resampling if survey weights/strata/clusters exist;

distinction between screening and confirmatory pairwise analysis;

explicit avoidance of causal language unless the study design supports
it.

## 28. Function-selection guide

| Question | Function | Key output |
|----|----|----|
| Is there global association? | [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md) | test statistic and p-value |
| How large is nominal association? | [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md) | Cramer’s V, interval |
| What about a 2 x 2 comparison? | [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md) | V/phi/odds ratio |
| Which cells depart from independence? | [`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md) | adjusted/Pearson residuals, adjusted p-values |
| Which cells contribute most to chi-squared? | [`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md) | contribution |
| Are variables ordered? | [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md) / enhanced [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md) | gamma, Somers’ D, tau measures |
| How do I visualize local structure? | [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md) | residual/contribution plot |
| Which pairs in a large form deserve attention? | [`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md) | pairwise heterogeneous measure matrix |
| How do I return to a reportable pair? | [`drill_down()`](https://wep69.github.io/agriFormFlow/reference/drill_down.md) | detailed pair analysis |
| Does a probability sample require different uncertainty? | survey-aware [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md) | replicate/design-aware CI |

## 29. Practical importance versus statistical evidence

Effect sizes are most useful when interpreted on the decision scale of
the study. Suppose a statewide extension program reaches 100,000 farms.
A seemingly modest change in adoption probability could correspond to
thousands of farms, whereas a larger association in a niche practice
affecting only a few dozen farms may have different operational
importance.

Cramer’s V is standardized and useful for comparing the strength of
nominal association within context, but it does not translate directly
into an agronomic benefit. When the table is 2 x 2, supplementing V with
an odds ratio and the observed conditional proportions often makes the
result more interpretable.

A reporting hierarchy can be:

1.  conditional percentages in natural units;
2.  odds ratio for a directional 2 x 2 comparison when meaningful;
3.  Cramer’s V as a standardized nominal effect;
4.  uncertainty for the selected effect measures;
5.  adjusted residuals to explain the pattern.

## 30. Residual-review exercise

When a table has many cells, do not write one sentence for every
significant residual. Group the interpretation around substantive
contrasts. If three neighboring management categories all show excess
counts in the same region, a coherent regional management pattern may be
more informative than a list of three p-values.

At the same time, do not merge categories after seeing the residuals
solely to make the story simpler. Category definition belongs to the
instrument/audit stage; residuals describe the already-defined table.

## 31. Sensitivity note for bootstrap intervals

For publication-scale resampling, rerun the interval with a larger `B`
and compare endpoint stability. If the lower endpoint changes materially
between 999 and 9,999 replicates, Monte Carlo error may still be
important relative to the desired reporting precision. This is an
implementation-quality check, not a procedure for choosing the interval
with the preferred conclusion.

## 32. Effect-size interpretation exercise with two tables

Suppose two 3 x 3 tables produce the same Cramer’s V. In the first,
departure from independence is spread across many cells; in the second,
nearly all departure is concentrated in one rare but extreme category
combination. The global V can be identical while the substantive
narratives differ.

This is why an effect size should be paired with the observed table and
cell diagnostics. A standardized global magnitude compresses the table
by design. Residuals and contribution tables restore information about
**where** the magnitude originates.

## 33. Confidence-interval reporting precision

Do not report more decimal places than the interval can support. If a
bootstrap interval is `(0.127, 0.294)`, reporting V as `0.2017364`
creates spurious precision. Match numerical rounding to scientific use
and retain the full-precision object internally for reproducibility.

## 34. Final perspective

The most informative categorical result is rarely “chi-squared = …, p =
…”. A scientifically useful result describes **whether** a pattern
exists, **how large** it is, **which cells** produce it, **how
uncertain** the magnitude is, and **whether the study design permits
stronger interpretation**.

The recommended sequence is:

**global test -\> effect magnitude -\> uncertainty -\> cell
residuals/contributions -\> visualization -\> scientific
interpretation.**

For ordered responses, add direction-aware measures. For complex
surveys, replace IID uncertainty with design-aware uncertainty. For
large questionnaires, use the association map only to prioritize
transparent drill-down analyses.

The next vignette extends this reasoning to probability samples, where
weights, strata, clusters, calibration, domains, and replicate designs
change both estimation and uncertainty.

Agresti, Alan. 2018. *An Introduction to Categorical Data Analysis*. 3rd
ed. Wiley Series in Probability and Statistics. John Wiley & Sons.

Lumley, Thomas. 2004. “Analysis of Complex Survey Samples.” *Journal of
Statistical Software* 9 (8): 1–19.
<https://doi.org/10.18637/jss.v009.i08>.

Lumley, Thomas. 2010. *Complex Surveys: A Guide to Analysis Using r*.
John Wiley & Sons. <https://doi.org/10.1002/9780470580066>.
