# Complex Agricultural Surveys, Weights, Calibration, Domains, and Replicate Designs

## 1. Why the sampling design belongs inside the analysis

Agricultural surveys are rarely literal simple random samples. A study
may stratify farms by size, oversample a rare production system, select
municipalities before farms, use unequal inclusion probabilities, adjust
for nonresponse, or calibrate weights to known census margins. Those
decisions affect both what each sampled unit represents and how
uncertain an estimate should be.

The `survey` framework separates this design-based problem from ordinary
IID analysis ([Lumley 2004](#ref-lumley2004), [2010](#ref-lumley2010)).
Rao-Scott procedures adapt categorical chi-squared inference to
estimated population tables from complex samples ([Rao and Scott
1981](#ref-raoScott1981), [1984](#ref-raoScott1984)). `agriFormFlow`
wraps this machinery so that questionnaire semantics and the survey
design remain visible in the same workflow.

The central principle is:

> **Define the design before estimation. Do not fit an ordinary analysis
> and add weights afterward merely as a cosmetic correction.**

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  distinguish sampling weights from arbitrary analytical weights;
2.  create a design object with weights, strata, clusters, and optional
    FPC information;
3.  produce weighted categorical and quantitative summaries with
    uncertainty;
4.  conduct Rao-Scott association inference;
5.  compare naive and design-based results for teaching without
    selecting by p-value;
6.  understand how calibration, post-stratification, and raking modify
    weights;
7.  inspect weight dispersion and Kish effective sample size as
    diagnostics;
8.  define survey domains without rebuilding the design from a filtered
    data frame;
9.  convert a design to replicate-weight form when required;
10. understand why design-aware effect-size intervals differ from an IID
    bootstrap;
11. report enough design information for a survey result to be
    reproducible.

## 3. Teaching dataset and sampling structure

``` r

data(weighted_extension)
str(weighted_extension)
#> 'data.frame':    360 obs. of  8 variables:
#>  $ stratum          : Factor w/ 3 levels "commercial","medium",..: 3 2 1 3 3 3 3 2 3 2 ...
#>  $ psu              : Factor w/ 54 levels "commercial.1",..: 3 53 28 30 48 30 42 5 39 2 ...
#>  $ weight           : num  1.63 1.09 0.6 1.67 1.65 ...
#>  $ region           : Factor w/ 3 levels "Central","East",..: 1 2 1 1 3 3 2 1 3 2 ...
#>  $ extension_contact: Factor w/ 2 levels "no","yes": 2 2 2 2 2 2 2 2 1 2 ...
#>  $ soil_test        : Factor w/ 2 levels "no","yes": 1 2 1 1 2 2 1 2 2 2 ...
#>  $ adoption         : Factor w/ 2 levels "no","yes": 2 2 1 2 2 2 2 1 1 2 ...
#>  $ area_ha          : num  8.5 23.2 61.2 3.7 3.7 4.1 7.8 21.5 6.7 8.1 ...
head(weighted_extension)
#>       stratum            psu weight  region extension_contact soil_test
#> 1 smallholder  smallholder.1  1.630 Central               yes        no
#> 2      medium      medium.18  1.087    East               yes       yes
#> 3  commercial  commercial.10  0.600 Central               yes        no
#> 4 smallholder smallholder.10  1.674 Central               yes        no
#> 5 smallholder smallholder.16  1.648    West               yes       yes
#> 6 smallholder smallholder.10  1.479    West               yes       yes
#>   adoption area_ha
#> 1      yes     8.5
#> 2      yes    23.2
#> 3       no    61.2
#> 4      yes     3.7
#> 5      yes     3.7
#> 6      yes     4.1
```

The synthetic dataset contains 360 sampled farms with:

| Variable | Role |
|----|----|
| `stratum` | sampling stratum (`smallholder`, `medium`, `commercial`) |
| `psu` | primary sampling unit |
| `weight` | survey weight |
| `region` | geographic characteristic |
| `extension_contact` | categorical survey response |
| `soil_test` | categorical survey response |
| `adoption` | categorical survey response |
| `area_ha` | quantitative farm characteristic |

The weights range across sampled units rather than being constant. That
means a raw sample percentage and a population-weighted percentage need
not be identical.

## 4. What a survey weight means

In a probability sample, a base weight is commonly related to the
inverse inclusion probability. Later adjustments may account for
nonresponse or calibration. Conceptually, a sampled farm with weight 2
represents more target-population units than a sampled farm with weight
0.7.

A weight is therefore not equivalent to duplicating rows in a
spreadsheet. Variance estimation must account for how the sample was
selected, including clusters and strata.

If the study is a convenience sample, assigning numbers called “weights”
does not transform it into a probability sample. Design-based population
inference requires a defensible sampling mechanism.

## 5. Define the design once

``` r

des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)
des
#> agriFormFlow survey design
#> $weights
#> [1] "weight"
#> 
#> $strata
#> [1] "stratum"
#> 
#> $cluster
#> [1] "psu"
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> survey.design object created.
```

The wrapper stores both visible metadata and the underlying
`survey.design` object. Subsequent `agriFormFlow` functions can
recognize the object and select design-aware methods.

## 6. Inspect the design before using it

``` r

des$design
#> NULL
class(des$survey_design)
#> [1] "survey.design2" "survey.design"
```

A design declaration should be checked against the field protocol or
sampling documentation. A syntactically valid design object can still be
scientifically wrong if, for example, the wrong field is used as a PSU.

Questions to verify include:

- Were PSUs sampled before farms?
- Are strata mutually exclusive and exhaustive for the sampling frame?
- Do weights refer to the same analysis population?
- Were weights already calibrated by the data provider?
- Is finite-population information available and appropriate?

## 7. Weighted summaries and uncertainty

``` r

ss <- form_survey_summary(
  des,
  variables = c(
    "extension_contact",
    "soil_test",
    "adoption",
    "area_ha"
  )
)
ss
#> Design-aware survey summary
#>           variable category   estimate         se   conf_low  conf_high
#>  extension_contact       no  0.4182367 0.03372917  0.3521288  0.4843447
#>  extension_contact      yes  0.5817633 0.03372917  0.5156553  0.6478712
#>          soil_test       no  0.5400591 0.02682519  0.4874827  0.5926355
#>          soil_test      yes  0.4599409 0.02682519  0.4073645  0.5125173
#>           adoption       no  0.5023431 0.03186886  0.4398813  0.5648049
#>           adoption      yes  0.4976569 0.03186886  0.4351951  0.5601187
#>            area_ha     <NA> 15.2303810 0.84190187 13.5802836 16.8804783
```

For categorical variables, the result estimates weighted proportions
rather than raw sample fractions. For quantitative variables, the design
controls the standard error calculation.

A valid interpretation is population-oriented only if the weights and
design correspond to a probability sample and target population.

## 8. Raw sample summaries are still useful, but answer a different question

``` r

form_summary(
  weighted_extension,
  variables = c("extension_contact", "adoption", "area_ha")
)
#> Categorical summary
#>           variable category   n proportion  conf_low conf_high
#>  extension_contact       no 143  0.3972222 0.3466756 0.4477689
#>  extension_contact      yes 217  0.6027778 0.5522311 0.6533244
#>           adoption       no 175  0.4861111 0.4344815 0.5377408
#>           adoption      yes 185  0.5138889 0.4622592 0.5655185
#> 
#> Quantitative summary
#>  variable   n     mean      sd median  q1     q3 min   max
#>   area_ha 360 21.78972 29.1711   9.85 4.5 26.225 1.4 225.4

form_survey_summary(
  des,
  variables = c("extension_contact", "adoption", "area_ha")
)
#> Design-aware survey summary
#>           variable category   estimate         se   conf_low  conf_high
#>  extension_contact       no  0.4182367 0.03372917  0.3521288  0.4843447
#>  extension_contact      yes  0.5817633 0.03372917  0.5156553  0.6478712
#>           adoption       no  0.5023431 0.03186886  0.4398813  0.5648049
#>           adoption      yes  0.4976569 0.03186886  0.4351951  0.5601187
#>            area_ha     <NA> 15.2303810 0.84190187 13.5802836 16.8804783
```

The first output describes the achieved sample. The second estimates the
design-weighted population quantities. Both can be useful, but they
should not be confused.

## 9. Weighted contingency tables

``` r

tab <- assoc_table(
  des,
  "extension_contact",
  "adoption"
)
tab
#> Contingency table: extension_contact x adoption (n = 468.4)
#>                  adoption
#> extension_contact      no     yes
#>               no  131.878  64.022
#>               yes 103.417 169.078
#> Expected counts: min 97.49; 0.0% below 5
```

The cell estimates now represent the weighted design rather than simple
observed counts.

## 10. Rao-Scott categorical inference

``` r

test <- assoc_test(
  des,
  "extension_contact",
  "adoption",
  method = "auto"
)
test
#> Association test: rao_scott 
#> Reason: Complex survey design detected; second-order Rao-Scott F correction is used. 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 18.44, ndf = 1, ddf = 51, p-value = 7.862e-05
cat(paste(interpret(test), collapse = "\n"))
#> Method: rao_scott. Complex survey design detected; second-order Rao-Scott F correction is used.
#> p = 7.86e-05. The data provide evidence against the null association model at the 0.05 level.
#> Statistical association alone should not be interpreted as causation.
```

`method="auto"` recognizes the survey object and uses design-adjusted
categorical inference rather than ordinary Pearson chi-squared.
Rao-Scott adjustments account for the fact that cell proportions are
estimated under a complex sample ([Rao and Scott
1981](#ref-raoScott1981), [1984](#ref-raoScott1984)).

## 11. Teaching comparison: naive versus design-based

``` r

naive <- assoc_test(
  weighted_extension,
  "extension_contact",
  "adoption"
)

design_based <- assoc_test(
  des,
  "extension_contact",
  "adoption"
)

naive$p_value
#> [1] 4.164072e-07
design_based$p_value
#> [1] 7.861862e-05
```

The purpose of this comparison is educational. The appropriate analysis
is determined by the sampling design, not by which procedure gives the
more favorable p-value.

A smaller design-based p-value is not proof that weighting “improved”
the data; a larger p-value is not evidence that survey adjustment was
unnecessarily conservative.

## 12. Design-aware effect-size uncertainty

``` r

eff <- assoc_effect(
  tab,
  B = 49,
  seed = 100
)
eff
#> Cramer's V = 0.286 (95.0% CI 0.148 to 0.411; survey bootstrap replicate weights)
eff$ci_method
#> [1] "survey bootstrap replicate weights"
```

The point estimate is derived from the weighted table. The interval uses
survey replicate-weight logic rather than an ordinary IID multinomial
bootstrap.

This distinction matters because resampling individual rows
independently would ignore the cluster and stratum structure declared in
the design.

## 13. Questionnaire-wide association mapping under the design

``` r

am <- assoc_matrix(
  des,
  variables = c(
    "extension_contact",
    "soil_test",
    "adoption",
    "area_ha"
  )
)
am
#> Pairwise association effect matrix
#>                   extension_contact soil_test adoption area_ha
#> extension_contact             1.000     0.252    0.286      NA
#> soil_test                     0.252     1.000    0.179      NA
#> adoption                      0.286     0.179    1.000      NA
#> area_ha                          NA        NA       NA       1
am$measure
#>                   extension_contact                         
#> extension_contact "self"                                    
#> soil_test         "weighted Cramer's V"                     
#> adoption          "weighted Cramer's V"                     
#> area_ha           "mixed design-aware effect not summarized"
#>                   soil_test                                 
#> extension_contact "weighted Cramer's V"                     
#> soil_test         "self"                                    
#> adoption          "weighted Cramer's V"                     
#> area_ha           "mixed design-aware effect not summarized"
#>                   adoption                                  
#> extension_contact "weighted Cramer's V"                     
#> soil_test         "weighted Cramer's V"                     
#> adoption          "self"                                    
#> area_ha           "mixed design-aware effect not summarized"
#>                   area_ha                                   
#> extension_contact "mixed design-aware effect not summarized"
#> soil_test         "mixed design-aware effect not summarized"
#> adoption          "mixed design-aware effect not summarized"
#> area_ha           "self"
am$p_value
#>                   extension_contact    soil_test     adoption area_ha
#> extension_contact      0.000000e+00 0.0000299347 7.861862e-05      NA
#> soil_test              2.993470e-05 0.0000000000 2.471438e-03      NA
#> adoption               7.861862e-05 0.0024714378 0.000000e+00      NA
#> area_ha                          NA           NA           NA       0
```

Categorical pairs can receive weighted Cramer’s V and Rao-Scott
p-values. The package intentionally avoids inventing a generic
design-based mixed categorical/quantitative shortcut where the
statistical meaning would be unclear.

An association map remains exploratory. Use
[`drill_down()`](https://wep69.github.io/agriFormFlow/reference/drill_down.md)
or a direct pairwise analysis for final reporting.

## 14. Why calibration may be needed after base weighting

Base sampling weights can still produce a weighted sample that differs
from reliable known population totals. Calibration adjusts weights so
that selected auxiliary variables reproduce those totals.

Examples of defensible auxiliary information include:

- official counts of farms by region;
- census totals by farm-size category;
- known distributions of production-system classes;
- frame totals used in the original sample design.

Calibration is not justified by a desire to make the sample resemble a
preferred result. Population margins must be external and scientifically
defensible.

## 15. Post-stratification to known regional totals

Create a synthetic population margin:

``` r

region_pop <- data.frame(
  region = factor(
    c("Central", "East", "West"),
    levels = levels(weighted_extension$region)
  ),
  Freq = c(12000, 18000, 10000)
)
region_pop
#>    region  Freq
#> 1 Central 12000
#> 2    East 18000
#> 3    West 10000
```

Post-stratify:

``` r

cal <- form_survey_calibrate(
  des,
  region_pop,
  method = "poststratify"
)
cal
#> agriFormFlow survey design
#> $weights
#> [1] "weight"
#> 
#> $strata
#> [1] "stratum"
#> 
#> $cluster
#> [1] "psu"
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> $calibration
#> $calibration$method
#> [1] "poststratify"
#> 
#> $calibration$formula
#> [1] "~region"
#> 
#> $calibration$time
#> [1] "2026-12-20 15:59:09 UTC"
#> 
#> 
#> survey.design object created.
```

Inspect weights after calibration:

``` r

form_weight_diagnostics(cal)$summary
#>   raw_n sum_weights      min       q1   median     mean       q3      max
#> 1   360       40000 33.31576 74.31805 101.0293 111.1111 137.6089 240.8051
#>   cv_weights kish_ess ess_ratio kish_design_effect design_df
#> 1  0.4473545 300.1075  0.833632            1.19957        51
```

The calibrated design targets the supplied regional totals. It does not
claim that the margins are true merely because the function accepts
them.

## 16. Raking and general calibration

When several separate marginal tables are known rather than one
cross-classification, raking can iteratively align the design with those
margins.

A schematic example is shown without evaluation because real margins
should come from an external population source:

``` r

region_margin <- data.frame(
  region = factor(c("Central", "East", "West")),
  Freq = c(12000, 18000, 10000)
)

stratum_margin <- data.frame(
  stratum = factor(c("smallholder", "medium", "commercial")),
  Freq = c(23000, 12000, 5000)
)

raked <- form_survey_calibrate(
  des,
  population = list(region_margin, stratum_margin),
  sample_margins = list(~region, ~stratum),
  method = "rake"
)
```

General calibration methods (`linear`, `raking`, `logit`) expose the
corresponding
[`survey::calibrate()`](https://rdrr.io/pkg/survey/man/calibrate.html)
logic ([Lumley 2026](#ref-survey2026)). Use bounds when needed to
prevent implausibly extreme calibrated weights, but report those bounds
because they change the calibration solution.

## 17. Compare weight distributions before and after calibration

``` r

wd_base <- form_weight_diagnostics(des)
wd_cal <- form_weight_diagnostics(cal)

wd_base$summary
#>   raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#> 1   360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>   kish_ess ess_ratio kish_design_effect design_df
#> 1 326.5255 0.9070153           1.102517        51
wd_cal$summary
#>   raw_n sum_weights      min       q1   median     mean       q3      max
#> 1   360       40000 33.31576 74.31805 101.0293 111.1111 137.6089 240.8051
#>   cv_weights kish_ess ess_ratio kish_design_effect design_df
#> 1  0.4473545 300.1075  0.833632            1.19957        51
```

A calibration that greatly increases weight dispersion may improve
agreement with auxiliary totals while reducing precision for some
estimators. This is a real trade-off, not a software failure.

## 18. Weight diagnostics

``` r

wd <- form_weight_diagnostics(
  cal,
  trimming = c(.99, .975)
)
wd
#> Survey-weight diagnostics
#>  raw_n sum_weights      min       q1   median     mean       q3      max
#>    360       40000 33.31576 74.31805 101.0293 111.1111 137.6089 240.8051
#>  cv_weights kish_ess ess_ratio kish_design_effect design_df
#>   0.4473545 300.1075  0.833632            1.19957        51
#> Sensitivity only (weights not modified):
#>  upper_quantile      cap percent_capped kish_ess ess_ratio kish_design_effect
#>           0.990 235.7417       1.111111 300.2173 0.8339368           1.199132
#>           0.975 228.9809       2.500000 300.7868 0.8355188           1.196861
cat(paste(interpret(wd), collapse = "\n"))
#> The raw sample size is 360 and Kish effective sample size is 300.1 (83.4% of the raw n).
#> The weight CV is 0.447 and the weight-only Kish design effect is 1.200.
#> Trimming values are sensitivity diagnostics only; no weights were modified.
```

The output summarizes properties such as weight range, dispersion, and
Kish effective sample size.

## 19. Kish effective sample size is a diagnostic, not a replacement N

A familiar approximation based only on weights is

``` math
n_{eff} = \frac{(\sum_i w_i)^2}{\sum_i w_i^2}.
```

This quantity summarizes weight dispersion. It is useful for diagnosing
how unequal weights can reduce information relative to equal weighting.

It is **not** a universal effective sample size for every estimator.
Actual design effects also depend on clustering, stratification, the
outcome, and the estimator ([Lumley 2010](#ref-lumley2010)).

Do not replace the reported sample size with one Kish ESS number as if
it applied to every analysis.

## 20. Trimming is a sensitivity analysis unless explicitly applied

The trimming component of
[`form_weight_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_weight_diagnostics.md)
shows what weight distribution would look like under candidate cutoffs.
It does not silently modify the design.

This behavior is intentional. Trimming can reduce variance but introduce
bias if high weights correctly represent under-sampled population units.

A defensible workflow is:

1.  identify why extreme weights occur;
2.  inspect whether they result from design, nonresponse, or
    calibration;
3.  evaluate sensitivity to trimming;
4.  apply trimming only with a declared method;
5.  if trimmed weights no longer satisfy calibration totals, consider
    recalibration;
6.  report both the rule and its impact.

## 21. Domain analysis: subpopulations are not ordinary filtered samples

Suppose the scientific question concerns only East-region farms.

A common but risky approach is:

``` r

# Do not use this as the default design-based workflow:
east_data <- subset(weighted_extension, region == "East")
# then rebuild a new design as if East were the original sample
```

Instead, define a survey domain so that the parent sample design remains
available for variance estimation.

``` r

east <- form_domain(
  cal,
  ~ region == "East",
  label = "East-region farms"
)

east
#> agriFormFlow survey design
#> $weights
#> [1] "weight"
#> 
#> $strata
#> [1] "stratum"
#> 
#> $cluster
#> [1] "psu"
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> $calibration
#> $calibration$method
#> [1] "poststratify"
#> 
#> $calibration$formula
#> [1] "~region"
#> 
#> $calibration$time
#> [1] "2026-12-20 15:59:09 UTC"
#> 
#> 
#> $domain
#> $domain$label
#> [1] "East-region farms"
#> 
#> $domain$n
#> [1] 116
#> 
#> $domain$time
#> [1] "2026-12-20 15:59:09 UTC"
#> 
#> 
#> survey.design object created.
head(east$data)
#>        stratum            psu weight region extension_contact soil_test
#> 2       medium      medium.18  1.087   East               yes       yes
#> 7  smallholder smallholder.14  1.445   East               yes        no
#> 10      medium       medium.1  1.283   East               yes       yes
#> 11 smallholder smallholder.15  1.629   East                no        no
#> 14  commercial  commercial.15  0.632   East               yes        no
#> 18      medium      medium.10  1.294   East                no        no
#>    adoption area_ha
#> 2       yes    23.2
#> 7       yes     7.8
#> 10      yes     8.1
#> 11       no     5.9
#> 14      yes    55.9
#> 18       no    29.6
```

Survey summaries inside the domain:

``` r

form_survey_summary(
  east,
  c("extension_contact", "adoption", "area_ha")
)
#> Design-aware survey summary
#>           variable category   estimate         se   conf_low  conf_high
#>  extension_contact       no  0.4272710 0.05425819  0.3209269  0.5336151
#>  extension_contact      yes  0.5727290 0.05425819  0.4663849  0.6790731
#>           adoption       no  0.4977159 0.04095644  0.4174427  0.5779890
#>           adoption      yes  0.5022841 0.04095644  0.4220110  0.5825573
#>            area_ha     <NA> 15.4765410 1.37632731 12.7789891 18.1740930
```

The user-facing `$data` contains the domain records for clarity, while
the internal survey object retains the information required by the
`survey` framework.

## 22. Domain association example

``` r

assoc_test(
  east,
  "extension_contact",
  "adoption",
  method = "auto"
)
#> Association test: rao_scott 
#> Reason: Complex survey design detected; second-order Rao-Scott F correction is used. 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 7.2659, ndf = 1, ddf = 46, p-value = 0.009782
```

The inferential target is now the East-region subpopulation represented
within the parent survey design.

## 23. Replicate-weight designs

Some survey files arrive with replicate weights, and some estimators are
conveniently handled through a replicate-weight representation. `survey`
supports jackknife, BRR, Fay, bootstrap, and related schemes ([Lumley
2026](#ref-survey2026)).

Convert the design:

``` r

repdes <- form_replicate_design(
  des,
  type = "bootstrap",
  replicates = 30
)

class(repdes$survey_design)
#> [1] "svyrep.design"
form_weight_diagnostics(repdes)$summary
#>   raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#> 1   360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>   kish_ess ess_ratio kish_design_effect design_df
#> 1 326.5255 0.9070153           1.102517        29
```

The conversion changes the variance-estimation representation, not the
scientific definition of the target population.

## 24. When to use replicate weights

Replicate weights are especially useful when:

- the data provider supplies official replicate weights;
- a nonlinear estimator is easier to propagate through replicate
  estimates;
- a downstream procedure expects an `svyrep.design` object;
- the survey’s variance methodology is defined by replicate weights.

Do not generate replicate weights merely because they look more
advanced. Taylor linearization and replicate methods can both be valid
depending on the estimator and design.

## 25. BRR, jackknife, bootstrap, and Fay are not interchangeable labels

The replicate method should match the survey design. For example, BRR is
associated with stratified designs having appropriate PSU structure,
while jackknife and bootstrap schemes make different assumptions and
replicate constructions.

[`form_replicate_design()`](https://wep69.github.io/agriFormFlow/reference/form_replicate_design.md)
passes the declared method to
[`survey::as.svrepdesign()`](https://rdrr.io/pkg/survey/man/as.svrepdesign.html).
If the design does not support the requested conversion, the wrapper
should fail rather than silently substitute another method.

## 26. Calibration and replicate weights: order matters

If replicate weights are used for an estimator, calibration or
nonresponse adjustments may need to be propagated into each replicate
according to the survey’s weighting methodology. This is why survey
weighting is a workflow rather than a single numeric column.

For sophisticated official survey products, follow the variance
instructions supplied by the survey organization rather than
reconstructing replicate weights generically.

## 27. A complete design-aware workflow

``` r

library(agriFormFlow)
data(weighted_extension)

# 1. Define original design from sampling documentation.
des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

# 2. Inspect original weights.
wd0 <- form_weight_diagnostics(des)
print(wd0)
#> Survey-weight diagnostics
#>  raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#>    360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>  kish_ess ess_ratio kish_design_effect design_df
#>  326.5255 0.9070153           1.102517        51

# 3. Calibrate only to external population information.
region_pop <- data.frame(
  region = factor(
    c("Central", "East", "West"),
    levels = levels(weighted_extension$region)
  ),
  Freq = c(12000, 18000, 10000)
)

des_cal <- form_survey_calibrate(
  des,
  region_pop,
  method = "poststratify"
)

# 4. Check consequences for weight dispersion.
print(form_weight_diagnostics(des_cal))
#> Survey-weight diagnostics
#>  raw_n sum_weights      min       q1   median     mean       q3      max
#>    360       40000 33.31576 74.31805 101.0293 111.1111 137.6089 240.8051
#>  cv_weights kish_ess ess_ratio kish_design_effect design_df
#>   0.4473545 300.1075  0.833632            1.19957        51

# 5. Estimate population summaries.
summary_all <- form_survey_summary(
  des_cal,
  c("extension_contact", "soil_test", "adoption", "area_ha")
)
print(summary_all)
#> Design-aware survey summary
#>           variable category   estimate         se   conf_low  conf_high
#>  extension_contact       no  0.4186087 0.03560328  0.3488275  0.4883898
#>  extension_contact      yes  0.5813913 0.03560328  0.5116102  0.6511725
#>          soil_test       no  0.5381607 0.02706692  0.4851106  0.5912109
#>          soil_test      yes  0.4618393 0.02706692  0.4087891  0.5148894
#>           adoption       no  0.5014239 0.03148654  0.4397114  0.5631364
#>           adoption      yes  0.4985761 0.03148654  0.4368636  0.5602886
#>            area_ha     <NA> 15.3692587 0.85986618 13.6839519 17.0545654

# 6. Focal categorical analysis.
tab <- assoc_table(des_cal, "extension_contact", "adoption")
test <- assoc_test(des_cal, "extension_contact", "adoption")
effect <- assoc_effect(tab, B = 999, seed = 260822)

print(test)
#> Association test: rao_scott 
#> Reason: Complex survey design detected; second-order Rao-Scott F correction is used. 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 16.047, ndf = 1, ddf = 51, p-value = 0.0002013
print(effect)
#> Cramer's V = 0.284

# 7. Domain analysis without rebuilding a filtered design.
east <- form_domain(des_cal, ~ region == "East")
print(form_survey_summary(east, c("adoption", "area_ha")))
#> Design-aware survey summary
#>  variable category   estimate         se   conf_low  conf_high
#>  adoption       no  0.4977159 0.04095644  0.4174427  0.5779890
#>  adoption      yes  0.5022841 0.04095644  0.4220110  0.5825573
#>   area_ha     <NA> 15.4765410 1.37632731 12.7789891 18.1740930
```

## 28. How to report a complex-survey categorical analysis

A methods paragraph should identify the design, weighting, calibration,
and inferential procedure. For example:

> Analyses incorporated the survey weights, sampling strata, and primary
> sampling units specified in the study design. Weighted proportions and
> means were estimated using design-based variance calculations.
> Categorical associations were evaluated using Rao-Scott
> design-adjusted tests. Where auxiliary population margins were
> available, weights were post-stratified to those external totals;
> weight dispersion was inspected before and after calibration. Domain
> analyses retained the parent survey design rather than treating
> filtered subpopulations as independent simple random samples.

For replicate-weight analyses, add the replicate method and
number/source of replicates.

## 29. Common mistakes

### 29.1 Adding weights to an ordinary chi-squared table

Weighted counts alone do not provide design-correct inference. Use a
survey design object and Rao-Scott procedure.

### 29.2 Calling a convenience sample “weighted” and treating it as representative

Weights require a defensible link to inclusion probabilities, response
adjustment, or external calibration.

### 29.3 Calibrating to sample margins

Calibration gains meaning from external population information.
Reproducing the sample itself adds no population knowledge.

### 29.4 Automatically trimming high weights

An extreme weight may correctly represent a rare population segment.
Investigate before changing it.

### 29.5 Filtering a domain and rebuilding the design

This can lose parent-design information required for variance
estimation.

### 29.6 Treating Kish ESS as the exact information content of every estimate

It is a weight-dispersion summary, not a universal estimator-specific
design effect.

### 29.7 Generating replicate weights without checking design compatibility

The replicate scheme should follow the survey design or provider
documentation.

### 29.8 Comparing naive and survey p-values to choose the preferred conclusion

The design determines the inferential framework.

## 30. Reporting checklist

Before reporting a complex survey result, document:

target population and sampling frame;

primary sampling units;

strata;

base or final survey weights;

finite-population corrections, if used;

nonresponse adjustment, if known;

calibration/post-stratification/raking margins and their external
source;

calibration bounds, if used;

weight range and diagnostic review;

domain definitions;

categorical test as Rao-Scott/design adjusted;

effect-size interval method;

replicate-weight method and replicate count if applicable;

software and package versions;

clear distinction between sample summaries and population-weighted
estimates.

## 31. Function-selection guide

| Survey task | Function | Main purpose |
|----|----|----|
| declare design | [`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md) | attach weights/strata/cluster/FPC |
| summarize population variables | [`form_survey_summary()`](https://wep69.github.io/agriFormFlow/reference/form_survey_summary.md) | weighted estimates and intervals |
| weighted table | [`assoc_table()`](https://wep69.github.io/agriFormFlow/reference/assoc_table.md) on design | population table estimate |
| categorical test | [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md) on design | Rao-Scott inference |
| effect magnitude | [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md) on design table | weighted V + design-aware uncertainty |
| inspect weight dispersion | [`form_weight_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_weight_diagnostics.md) | min/max/CV/ESS/sensitivity |
| post-stratify/rake/calibrate | [`form_survey_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_survey_calibrate.md) | align with external population information |
| analyze subpopulation | [`form_domain()`](https://wep69.github.io/agriFormFlow/reference/form_domain.md) | preserve parent-design variance logic |
| replicate-weight representation | [`form_replicate_design()`](https://wep69.github.io/agriFormFlow/reference/form_replicate_design.md) | BRR/JK/bootstrap/Fay etc. |
| survey-wide association screen | [`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md) on design | design-aware categorical pairs |

## 32. Design reconstruction exercise

Suppose a study selected 12 municipalities, then sampled farms within
each municipality, with separate sampling fractions for small, medium,
and commercial farms. The final data file contains one row per farm and
a survey weight.

A common error is to declare only `weights="weight"`. That uses unequal
representation but omits the multistage dependence created by selecting
farms within the same municipality. If municipality is the PSU and
farm-size class is the stratum, both should appear in the design
declaration when consistent with the actual sampling protocol.

This example illustrates why a `survey.design` object is not simply a
convenient container for weights. It encodes the sample-selection
structure needed for variance estimation.

## 33. Calibration source-quality checklist

Before calling
[`form_survey_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_survey_calibrate.md),
verify that the population information:

- refers to the same target population and time period;
- uses definitions compatible with the survey variables;
- comes from an external defensible source;
- contains categories present in the sample or is handled under a
  documented partial-calibration rule;
- is expressed as totals or margins in the format expected by the
  backend;
- does not inadvertently double count overlapping groups.

A perfectly converged raking algorithm can still calibrate to the wrong
population if the margin definitions are inconsistent.

## 34. Design-based reporting exercise

For a table comparing extension contact with adoption, the minimum
useful report is not “weighted chi-square p \< 0.05.” It should state
that the estimate incorporated weights, strata, and PSUs; identify any
calibration; name the Rao-Scott adjustment; and report the weighted
effect magnitude with design-aware uncertainty.

This information tells the reader which population the result represents
and why its precision differs from an unweighted analysis.

## 35. Final perspective

Complex survey analysis is not an optional correction added at the end
of a questionnaire workflow. The sampling design determines who each row
represents and how much independent information the sample contains.

The recommended sequence is:

**sampling documentation -\> original design -\> weight diagnostics -\>
calibration only to defensible external margins -\> population estimates
-\> design-adjusted association -\> domain analysis -\> replicate-weight
representation when required.**

Every step should be auditable. A well-designed analysis can then
explain why its weighted population result differs from the raw sample
without treating either result as an inconvenience.

Continue to `v06-correspondence-analysis.Rmd` for geometric exploration
of contingency tables, and to `v12-agronomic-case-studies.Rmd` for an
integrated extension-survey example combining design-aware inference
with substantive reporting.

## 36. Voluntary samples and external reference information

An opt-in questionnaire is not a probability survey. Document the target
population, participation mechanism, reference source, timing and
comparable measurement. For known joint cells, use
[`form_nonprob_poststrat()`](https://wep69.github.io/agriFormFlow/reference/form_nonprob_poststrat.md);
for known auxiliary totals use
[`form_nonprob_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_nonprob_calibrate.md).
Neither route reports design-based standard errors for voluntary
responses.

``` r

d <- data.frame(adoption=c(0,0,1,1), region=c("A","A","A","B"))
np <- form_nonprob_poststrat(d,"adoption","region",c(A=30,B=70),caps=c(.5,.9))
np$estimates
#>               method estimate se lower upper
#> 1         unweighted      0.5 NA    NA    NA
#> 2 poststratification      0.8 NA    NA    NA
np$balance
#>   variable category        kind target  raw adjusted    raw_smd adjusted_smd
#> 1   region        A categorical    0.3 0.75      0.3  0.9819805            0
#> 2   region        B categorical    0.7 0.25      0.7 -0.9819805            0
#>   target_outside_range
#> 1                    0
#> 2                    0
np$weight_summary
#>   n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 4          4      0 1.923077 0.4807692                     2.08
#>   max_weight_share
#> 1              0.7
form_effective_n(c(1, 1, 2, 3))$summary
#>   n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 4          4      0 3.266667 0.8166667                  1.22449
#>   max_weight_share
#> 1        0.4285714
```

With known model-matrix totals, calibration can reproduce the same two
cell totals. This optional example needs `survey`; it is not a
probability design and reports no design-based standard error.

``` r

d <- data.frame(adoption=c(0,0,1,1), region=factor(c("A","A","A","B")))
form_nonprob_calibrate(d, "adoption", ~region,
  c("(Intercept)"=100, regionB=70), method="raking")
#> $estimates
#>               method estimate se lower upper
#> 1         unweighted      0.5 NA    NA    NA
#> 2 calibration_raking      0.8 NA    NA    NA
#> 
#> $balance
#>          term target raw adjusted      residual
#> 1 (Intercept)    100 100      100  1.442423e-06
#> 2     regionB     70  25       70 -1.421085e-14
#> 
#> $weight_summary
#>   n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 4          4      0 1.923077 0.4807692                     2.08
#>   max_weight_share
#> 1              0.7
#> 
#> $sensitivity
#> NULL
#> 
#> $weights
#> [1] 10 10 10 70
#> 
#> $metadata
#> $metadata$method
#> [1] "raking"
#> 
#> $metadata$outcome
#> [1] "adoption"
#> 
#> $metadata$target_N
#> [1] 100
#> 
#> $metadata$tolerance
#> [1] 1e-06
#> 
#> $metadata$scope
#> [1] "calibration point estimates; no design-based inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_nonprob"
```

These numbers are synthetic. The adjustment targets the declared cell
totals, not unobserved selection within cells. Weight capping changes
the estimator and need not preserve balance; it is a sensitivity
exercise only.

When a genuine probability reference design is available, the optional
`nonprobsvy` engine (version 0.3.0 or newer) supplies IPW, mass
imputation and doubly robust estimates. The latter requires the
identification assumptions and correct specification of at least one of
the two relevant nuisance models ([Chen et al. 2020](#ref-chen2020)).
Marginal balance is not evidence of joint positivity. Inspect propensity
distributions, reference support, coding and model adequacy. The
optional engine’s intervals are not validated locally by this source
update.

``` r

# ref is a genuine survey.design2 object with the target survey design.
# Both sources must have harmonized covariates and substantive complete values.
np_dr <- form_nonprob(voluntary, ref, "adoption", c("age", "area"),
                      method="dr", family="binomial", seed=123)
form_table(np_dr, language="pt-BR")
form_plot_nonprob(np_dr, "balance")
```

The specialized engine is described by Chrostowski et al.
([2026](#ref-chrostowski2026)).

Chen, Yilin, Pengfei Li, and Changbao Wu. 2020. “Doubly Robust Inference
With Nonprobability Survey Samples.” *Journal of the American
Statistical Association*, ahead of print.
<https://doi.org/10.1080/01621459.2019.1677241>.

Chrostowski, Łukasz, Piotr Chlebicki, and Maciej Beręsewicz. 2026.
“nonprobsvy: An R Package for Modern Methods for Non-Probability
Surveys.” *Journal of Statistical Software*, ahead of print.
<https://doi.org/10.18637/jss.v117.i02>.

Lumley, Thomas. 2004. “Analysis of Complex Survey Samples.” *Journal of
Statistical Software* 9 (8): 1–19.
<https://doi.org/10.18637/jss.v009.i08>.

Lumley, Thomas. 2010. *Complex Surveys: A Guide to Analysis Using r*.
John Wiley & Sons. <https://doi.org/10.1002/9780470580066>.

Lumley, Thomas. 2026. *Survey: Analysis of Complex Survey Samples*.
<https://doi.org/10.32614/CRAN.package.survey>.

Rao, J. N. K., and A. J. Scott. 1981. “The Analysis of Categorical Data
from Complex Sample Surveys: Chi-Squared Tests for Goodness of Fit and
Independence in Two-Way Tables.” *Journal of the American Statistical
Association* 76 (374): 221–30.
<https://doi.org/10.1080/01621459.1981.10477633>.

Rao, J. N. K., and A. J. Scott. 1984. “On Chi-Squared Tests for Multiway
Contingency Tables with Cell Proportions Estimated from Survey Data.”
*The Annals of Statistics* 12 (1): 46–60.
<https://doi.org/10.1214/aos/1176346391>.
