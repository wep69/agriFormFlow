# Integrated Agronomic Case Studies: From Form Audit to Reproducible Interpretation

## 1. Why this integrated tutorial exists

Method-specific vignettes are useful when the analyst already knows what
structure must be analyzed. Real agricultural projects rarely arrive in
that form. A researcher instead receives a questionnaire export and asks
a broader question: which producers use soil testing, whether extension
access is associated with adoption, whether response profiles differ
among regions, how much weights change population estimates, or whether
a set of management responses can be summarized into farmer typologies.

The purpose of this vignette is to connect those decisions into complete
workflows. It follows the same instructional principle as the package as
a whole:

> **Start with the instrument and analytical population, preserve the
> sampling and response structure, describe before testing, use geometry
> only when it answers the question, quantify uncertainty, and separate
> association from causality.**

The examples use the package’s synthetic teaching datasets. Their
numerical results illustrate software behavior and reasoning. They are
not field evidence and should not be cited as empirical agronomic
findings.

## 2. Learning objectives

After working through the case studies, the reader should be able to:

1.  translate an agronomic research question into a transparent
    `agriFormFlow` workflow;
2.  decide when pairwise categorical inference is sufficient and when
    MCA adds useful structure;
3.  combine global tests, effect sizes, residuals, and visual
    diagnostics without duplicating interpretation;
4.  incorporate sampling weights, strata, clusters, calibration, and
    domains when required;
5.  integrate qualitative and quantitative farm characteristics through
    mixed-data methods;
6.  preserve semantic nonresponse and multiple-response dependence in a
    realistic form analysis;
7.  use advanced MCA only when category order, passive information, or
    predefined groups require it;
8.  build exploratory typologies after constructing a defensible factor
    space;
9.  generate deterministic interpretation and reproducible report
    output;
10. recognize where `agriFormFlow` should stop and a different modeling
    framework should begin.

## 3. An analysis map for the case studies

| Case | Agronomic question | Main methods |
|----|----|----|
| 1 | Is soil-testing frequency associated with fertilizer planning? | contingency table, test, V, residuals |
| 2 | Which categories jointly characterize technology-adoption profiles? | MCA, diagnostics, dimension description, stability |
| 3 | Does extension/adoption inference change under a complex probability design? | survey design, Rao-Scott, calibration, domains |
| 4 | How do qualitative and quantitative farm characteristics align? | FAMD/PCAmix, MFA |
| 5 | How should semantic nonresponse, checkbox practices, and Likert blocks be handled? | missing metadata, MRCV, Likert, scale reliability |
| 6 | Do predefined regions organize the categorical management space? | between-class MCA; ordered MCA sensitivity |
| 7 | Can respondent profiles be summarized as exploratory farmer typologies? | MCA factor space + Ward/k-means sensitivity |
| 8 | How can the complete result become an auditable report? | [`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md), [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md), [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md) |

## Part I. Focused categorical inference

## 4. Case study 1: soil testing and fertilizer planning

### 4.1 Scientific question

A soil-management survey asks whether farms that test soils regularly
are more likely to base fertilizer planning on soil information rather
than on a fixed or empirical plan.

The scientific question is associative:

> **Are soil-testing frequency and fertilizer-planning strategy
> associated in the surveyed farms?**

It is not, by itself, a causal question. Farmers who test soils may also
differ in farm size, market access, technical assistance, capital, or
production intensity.

### 4.2 Load and audit the data

``` r

data(soil_practices)
str(soil_practices)
#> 'data.frame':    220 obs. of  7 variables:
#>  $ region            : Factor w/ 3 levels "Dry interior",..: 1 3 2 2 2 1 3 1 2 1 ...
#>  $ soil_testing      : Factor w/ 2 levels "annual_or_biennial",..: 2 2 1 1 1 1 1 1 1 1 ...
#>  $ fertilizer_plan   : Factor w/ 2 levels "fixed_or_empirical",..: 2 1 2 2 2 2 1 1 2 1 ...
#>  $ liming            : Factor w/ 2 levels "guided","occasional_or_none": 1 1 2 2 1 1 1 1 1 1 ...
#>  $ cover_crop        : Factor w/ 2 levels "no","yes": 2 2 1 2 2 2 2 2 2 1 ...
#>  $ no_till           : Factor w/ 2 levels "no","yes": 2 1 1 2 2 2 2 1 2 2 ...
#>  $ erosion_perception: Ord.factor w/ 3 levels "low"<"moderate"<..: 2 3 1 3 2 2 3 1 3 1 ...

form_audit(soil_practices)
#> agriFormFlow data audit
#>  Rows: 220 | Variables: 7 | Duplicate rows: 76
#>            variable    type n_nonmissing missing_n missing_pct unique_n
#>              region nominal          220         0           0        3
#>        soil_testing  binary          220         0           0        2
#>     fertilizer_plan  binary          220         0           0        2
#>              liming  binary          220         0           0        2
#>          cover_crop  binary          220         0           0        2
#>             no_till  binary          220         0           0        2
#>  erosion_perception ordinal          220         0           0        3
#>  protected_n unlabelled_na_n
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
form_summary(
  soil_practices,
  variables = c("soil_testing", "fertilizer_plan", "region")
)
#> Categorical summary
#>         variable           category   n proportion  conf_low conf_high
#>     soil_testing annual_or_biennial 108  0.4909091 0.4248496 0.5569685
#>     soil_testing      rare_or_never 112  0.5090909 0.4430315 0.5751504
#>  fertilizer_plan fixed_or_empirical 107  0.4863636 0.4203178 0.5524094
#>  fertilizer_plan         soil_based 113  0.5136364 0.4475906 0.5796822
#>           region       Dry interior  77  0.3500000 0.2869729 0.4130271
#>           region       Humid upland  72  0.3272727 0.2652699 0.3892755
#>           region         Transition  71  0.3227273 0.2609489 0.3845056
```

Before testing, confirm that the two response variables have the
intended binary categories and no semantic missing codes.

### 4.3 Plan the analysis

``` r

form_plan(
  soil_practices,
  variables = c("soil_testing", "fertilizer_plan"),
  outcome = "fertilizer_plan",
  goal = "association"
)
#> agriFormFlow analysis plan
#> Goal: association 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                                      CA
#>                                                                                                                                       reason
#>                     Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                   Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality.
```

The plan reinforces that a two-way contingency workflow is appropriate.

### 4.4 Construct and inspect the table

``` r

t1 <- assoc_table(
  soil_practices,
  "soil_testing",
  "fertilizer_plan"
)
t1
#> Contingency table: soil_testing x fertilizer_plan (n = 220.0)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial                 40         68
#>   rare_or_never                      67         45
#> Expected counts: min 52.53; 0.0% below 5
round(t1$expected, 2)
#>                    fixed_or_empirical soil_based
#> annual_or_biennial              52.53      55.47
#> rare_or_never                   54.47      57.53
round(t1$row_percent, 3)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial              0.370      0.630
#>   rare_or_never                   0.598      0.402
```

The row percentages answer the descriptive question: within each
soil-testing group, how is fertilizer planning distributed?

### 4.5 Global inference, magnitude, and local cells

``` r

a1 <- assoc_test(t1, method = "auto")
e1 <- assoc_effect(t1, B = 499, seed = 1201)
r1 <- assoc_residuals(t1, p_adjust = "BH")

a1
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 11.426, df = 1, p-value = 0.0007244
e1
#> Cramer's V = 0.218 (95.0% CI 0.059 to 0.353; multinomial bootstrap)
#> Odds ratio = 0.397
r1[order(abs(r1$residual), decreasing = TRUE), ]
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

A good interpretation separates three statements:

1.  the global test evaluates independence;
2.  Cramer’s V quantifies the magnitude of association;
3.  adjusted residuals identify cell combinations that contribute to the
    departure.

These components should not be compressed into “soil testing
significantly affected fertilizer planning.” The observational design
does not support the verb “affected.”

### 4.6 Visualize the same statistical structure

``` r

autoplot_form(t1, type = "residual")
```

![](v12-agronomic-case-studies_files/figure-html/case1-plot-1.png)

A residual plot is useful because it visualizes the same model
represented in the numerical residual table. It should not introduce a
separate interpretation.

### 4.7 Reporting template

A defensible paragraph is:

> Soil-testing frequency and fertilizer-planning strategy were
> cross-tabulated and evaluated using a contingency-table procedure
> selected from the observed table structure. Association magnitude was
> summarized by Cramer’s V with bootstrap uncertainty.
> Multiplicity-adjusted residuals were inspected to identify the
> category combinations contributing most strongly to departure from
> independence. Because the data were observational, the relationship
> was interpreted as an association rather than a causal effect.

Insert actual estimates, interval limits, and cell descriptions from the
output.

## Part II. Multivariate categorical structure

## 5. Case study 2: technology-adoption profiles

### 5.1 Scientific question

A farm-adoption survey contains region, farm size, extension source,
adoption status, soil testing, and irrigation. Pairwise tests can study
each combination separately, but the substantive question is
multivariate:

> **Which categories jointly characterize major respondent profiles
> across farm context, technical assistance, management, and adoption?**

MCA is appropriate because all selected active variables are categorical
([Le Roux and Rouanet 2010](#ref-lerouxRouanet2010)).

### 5.2 Audit and select active variables

``` r

data(farmer_adoption)

vars <- c(
  "region",
  "farm_size",
  "extension",
  "adoption",
  "soil_test",
  "irrigation"
)

form_audit(farmer_adoption)
#> agriFormFlow data audit
#>  Rows: 240 | Variables: 8 | Duplicate rows: 0
#>    variable         type n_nonmissing missing_n missing_pct unique_n
#>      region      nominal          240         0           0        3
#>   farm_size      ordinal          240         0           0        3
#>   extension      nominal          240         0           0        4
#>    adoption       binary          240         0           0        2
#>   soil_test       binary          240         0           0        2
#>  irrigation      nominal          240         0           0        3
#>     area_ha quantitative          240         0           0      163
#>  yield_t_ha quantitative          240         0           0      153
#>  protected_n unlabelled_na_n
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
form_sparse_categories(
  farmer_adoption,
  variables = vars,
  min_n = 10,
  min_prop = 0.02,
  action = "flag"
)
#> Sparse-category audit | action: flag 
#> 0 flagged category rows
```

Variables are selected because they answer the profile question, not
simply because they are available in the data frame.

### 5.3 Plan a dimensional analysis

``` r

form_plan(
  farmer_adoption,
  variables = vars,
  goal = "dimension"
)
#> agriFormFlow analysis plan
#> Goal: dimension 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                               MCA (adjusted by default)
#>                                                                                                                                                   reason
#>                                 Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                               Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.
```

### 5.4 Fit adjusted MCA

``` r

m2 <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "adjusted",
  nd = 3
)
m2
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value     Percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
```

The adjusted MCA option uses a method-specific inertia treatment rather
than interpreting raw indicator inertia as if it were PCA variance
([Nenadić and Greenacre 2007](#ref-nenadic2007)).

### 5.5 Diagnose dimensions before plotting

``` r

d2 <- mca_diagnostics(m2, axes = 1:2)
d2$eigen
#> NULL
d2$category_contrib
#>                               Dim1         Dim2
#> region:Coastal zone   0.0006297297 1.101646e-01
#> region:Highland       0.0051380806 1.155620e-03
#> region:Interior       0.0109545481 8.115701e-02
#> farm_size:small       0.0435310405 6.082235e-02
#> farm_size:medium      0.0004700250 8.556760e-02
#> farm_size:large       0.1672106341 2.608877e-03
#> extension:cooperative 0.0617235942 4.800550e-02
#> extension:none        0.1922471894 3.241127e-02
#> extension:private     0.0001205695 2.957999e-01
#> extension:public      0.0200637902 1.093783e-02
#> adoption:no           0.0736494836 6.195632e-04
#> adoption:yes          0.0623187938 5.242458e-04
#> soil_test:no          0.2088892739 2.377208e-02
#> soil_test:yes         0.0895239745 1.018803e-02
#> irrigation:drip       0.0068128551 1.522161e-01
#> irrigation:rainfed    0.0281829978 9.031917e-05
#> irrigation:sprinkler  0.0285334200 8.395913e-02
d2$category_cos2
#>                               Dim1         Dim2
#> region:Coastal zone   0.0086277784 0.6053666494
#> region:Highland       0.1477681632 0.0133298958
#> region:Interior       0.1785767138 0.5306256507
#> farm_size:small       0.4473620156 0.2507004471
#> farm_size:medium      0.0103982455 0.7592421133
#> farm_size:large       0.7598336731 0.0047548850
#> extension:cooperative 0.5157728886 0.1608904117
#> extension:none        0.6915725368 0.0467633553
#> extension:private     0.0006409505 0.6306910958
#> extension:public      0.1899171279 0.0415254423
#> adoption:no           0.8690091167 0.0029320546
#> adoption:yes          0.8690091167 0.0029320546
#> soil_test:no          0.6288357251 0.0287025238
#> soil_test:yes         0.6288357251 0.0287025238
#> irrigation:drip       0.0596830057 0.5348279326
#> irrigation:rainfed    0.7218294975 0.0009278104
#> irrigation:sprinkler  0.3253333684 0.3839498840
```

The first questions are:

- which categories define each axis?
- are those categories adequately represented on the displayed plane?
- do their positive and negative coordinates create a coherent agronomic
  contrast?

### 5.6 Describe dimensions algorithmically

``` r

desc2 <- mca_dimdesc(
  m2,
  axes = 1:2,
  top = 8,
  engine = "native"
)

desc2$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average p_value
#> 1                 0.1176471          TRUE      NA
#> 2                 0.2352941          TRUE      NA
#> 3                 0.1764706          TRUE      NA
#> 4                 0.1176471         FALSE      NA
#> 5                 0.1764706         FALSE      NA
#> 6                 0.1764706         FALSE      NA
#> 7                 0.2352941          TRUE      NA
#> 8                 0.1764706          TRUE      NA
#> 9                 0.1764706          TRUE      NA
#> 10                0.1764706         FALSE      NA
#> 11                0.1176471         FALSE      NA
#> 12                0.1176471         FALSE      NA
desc2$categories
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  soil_test          yes         soil_test:yes active 168
#> 3          1  extension         none        extension:none active  49
#> 4          1  farm_size        large       farm_size:large active  39
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  farm_size        small       farm_size:small active 129
#> 8          1  extension  cooperative extension:cooperative active  54
#> 9          2  extension      private     extension:private active  50
#> 10         2 irrigation         drip       irrigation:drip active  41
#> 11         2     region Coastal zone   region:Coastal zone active  71
#> 12         2  farm_size        small       farm_size:small active 129
#> 13         2  farm_size       medium      farm_size:medium active  72
#> 14         2     region     Interior       region:Interior active  75
#> 15         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 16         2  extension  cooperative extension:cooperative active  54
#>    proportion       mass  coordinate contribution      cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.6288357            NA
#> 2   0.7000000 0.11666667  0.09780738   0.08952397 0.6288357            NA
#> 3   0.2041667 0.03402778 -0.26539244   0.19224719 0.6915725            NA
#> 4   0.1625000 0.02708333  0.27743180   0.16721063 0.7598337            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.8690091            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.8690091            NA
#> 7   0.5375000 0.08958333 -0.07783255   0.04353104 0.4473620            NA
#> 8   0.2250000 0.03750000  0.14324693   0.06172359 0.5157729            NA
#> 9   0.2083333 0.03472222  0.20638897   0.29579985 0.6306911            NA
#> 10  0.1708333 0.02847222  0.16349743   0.15221615 0.5348279            NA
#> 11  0.2958333 0.04930556 -0.10569739   0.11016455 0.6053666            NA
#> 12  0.5375000 0.08958333  0.05826520   0.06082235 0.2507004            NA
#> 13  0.3000000 0.05000000 -0.09250409   0.08556760 0.7592421            NA
#> 14  0.3125000 0.05208333  0.08826833   0.08115701 0.5306257            NA
#> 15  0.2833333 0.04722222 -0.09428704   0.08395913 0.3839499            NA
#> 16  0.2250000 0.03750000 -0.08000574   0.04800550 0.1608904            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA       0.2275035  10.542159  FALSE          TRUE
#> 3              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 4              NA       0.6453164   8.623033  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA      -0.1810413  -5.920579  FALSE         FALSE
#> 8              NA       0.3331976   5.446221  FALSE          TRUE
#> 9              NA       0.6584473  10.994241  FALSE          TRUE
#> 10             NA       0.5216095   7.706318  FALSE          TRUE
#> 11             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 12             NA       0.1858848   6.522487  FALSE          TRUE
#> 13             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 14             NA       0.2816044   6.179654  FALSE          TRUE
#> 15             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 16             NA      -0.2552441  -4.476433  FALSE         FALSE
```

This helps prevent an axis from being named solely from one visually
extreme point.

### 5.7 Plot only after diagnostics

``` r

autoplot_form(m2)
```

![](v12-agronomic-case-studies_files/figure-html/case2-map-1.png)

The map is a compressed visualization of the diagnostic tables. Visual
proximity alone is not a universal association coefficient ([Greenacre
2017](#ref-greenacre2017)).

### 5.8 Assess stability

``` r

st2 <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 49,
  seed = 1202
)

head(st2$summary)
#>              category dimension        mean        se      lower     upper  n
#> 1 region:Coastal zone         1 -0.07361912 0.3599027 -0.6690798 0.4677798 49
#> 2 region:Coastal zone         2 -0.46952526 0.3164475 -0.8547967 0.1541406 49
#> 3     region:Highland         1 -0.08753949 0.2009571 -0.3933150 0.3396453 49
#> 4     region:Highland         2 -0.01165357 0.3215203 -0.5457781 0.5833595 49
#> 5     region:Interior         1  0.17979275 0.3743989 -0.4653633 0.6814089 49
#> 6     region:Interior         2  0.47325490 0.3623451 -0.2940855 0.9385641 49
head(st2$regions)
#>                 point  n      center1     center2     axis1     axis2     angle
#> 1 region:Coastal zone 49 -0.073619120 -0.46952526 0.9153876 0.7335660 152.98441
#> 2     region:Highland 49 -0.087539488 -0.01165357 0.7870628 0.4917920  89.07472
#> 3     region:Interior 49  0.179792746  0.47325490 1.0004585 0.7909342 139.07480
#> 4     farm_size:small 49  0.348546437  0.34688800 0.6339148 0.3152768 117.17931
#> 5    farm_size:medium 49  0.005323363 -0.49540565 0.8587097 0.6892577 121.34109
#> 6     farm_size:large 49 -1.206968396 -0.21197604 1.5217471 0.5383269  93.62420
```

If a rare category has a broad bootstrap region, avoid making a
fine-grained interpretation based on its exact plotted position.

### 5.9 Reporting template

> An adjusted multiple correspondence analysis was fitted to six
> categorical variables describing farm context, extension, management,
> and adoption. Dimensions were interpreted using category
> contributions, squared-cosine representation quality, and an
> independent dimension-description routine. Bootstrap resampling was
> used to assess coordinate stability. The MCA was interpreted as an
> exploratory joint response structure rather than as evidence of causal
> pathways among questionnaire variables.

## Part III. Probability-sample inference

## 6. Case study 3: extension and adoption under a complex survey design

### 6.1 Scientific question

An extension survey was sampled using strata, PSUs, and unequal weights.
The question is:

> **In the target population represented by the sampling design, is
> extension contact associated with adoption?**

The raw sample is not the inferential target. Design-based methods are
required ([Lumley 2010](#ref-lumley2010)).

### 6.2 Define the design

``` r

data(weighted_extension)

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

### 6.3 Inspect weights before interpreting precision

``` r

wd0 <- form_weight_diagnostics(des)
wd0
#> Survey-weight diagnostics
#>  raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#>    360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>  kish_ess ess_ratio kish_design_effect design_df
#>  326.5255 0.9070153           1.102517        51
```

Weight diagnostics describe how unequal representation can reduce
effective information. Kish ESS is a weight-dispersion diagnostic, not a
universal sample size for every estimator.

### 6.4 Population-weighted summaries

``` r

form_survey_summary(
  des,
  variables = c("extension_contact", "soil_test", "adoption", "area_ha")
)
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

These estimates target the weighted population implied by the design.

### 6.5 Rao-Scott association

``` r

t3 <- assoc_table(
  des,
  "extension_contact",
  "adoption"
)

a3 <- assoc_test(
  des,
  "extension_contact",
  "adoption",
  method = "auto"
)

e3 <- assoc_effect(
  t3,
  B = 49,
  seed = 1203
)

a3
#> Association test: rao_scott 
#> Reason: Complex survey design detected; second-order Rao-Scott F correction is used. 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 18.44, ndf = 1, ddf = 51, p-value = 7.862e-05
e3
#> Cramer's V = 0.286 (95.0% CI 0.121 to 0.404; survey bootstrap replicate weights)
```

Rao-Scott adjustments adapt categorical inference to complex survey cell
estimates ([Rao and Scott 1981](#ref-raoScott1981),
[1984](#ref-raoScott1984)). The effect-size interval uses design-aware
resampling rather than an ordinary row bootstrap.

### 6.6 Demonstrate why the naive result is not the target

``` r

naive3 <- assoc_test(
  weighted_extension,
  "extension_contact",
  "adoption"
)

naive3$p_value
#> [1] 4.164072e-07
a3$p_value
#> [1] 7.861862e-05
```

The comparison is pedagogical. The correct inferential framework comes
from the design, not from whichever p-value is smaller.

### 6.7 Calibrate to external population information

Assume defensible known region totals for the teaching example:

``` r

region_pop <- data.frame(
  region = factor(
    c("Central", "East", "West"),
    levels = levels(weighted_extension$region)
  ),
  Freq = c(12000, 18000, 10000)
)

cal3 <- form_survey_calibrate(
  des,
  region_pop,
  method = "poststratify"
)

form_weight_diagnostics(cal3)$summary
#>   raw_n sum_weights      min       q1   median     mean       q3      max
#> 1   360       40000 33.31576 74.31805 101.0293 111.1111 137.6089 240.8051
#>   cv_weights kish_ess ess_ratio kish_design_effect design_df
#> 1  0.4473545 300.1075  0.833632            1.19957        51
```

Calibration is justified only by external population information, not by
a desire to adjust the result toward a preferred pattern.

### 6.8 Domain analysis

Estimate adoption among East-region farms while preserving parent-design
variance logic:

``` r

east3 <- form_domain(
  cal3,
  ~ region == "East",
  label = "East-region farms"
)

form_survey_summary(
  east3,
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

Filtering the data first and rebuilding the design would answer a subtly
different variance-estimation problem.

### 6.9 Reporting template

> Analyses incorporated sampling weights, strata, and primary sampling
> units. Weighted proportions and categorical associations were
> estimated using the declared design, with Rao-Scott adjustment for
> contingency-table inference. Weights were post-stratified to external
> regional totals and inspected for dispersion before interpretation.
> Subpopulation estimates were obtained as survey domains so that
> parent-design information remained available for variance estimation.

## Part IV. Mixed qualitative and quantitative farm information

## 7. Case study 4: production structure, market access, and performance

### 7.1 Scientific question

A farm survey records both qualitative and quantitative characteristics.
The question is:

> **Which joint contrasts connect production system, farm scale,
> irrigation, market access, credit, yield, and gross-margin
> performance?**

Arbitrary numeric coding of categories would be inappropriate.
FAMD/PCAmix provides a mixed-data factor representation ([Lê et al.
2008](#ref-le2008); [Chavent et al. 2022](#ref-chavent2022)).

### 7.2 Inspect the data

``` r

data(mixed_farm_survey)
str(mixed_farm_survey)
#> 'data.frame':    200 obs. of  9 variables:
#>  $ production_system : Factor w/ 3 levels "irrigated horticulture",..: 2 1 2 3 2 2 3 3 3 3 ...
#>  $ region            : Factor w/ 3 levels "Central","North",..: 3 2 3 3 3 3 1 2 2 2 ...
#>  $ area_ha           : num  22.5 30.1 12.6 38.1 9 4.7 29.9 7 8.4 51 ...
#>  $ labor_units       : num  3 4 4 4 1 3 3 5 3 4 ...
#>  $ irrigation        : Factor w/ 3 levels "drip","none",..: 2 1 2 3 2 2 3 3 2 2 ...
#>  $ market            : Factor w/ 3 levels "cooperative",..: 2 1 2 2 1 2 1 2 2 3 ...
#>  $ credit            : Factor w/ 3 levels "none","private",..: 1 1 2 1 1 2 1 1 3 3 ...
#>  $ yield_index       : num  95.2 109.9 115 69.3 96.9 ...
#>  $ gross_margin_index: num  114.1 114.6 139.6 102 96.7 ...

form_summary(
  mixed_farm_survey,
  variables = names(mixed_farm_survey)
)
#> Categorical summary
#>           variable               category   n proportion  conf_low conf_high
#>  production_system irrigated horticulture  52      0.260 0.1992095 0.3207905
#>  production_system          mixed farming  78      0.390 0.3224025 0.4575975
#>  production_system         rainfed grains  70      0.350 0.2838966 0.4161034
#>             region                Central  65      0.325 0.2600878 0.3899122
#>             region                  North  69      0.345 0.2791185 0.4108815
#>             region                  South  66      0.330 0.2648330 0.3951670
#>         irrigation                   drip  32      0.160 0.1091919 0.2108081
#>         irrigation                   none 114      0.570 0.5013873 0.6386127
#>         irrigation              sprinkler  54      0.270 0.2084715 0.3315285
#>             market            cooperative  58      0.290 0.2271129 0.3528871
#>             market                  local  81      0.405 0.3369671 0.4730329
#>             market              wholesale  61      0.305 0.2411920 0.3688080
#>             credit                   none  77      0.385 0.3175626 0.4524374
#>             credit                private  45      0.225 0.1671271 0.2828729
#>             credit                 public  78      0.390 0.3224025 0.4575975
#> 
#> Quantitative summary
#>            variable   n     mean        sd median      q1      q3  min   max
#>             area_ha 200  25.9285 25.654849  19.30  11.875  30.300  2.3 227.1
#>         labor_units 200   3.4750  1.206921   3.00   3.000   4.000  1.0   7.0
#>         yield_index 200 107.0580 16.085551 106.35  96.200 118.225 61.1 145.9
#>  gross_margin_index 200 113.0590 13.175934 112.60 104.150 121.200 78.6 155.6
```

### 7.3 Fit FAMD

``` r

mx <- mixed_fit(
  mixed_farm_survey,
  variables = c(
    "production_system",
    "region",
    "area_ha",
    "labor_units",
    "irrigation",
    "market",
    "credit",
    "yield_index",
    "gross_margin_index"
  ),
  nd = 3,
  backend = "FactoMineR"
)
mx
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
cat(paste(interpret(mx), collapse = "\n"))
#> Mixed-data factor analysis used FactoMineR::FAMD with 4 quantitative and 5 categorical variables.
#> Interpret dimensions from variable/category contributions and representation quality, not from axis position alone.
```

The interpretation should combine quantitative and categorical
information rather than treating the axis as a PCA of numeric variables
with categories added afterward.

### 7.4 Compare a focused scientific subset

``` r

mx_focus <- mixed_fit(
  mixed_farm_survey,
  variables = c(
    "production_system",
    "area_ha",
    "labor_units",
    "irrigation",
    "yield_index",
    "gross_margin_index"
  ),
  nd = 2,
  backend = "FactoMineR"
)
mx_focus
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, irrigation
```

If the substantive axis changes substantially when region, market, and
credit are removed, the original geometry should be described as a
broader socioeconomic/production profile rather than a pure
farm-structure axis.

### 7.5 Thematic blocks through MFA

``` r

groups4 <- list(
  structure = c(
    "area_ha", "labor_units",
    "yield_index", "gross_margin_index"
  ),
  management = c(
    "production_system", "region",
    "irrigation", "market", "credit"
  )
)

mfa4 <- mfa_fit(
  mixed_farm_survey,
  groups = groups4,
  types = c("s", "n"),
  nd = 2
)
mfa4
#> Multiple factor analysis
#> Groups: structure, management 
#>        eigenvalue percentage of variance cumulative percentage of variance
#> comp 1   1.479912               17.91708                          17.91708
#> comp 2   0.963500               11.66496                          29.58204
```

MFA is preferable when the thematic blocks themselves are part of the
scientific design and should be balanced.

## Part V. Questionnaire structures that ordinary tables mishandle

## 8. Case study 5: semantic missingness, checkbox practices, and Likert blocks

### 8.1 Semantic missingness

``` r

data(missing_questionnaire)

rules5 <- list(
  soil_advice = list(dont_know = "DK", not_applicable = "NAP", refused = "REF"),
  irrigation_need = list(dont_know = "DK", not_applicable = "NAP"),
  credit_access = list(dont_know = "DK", refused = "REF"),
  climate_concern = list(dont_know = "DK")
)

meta5 <- form_missing(
  missing_questionnaire,
  rules5,
  strategy = "metadata"
)

form_audit(meta5)$semantic_missing
#>           variable         reason Freq
#> 1  climate_concern      dont_know   21
#> 2    credit_access      dont_know   14
#> 3  irrigation_need      dont_know   19
#> 4      soil_advice      dont_know   16
#> 7  irrigation_need not_applicable   14
#> 8      soil_advice not_applicable   12
#> 10   credit_access        refused   10
#> 12     soil_advice        refused    6
```

The important result is not merely fewer visible special codes. The
reason for missingness remains auditable.

### 8.2 Passive information for MCA

``` r

pass5 <- form_missing(
  missing_questionnaire,
  rules5,
  strategy = "passive"
)
pass5$passive_categories
#> [1] "soil_advice:[dont_know]"          "soil_advice:[not_applicable]"    
#> [3] "soil_advice:[refused]"            "irrigation_need:[dont_know]"     
#> [5] "irrigation_need:[not_applicable]" "credit_access:[dont_know]"       
#> [7] "credit_access:[refused]"          "climate_concern:[dont_know]"
```

This supports specific MCA when nonresponse categories should remain
visible without defining respondent distances.

### 8.3 Multiple-response conservation practices

``` r

set.seed(1250)
practices5 <- data.frame(
  region = factor(sample(c("Coast", "Plateau", "Valley"), 150, TRUE)),
  mulching = rbinom(150, 1, .55),
  cover_crop = rbinom(150, 1, .40),
  compost = rbinom(150, 1, .35),
  minimum_tillage = rbinom(150, 1, .30)
)
```

Describe the response block:

``` r

form_multiselect(
  practices5,
  columns = c("mulching", "cover_crop", "compost", "minimum_tillage")
)
#> Multiple-response item
#> Respondents: 150 | Selections: 237 
#>        mulching      cover_crop         compost minimum_tillage 
#>              80              64              49              44
```

Inferential comparison across regions:

``` r

mr5 <- form_multiselect_assoc(
  practices5,
  responses = c("mulching", "cover_crop", "compost", "minimum_tillage"),
  group = "region",
  B = 99
)
mr5
#> Multiple-response association | single_vs_multiple 
#> Rao-Scott adjusted chi-square = 4.968, df = 7.72, p = 0.736
```

This retains within-respondent dependence rather than pretending the
four checkbox options arose from independent samples ([Bilder and
Loughin 2004](#ref-bilderLoughin2004); [Koziol and Bilder
2014](#ref-koziolBilder2014)).

### 8.4 Likert block

``` r

set.seed(1251)
lev5 <- c("very low", "low", "moderate", "high", "very high")

att5 <- data.frame(
  soil_confidence = ordered(sample(lev5, 100, TRUE), levels = lev5),
  fertilizer_confidence = ordered(sample(lev5, 100, TRUE), levels = lev5),
  irrigation_confidence = ordered(sample(lev5, 100, TRUE), levels = lev5)
)

lk5 <- form_likert(
  att5,
  c("soil_confidence", "fertilizer_confidence", "irrigation_confidence")
)
lk5
#> Ordinal/Likert block
#> Items: soil_confidence, fertilizer_confidence, irrigation_confidence 
#>                   item   n median_category median_score IQR
#>        soil_confidence 100        moderate            3   2
#>  fertilizer_confidence 100        moderate            3   3
#>  irrigation_confidence 100        moderate            3   2
```

The primary summary respects the ordered category distribution rather
than assuming equal interval distances.

### 8.5 Reliability only if the scale was planned

``` r

form_scale(
  att5,
  c("soil_confidence", "fertilizer_confidence", "irrigation_confidence")
)
#> Scale reliability diagnostics (psych::alpha)
#> Raw alpha: -0.070 | Standardized alpha: -0.069
#> Reliability does not by itself establish unidimensionality or construct validity.
```

Alpha is a consistency diagnostic, not proof that these items form a
valid agronomic construct ([Cronbach 1951](#ref-cronbach1951)).

## Part VI. Advanced categorical geometry

## 9. Case study 6: predefined regions and ordered management intensity

### 9.1 Between-class MCA

Suppose the researcher wants to know how much of the categorical
management space is structured between regions that were defined before
analysis.

``` r

bc6 <- mca_between(
  farmer_adoption,
  active = c(
    "farm_size",
    "extension",
    "adoption",
    "soil_test",
    "irrigation"
  ),
  group = "region"
)

bc6
#> Between-class MCA | GDAtools::bcMCA 
#> Group: region | Between-class inertia ratio: 2.24%
bc6$between_ratio
#> [1] 0.02241186
bc6$group_coord
#>                    Dim 1       Dim 2
#> Coastal zone  0.12969767 -0.04041466
#> Highland     -0.01496123  0.08010450
#> Interior     -0.10402905 -0.06213844
```

The between-class ratio is descriptive. It does not prove that region
causes the response profile or that region can be predicted perfectly
from the categories.

### 9.2 Ordered MCA for frequency items

Create a teaching block of ordered management frequencies:

``` r

set.seed(1260)
lev6 <- c("never", "sometimes", "often")

ord6 <- data.frame(
  soil_testing = ordered(sample(lev6, 120, TRUE), levels = lev6),
  scouting = ordered(sample(lev6, 120, TRUE), levels = lev6),
  record_keeping = ordered(sample(lev6, 120, TRUE), levels = lev6)
)
```

``` r

om6 <- mca_ordered(ord6, nd = 2)
om6
#> Ordered MCA | MCAvariants::MCAvariants(catype='omca') 
#> Active: soil_testing, scouting, record_keeping 
#>  dimension adjusted_inertia percent cumulative
#>          1            0.019    69.3       69.3
#>          2            0.004    15.8       85.1
#>          3            0.004    14.9      100.0
head(om6$categories$coord)
#>                                Dim1        Dim2
#> soil_testing:never      0.128583708  0.09873508
#> soil_testing:sometimes -0.014287079 -0.01097056
#> soil_testing:often     -0.157157866 -0.12067621
#> scouting:never         -0.292241367 -0.41247931
#> scouting:sometimes     -0.002415218 -0.00340892
#> scouting:often          0.287410931  0.40566147
```

The ordered method is justified because order was declared before
analysis. If the categories were irrigation systems or market channels,
ordered MCA would be inappropriate.

## Part VII. Exploratory profiles

## 10. Case study 7: farmer typologies after MCA

### 10.1 Build a factor space wider than the displayed map

``` r

m7 <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 5
)
```

### 10.2 Inspect candidate cluster counts

``` r

typ_candidates <- form_typology(
  m7,
  dims = 1:3,
  k = NULL,
  k_range = 2:6,
  method = "ward",
  seed = 1270
)
typ_candidates$k_diagnostics
#> NULL
```

### 10.3 Fit an interpretable three-group solution

``` r

typ7 <- form_typology(
  m7,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 1270
)

typ7$cluster_sizes
#> NULL
head(typ7$profiles, 20)
#>    cluster variable_value proportion  variable
#> 1        1   Coastal zone 0.39130435    region
#> 2        2   Coastal zone 0.38461538    region
#> 3        3   Coastal zone 0.10389610    region
#> 4        1       Highland 0.26086957    region
#> 5        2       Highland 0.39316239    region
#> 6        3       Highland 0.46753247    region
#> 7        1       Interior 0.34782609    region
#> 8        2       Interior 0.22222222    region
#> 9        3       Interior 0.42857143    region
#> 10       1          small 0.69565217 farm_size
#> 11       2          small 0.42735043 farm_size
#> 12       3          small 0.61038961 farm_size
#> 13       1         medium 0.30434783 farm_size
#> 14       2         medium 0.35042735 farm_size
#> 15       3         medium 0.22077922 farm_size
#> 16       1          large 0.00000000 farm_size
#> 17       2          large 0.22222222 farm_size
#> 18       3          large 0.16883117 farm_size
#> 19       1    cooperative 0.02173913 extension
#> 20       2    cooperative 0.35042735 extension
```

The profiles, not the cluster numbers, should determine names.

### 10.4 Algorithm sensitivity

``` r

typ7_km <- form_typology(
  m7,
  dims = 1:3,
  k = 3,
  method = "kmeans",
  seed = 1270
)

table(
  ward = typ7$cluster,
  kmeans = typ7_km$cluster
)
#>     kmeans
#> ward   1   2   3
#>    1  45   0   1
#>    2  15   1 101
#>    3  12  49  16
```

Agreement supports broad descriptive profiles; disagreement should be
reported as instability rather than hidden.

## Part VIII. One reproducible package-level workflow

## 11. Case study 8: complete automated analysis object

The earlier cases used lower-level functions to expose every decision.
[`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md)
is useful when a standard workflow should be orchestrated reproducibly.

``` r

all8 <- form_analysis(
  farmer_adoption,
  outcome = "adoption",
  mca_variables = vars,
  mca_method = "indicator",
  effect_B = 49,
  seed = 1280
)
all8
#> agriFormFlow integrated analysis
#> Variables: region, farm_size, extension, adoption, soil_test, irrigation, area_ha, yield_t_ha 
#> agriFormFlow analysis plan
#> Goal: explore 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                           FAMD / PCAmix
#>                                                                                                                      reason
#>    Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>  Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>                                                     The selected form contains both categorical and quantitative variables.
#> Focal association analyses: 5 
#> Multiple correspondence analysis
#> Method: indicator | Engine: ca::mjca 
#>    Dimension     Value   Percent
#> 1          1 0.2597119 14.166103
#> 2          2 0.2255931 12.305077
#> 3          3 0.1993328 10.872701
#> 4          4 0.1708074  9.316765
#> 5          5 0.1657238  9.039482
#> 6          6 0.1625630  8.867072
#> 7          7 0.1530939  8.350576
#> 8          8 0.1495761  8.158696
#> 9          9 0.1254116  6.840632
#> 10        10 0.1179575  6.434048
#> 11        11 0.1035622  5.648847
```

Generate deterministic interpretation:

``` r

cat(paste(interpret(all8), collapse = "\n"))
#> Integrated agriFormFlow analysis.
#> The analysis goal is 'explore'.
#> quality: form_audit. Rationale: Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#> association: Pearson/exact/permutation selected by table diagnostics. Rationale: Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#> dimension: FAMD / PCAmix. Rationale: The selected form contains both categorical and quantitative variables.
#> A pairwise effect-size map was computed.
#> MCA engine: ca::mjca.
#> MCA method: indicator.
#> Dimension 1: 14.2% of method-specific inertia.
#> Dimension 1, largest active category contributors: soil_test:no (CTR 20.9%; cos² 0.465); extension:none (CTR 19.2%; cos² 0.376); farm_size:large (CTR 16.7%; cos² 0.311); soil_test:yes (CTR 9.0%; cos² 0.465); adoption:no (CTR 7.4%; cos² 0.212).
#> Possible descriptive axis contrast (not a confirmed construct): soil_test:no, extension:none, adoption:no versus farm_size:large, soil_test:yes.
#> Dimension 1, largest variable contributions: soil_test (CTR 29.8%); extension (CTR 27.4%); farm_size (CTR 21.1%); adoption (CTR 13.6%); irrigation (CTR 6.4%).
#> Dimension 1, largest absolute descriptive v-tests: soil_test:no (10.542); soil_test:yes (-10.542); extension:none (9.485); farm_size:large (-8.623); adoption:no (7.116).
#> Dimension 1, largest individual contribution share: 2.3% (cos-squared 0.746); descriptive only.
#> Dimension 1, strongest descriptive eta-squared associations: soil_test (η² 0.465; active); extension (η² 0.427; active); farm_size (η² 0.329; active); adoption (η² 0.212; active); irrigation (η² 0.099; active).
#> Dimension 2: 12.3% of method-specific inertia.
#> Dimension 2, largest active category contributors: extension:private (CTR 29.6%; cos² 0.506); irrigation:drip (CTR 15.2%; cos² 0.248); region:Coastal zone (CTR 11.0%; cos² 0.212); farm_size:medium (CTR 8.6%; cos² 0.165); irrigation:sprinkler (CTR 8.4%; cos² 0.159).
#> Dimension 2: some listed contributors have cos-squared below 0.20; interpret positions cautiously.
#> Possible descriptive axis contrast (not a confirmed construct): extension:private, irrigation:drip versus region:Coastal zone.
#> Dimension 2, largest variable contributions: extension (CTR 38.7%); irrigation (CTR 23.6%); region (CTR 19.2%); farm_size (CTR 14.9%); soil_test (CTR 3.4%).
#> Dimension 2, largest absolute descriptive v-tests: extension:private (10.994); irrigation:drip (7.706); region:Coastal zone (-7.114); farm_size:small (6.522); farm_size:medium (-6.288).
#> Dimension 2, largest individual contribution share: 3.0% (cos-squared 0.756); descriptive only.
#> Dimension 2, strongest descriptive eta-squared associations: extension (η² 0.524; active); irrigation (η² 0.320; active); region (η² 0.261; active); farm_size (η² 0.202; active); soil_test (η² 0.046; active).
#> Raw indicator inertia may understate cross-variable structure; adjusted inertia uses different denominators.
#> V-tests describe standardized group means; axes were estimated from the data, so these are not confirmatory p-values.
#> 6 respondents were flagged by selected-axis distance; this is descriptive and removes no observations.
#> Rankings reflect the stored filters. Use contribution and cos-squared jointly. Inspect rare categories and possible arch effects; axis names are tentative hypotheses, not confirmed constructs.
#> Exploratory structure is not causal evidence; population generalization depends on sampling design.
```

The integrated object stores the audit, planning information, summaries,
pairwise association structure, focal analyses, dimensional result, and
settings.

## 12. When the integrated workflow is appropriate

[`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md)
is useful when:

- the questionnaire has already been prepared and audited;
- the focal outcome and MCA variable set are clear;
- the standard association + dimensional workflow matches the question;
- reproducible defaults are desirable.

Use lower-level functions instead when the problem requires:

- paired responses;
- stratified association;
- ordered association;
- complex survey design/calibration;
- multiple-response inference;
- ordered or between-class MCA;
- specialized missingness handling.

Automation should never erase the structure that makes the method valid.

## 13. Add advanced results to a report

[`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md)
can append additional analysis objects through `extras`.

``` r

form_report(
  all8,
  output_file = "agriFormFlow_integrated_case.html",
  format = "html",
  title = "Integrated agricultural questionnaire analysis",
  plots = TRUE,
  extras = list(
    between_region = bc6,
    typology = typ7
  )
)
```

This keeps advanced analyses visible without forcing them into the
default integrated object.

## 14. Cross-case interpretation principles

Across all eight cases, several principles recur.

### 14.1 Description precedes inference

Observed distributions and tables establish what was actually recorded.
Tests operate on that structure; they do not replace it.

### 14.2 The measurement scale determines the method

Nominal, ordered, quantitative, checkbox, and semantic-missing responses
require different treatment.

### 14.3 Sampling design can matter more than the choice among ordinary tests

A probability-weighted clustered sample is a different inferential
problem from a simple random sample ([Lumley 2010](#ref-lumley2010)).

### 14.4 Geometry is exploratory structure, not causality

CA/MCA/FAMD reveal response configurations. They do not establish causal
pathways.

### 14.5 Stability matters when interpretation depends on positions or groups

Bootstrap regions, alternative variable sets, retained dimensions, and
clustering algorithms are all ways to ask whether the narrative is
robust.

### 14.6 Advanced methods should solve a stated problem

Ordered MCA is not “better MCA.” Between-class MCA is not “better
clustering.” Calibration is not “better weighting.” Each extension
changes the question or assumptions.

## 15. A complete project workflow

A reusable project sequence is:

``` text
01. Archive raw questionnaire export
        |
02. Build dictionary and provenance
        |
03. Declare nominal / ordered / numeric roles
        |
04. Audit rare levels, missing codes, schema changes
        |
05. Define sampling design if applicable
        |
06. Produce descriptive summaries
        |
07. Answer focal pairwise questions
        |
08. Quantify effect + uncertainty + residual structure
        |
09. Use CA/MCA/FAMD only for multivariate questions
        |
10. Assess permutation / bootstrap / sensitivity
        |
11. Build typologies only if grouping is useful
        |
12. Generate report with all decisions recorded
```

## 16. Minimum manuscript reporting by method

| Method | Essential reporting elements |
|----|----|
| Contingency table | variables, observed percentages, expected-count considerations, test |
| Effect size | coefficient definition, estimate, interval, bootstrap settings |
| Residuals | residual type, multiplicity adjustment, cells interpreted |
| Survey | weights, strata, PSUs, calibration, domain/replicate method |
| CA | table, scaling/backend, inertia, contribution, cos2, stability |
| MCA | active/supplementary variables, variant, contributions, cos2, dimension description |
| Ordered MCA | explicit order and backend constraints |
| Between-class MCA | predefined group, between ratio, descriptive interpretation |
| FAMD/PCAmix | variable types, backend, retained dimensions, mixed contributors |
| MFA | groups, group types, rationale for block structure |
| Multiple response | options, respondent denominator, dependence-aware method |
| Likert/scale | ordered levels, distributions, a priori scale rationale |
| Typology | factor space, dimensions, k, algorithm, profiles, sensitivity |

## 17. Common cross-case mistakes

### 17.1 Treating storage class as measurement scale

Numeric category codes do not become quantitative measurements.

### 17.2 Using the most significant available method

Method choice should precede the result.

### 17.3 Interpreting effect size without uncertainty

A point estimate alone can overstate precision.

### 17.4 Calling an MCA axis a causal pathway

The geometry describes association structure.

### 17.5 Filtering a complex survey and rebuilding the design

Use domain analysis.

### 17.6 Imputing “not applicable”

Structural skip information should not be invented.

### 17.7 Treating checkbox selections as independent respondents

Use multiple-response methods.

### 17.8 Treating alpha as proof of a valid scale

Reliability is only one measurement property.

### 17.9 Calling clusters natural farmer types

They are algorithmic exploratory summaries unless independently
validated.

### 17.10 Selecting an advanced variant by the prettiest figure

Choose geometry from the question before plotting.

## 18. Reproducibility checklist for an agronomic questionnaire project

Before finalizing the analysis, confirm:

raw data are archived unchanged;

questionnaire/codebook is stored with the project;

variable dictionary includes question meaning and units;

all recodes are scripted;

semantic missing codes are documented;

sparse categories were reviewed;

repeated waves were schema-compared;

survey design is declared before analysis;

random procedures have fixed seeds;

bootstrap/permutation counts are adequate for final inference;

every map is accompanied by numerical diagnostics;

every cluster is described using original variables;

causal language matches the study design;

package versions and optional backends are recorded;

final reports can be regenerated from the analytical objects.

## 19. A single starter-to-report script

``` r

library(agriFormFlow)

data(farmer_adoption)
d <- farmer_adoption

# 1. Audit.
aud <- form_audit(d)
print(aud)

# 2. Plan focal association.
plan <- form_plan(
  d,
  variables = c("extension", "adoption"),
  outcome = "adoption",
  goal = "association"
)
print(plan)

# 3. Describe.
form_summary(d, c("extension", "adoption"))

# 4. Focal pair.
tab <- assoc_table(d, "extension", "adoption")
test <- assoc_test(tab)
effect <- assoc_effect(tab, B = 1999, seed = 260822)
res <- assoc_residuals(tab, p_adjust = "BH")

# 5. Multivariate categorical profile.
vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

m <- mca_fit(d, active = vars, method = "adjusted", nd = 3)
diag <- mca_diagnostics(m, axes = 1:2)
desc <- mca_dimdesc(m, axes = 1:2, top = 8)
stab <- mca_stability(
  d,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 260822
)

# 6. Optional exploratory typology.
typ <- form_typology(
  m,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 260822
)

# 7. Standard integrated object.
analysis <- form_analysis(
  d,
  outcome = "adoption",
  mca_variables = vars,
  mca_method = "adjusted",
  effect_B = 999,
  seed = 260822
)

# 8. Report.
form_report(
  analysis,
  output_file = "agriFormFlow_project_report.html",
  format = "html",
  title = "Agricultural questionnaire analysis",
  plots = TRUE,
  extras = list(
    mca_stability = stab,
    typology = typ
  )
)
```

## 20. Case study 9: repeated survey waves and schema drift

Agricultural extension programs are often evaluated through
questionnaires repeated annually or every few years. Pooling those waves
is tempting, but questionnaire drift can create artificial trends.
Suppose Wave 1 recorded irrigation as `rainfed`, `sprinkler`, and
`drip`, while Wave 2 added `subsurface_drip` and changed cultivated area
from hectares to square metres in one export pipeline.

The first analysis is not a trend model. It is a schema comparison.

``` r

wave1 <- data.frame(
  irrigation = factor(c("rainfed", "sprinkler", "drip")),
  area_ha = c(8, 12, 4),
  soil_test = factor(c("no", "yes", "yes"))
)

wave2 <- data.frame(
  irrigation = factor(c("rainfed", "subsurface_drip", "drip")),
  area_m2 = c(80000, 120000, 40000),
  soil_test = factor(c("no", "yes", "yes"))
)

schema_change <- form_schema_diff(wave1, wave2)
schema_change
#> Questionnaire schema difference
#> Added variables: area_m2 
#> Removed variables: area_ha 
#> Type changes: 0 | Level changes: 2 | Metadata changes: 0
```

The output identifies structural changes, but the researcher must decide
their scientific meaning. `area_ha` and `area_m2` may represent the same
construct in different units; they still require explicit harmonization.
`subsurface_drip` may be a genuinely new technology that should not be
collapsed simply to preserve old categories.

A longitudinal reporting note should distinguish at least three kinds of
change:

- **technical change:** file name, storage class, or unit changed while
  construct remained stable;
- **instrument change:** response options or wording changed;
- **population/design change:** sampling frame, strata, weights, or
  recruitment changed.

Only after these are resolved should wave comparisons be interpreted as
temporal change rather than measurement change.

## 21. Case study 10: calibration and domain-specific inference

Suppose the achieved sample underrepresents farms in one region relative
to defensible external population totals. Calibration can reduce that
discrepancy when the auxiliary margins refer to the same target
population and use compatible definitions.

``` r

data(weighted_extension)

d0 <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

region_population <- data.frame(
  region = factor(
    c("Central", "East", "West"),
    levels = levels(weighted_extension$region)
  ),
  Freq = c(12000, 18000, 10000)
)

d_cal <- form_survey_calibrate(
  d0,
  population = region_population,
  method = "poststratify"
)

form_weight_diagnostics(d_cal)$summary
#>   raw_n sum_weights      min       q1   median     mean       q3      max
#> 1   360       40000 33.31576 74.31805 101.0293 111.1111 137.6089 240.8051
#>   cv_weights kish_ess ess_ratio kish_design_effect design_df
#> 1  0.4473545 300.1075  0.833632            1.19957        51
```

Now consider an agronomic report focused on East-region farms. The
correct strategy is not necessarily to delete all non-East records and
pretend the resulting file came from an independent simple sample. Use a
survey domain so that the original design remains available for variance
estimation.

``` r

east <- form_domain(d_cal, ~ region == "East", label = "East-region farms")

form_survey_summary(
  east,
  c("extension_contact", "soil_test", "adoption", "area_ha")
)
#> Design-aware survey summary
#>           variable category   estimate         se   conf_low  conf_high
#>  extension_contact       no  0.4272710 0.05425819  0.3209269  0.5336151
#>  extension_contact      yes  0.5727290 0.05425819  0.4663849  0.6790731
#>          soil_test       no  0.5161957 0.04662664  0.4248092  0.6075823
#>          soil_test      yes  0.4838043 0.04662664  0.3924177  0.5751908
#>           adoption       no  0.4977159 0.04095644  0.4174427  0.5779890
#>           adoption      yes  0.5022841 0.04095644  0.4220110  0.5825573
#>            area_ha     <NA> 15.4765410 1.37632731 12.7789891 18.1740930

assoc_test(east, "extension_contact", "adoption")
#> Association test: rao_scott 
#> Reason: Complex survey design detected; second-order Rao-Scott F correction is used. 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 7.2659, ndf = 1, ddf = 46, p-value = 0.009782
```

The scientific interpretation is domain-specific: estimates describe
East-region farms under the declared design/calibration assumptions.
They should not be generalized automatically to all surveyed regions.

## 22. Case study 11: select-all-that-apply management practices

Imagine an extension survey asks which soil-conservation practices are
currently used. Each farmer can choose several options. A respondent
selecting both mulching and cover crops contributes to both item
prevalences, creating within-respondent dependence.

``` r

set.seed(260823)
soil_management <- data.frame(
  region = factor(sample(c("Coast", "Plateau", "Valley"), 180, TRUE)),
  mulching = rbinom(180, 1, .52),
  cover_crop = rbinom(180, 1, .41),
  compost = rbinom(180, 1, .35),
  minimum_tillage = rbinom(180, 1, .29)
)

mr <- form_multiselect_assoc(
  soil_management,
  responses = c("mulching", "cover_crop", "compost", "minimum_tillage"),
  group = "region",
  B = 49
)

mr
#> Multiple-response association | single_vs_multiple 
#> Rao-Scott adjusted chi-square = 9.408, df = 8.04, p = 0.313
```

The inferential question is joint: does the multiple-response practice
profile differ across regions? This is different from four unrelated
Pearson tests. Item-specific percentages remain useful for
interpretation, but their denominators must be respondent counts rather
than total selections unless the latter is explicitly intended ([Bilder
and Loughin 2004](#ref-bilderLoughin2004); [Koziol and Bilder
2014](#ref-koziolBilder2014)).

## 23. Case study 12: an ordered management-intensity battery

Suppose farmers report how often they perform soil testing, pest
monitoring, and record keeping using `never`, `sometimes`, and `often`.
Because the order was defined by the questionnaire, ordered MCA can
preserve that structure.

``` r

set.seed(260824)
lev <- c("never", "sometimes", "often")
management_intensity <- data.frame(
  soil_testing = ordered(sample(lev, 150, TRUE), levels = lev),
  pest_monitoring = ordered(sample(lev, 150, TRUE), levels = lev),
  record_keeping = ordered(sample(lev, 150, TRUE), levels = lev)
)

om <- mca_ordered(management_intensity, nd = 2)
om
#> Ordered MCA | MCAvariants::MCAvariants(catype='omca') 
#> Active: soil_testing, pest_monitoring, record_keeping 
#>  dimension adjusted_inertia percent cumulative
#>          1            0.023    97.9       97.9
#>          2            0.000     1.3       99.2
#>          3            0.000     0.8      100.0
```

This analysis is appropriate because the levels are genuinely ordered
and all active variables meet the backend’s validated structure. If one
item were nominal—such as
`market_channel = local/cooperative/wholesale`—the conservative wrapper
would reject the unsupported mixed ordered/nominal configuration rather
than silently downgrade the analysis to nominal MCA.

A methods section should report the order explicitly. Integer coding
alone is not evidence that the categories are ordinal.

## 24. Case study 13: triangulating evidence without creating a causal claim

Suppose the project finds:

- an association between extension contact and adoption;
- an MCA dimension contrasting technical-support categories with
  low-support categories;
- a typology containing a high-support/high-adoption profile;
- similar patterns after survey weighting.

These results are mutually reinforcing descriptions of the same dataset,
but they are not four independent causal proofs. They share respondents
and variables. A responsible discussion can say that several descriptive
analyses converge on a consistent management-support pattern while still
acknowledging that the observational questionnaire design does not
establish direction of causation.

This distinction is important because multivariate visualization and
clustering can make a descriptive story feel more mechanistic than the
design permits.

## 25. Case study 14: reporting a null or weak result well

Not every case study should culminate in a strong association. Suppose a
soil-practice table yields a non-significant global test, a small
Cramer’s V, and no stable large adjusted residuals. A useful report is:

> The surveyed variables showed little evidence of association under the
> specified analysis; the estimated effect was small and the cell
> residual pattern did not identify a stable concentration of departure
> from independence.

Avoid “the variables are unrelated” because a non-significant test does
not prove exact independence. Also avoid searching through every
possible recoding until one table becomes significant. The null/weak
result may itself be agronomically informative.

## 26. Case study 15: conflicting analyses as a diagnostic signal

Suppose the naive table suggests strong association but the
design-adjusted Rao-Scott test is much weaker. Do not report the naive
result simply because it is more exciting. Investigate why weighting,
clustering, or stratification changes uncertainty or the estimated
table.

Similarly, suppose ordinary MCA shows a striking category separation but
bootstrap regions are broad. Report the instability. Suppose Ward
clustering suggests three groups but k-means assignments disagree
heavily. Report fragility or choose not to define a typology.

Conflicting defensible analyses are not an inconvenience to hide. They
identify which conclusions depend on assumptions or design features.

## 27. A case-study decision matrix

| Research situation | Primary function(s) | Main reporting emphasis |
|----|----|----|
| two nominal survey items | [`assoc_table()`](https://wep69.github.io/agriFormFlow/reference/assoc_table.md), [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md), [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md) | percentages, test, effect, residual pattern |
| ordered response pair | [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md) | direction and ordinal coefficients |
| before/after categories | [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md) | paired transition structure |
| association controlling strata | [`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md) | common association + heterogeneity |
| complex probability sample | [`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md), survey-aware `assoc_*` | design, weighted estimates, Rao-Scott |
| several nominal items | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md) | inertia, contribution, cos2, stability |
| passive nonresponse levels | specific MCA | active/passive semantics |
| ordered questionnaire block | [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md) | declared order and ordered geometry |
| predefined groups | [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md) | between-class geometry, descriptive ratio |
| mixed numeric/categorical form | [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md) / [`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md) | joint variable/category structure |
| exploratory segmentation | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | profile interpretation and sensitivity |
| select-all-that-apply | [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md) | respondent denominator + joint dependence |
| repeated survey waves | [`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md) | instrument/schema comparability |

## 28. How to move from case study to thesis chapter

A thesis chapter can use the same sequence as these examples:

1.  define the agronomic and sampling context;
2.  describe questionnaire construction and variable coding;
3.  audit nonresponse and sparse categories;
4.  state the primary estimand and method before presenting results;
5.  report observed distributions before inferential summaries;
6.  add multivariate structure only when it answers a distinct question;
7.  use sensitivity analyses to test robustness, not to search for
    preferred conclusions;
8.  connect results to agronomic interpretation without exceeding the
    design;
9.  archive scripts, seeds, package versions, and generated report
    objects.

This sequence is deliberately more important than memorizing the syntax
of any individual function.

## 29. A peer-review checklist for integrated agronomic analyses

Before submission, verify:

- Are synthetic examples clearly distinguished from empirical evidence?
- Is the survey population and sampling design described?
- Are coding and missing-value decisions reproducible?
- Are rare categories handled for scientific reasons?
- Are exact/Monte Carlo alternatives used when asymptotics are weak?
- Are effect sizes and intervals shown with p-values?
- Are survey analyses design-adjusted?
- Are CA/MCA maps interpreted using contribution and cos2?
- Are bootstrap/permutation procedures described separately?
- Are typologies treated as exploratory unless externally validated?
- Are multiple-response denominators explicit?
- Are ordered variables genuinely ordered by the instrument?
- Are report tables regenerated from saved analytical objects?

A chapter that passes this checklist is substantially easier to audit
and reproduce.

## 30. Case study 16: from exploratory result to extension recommendation

Suppose the questionnaire identifies a profile with low soil-testing
frequency, little extension contact, and low adoption of record keeping.
It is tempting to recommend a specific extension intervention
immediately. The statistical workflow, however, has only described a
response configuration. Before converting it into a program
recommendation, ask whether the barriers were actually measured, whether
the profile is sufficiently common, whether the sampling design supports
population generalization, and whether intervention effectiveness has
independent evidence.

A defensible translation separates three layers:

1.  **descriptive evidence:** what profile is observed in the survey;
2.  **diagnostic hypothesis:** what barriers might explain the profile;
3.  **intervention evidence:** what action has been shown to change the
    target behavior.

`agriFormFlow` supports the first layer and helps make its uncertainty
visible. The second and third require substantive agronomy, extension
science, and often additional study designs.

## 31. Case study 17: combining weighted and unweighted descriptive graphics

For a complex survey, an unweighted scatter or category-count figure can
still be useful for showing the realized sample, but it should not be
confused with a population estimate. If a manuscript displays raw counts
beside weighted percentages, label both explicitly. The raw plot answers
“what was observed in the sample?” while the weighted summary answers
“what does the design-based estimator imply for the target population?”

This distinction is particularly important when weights vary
substantially. A visually dominant category in the raw sample can have a
smaller population share after weighting, or vice versa.

## 32. Case study 18: a defensible negative finding in MCA

Suppose the first MCA dimensions have weak inertia, no category
contributes strongly and consistently, and bootstrap regions are broad.
The appropriate conclusion may be that the selected questionnaire block
does not exhibit a stable low-dimensional categorical structure in this
sample. Do not force an axis label simply because the software returned
coordinates.

A negative multivariate finding can guide future instrument design:
perhaps the items measure several unrelated constructs, perhaps response
categories are too sparse, or perhaps the population is genuinely
heterogeneous without a dominant profile. These are substantive
possibilities to investigate, not reasons to hide the analysis.

## 33. Case study 19: checking whether a report overstates evidence

Take the generated report and highlight every verb that implies
causation, prediction, superiority, or temporal change. For each
highlighted phrase, identify the statistical object and design feature
that justifies it. If no such support exists, replace the phrase with
descriptive language. This editing exercise is simple but effective
because statistical overstatement often enters during prose writing
rather than computation.

## 34. Integrated workflow grading rubric

A complete agronomic questionnaire analysis can be scored across six
dimensions: design fidelity, metadata preservation, method-data
alignment, interpretation depth, sensitivity analysis, and
reproducibility. An analysis should not be considered “advanced” merely
because it uses MCA, survey calibration, or clustering. Advanced work is
work in which each additional method answers a distinct scientific
question and its assumptions remain visible.

## 35. Final project archive

For a real project, retain the original immutable export, prepared
analytical data, dictionary, schema-difference records for repeated
waves, analysis script, random seeds, saved model/result objects,
rendered report,
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html), package
version, and the validation status of the package build used. If the
questionnaire contains sensitive respondent information, archive and
share these materials under the appropriate governance rules rather than
treating reproducibility as permission to expose raw confidential data.

## 36. Case study 20: documenting analytical decisions for collaborators

In collaborative agronomic projects, the person who designed the
questionnaire, the statistician, and the extension specialist may be
different people. A short decision table can prevent interpretation
drift. Record each major choice—such as treating a response as ordered,
retaining a rare category, applying survey calibration, choosing passive
MCA categories, or retaining three dimensions for clustering—together
with the scientific rationale and the person or source that justified
it.

This record is particularly valuable during manuscript revision. A
reviewer may ask why a category was not collapsed or why a weighted
analysis differs from raw percentages. The answer should come from a
prespecified or documented analytical decision rather than a
reconstruction from memory.

The same table helps distinguish software defaults from scientific
choices. Defaults can make code concise, but the manuscript must still
state the decisions that affect interpretation. In that sense, the final
analytical product is not only an R object: it is the combination of
data provenance, design metadata, explicit decisions, statistical
results, and a reproducible report.

## 37. Final synthesis exercise

Select any two case studies in this vignette and explain why their
methods cannot be substituted for one another even when they use the
same respondents. Identify the estimand, measurement structure,
uncertainty source, and strongest permissible conclusion for each case.
Then write one paragraph describing how the two results can be discussed
together without counting them as independent evidence. This exercise is
particularly useful for thesis chapters that combine tables, MCA, and
typologies, because it forces each analytical layer to retain its own
interpretation boundary.

This final distinction keeps integrated interpretation scientifically
disciplined and reproducible.

## 20. Final perspective

The individual functions in `agriFormFlow` are most useful when they
form one transparent reasoning chain. A high-quality agricultural
questionnaire analysis does not begin with a preferred test or map. It
begins by defining what the instrument measured and how observations
entered the sample.

The complete grammar is:

**instrument -\> metadata -\> audit -\> design -\> descriptive evidence
-\> focal inference -\> effect magnitude -\> local diagnostics -\>
multivariate geometry when needed -\> stability/sensitivity -\>
exploratory typology when useful -\> reproducible report.**

No single case requires every function in the package. The skill is
knowing which steps are necessary for the scientific question and which
would merely add complexity.

The next vignette focuses on communication: deterministic
interpretation, Markdown/HTML/Word/PDF reporting, import connectors, the
Shiny interface, and reproducible integration of advanced analysis
objects.

Bilder, Christopher R., and Thomas M. Loughin. 2004. “Testing for
Marginal Independence Between Two Categorical Variables with Multiple
Responses.” *Biometrics* 60 (1): 241–48.
<https://doi.org/10.1111/j.0006-341X.2004.00147.x>.

Chavent, Marie, Vanessa Kuentz-Simonet, Amaury Labenne, and Jérôme
Saracco. 2022. “Multivariate Analysis of Mixed Data. The r Package
PCAmixdata.” *Electronic Journal of Applied Statistical Analysis* 15
(3): 606–45. <https://doi.org/10.1285/i20705948v15n3p606>.

Cronbach, Lee J. 1951. “Coefficient Alpha and the Internal Structure of
Tests.” *Psychometrika* 16 (3): 297–334.
<https://doi.org/10.1007/BF02310555>.

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Koziol, Natalie A., and Christopher R. Bilder. 2014. “MRCV: A Package
for Analyzing Categorical Variables with Multiple Response Options.”
*The R Journal* 6 (1): 144–50. <https://doi.org/10.32614/RJ-2014-014>.

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.

Lumley, Thomas. 2010. *Complex Surveys: A Guide to Analysis Using r*.
John Wiley & Sons. <https://doi.org/10.1002/9780470580066>.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.

Rao, J. N. K., and A. J. Scott. 1981. “The Analysis of Categorical Data
from Complex Sample Surveys: Chi-Squared Tests for Goodness of Fit and
Independence in Two-Way Tables.” *Journal of the American Statistical
Association* 76 (374): 221–30.
<https://doi.org/10.1080/01621459.1981.10477633>.

Rao, J. N. K., and A. J. Scott. 1984. “On Chi-Squared Tests for Multiway
Contingency Tables with Cell Proportions Estimated from Survey Data.”
*The Annals of Statistics* 12 (1): 46–60.
<https://doi.org/10.1214/aos/1176346391>.
