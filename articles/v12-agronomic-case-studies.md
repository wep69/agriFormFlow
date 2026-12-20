# Integrated Agronomic Case Studies, From Form Audit to Reproducible Interpretation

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
item were nominal, such as
`market_channel = local/cooperative/wholesale`, the conservative wrapper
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
drift. Record each major choice, such as treating a response as ordered,
retaining a rare category, applying survey calibration, choosing passive
MCA categories, or retaining three dimensions for clustering, together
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

## 38. Final perspective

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

## Advanced modeling extensions

### Categorical regression for adoption surveys

The following synthetic example models the probability of technology
adoption. Factor order explicitly defines the event (`yes`). This is an
association model, not an experiment or a causal estimate. In real
surveys, first declare the sampling design and mask semantic absences.
Use `engine = "survey"` with a materialized design for binary or ordinal
responses. Nonproportional terms in
[`ordinal::clm`](https://rdrr.io/pkg/ordinal/man/clm.html) belong in
`nominal`, not in both formulas. No model is replaced automatically.

``` r

set.seed(123)
n <- 240
survey_data <- data.frame(area = runif(n, 1, 30),
                          extension = factor(sample(c("no", "yes"), n, TRUE)))
p <- plogis(-1 + 0.04 * survey_data$area + 0.7 * (survey_data$extension == "yes"))
survey_data$adoption <- factor(ifelse(rbinom(n, 1, p) == 1, "yes", "no"),
                               levels = c("no", "yes"))
fit <- form_regression(survey_data, adoption ~ area + extension)
form_table(fit, language = "en")
#> $raw
#> $raw$reg_coefficients
#>           term category    estimate         se    p_value       upper
#> 1  (Intercept)     <NA> -0.65106396 0.32554365 0.04550801 -0.01301013
#> 2         area     <NA>  0.02717285 0.01675319 0.10481391  0.06000850
#> 3 extensionyes     <NA>  0.64465901 0.26754586 0.01597321  1.16903926
#>          lower  role
#> 1 -1.289117799 logit
#> 2 -0.005662802 logit
#> 3  0.120278760 logit
#> 
#> $raw$reg_fit
#>        AIC      BIC    logLik
#> 1 330.7369 341.1788 -162.3685
#> 
#> $raw$reg_counts
#>   category   n
#> 1       no 117
#> 2      yes 123
#> 
#> $raw$reg_audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> 
#> $display
#> $display$reg_coefficients
#>           term category estimate    se p_value  upper  lower  role
#> 1  (Intercept)       NA   -0.651 0.326   0.046 -0.013 -1.289 logit
#> 2         area       NA    0.027 0.017   0.105  0.060 -0.006 logit
#> 3 extensionyes       NA    0.645 0.268   0.016  1.169  0.120 logit
#> 
#> $display$reg_fit
#>       AIC     BIC   logLik
#> 1 330.737 341.179 -162.368
#> 
#> $display$reg_counts
#>   category   n
#> 1       no 117
#> 2      yes 123
#> 
#> $display$reg_audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> 
#> $captions
#>                          reg_coefficients 
#> "Regression coefficients on engine scale" 
#>                                   reg_fit 
#>           "Likelihood criteria (ML only)" 
#>                                reg_counts 
#>            "Observed response categories" 
#>                                 reg_audit 
#>                        "Regression audit" 
#> 
#> $notes
#>  [1] "Non-survey intervals are asymptotic Wald; survey binary intervals use residual design degrees of freedom when available; survey ordinal reports engine SE. Thresholds are not odds ratios."
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."                                                                               
#>  [3] "source_class = agri_form_regression"                                                                                                                                                       
#>  [4] "regression.engine = glm"                                                                                                                                                                   
#>  [5] "regression.family = binary"                                                                                                                                                                
#>  [6] "regression.response = adoption"                                                                                                                                                            
#>  [7] "regression.levels = no, yes"                                                                                                                                                               
#>  [8] "regression.cluster = NULL"                                                                                                                                                                 
#>  [9] "regression.missing = error"                                                                                                                                                                
#> [10] "regression.conf_level = 0.95"                                                                                                                                                              
#> [11] "regression.weighted = FALSE"                                                                                                                                                               
#> [12] "regression.partial_odds = FALSE"                                                                                                                                                           
#> [13] "presentation.language = en"                                                                                                                                                                
#> [14] "presentation.digits = 3"                                                                                                                                                                   
#> [15] "presentation.decimal_mark = ."                                                                                                                                                             
#> [16] "presentation.include_individuals = FALSE"                                                                                                                                                  
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_regression"
#> 
#> $metadata$regression
#> $metadata$regression$engine
#> [1] "glm"
#> 
#> $metadata$regression$family
#> [1] "binary"
#> 
#> $metadata$regression$response
#> [1] "adoption"
#> 
#> $metadata$regression$levels
#> [1] "no"  "yes"
#> 
#> $metadata$regression$cluster
#> NULL
#> 
#> $metadata$regression$missing
#> [1] "error"
#> 
#> $metadata$regression$conf_level
#> [1] 0.95
#> 
#> $metadata$regression$weighted
#> [1] FALSE
#> 
#> $metadata$regression$partial_odds
#> [1] FALSE
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
form_predict(fit, survey_data)$probabilities[1:5, , drop=FALSE]
#>             no       yes
#> [1,] 0.5980331 0.4019669
#> [2,] 0.3448031 0.6551969
#> [3,] 0.5748366 0.4251634
#> [4,] 0.3281428 0.6718572
#> [5,] 0.4707313 0.5292687
baseline <- transform(survey_data, extension = factor("no", levels = c("no", "yes")))
comparison <- transform(survey_data, extension = factor("yes", levels = c("no", "yes")))
contrast <- form_marginal_effects(fit, baseline, comparison)
form_table(contrast)
#> $raw
#> $raw$reg_contrast
#>     category  baseline comparison difference
#> no        no 0.5559535  0.3982789 -0.1576745
#> yes      yes 0.4440465  0.6017211  0.1576745
#> 
#> 
#> $display
#> $display$reg_contrast
#>     category baseline comparison difference
#> no        no    0.556      0.398     -0.158
#> yes      yes    0.444      0.602      0.158
#> 
#> 
#> $captions
#>                               reg_contrast 
#> "Descriptive paired probability contrasts" 
#> 
#> $notes
#>  [1] "No uncertainty intervals or causal interpretation."                                                         
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."
#>  [3] "source_class = agri_form_marginal"                                                                          
#>  [4] "regression.n = 240"                                                                                         
#>  [5] "regression.mixed = error"                                                                                   
#>  [6] "regression.weighted_average = FALSE"                                                                        
#>  [7] "regression.estimand = paired scenario average probability difference; descriptive"                          
#>  [8] "presentation.language = en"                                                                                 
#>  [9] "presentation.digits = 3"                                                                                    
#> [10] "presentation.decimal_mark = ."                                                                              
#> [11] "presentation.include_individuals = FALSE"                                                                   
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_marginal"
#> 
#> $metadata$regression
#> $metadata$regression$n
#> [1] 240
#> 
#> $metadata$regression$mixed
#> [1] "error"
#> 
#> $metadata$regression$weighted_average
#> [1] FALSE
#> 
#> $metadata$regression$estimand
#> [1] "paired scenario average probability difference; descriptive"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
validation <- form_regression_validate(fit, survey_data, assessment = "apparent")
form_plot_regression(validation)
```

![](v12-agronomic-case-studies_files/figure-html/regression-09g-1.png)

#### Regressão categórica para adoção de tecnologias

O exemplo simulado acima fornece probabilidades e diferenças médias
entre cenários. As diferenças são descritivas e não possuem intervalos
de confiança nesta implementação. A avaliação aparente não comprova
generalização: separe dados de avaliação antes da modelagem e mantenha
propriedades ou conglomerados inteiros no mesmo conjunto, quando
pertinente. Para modelos mistos binários, `mixed = "zero_random"` fixa o
efeito aleatório em zero, sem integrá-lo sobre sua distribuição.
`mixed = "conditional"` utiliza efeitos de grupos conhecidos. A predição
para regressão ordinal mista não está implementada na interface comum. O
ajuste fica disponível em `fit$backend_fit`, para fluxos especializados.
A redução de viés binária ([Firth 1993](#ref-firth1993)) é uma escolha
explícita, não uma correção automática. O escore de Brier utilizado é a
soma dos erros quadráticos por classe, em média por observação (duas
vezes o escore binário usual). A perda logarítmica pode ser infinita se
a probabilidade atribuída ao resultado observado for zero. A calibração
é descritiva e as classes de probabilidade são de largura igual.

### Stated preferences for agricultural technologies

Discrete choice experiments require a purpose-designed questionnaire
with explicit sets of available alternatives. Encode attributes
numerically, including categorical contrasts and any alternative
constants. Use one row per alternative and exactly one observed choice
per respondent-task. Never remove one alternative from an observed set
merely because its attribute is missing. The following is a synthetic
illustration (not survey results).

``` r

set.seed(123)
d <- expand.grid(alternative=c('A','B','C'), task=1:5, farmer=1:150)
d$cost <- runif(nrow(d), 1, 8)
d$yield <- runif(nrow(d), 0, 4)
d$chosen <- 0L
for(i in split(seq_len(nrow(d)), interaction(d$farmer,d$task))) {
  u <- -.8*d$cost[i]+.9*d$yield[i]
  d$chosen[sample(i,1,prob=exp(u-max(u)))] <- 1L
}
audit <- form_choice_design(d,'farmer','task','alternative',c('cost','yield'),'chosen')
fit <- form_choice(d,'farmer','task','alternative',c('cost','yield'),'chosen')
form_table(fit, language='pt-BR')
#> $raw
#> $raw$choice_design
#>   respondents tasks alternatives parameters rank condition min_alternatives
#> 1         150   750         2250          2    2  1.734621                3
#>   max_alternatives
#> 1                3
#> 
#> $raw$choice_attributes
#>       attribute within_task_sd varying_tasks
#> cost       cost      1.6589853           750
#> yield     yield      0.9564973           750
#> 
#> $raw$choice_coefficients
#>    term   estimate         se      lower      upper
#> 1  cost -0.8129904 0.04656298 -0.9042521 -0.7217286
#> 2 yield  0.9219399 0.05605043  0.8120831  1.0317967
#> 
#> $raw$choice_diagnostics
#>   log_likelihood mean_log_loss accuracy
#> 1      -447.2789     0.5963719    0.724
#> 
#> $raw$choice_warnings
#>   warning
#> 1    <NA>
#> 
#> 
#> $display
#> $display$choice_design
#>   respondents tasks alternatives parameters rank condition min_alternatives
#> 1         150   750         2250          2    2     1,735                3
#>   max_alternatives
#> 1                3
#> 
#> $display$choice_attributes
#>       attribute within_task_sd varying_tasks
#> cost       cost          1,659           750
#> yield     yield          0,956           750
#> 
#> $display$choice_coefficients
#>    term estimate    se  lower  upper
#> 1  cost   -0,813 0,047 -0,904 -0,722
#> 2 yield    0,922 0,056  0,812  1,032
#> 
#> $display$choice_diagnostics
#>   log_likelihood mean_log_loss accuracy
#> 1       -447,279         0,596    0,724
#> 
#> $display$choice_warnings
#>   warning
#> 1      NA
#> 
#> 
#> $captions
#>                          choice_design                      choice_attributes 
#> "Auditoria do delineamento de escolha"          "Variação dentro das tarefas" 
#>                    choice_coefficients                     choice_diagnostics 
#>            "Coeficientes de utilidade"              "Diagnósticos na amostra" 
#>                        choice_warnings 
#>                "Advertências do motor" 
#> 
#> $notes
#>  [1] "Preferências declaradas não representam adoção efetiva. Sem seleção automática ou certificação da convergência. Disposição a pagar e probabilidades condicionadas ao modelo especificado."
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."                                                            
#>  [3] "source_class = agri_choice_fit"                                                                                                                                                           
#>  [4] "preference.model = conditional"                                                                                                                                                           
#>  [5] "preference.engine = survival"                                                                                                                                                             
#>  [6] "preference.conf_level = 0.95"                                                                                                                                                             
#>  [7] "preference.seed = 123"                                                                                                                                                                    
#>  [8] "preference.random = NULL"                                                                                                                                                                 
#>  [9] "preference.classes = 2"                                                                                                                                                                   
#> [10] "preference.draws = 200"                                                                                                                                                                   
#> [11] "preference.attribute_names = cost, yield"                                                                                                                                                 
#> [12] "presentation.language = pt-BR"                                                                                                                                                            
#> [13] "presentation.digits = 3"                                                                                                                                                                  
#> [14] "presentation.decimal_mark = ,"                                                                                                                                                            
#> [15] "presentation.include_individuals = FALSE"                                                                                                                                                 
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_choice_fit"
#> 
#> $metadata$preference
#> $metadata$preference$model
#> [1] "conditional"
#> 
#> $metadata$preference$engine
#> [1] "survival"
#> 
#> $metadata$preference$conf_level
#> [1] 0.95
#> 
#> $metadata$preference$seed
#> [1] 123
#> 
#> $metadata$preference$random
#> NULL
#> 
#> $metadata$preference$classes
#> [1] 2
#> 
#> $metadata$preference$draws
#> [1] 200
#> 
#> $metadata$preference$attribute_names
#> [1] "cost"  "yield"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "pt-BR"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] ","
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
form_choice_value(fit, 'cost', ranges=c(cost=7,yield=4))
#> $wtp
#>   attribute estimate         se     lower    upper
#> 1     yield 1.134011 0.07128295 0.9942989 1.273723
#> 
#> $importance
#>   attribute range utility_range importance
#> 1      cost     7      5.690933  0.6067938
#> 2     yield     4      3.687760  0.3932062
#> 
#> $metadata
#> $metadata$cost
#> [1] "cost"
#> 
#> $metadata$cost_interval_excludes_zero
#> cost 
#> TRUE 
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_value"
form_choice_predict(fit,d[1:3,],'farmer','task','alternative')
#> $probabilities
#>   row scenario alternative probability
#> 1   1        1           A  0.88560778
#> 2   2        1           B  0.04898633
#> 3   3        1           C  0.06540588
#> 
#> $metadata
#> $metadata$model
#> [1] "conditional"
#> 
#> $metadata$scenario_only
#> [1] TRUE
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_prediction"
form_plot_preference(fit, language='pt-BR')
```

![](v12-agronomic-case-studies_files/figure-html/preference-09M-1.png)

A variância do logit condicional considera o agrupamento por agricultor,
mas não corrige heterogeneidade não observada. As rotas opcionais
`mixed` e `latent_class` usam `gmnl` ([Sarrias and Daziano
2017](#ref-sarrias2017)) e exigem os mesmos rótulos de alternativas em
todas as tarefas. Examine máximos locais, convergência e sensibilidade
aos valores iniciais e ao número de simulações. Não compare coeficientes
entre modelos sem considerar a escala. A disposição a pagar é em
unidades do custo por unidade do atributo. Intervalos delta não são
fornecidos quando o intervalo do coeficiente do custo inclui zero. A
importância depende das amplitudes escolhidas; não é uma propriedade
intrínseca do atributo. Nenhum resultado comprova adoção real.

[`form_bws()`](https://wep69.github.io/agriFormFlow/reference/form_bws.md)
aceita questões de melhor-pior do tipo objeto (Case 1), com os itens
apresentados e indicadores distintos de melhor e pior. O MaxDiff utiliza
pares ordenados, não duas escolhas independentes.
[`form_rank_preference()`](https://wep69.github.io/agriFormFlow/reference/form_rank_preference.md)
aceita ordenações de subconjuntos efetivamente oferecidos, inclusive
empates no Plackett-Luce ([Turner et al. 2020](#ref-turner2020)). Para
Bradley-Terry, cada linha contém apenas dois itens ordenados sem empate.
Não use zero para itens censurados em rankings top-k. Esses modelos de
ordenação pressupõem linhas independentes.

``` r

# Two synthetic best-worst tasks. Scores only; no MaxDiff fit.
bws <- data.frame(id=rep(1:2,each=3), task=1,
  item=rep(c("a","b","c"),2), best=c(1,0,0,0,1,0),
  worst=c(0,0,1,0,0,1))
form_bws(bws,"id","task","item","best","worst",fit=FALSE)$scores
#>   item exposure best worst score
#> 1    a        2    1     0   0.5
#> 2    b        2    1     0   0.5
#> 3    c        2    0     2  -1.0
# Six independent paired preferences; requires PlackettLuce.
r <- rbind(c(1,2,0),c(2,1,0),c(1,0,2),c(2,0,1),c(0,1,2),c(0,2,1))
colnames(r) <- c("a","b","c")
form_rank_preference(r,model="bradley_terry")$worth
#>   item     worth
#> 1    a 0.3333333
#> 2    b 0.3333333
#> 3    c 0.3333333
```

The counts are only a teaching illustration. The ranking example is a
connected, balanced toy design, not a sample-size recommendation.

### Longitudinal follow-up of technology adoption

The following synthetic panel includes a skipped wave. Declare the
planned schedule even if no respondent attended a particular wave. The
pooled transitions are based on observed consecutive pairs, not
independent farmers. No missing visit is treated as a direct transition
across the gap.

``` r

panel <- data.frame(id = c(1,1,1,2,2,3,3), wave = c(1,2,3,1,3,2,3),
  adoption = factor(c("no","yes","yes","no","yes","yes","no"),
                    levels = c("no","yes")))
audit <- form_longitudinal_audit(panel, "id", "wave", 1:3, "adoption")
audit$waves
#>   wave records baseline_n baseline_present outcome_observed baseline_absent
#> 1    1       2          2                2                2               0
#> 2    2       2          2                1                2               1
#> 3    3       3          2                2                3               0
#>   baseline_retention outcome_missing_given_visit
#> 1                1.0                           0
#> 2                0.5                           0
#> 3                1.0                           0
trans <- form_transitions(panel, "id", "wave", 1:3, "adoption")
trans$pooled
#>   interval from_wave to_wave from  to count origin_n probability
#> 1   pooled      <NA>    <NA>   no  no     0        1         0.0
#> 2   pooled      <NA>    <NA>  yes  no     1        2         0.5
#> 3   pooled      <NA>    <NA>   no yes     1        1         1.0
#> 4   pooled      <NA>    <NA>  yes yes     1        2         0.5
scenario <- form_markov(trans, c(no=1,yes=0), steps=3, homogeneous=TRUE)
scenario$projection
#>   step category probability
#> 1    0       no        1.00
#> 2    1       no        0.00
#> 3    2       no        0.50
#> 4    3       no        0.25
#> 5    0      yes        0.00
#> 6    1      yes        1.00
#> 7    2      yes        0.50
#> 8    3      yes        0.75
```

The Markov scenario assumes equal spacing and time-homogeneous
first-order transitions. It does not validate those assumptions. GEE
([Halekoh et al. 2006](#ref-halekoh2006)) estimates marginal
associations and random-intercept models estimate conditional
associations; the two are not interchangeable. The latent Markov adapter
requires balanced complete panels. Longitudinal ordinal measurement
invariance is investigated one stage at a time, with syntax review
before fitting. These demonstrations do not establish population
representativeness or correct for dropout.

``` r

# Synthetic complete panel, not the incomplete panel above; requires LMest.
set.seed(2026)
n <- 250L; T <- 4L
state <- matrix(0L,n,T); state[,1] <- rbinom(n,1,.5)
for(t in 2:T) state[,t] <- rbinom(n,1,ifelse(state[,t-1]==1,.8,.2))
d <- expand.grid(wave=seq_len(T),id=seq_len(n)); s <- as.vector(t(state))
for(j in 1:4) d[[paste0("q",j)]] <- factor(
  rbinom(n*T,1,ifelse(s==1,.85,.15)),levels=0:1)
lta <- form_latent_transition(d,"id","wave",1:T,paste0("q",1:4),k=2,ntry=5)
#> * Deterministic inditialization *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           0 |           0 |    -2201.66 | 
#>           1 |           2 |           0 |           8 |    -2147.47 | 7.90452e-06 | 2.28489e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (1/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3200.01 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 3.68802e-05 | 4.97815e-05 | 
#>           1 |           2 |           1 |          11 |    -2147.47 | 7.66742e-06 | 2.27617e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (2/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3183.22 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 0.000547661 | 0.000193177 | 
#>           1 |           2 |           1 |          13 |    -2147.47 | 4.93962e-06 | 1.83285e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (3/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3335.59 | 
#>           1 |           2 |           1 |          10 |    -2147.49 |    0.087049 |  0.00249624 | 
#>           1 |           2 |           1 |          16 |    -2147.47 | 7.14944e-06 | 2.20584e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (4/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -2966.21 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 5.50881e-05 | 6.14381e-05 | 
#>           1 |           2 |           1 |          11 |    -2147.47 | 1.14527e-05 | 2.79599e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (5/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3242.17 | 
#>           1 |           2 |           1 |          10 |    -2147.47 |  0.00285432 | 0.000437045 | 
#>           1 |           2 |           1 |          14 |    -2147.47 | 5.35684e-06 | 1.90778e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (6/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -2856.75 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 0.000588966 | 0.000199147 | 
#>           1 |           2 |           1 |          13 |    -2147.47 | 5.30754e-06 | 1.89971e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (7/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3300.38 | 
#>           1 |           2 |           1 |          10 |    -2147.48 |   0.0433935 |  0.00164376 | 
#>           1 |           2 |           1 |          15 |    -2147.47 | 1.69345e-05 | 3.39136e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (8/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -2969.05 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 1.76242e-05 | 3.90312e-05 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 1.76242e-05 | 3.90312e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (9/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3452.28 | 
#>           1 |           2 |           1 |          10 |    -2147.47 |   0.0154394 |  0.00101079 | 
#>           1 |           2 |           1 |          15 |    -2147.47 | 6.00354e-06 | 2.02071e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#> 
#> * Random inditialization (10/10) *
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>      mod    |      k      |    start    |     step    |     lk      |    lk-lko   | discrepancy |
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
#>           1 |           2 |           1 |           0 |    -3324.07 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 9.54963e-06 | 2.49852e-05 | 
#>           1 |           2 |           1 |          10 |    -2147.47 | 9.54963e-06 | 2.49852e-05 | 
#> ------------|-------------|-------------|-------------|-------------|-------------|-------------|
lta$criteria
#>   k   logLik     AIC      BIC parameters
#> 1 2 -2147.47 4316.94 4355.677         11
lta$warnings
#>   warning
#> 1    <NA>
```

``` r

# Independent synthetic respondents in wide format; requires lavaan and semTools.
set.seed(18)
w <- as.data.frame(matrix(sample(1:3,600,TRUE),100,6))
names(w) <- letters[1:6]; w[] <- lapply(w,ordered,levels=1:3)
syntax <- form_longitudinal_invariance(w,
  list(t1=letters[1:3],t2=letters[4:6]),stage="thresholds",fit=FALSE)
syntax$syntax
#> [1] "## LOADINGS:\n\nlatent1 =~ NA*item1 + lambda.1_1*item1\nlatent1 =~ NA*item2 + lambda.2_1*item2\nlatent1 =~ NA*item3 + lambda.3_1*item3\nlatent2 =~ NA*item4 + lambda.4_2*item4\nlatent2 =~ NA*item5 + lambda.5_2*item5\nlatent2 =~ NA*item6 + lambda.6_2*item6\n\n## THRESHOLDS:\n\nitem1 | NA*t1 + item1.thr1*t1\nitem1 | NA*t2 + item1.thr2*t2\nitem2 | NA*t1 + item2.thr1*t1\nitem2 | NA*t2 + item2.thr2*t2\nitem3 | NA*t1 + item3.thr1*t1\nitem3 | NA*t2 + item3.thr2*t2\nitem4 | NA*t1 + item1.thr1*t1\nitem4 | NA*t2 + item1.thr2*t2\nitem5 | NA*t1 + item2.thr1*t1\nitem5 | NA*t2 + item2.thr2*t2\nitem6 | NA*t1 + item3.thr1*t1\nitem6 | NA*t2 + item3.thr2*t2\n\n## INTERCEPTS:\n\nitem1 ~ 0*1 + nu.1*1\nitem2 ~ 0*1 + nu.2*1\nitem3 ~ 0*1 + nu.3*1\nitem4 ~ NA*1 + nu.4*1\nitem5 ~ NA*1 + nu.5*1\nitem6 ~ NA*1 + nu.6*1\n\n## UNIQUE-FACTOR VARIANCES:\n\nitem1 ~~ 1*item1 + theta.1_1*item1\nitem2 ~~ 1*item2 + theta.2_2*item2\nitem3 ~~ 1*item3 + theta.3_3*item3\nitem4 ~~ NA*item4 + theta.4_4*item4\nitem5 ~~ NA*item5 + theta.5_5*item5\nitem6 ~~ NA*item6 + theta.6_6*item6\n\n## UNIQUE-FACTOR COVARIANCES:\n\nitem1 ~~ NA*item4 + theta.4_1*item4\nitem2 ~~ NA*item5 + theta.5_2*item5\nitem3 ~~ NA*item6 + theta.6_3*item6\n\n## LATENT MEANS/INTERCEPTS:\n\nlatent1 ~ 0*1 + alpha.1*1\nlatent2 ~ 0*1 + alpha.2*1\n\n## COMMON-FACTOR VARIANCES:\n\nlatent1 ~~ 1*latent1 + psi.1_1*latent1\nlatent2 ~~ 1*latent2 + psi.2_2*latent2\n\n## COMMON-FACTOR COVARIANCES:\n\nlatent1 ~~ NA*latent2 + psi.2_1*latent2\n"
```

The second example reviews syntax only. The simulated indicators do not
establish a suitable latent measurement model. Inspect identification
and category support before fitting each cumulative stage.

### Predicting technology adoption without leakage

This synthetic example compares fixed predictive procedures on the same
grouped folds. All observations from a farmer must remain in one fold.
The event is explicit and no globally fitted encoding, imputation, or
feature selection is used. A high cross-validated score is not evidence
of causality.

``` r

set.seed(120)
farms <- data.frame(farmer = rep(seq_len(60), each=2),
  area = runif(120, 1, 30), experience = rnorm(120, 15, 3))
farms$adoption <- factor(ifelse(runif(120) < plogis(-1 + .08*farms$area),
  "yes", "no"), levels=c("no", "yes"))
cv <- form_ml_cv(farms, "adoption", c("area", "experience"), "yes",
  candidates=list(logistic=list(engine="glm")), group="farmer", k=4L)
cv$metrics
#>   engine coverage   n events prevalence  log_loss     brier   roc_auc
#> 1    glm        1 120     67  0.5583333 0.6633921 0.2338247 0.6460152
#>   average_precision  accuracy sensitivity specificity balanced_accuracy
#> 1         0.6796959 0.6166667   0.6716418   0.5471698         0.6094058
form_ml_folds(farms$adoption,k=4L,groups=farms$farmer,seed=120L)
#>   [1] 1 1 2 2 4 4 3 3 4 4 1 1 4 4 4 4 1 1 2 2 4 4 2 2 2 2 3 3 4 4 4 4 4 4 1 1 1
#>  [38] 1 2 2 2 2 3 3 3 3 4 4 4 4 3 3 3 3 2 2 1 1 1 1 4 4 3 3 1 1 3 3 2 2 2 2 4 4
#>  [75] 4 4 1 1 1 1 3 3 1 1 4 4 2 2 2 2 3 3 3 3 1 1 4 4 2 2 1 1 1 1 2 2 2 2 3 3 3
#> [112] 3 2 2 3 3 1 1 3 3
```

``` r

# Fixed independent teaching fixtures supplied by the package.
source(system.file("examples","agronomy","load_cases.R",package="agriFormFlow"))
a <- case_data("farm_development"); b <- case_data("farm_validation")
p <- c("extension","soil_testing","area_ha","experience_years")
f <- form_ml_fit(a,"adoption",p,"yes",engine="glm")
head(form_ml_predict(f,b))
#> [1] 0.4263359 0.6160361 0.3214209 0.4869838 0.4386918 0.5042364
form_ml_importance(f,b,B=50,seed=123L)
#> $importance
#>           variable mean_increase          sd        mc_se
#> 1        extension  0.0062546561 0.009778654 0.0013829105
#> 2     soil_testing  0.0090021611 0.012649380 0.0017888925
#> 3          area_ha  0.0212061792 0.009006284 0.0012736809
#> 4 experience_years -0.0006760687 0.003256069 0.0004604777
#> 
#> $metadata
#> $metadata$B
#> [1] 50
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$baseline_log_loss
#> [1] 0.6809347
#> 
#> $metadata$assessment
#> [1] "independent rows as declared by user"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ml_importance"
# Optional xgboost engine; contributions are on the log-odds scale.
x <- form_ml_fit(a,"adoption",p,"yes",engine="xgboost",
  params=list(nrounds=30L))
form_ml_shap(x,b)
#> $summary
#>                          variable   mean_abs mean_signed
#> extension               extension 0.13894500 0.013868006
#> soil_testing         soil_testing 0.09558312 0.002607916
#> area_ha                   area_ha 0.30985928 0.029631484
#> experience_years experience_years 0.16421102 0.002995843
#> 
#> $individual
#>     row       bias       margin    extension soil_testing       area_ha
#> 1     1 -0.1089185 -0.395089388 -0.017354101 -0.074906046 -0.0988786891
#> 2     2 -0.1089185  0.960882902 -0.048743482  0.109617016  0.8061165214
#> 3     3 -0.1089185 -0.919984758 -0.164615616 -0.093923244 -0.3608072996
#> 4     4 -0.1089185 -1.030449033  0.215466179 -0.095570254 -1.0032417774
#> 5     5 -0.1089185  0.172947228 -0.091642112 -0.034188653  0.1017037407
#> 6     6 -0.1089185 -0.228385121 -0.202779025  0.076058826  0.2008099258
#> 7     7 -0.1089185 -0.146535695 -0.078851819 -0.123486137  0.0047232732
#> 8     8 -0.1089185 -0.498541564 -0.117515206 -0.042066577 -0.0319964588
#> 9     9 -0.1089185 -0.238019720  0.050652689 -0.054358839 -0.0557822585
#> 10   10 -0.1089185 -1.030449033  0.342485763 -0.095570254 -0.9995403886
#> 11   11 -0.1089185  0.116263494  0.023692537 -0.104234855 -0.0323292390
#> 12   12 -0.1089185  0.270205617 -0.145165473  0.109617016  0.3077783585
#> 13   13 -0.1089185  1.087342739  0.101993999  0.106131739  0.8760372996
#> 14   14 -0.1089185 -0.940491796  0.293446647 -0.077680422 -0.8378341794
#> 15   15 -0.1089185  0.250596821  0.160428278  0.157718530 -0.0415018052
#> 16   16 -0.1089185  0.404497176  0.257745942 -0.043157442  0.4097438455
#> 17   17 -0.1089185 -0.919984758 -0.162039138 -0.131411487 -0.3290478289
#> 18   18 -0.1089185 -0.756774783 -0.078851819 -0.080161156 -0.7135617733
#> 19   19 -0.1089185  0.172947228 -0.090395331  0.082677467 -0.0111590903
#> 20   20 -0.1089185 -0.500039041 -0.080474466 -0.106644216 -0.3674553633
#> 21   21 -0.1089185  0.759559214  0.129863193 -0.045671328  0.8223127127
#> 22   22 -0.1089185  0.074125133  0.084952608 -0.053195136 -0.0365722105
#> 23   23 -0.1089185  0.008566629  0.132139660  0.159233410 -0.0748585910
#> 24   24 -0.1089185  0.501117110  0.031486526 -0.034188653  0.4018841982
#> 25   25 -0.1089185 -1.191209555 -0.141302422 -0.143556665 -0.2674743533
#> 26   26 -0.1089185  0.433939517 -0.131828956 -0.034764448  0.3998083472
#> 27   27 -0.1089185 -1.073176146 -0.149452239  0.209747884 -0.7523834109
#> 28   28 -0.1089185 -0.217023909 -0.155945256  0.222133747  0.1101022810
#> 29   29 -0.1089185 -0.605759442 -0.204025805 -0.031390722 -0.1680906862
#> 30   30 -0.1089185  0.232457250  0.276260393  0.278223312 -0.1618270427
#> 31   31 -0.1089185  0.516005576  0.317385048  0.072573549  0.2048188597
#> 32   32 -0.1089185  1.017022967  0.001351200  0.119695193  0.9277983904
#> 33   33 -0.1089185  0.172573835 -0.253538311  0.076058826  0.6525282860
#> 34   34 -0.1089185 -0.128161386 -0.057944462 -0.055363344 -0.0001948201
#> 35   35 -0.1089185 -0.002882366 -0.260418609 -0.045041604  0.5749397874
#> 36   36 -0.1089185 -0.394821495 -0.069112413 -0.117073605 -0.3234305382
#> 37   37 -0.1089185 -0.420092016  0.302901285 -0.145902319 -0.3714022934
#> 38   38 -0.1089185  0.008566629  0.132139660  0.159233410 -0.0748585910
#> 39   39 -0.1089185 -0.434110910 -0.117515206 -0.055363344 -0.0298328716
#> 40   40 -0.1089185  0.048286323 -0.060763743 -0.054787549  0.0347764567
#> 41   41 -0.1089185  0.142685100  0.181703968  0.111689927 -0.1137526035
#> 42   42 -0.1089185 -0.187311515 -0.260418609 -0.044465809  0.3905106485
#> 43   43 -0.1089185 -0.498541564 -0.152067818 -0.042066577  0.0025561482
#> 44   44 -0.1089185  0.101890303 -0.059516963  0.131441331 -0.0386313573
#> 45   45 -0.1089185 -0.114907898  0.104415976 -0.053195136 -0.0534049124
#> 46   46 -0.1089185 -0.238019720 -0.041581102 -0.104234855 -0.0172177348
#> 47   47 -0.1089185  0.074200645  0.321215957 -0.029798305 -0.1742371619
#> 48   48 -0.1089185 -0.187181056 -0.066033091  0.251342541 -0.2176773399
#> 49   49 -0.1089185 -0.471439064 -0.008683734  0.181072509 -0.5922468305
#> 50   50 -0.1089185 -0.670190096 -0.202779025  0.076058826 -0.2621203959
#> 51   51 -0.1089185  0.010184802  0.080431510 -0.007705593 -0.1241042763
#> 52   52 -0.1089185  0.961365938  0.118795609  0.106131739  0.8526433110
#> 53   53 -0.1089185  0.126225173  0.023884909 -0.054787549 -0.0085198535
#> 54   54 -0.1089185  0.520526052  0.027475648 -0.020780681  0.4274108410
#> 55   55 -0.1089185 -0.249141172  0.217059499 -0.043733237 -0.0794675127
#> 56   56 -0.1089185  0.057783477 -0.023341707  0.115175204 -0.0698792785
#> 57   57 -0.1089185 -0.082276352 -0.204025805 -0.031966516  0.3765177429
#> 58   58 -0.1089185 -0.631774545  0.121295860 -0.043157442 -0.4011791646
#> 59   59 -0.1089185 -1.150806546 -0.162209466 -0.034764448 -0.2267144620
#> 60   60 -0.1089185  0.032136790 -0.065100372  0.081794164  0.1656631529
#> 61   61 -0.1089185 -0.422123730  0.127015449  0.280017931 -0.6275341511
#> 62   62 -0.1089185 -0.576594889  0.040540526 -0.032167531 -0.1795142591
#> 63   63 -0.1089185  1.164843321  0.449405938 -0.018455043  0.7505779266
#> 64   64 -0.1089185  0.857156217  0.129863193 -0.045671328  0.7769691944
#> 65   65 -0.1089185 -0.979158223 -0.131331101 -0.055363344 -0.0405662805
#> 66   66 -0.1089185 -1.184035301 -0.097201347 -0.075910555 -0.9268070459
#> 67   67 -0.1089185 -0.032932363 -0.095043946  0.107954292  0.0803731382
#> 68   68 -0.1089185  1.145847678  0.238052508  0.079192190  0.7846805453
#> 69   69 -0.1089185 -0.303549200 -0.254785091 -0.047608284  0.3428010345
#> 70   70 -0.1089185 -0.498541564 -0.152067818 -0.042642371  0.0025561482
#> 71   71 -0.1089185 -0.418207824 -0.066347156 -0.033759943 -0.0863774642
#> 72   72 -0.1089185 -0.010953706 -0.070181459  0.235959725 -0.2224675268
#> 73   73 -0.1089185 -0.500039041 -0.070735056 -0.143556665 -0.3602686226
#> 74   74 -0.1089185  0.255386561 -0.142401382 -0.034188653  0.3517810702
#> 75   75 -0.1089185 -0.308042765 -0.212968722 -0.034188653  0.6879341602
#> 76   76 -0.1089185 -0.032932363 -0.145803198  0.107954292  0.1311324090
#> 77   77 -0.1089185 -0.656547189 -0.074703444 -0.106791297 -0.3494424522
#> 78   78 -0.1089185  0.738436699  0.129234090  0.076058826  0.6993125677
#> 79   79 -0.1089185  1.180286169  0.173992321 -0.040034176  1.1526720524
#> 80   80 -0.1089185 -0.586200535 -0.164615616 -0.093923244 -0.0044754744
#> 81   81 -0.1089185 -0.050922316  0.165445495 -0.042642371 -0.0680747256
#> 82   82 -0.1089185  0.400120944 -0.091642112 -0.034188653  0.3932367861
#> 83   83 -0.1089185 -0.549604595 -0.069112413 -0.143556665 -0.3234305382
#> 84   84 -0.1089185 -0.394250989 -0.204025805 -0.031966516  0.0425842777
#> 85   85 -0.1089185 -0.014769983  0.044881667 -0.054787549 -0.0404244289
#> 86   86 -0.1089185  0.623809159  0.183823578  0.426154173 -0.0101586133
#> 87   87 -0.1089185 -0.756623983  0.011678435 -0.034188653  0.0307448599
#> 88   88 -0.1089185 -0.238019720  0.019083500 -0.104234855 -0.0187433492
#> 89   89 -0.1089185 -0.238019720 -0.054992724 -0.054358839  0.0088817542
#> 90   90 -0.1089185  0.026621614 -0.059141099 -0.028304489  0.0081734322
#> 91   91 -0.1089185 -0.422100186 -0.060162630 -0.144132459 -0.3603359461
#> 92   92 -0.1089185  0.109734036  0.268432127  0.155748133 -0.1137526035
#> 93   93 -0.1089185  1.224808574  0.257745942 -0.043157442  0.8316698074
#> 94   94 -0.1089185 -0.098882131  0.132139660  0.101349263 -0.0915855095
#> 95   95 -0.1089185 -1.217507243 -0.164615616 -0.093923244 -0.7002128363
#> 96   96 -0.1089185  0.032136790 -0.091642112 -0.033759943  0.2798928916
#> 97   97 -0.1089185 -0.302263975 -0.094907619 -0.193579772 -0.2918445468
#> 98   98 -0.1089185 -0.500039041 -0.070735056 -0.144132459 -0.3674866855
#> 99   99 -0.1089185  0.212312877 -0.142401382 -0.034188653  0.3301055431
#> 100 100 -0.1089185 -0.115352981  0.130892880 -0.042642371 -0.0335220993
#> 101 101 -0.1089185  0.168026611  0.276260393  0.278223312 -0.1618270427
#> 102 102 -0.1089185 -0.238019720 -0.054992724 -0.054934633  0.0088817542
#> 103 103 -0.1089185 -0.115352981  0.130892880 -0.042066577 -0.0335220993
#> 104 104 -0.1089185  0.039875109  0.106407635 -0.026712077 -0.0514132455
#> 105 105 -0.1089185 -0.302263975 -0.094907619 -0.193003978 -0.2918445468
#> 106 106 -0.1089185  0.212392837  0.133508470  0.209747884  0.0150039848
#> 107 107 -0.1089185 -0.631774545  0.121295860 -0.043157442 -0.4011791646
#> 108 108 -0.1089185  0.623809159  0.183823578  0.426154173 -0.0101586133
#> 109 109 -0.1089185 -0.394250989 -0.204025805 -0.031390722  0.0425842777
#> 110 110 -0.1089185  0.047297556 -0.056293685  0.331669366 -0.0722600296
#> 111 111 -0.1089185  0.625140250  0.231110564  0.062926063  0.3616624773
#> 112 112 -0.1089185  0.067768991  0.305966862  0.308315402 -0.0537727028
#> 113 113 -0.1089185  0.255386561 -0.141154602  0.082677467  0.2389181554
#> 114 114 -0.1089185  0.048745755 -0.095043946  0.107954292  0.1620512307
#> 115 115 -0.1089185  0.805456102  0.253915032  0.104469015  0.6363193989
#> 116 116 -0.1089185 -0.153651908  0.013312478 -0.084574106 -0.1734534651
#> 117 117 -0.1089185  0.356000662 -0.142401382 -0.034188653  0.3926576078
#> 118 118 -0.1089185 -0.265991420 -0.254785091 -0.047608284  0.3803588152
#> 119 119 -0.1089185  0.363500118  0.179826222 -0.102642435  0.0142705012
#> 120 120 -0.1089185  1.002886534  0.154098116  0.119695193  0.7771285176
#> 121 121 -0.1089185  0.248837486 -0.140778735 -0.051030574  0.3732726872
#> 122 122 -0.1089185 -0.721616387 -0.094907619 -0.193579772 -0.3128113151
#> 123 123 -0.1089185 -0.500039041 -0.080474466 -0.106644216 -0.3884466290
#> 124 124 -0.1089185  0.121753350 -0.142720602 -0.034188653  0.0896707699
#> 125 125 -0.1089185  0.121753350 -0.142720602 -0.034188653  0.0896707699
#> 126 126 -0.1089185 -0.498541564 -0.152067818 -0.042066577  0.0025561482
#> 127 127 -0.1089185 -0.656547189  0.009112183 -0.193003978 -0.3488895595
#> 128 128 -0.1089185 -0.649610758  0.136403240  0.141452404 -0.8303508162
#> 129 129 -0.1089185 -0.014185555  0.272263037 -0.041049959 -0.0825714841
#> 130 130 -0.1089185 -0.509201765 -0.088822838 -0.034764448 -0.2214247882
#> 131 131 -0.1089185 -0.487701625 -0.213287964 -0.034188653  0.0325627103
#> 132 132 -0.1089185 -0.372906893 -0.070181459  0.235959725 -0.5844206810
#> 133 133 -0.1089185 -1.246025443 -0.106651407 -0.123486137 -0.9517944455
#> 134 134 -0.1089185 -0.395089388 -0.091430321 -0.124782051 -0.0543473065
#> 135 135 -0.1089185  1.102757573 -0.041038889 -0.047839535  1.0625767708
#> 136 136 -0.1089185 -0.678763926  0.209152408 -0.053195136 -0.2556986511
#> 137 137 -0.1089185  1.102757573 -0.041038889 -0.047263740  1.0625767708
#> 138 138 -0.1089185 -0.055852242  0.179826222 -0.103218229 -0.0066962224
#> 139 139 -0.1089185 -0.302263975 -0.094907619 -0.193579772 -0.2918445468
#> 140 140 -0.1089185  0.579055965  0.043305740  0.082677467  0.2890213132
#> 141 141 -0.1089185  0.108707525  0.141877435 -0.095570254  0.0126400366
#> 142 142 -0.1089185 -0.092663884  0.101602456  0.079192190 -0.3069892824
#> 143 143 -0.1089185  0.237004504 -0.254785091 -0.031966516  0.7465579510
#> 144 144 -0.1089185  0.001752341  0.102576725  0.127956054 -0.0847579688
#> 145 145 -0.1089185  0.111756593  0.121295860 -0.043157442  0.2534533739
#> 146 146 -0.1089185  1.037585378  0.449405938 -0.042873396  0.5689467788
#> 147 147 -0.1089185  0.318442822 -0.091642112 -0.034764448  0.3115586936
#> 148 148 -0.1089185  0.433095783 -0.117106400 -0.033759943  0.7276204228
#> 149 149 -0.1089185 -0.656547189  0.009112183 -0.193003978 -0.3488895595
#> 150 150 -0.1089185  0.190785393  0.109518692  0.127956054 -0.0626988336
#> 151 151 -0.1089185  0.662697971  0.231110564  0.062926063  0.3992202580
#> 152 152 -0.1089185 -0.414119095  0.099070877 -0.132428984 -0.1788479537
#> 153 153 -0.1089185  0.127729103  0.109518692  0.127956054 -0.0732357353
#> 154 154 -0.1089185  0.930634618  0.367106926  0.062926063  0.4211564362
#> 155 155 -0.1089185  0.882877350  0.345351070 -0.059090959  0.7504030466
#> 156 156 -0.1089185 -0.968132436  0.011678435 -0.034764448 -0.1799301207
#> 157 157 -0.1089185  0.127729103  0.109518692  0.127956054 -0.0732357353
#> 158 158 -0.1089185 -0.886563122  0.342485763 -0.064260791 -0.6665673852
#> 159 159 -0.1089185  0.318442822 -0.090395331  0.082677467  0.1986957937
#> 160 160 -0.1089185  0.010184802  0.080431510 -0.007705593 -0.1241042763
#>     experience_years
#> 1       -0.095032126
#> 2        0.202811182
#> 3       -0.191720083
#> 4       -0.038184840
#> 5        0.305992693
#> 6       -0.193556398
#> 7        0.159997404
#> 8       -0.198044941
#> 9       -0.069612838
#> 10      -0.168905795
#> 11       0.338053495
#> 12       0.106894255
#> 13       0.112098098
#> 14      -0.209505379
#> 15       0.082870215
#> 16      -0.110916719
#> 17      -0.188567817
#> 18       0.224718496
#> 19       0.300742656
#> 20       0.163453579
#> 21      -0.038026858
#> 22       0.187858343
#> 23      -0.099029422
#> 24       0.210853547
#> 25      -0.529957652
#> 26       0.309643000
#> 27      -0.272170067
#> 28      -0.284396172
#> 29      -0.093333736
#> 30      -0.051280919
#> 31       0.030146642
#> 32       0.077096522
#> 33      -0.193556398
#> 34       0.094259664
#> 35      -0.163443387
#> 36       0.223713502
#> 37      -0.096770249
#> 38      -0.099029422
#> 39      -0.122481100
#> 40       0.237979650
#> 41       0.071962260
#> 42      -0.164019167
#> 43      -0.198044941
#> 44       0.177515760
#> 45      -0.003805366
#> 46       0.033932421
#> 47       0.065938644
#> 48      -0.045894649
#> 49       0.057337515
#> 50      -0.172431022
#> 51       0.170481592
#> 52      -0.007286242
#> 53       0.274566174
#> 54       0.195338637
#> 55      -0.234081402
#> 56       0.144747674
#> 57      -0.113883331
#> 58      -0.199815363
#> 59      -0.618199825
#> 60      -0.041301645
#> 61      -0.092704572
#> 62      -0.296535194
#> 63       0.092232756
#> 64       0.104913622
#> 65      -0.642979085
#> 66       0.024802141
#> 67      -0.017297367
#> 68       0.152840897
#> 69      -0.235038340
#> 70      -0.197469145
#> 71      -0.122804850
#> 72       0.154653996
#> 73       0.183439851
#> 74       0.189114049
#> 75      -0.639900982
#> 76      -0.017297367
#> 77      -0.016691517
#> 78      -0.057250224
#> 79       0.002574214
#> 80      -0.214267790
#> 81       0.003267670
#> 82       0.241633460
#> 83       0.095413566
#> 84      -0.091924533
#> 85       0.144478813
#> 86       0.132908598
#> 87      -0.655940235
#> 88      -0.025206547
#> 89      -0.028631434
#> 90       0.214812189
#> 91       0.251449406
#> 92      -0.091775179
#> 93       0.287468910
#> 94      -0.131867141
#> 95      -0.149837151
#> 96      -0.013435561
#> 97       0.386986434
#> 98       0.191233724
#> 99       0.167715847
#> 100     -0.061162975
#> 101     -0.115711577
#> 102     -0.028055642
#> 103     -0.061738770
#> 104      0.120511234
#> 105      0.386410624
#> 106     -0.036949072
#> 107     -0.199815363
#> 108      0.132908598
#> 109     -0.092500329
#> 110     -0.046899635
#> 111      0.078359678
#> 112     -0.383822083
#> 113      0.183863997
#> 114     -0.017297367
#> 115     -0.080328770
#> 116      0.199981645
#> 117      0.248851538
#> 118     -0.235038340
#> 119      0.380964279
#> 120      0.060883112
#> 121      0.176292628
#> 122     -0.011399213
#> 123      0.184444845
#> 124      0.317910284
#> 125      0.317910284
#> 126     -0.198044941
#> 127     -0.014847415
#> 128      0.011802785
#> 129     -0.053908702
#> 130     -0.055271138
#> 131     -0.163869277
#> 132      0.154653996
#> 133      0.044825193
#> 134     -0.015611269
#> 135      0.237977520
#> 136     -0.470103979
#> 137      0.237401724
#> 138     -0.016845550
#> 139      0.386986434
#> 140      0.272969902
#> 141      0.158678696
#> 142      0.142449155
#> 143     -0.113883331
#> 144     -0.035104025
#> 145     -0.110916719
#> 146      0.171024472
#> 147      0.242209256
#> 148     -0.034739576
#> 149     -0.014847415
#> 150      0.124927968
#> 151      0.078359678
#> 152     -0.092994668
#> 153      0.072408520
#> 154      0.188363791
#> 155     -0.044867311
#> 156     -0.656197846
#> 157      0.072408520
#> 158     -0.389302522
#> 159      0.236383408
#> 160      0.170481592
#> 
#> $metadata
#> $metadata$scale
#> [1] "log odds"
#> 
#> $metadata$engine
#> [1] "xgboost"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ml_shap"
```

For tuning and an independent outer assessment ([Varma and Simon
2006](#ref-varma2006)), add multiple named candidates for the same
engine and declare `inner_k`. The inner folds select the candidate by
log loss, then the outer fold assesses it. Comparison of the resulting
engine scores is not an independent evaluation of the overall winner. No
unseen factor category is silently merged; revise the coding or
resampling plan explicitly. Class balancing uses only training
frequencies and can distort probability calibration. Use a genuinely
independent evaluation sample for permutation importance. Tree SHAP is
on the log-odds scale and describes the fitted model, not causal
effects.

## Part IX. Extended reproducible synthetic case studies (10A)

Four additional fixed synthetic CSV files are installed under
`examples/agronomy/`. The bilingual dictionary identifies the
hypothetical questions, scales, units, factor levels, and sampling
limitations. One row is one independent hypothetical respondent. No
values are empirical findings. The source repository includes the exact
generator and independent numerical reference calculations. The four
files comprise 240 development farms, 160 separate assessment farms, 320
exploratory scale respondents, and 320 separate confirmatory scale
respondents. These sizes illustrate the workflow, not sample size
recommendations.

### 10A.1. Read and inspect the fixed inputs

``` r

source(system.file('examples', 'agronomy', 'load_cases.R',
                   package = 'agriFormFlow', mustWork = TRUE))
train <- case_data('farm_development')
test <- case_data('farm_validation')
stopifnot(!length(intersect(train$farm_id, test$farm_id)))
train$farm_id <- test$farm_id <- NULL
form_audit(train)
#> agriFormFlow data audit
#>  Rows: 240 | Variables: 12 | Duplicate rows: 0
#>          variable         type n_nonmissing missing_n missing_pct unique_n
#>            region      nominal          240         0           0        3
#>           area_ha quantitative          240         0           0      223
#>  experience_years quantitative          240         0           0      167
#>         extension      nominal          240         0           0        3
#>      soil_testing      nominal          240         0           0        3
#>   fertilizer_plan      nominal          240         0           0        3
#>          adoption       binary          240         0           0        2
#>            advice       binary          240         0           0        2
#>         soil_test       binary          240         0           0        2
#>     nutrient_plan       binary          240         0           0        2
#>        cover_crop       binary          240         0           0        2
#>   erosion_control       binary          240         0           0        2
#>  protected_n unlabelled_na_n
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
form_sample_adequacy(train, variables = case_items, method = 'MCA')
#> $summary
#>     n n_complete n_incomplete p free_parameters complete_per_parameter kish_ess
#> 1 240        240            0 5              NA                     NA       NA
#>   n_sparse_categories n_absent_categories n_group_unavailable design_present
#> 1                   0                   0                  NA          FALSE
#> 
#> $variables
#>          variable n_observed n_protected n_other_unavailable
#> 1          advice        240           0                   0
#> 2       soil_test        240           0                   0
#> 3   nutrient_plan        240           0                   0
#> 4      cover_crop        240           0                   0
#> 5 erosion_control        240           0                   0
#> 
#> $categories
#>           variable category   n n_complete  rare
#> 1           advice       no 123        123 FALSE
#> 2           advice      yes 117        117 FALSE
#> 3        soil_test       no 108        108 FALSE
#> 4        soil_test      yes 132        132 FALSE
#> 5    nutrient_plan       no 130        130 FALSE
#> 6    nutrient_plan      yes 110        110 FALSE
#> 7       cover_crop       no 114        114 FALSE
#> 8       cover_crop      yes 126        126 FALSE
#> 9  erosion_control       no 128        128 FALSE
#> 10 erosion_control      yes 112        112 FALSE
#> 
#> $pairs
#>          variable1       variable2 n_complete
#> 1           advice          advice        240
#> 2           advice       soil_test        240
#> 3        soil_test       soil_test        240
#> 4           advice   nutrient_plan        240
#> 5        soil_test   nutrient_plan        240
#> 6    nutrient_plan   nutrient_plan        240
#> 7           advice      cover_crop        240
#> 8        soil_test      cover_crop        240
#> 9    nutrient_plan      cover_crop        240
#> 10      cover_crop      cover_crop        240
#> 11          advice erosion_control        240
#> 12       soil_test erosion_control        240
#> 13   nutrient_plan erosion_control        240
#> 14      cover_crop erosion_control        240
#> 15 erosion_control erosion_control        240
#> 
#> $groups
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $metadata
#> $metadata$method
#> [1] "MCA"
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$group
#> NULL
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive; complete block, no adequacy cutoff"
#> 
#> 
#> attr(,"class")
#> [1] "agri_sample_adequacy"
```

The IDs are excluded from the analysis. The script checks category codes
before converting them to factors. The files are intentionally complete
and unweighted, so the example does not demonstrate a correction for
selective participation, missing data or complex sampling. Those methods
are discussed in the corresponding vignettes.

### 10A.2. Soil management and adoption

``` r

tab <- assoc_table(train, 'soil_testing', 'fertilizer_plan')
assoc_test(tab, method = 'chisq')
#> Association test: chisq 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 18.051, df = 4, p-value = 0.001206
assoc_effect(tab, B = 0, include_directional = FALSE)
#> Cramer's V = 0.172
ca <- ca_fit(tab, backend = 'native', nd = 2L)
form_table(ca, language = 'pt-BR')
#> $raw
#> $raw$eigen
#>   dimension eigenvalue  percent cumulative
#> 1         1 0.06094693 81.03125   81.03125
#> 2         2 0.01426718 18.96875  100.00000
#> 
#> $raw$row_points
#>                 point status      mass  distance2    inertia inertia_share
#> never           never active 0.1958333 0.12285084 0.02405829     0.3198641
#> occasional occasional active 0.5125000 0.02104551 0.01078582     0.1434016
#> regular       regular active 0.2916667 0.13841141 0.04036999     0.5367343
#>            inertia_retained inertia_selected contribution_selected
#> never            0.02405829       0.02405829             0.3198641
#> occasional       0.01078582       0.01078582             0.1434016
#> regular          0.04036999       0.04036999             0.5367343
#>            cos2_retained cos2_selected mean_contribution above_mean_inertia
#> never                  1             1         0.3333333              FALSE
#> occasional             1             1         0.3333333              FALSE
#> regular                1             1         0.3333333               TRUE
#>            low_mass
#> never         FALSE
#> occasional    FALSE
#> regular       FALSE
#> 
#> $raw$column_points
#>                 point status      mass  distance2    inertia inertia_share
#> fixed           fixed active 0.5416667 0.05146995 0.02787955     0.3706692
#> soil_based soil_based active 0.2833333 0.09721070 0.02754303     0.3661950
#> mixed           mixed active 0.1750000 0.11309442 0.01979152     0.2631358
#>            inertia_retained inertia_selected contribution_selected
#> fixed            0.02787955       0.02787955             0.3706692
#> soil_based       0.02754303       0.02754303             0.3661950
#> mixed            0.01979152       0.01979152             0.2631358
#>            cos2_retained cos2_selected mean_contribution above_mean_inertia
#> fixed                  1             1         0.3333333               TRUE
#> soil_based             1             1         0.3333333               TRUE
#> mixed                  1             1         0.3333333              FALSE
#>            low_mass
#> fixed         FALSE
#> soil_based    FALSE
#> mixed         FALSE
#> 
#> $raw$row_axes
#>        point axis status      mass  coordinate contribution       cos2
#> 1      never    1 active 0.1958333 -0.28966544   0.26960513 0.68299142
#> 2 occasional    1 active 0.5125000 -0.09878630   0.08206075 0.46369668
#> 3    regular    1 active 0.2916667  0.36807130   0.64833412 0.97879565
#> 4      never    2 active 0.1958333  0.19734429   0.53456154 0.31700858
#> 5 occasional    2 active 0.5125000 -0.10623925   0.40543925 0.53630332
#> 6    regular    2 active 0.2916667  0.05417494   0.05999922 0.02120435
#>   mean_contribution low_mass above_mean     side
#> 1         0.3333333    FALSE      FALSE negative
#> 2         0.3333333    FALSE      FALSE negative
#> 3         0.3333333    FALSE       TRUE positive
#> 4         0.3333333    FALSE       TRUE positive
#> 5         0.3333333    FALSE       TRUE negative
#> 6         0.3333333    FALSE      FALSE positive
#> 
#> $raw$column_axes
#>        point axis status      mass   coordinate contribution        cos2
#> 1      fixed    1 active 0.5416667 -0.226802159  0.457166751 0.999403009
#> 2 soil_based    1 active 0.2833333  0.282497389  0.371000679 0.820946433
#> 3      mixed    1 active 0.1750000  0.244629958  0.171832570 0.529149156
#> 4      fixed    2 active 0.5416667 -0.005543203  0.001166583 0.000596991
#> 5 soil_based    2 active 0.2833333 -0.131931505  0.345665987 0.179053567
#> 6      mixed    2 active 0.1750000  0.230760921  0.653167430 0.470850844
#>   mean_contribution low_mass above_mean     side
#> 1         0.3333333    FALSE       TRUE negative
#> 2         0.3333333    FALSE       TRUE positive
#> 3         0.3333333    FALSE      FALSE positive
#> 4         0.3333333    FALSE      FALSE negative
#> 5         0.3333333    FALSE       TRUE negative
#> 6         0.3333333    FALSE       TRUE positive
#> 
#> $raw$row_rank
#>        point axis status      mass  coordinate contribution       cos2
#> 3    regular    1 active 0.2916667  0.36807130   0.64833412 0.97879565
#> 1      never    1 active 0.1958333 -0.28966544   0.26960513 0.68299142
#> 2 occasional    1 active 0.5125000 -0.09878630   0.08206075 0.46369668
#> 4      never    2 active 0.1958333  0.19734429   0.53456154 0.31700858
#> 5 occasional    2 active 0.5125000 -0.10623925   0.40543925 0.53630332
#> 6    regular    2 active 0.2916667  0.05417494   0.05999922 0.02120435
#>   mean_contribution low_mass above_mean     side rank
#> 3         0.3333333    FALSE       TRUE positive    1
#> 1         0.3333333    FALSE      FALSE negative    2
#> 2         0.3333333    FALSE      FALSE negative    3
#> 4         0.3333333    FALSE       TRUE positive    1
#> 5         0.3333333    FALSE       TRUE negative    2
#> 6         0.3333333    FALSE      FALSE positive    3
#> 
#> $raw$column_rank
#>        point axis status      mass   coordinate contribution        cos2
#> 1      fixed    1 active 0.5416667 -0.226802159  0.457166751 0.999403009
#> 2 soil_based    1 active 0.2833333  0.282497389  0.371000679 0.820946433
#> 3      mixed    1 active 0.1750000  0.244629958  0.171832570 0.529149156
#> 6      mixed    2 active 0.1750000  0.230760921  0.653167430 0.470850844
#> 5 soil_based    2 active 0.2833333 -0.131931505  0.345665987 0.179053567
#> 4      fixed    2 active 0.5416667 -0.005543203  0.001166583 0.000596991
#>   mean_contribution low_mass above_mean     side rank
#> 1         0.3333333    FALSE       TRUE negative    1
#> 2         0.3333333    FALSE       TRUE positive    2
#> 3         0.3333333    FALSE      FALSE positive    3
#> 6         0.3333333    FALSE       TRUE positive    1
#> 5         0.3333333    FALSE       TRUE negative    2
#> 4         0.3333333    FALSE      FALSE negative    3
#> 
#> $raw$cells
#>          row     column observed expected pearson_residual chisq_component
#> 1      never      fixed       32 25.45833       1.29650270    1.6809192580
#> 2 occasional      fixed       73 66.62500       0.78101896    0.6099906191
#> 3    regular      fixed       25 37.91667      -2.09766135    4.4001831502
#> 4      never soil_based        6 13.31667      -2.00500521    4.0200458907
#> 5 occasional soil_based       35 34.85000       0.02540913    0.0006456241
#> 6    regular soil_based       27 19.83333       1.60923456    2.5896358543
#> 7      never      mixed        9  8.22500       0.27023012    0.0730243161
#> 8 occasional      mixed       15 21.52500      -1.40640025    1.9779616725
#> 9    regular      mixed       18 12.25000       1.64285714    2.6989795918
#>        inertia reference_share selected selected_share low_expected
#> 1 0.0070038302    0.0931185705     TRUE   0.0931185705        FALSE
#> 2 0.0025416276    0.0337918994     TRUE   0.0337918994        FALSE
#> 3 0.0183340965    0.2437587427     TRUE   0.2437587427        FALSE
#> 4 0.0167501912    0.2227001237     TRUE   0.2227001237        FALSE
#> 5 0.0000026901    0.0000357659     TRUE   0.0000357659        FALSE
#> 6 0.0107901494    0.1434591149     TRUE   0.1434591149        FALSE
#> 7 0.0003042680    0.0040453579     TRUE   0.0040453579        FALSE
#> 8 0.0082415070    0.1095739504     TRUE   0.1095739504        FALSE
#> 9 0.0112457483    0.1495164745     TRUE   0.1495164745        FALSE
#> 
#> $raw$cell_rank
#>          row     column observed expected pearson_residual chisq_component
#> 3    regular      fixed       25 37.91667      -2.09766135    4.4001831502
#> 4      never soil_based        6 13.31667      -2.00500521    4.0200458907
#> 9    regular      mixed       18 12.25000       1.64285714    2.6989795918
#> 6    regular soil_based       27 19.83333       1.60923456    2.5896358543
#> 8 occasional      mixed       15 21.52500      -1.40640025    1.9779616725
#> 1      never      fixed       32 25.45833       1.29650270    1.6809192580
#> 2 occasional      fixed       73 66.62500       0.78101896    0.6099906191
#> 7      never      mixed        9  8.22500       0.27023012    0.0730243161
#> 5 occasional soil_based       35 34.85000       0.02540913    0.0006456241
#>        inertia reference_share selected selected_share low_expected rank
#> 3 0.0183340965    0.2437587427     TRUE   0.2437587427        FALSE    1
#> 4 0.0167501912    0.2227001237     TRUE   0.2227001237        FALSE    2
#> 9 0.0112457483    0.1495164745     TRUE   0.1495164745        FALSE    3
#> 6 0.0107901494    0.1434591149     TRUE   0.1434591149        FALSE    4
#> 8 0.0082415070    0.1095739504     TRUE   0.1095739504        FALSE    5
#> 1 0.0070038302    0.0931185705     TRUE   0.0931185705        FALSE    6
#> 2 0.0025416276    0.0337918994     TRUE   0.0337918994        FALSE    7
#> 7 0.0003042680    0.0040453579     TRUE   0.0040453579        FALSE    8
#> 5 0.0000026901    0.0000357659     TRUE   0.0000357659        FALSE    9
#> 
#> 
#> $display
#> $display$eigen
#>   dimension eigenvalue percent cumulative
#> 1         1      0,061  81,031     81,031
#> 2         2      0,014  18,969    100,000
#> 
#> $display$row_points
#>                 point status  mass distance2 inertia inertia_share
#> never           never active 0,196     0,123   0,024         0,320
#> occasional occasional active 0,512     0,021   0,011         0,143
#> regular       regular active 0,292     0,138   0,040         0,537
#>            inertia_retained inertia_selected contribution_selected
#> never                 0,024            0,024                 0,320
#> occasional            0,011            0,011                 0,143
#> regular               0,040            0,040                 0,537
#>            cos2_retained cos2_selected mean_contribution above_mean_inertia
#> never              1,000         1,000             0,333              FALSE
#> occasional         1,000         1,000             0,333              FALSE
#> regular            1,000         1,000             0,333               TRUE
#>            low_mass
#> never         FALSE
#> occasional    FALSE
#> regular       FALSE
#> 
#> $display$column_points
#>                 point status  mass distance2 inertia inertia_share
#> fixed           fixed active 0,542     0,051   0,028         0,371
#> soil_based soil_based active 0,283     0,097   0,028         0,366
#> mixed           mixed active 0,175     0,113   0,020         0,263
#>            inertia_retained inertia_selected contribution_selected
#> fixed                 0,028            0,028                 0,371
#> soil_based            0,028            0,028                 0,366
#> mixed                 0,020            0,020                 0,263
#>            cos2_retained cos2_selected mean_contribution above_mean_inertia
#> fixed              1,000         1,000             0,333               TRUE
#> soil_based         1,000         1,000             0,333               TRUE
#> mixed              1,000         1,000             0,333              FALSE
#>            low_mass
#> fixed         FALSE
#> soil_based    FALSE
#> mixed         FALSE
#> 
#> $display$row_axes
#>        point axis status  mass coordinate contribution  cos2 mean_contribution
#> 1      never    1 active 0,196     -0,290        0,270 0,683             0,333
#> 2 occasional    1 active 0,512     -0,099        0,082 0,464             0,333
#> 3    regular    1 active 0,292      0,368        0,648 0,979             0,333
#> 4      never    2 active 0,196      0,197        0,535 0,317             0,333
#> 5 occasional    2 active 0,512     -0,106        0,405 0,536             0,333
#> 6    regular    2 active 0,292      0,054        0,060 0,021             0,333
#>   low_mass above_mean     side
#> 1    FALSE      FALSE negative
#> 2    FALSE      FALSE negative
#> 3    FALSE       TRUE positive
#> 4    FALSE       TRUE positive
#> 5    FALSE       TRUE negative
#> 6    FALSE      FALSE positive
#> 
#> $display$column_axes
#>        point axis status  mass coordinate contribution      cos2
#> 1      fixed    1 active 0,542     -0,227        0,457     0,999
#> 2 soil_based    1 active 0,283      0,282        0,371     0,821
#> 3      mixed    1 active 0,175      0,245        0,172     0,529
#> 4      fixed    2 active 0,542     -0,006        0,001 5,970e-04
#> 5 soil_based    2 active 0,283     -0,132        0,346     0,179
#> 6      mixed    2 active 0,175      0,231        0,653     0,471
#>   mean_contribution low_mass above_mean     side
#> 1             0,333    FALSE       TRUE negative
#> 2             0,333    FALSE       TRUE positive
#> 3             0,333    FALSE      FALSE positive
#> 4             0,333    FALSE      FALSE negative
#> 5             0,333    FALSE       TRUE negative
#> 6             0,333    FALSE       TRUE positive
#> 
#> $display$row_rank
#>        point axis status  mass coordinate contribution  cos2 mean_contribution
#> 3    regular    1 active 0,292      0,368        0,648 0,979             0,333
#> 1      never    1 active 0,196     -0,290        0,270 0,683             0,333
#> 2 occasional    1 active 0,512     -0,099        0,082 0,464             0,333
#> 4      never    2 active 0,196      0,197        0,535 0,317             0,333
#> 5 occasional    2 active 0,512     -0,106        0,405 0,536             0,333
#> 6    regular    2 active 0,292      0,054        0,060 0,021             0,333
#>   low_mass above_mean     side rank
#> 3    FALSE       TRUE positive    1
#> 1    FALSE      FALSE negative    2
#> 2    FALSE      FALSE negative    3
#> 4    FALSE       TRUE positive    1
#> 5    FALSE       TRUE negative    2
#> 6    FALSE      FALSE positive    3
#> 
#> $display$column_rank
#>        point axis status  mass coordinate contribution      cos2
#> 1      fixed    1 active 0,542     -0,227        0,457     0,999
#> 2 soil_based    1 active 0,283      0,282        0,371     0,821
#> 3      mixed    1 active 0,175      0,245        0,172     0,529
#> 6      mixed    2 active 0,175      0,231        0,653     0,471
#> 5 soil_based    2 active 0,283     -0,132        0,346     0,179
#> 4      fixed    2 active 0,542     -0,006        0,001 5,970e-04
#>   mean_contribution low_mass above_mean     side rank
#> 1             0,333    FALSE       TRUE negative    1
#> 2             0,333    FALSE       TRUE positive    2
#> 3             0,333    FALSE      FALSE positive    3
#> 6             0,333    FALSE       TRUE positive    1
#> 5             0,333    FALSE       TRUE negative    2
#> 4             0,333    FALSE      FALSE negative    3
#> 
#> $display$cells
#>          row     column observed expected pearson_residual chisq_component
#> 1      never      fixed   32,000   25,458            1,297           1,681
#> 2 occasional      fixed   73,000   66,625            0,781           0,610
#> 3    regular      fixed   25,000   37,917           -2,098           4,400
#> 4      never soil_based    6,000   13,317           -2,005           4,020
#> 5 occasional soil_based   35,000   34,850            0,025       6,456e-04
#> 6    regular soil_based   27,000   19,833            1,609           2,590
#> 7      never      mixed    9,000    8,225            0,270           0,073
#> 8 occasional      mixed   15,000   21,525           -1,406           1,978
#> 9    regular      mixed   18,000   12,250            1,643           2,699
#>     inertia reference_share selected selected_share low_expected
#> 1     0,007           0,093     TRUE          0,093        FALSE
#> 2     0,003           0,034     TRUE          0,034        FALSE
#> 3     0,018           0,244     TRUE          0,244        FALSE
#> 4     0,017           0,223     TRUE          0,223        FALSE
#> 5 2,690e-06       3,577e-05     TRUE      3,577e-05        FALSE
#> 6     0,011           0,143     TRUE          0,143        FALSE
#> 7 3,043e-04           0,004     TRUE          0,004        FALSE
#> 8     0,008           0,110     TRUE          0,110        FALSE
#> 9     0,011           0,150     TRUE          0,150        FALSE
#> 
#> $display$cell_rank
#>          row     column observed expected pearson_residual chisq_component
#> 3    regular      fixed   25,000   37,917           -2,098           4,400
#> 4      never soil_based    6,000   13,317           -2,005           4,020
#> 9    regular      mixed   18,000   12,250            1,643           2,699
#> 6    regular soil_based   27,000   19,833            1,609           2,590
#> 8 occasional      mixed   15,000   21,525           -1,406           1,978
#> 1      never      fixed   32,000   25,458            1,297           1,681
#> 2 occasional      fixed   73,000   66,625            0,781           0,610
#> 7      never      mixed    9,000    8,225            0,270           0,073
#> 5 occasional soil_based   35,000   34,850            0,025       6,456e-04
#>     inertia reference_share selected selected_share low_expected rank
#> 3     0,018           0,244     TRUE          0,244        FALSE    1
#> 4     0,017           0,223     TRUE          0,223        FALSE    2
#> 9     0,011           0,150     TRUE          0,150        FALSE    3
#> 6     0,011           0,143     TRUE          0,143        FALSE    4
#> 8     0,008           0,110     TRUE          0,110        FALSE    5
#> 1     0,007           0,093     TRUE          0,093        FALSE    6
#> 2     0,003           0,034     TRUE          0,034        FALSE    7
#> 7 3,043e-04           0,004     TRUE          0,004        FALSE    8
#> 5 2,690e-06       3,577e-05     TRUE      3,577e-05        FALSE    9
#> 
#> 
#> $captions
#>                                                eigen 
#>                          "Autovalores e inércia (%)" 
#>                                           row_points 
#>           "Massas e contribuições totais das linhas" 
#>                                        column_points 
#>          "Massas e contribuições totais das colunas" 
#>                                             row_axes 
#>           "Contribuições e cos² das linhas por eixo" 
#>                                          column_axes 
#>          "Contribuições e cos² das colunas por eixo" 
#>                                             row_rank 
#>                "Ranking de contribuições das linhas" 
#>                                          column_rank 
#>               "Ranking de contribuições das colunas" 
#>                                                cells 
#>          "Contribuições das células ao qui-quadrado" 
#>                                            cell_rank 
#> "Ranking de contribuições das células de referência" 
#> 
#> $notes
#>  [1] "Contribuições e cos² da AC são frações; percentuais de inércia usam escala de 0 a 100. Pontos suplementares não definem eixos; os denominadores do subconjunto e da referência são distintos."
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."                                                                
#>  [3] "source_class = agri_ca"                                                                                                                                                                       
#>  [4] "method = CA"                                                                                                                                                                                  
#>  [5] "engine = native"                                                                                                                                                                              
#>  [6] "n_reference = 240"                                                                                                                                                                            
#>  [7] "survey_table = FALSE"                                                                                                                                                                         
#>  [8] "diagnostics.method = CA"                                                                                                                                                                      
#>  [9] "diagnostics.engine = native"                                                                                                                                                                  
#> [10] "diagnostics.n_reference = 240"                                                                                                                                                                
#> [11] "diagnostics.survey_table = FALSE"                                                                                                                                                             
#> [12] "diagnostics.axes = 1, 2"                                                                                                                                                                      
#> [13] "diagnostics.retained_axes = 1, 2"                                                                                                                                                             
#> [14] "diagnostics.top_n = 10"                                                                                                                                                                       
#> [15] "diagnostics.min_mass = NULL"                                                                                                                                                                  
#> [16] "diagnostics.min_cos2 = NULL"                                                                                                                                                                  
#> [17] "diagnostics.min_contribution = NULL"                                                                                                                                                          
#> [18] "diagnostics.sparse_mass = 0.01"                                                                                                                                                               
#> [19] "diagnostics.expected_cutoff = 5"                                                                                                                                                              
#> [20] "diagnostics.frequency_type = integer"                                                                                                                                                         
#> [21] "diagnostics.is_subset = FALSE"                                                                                                                                                                
#> [22] "diagnostics.reference_inertia = 0.0752141082372033"                                                                                                                                           
#> [23] "diagnostics.selected_residual_inertia = 0.0752141082372033"                                                                                                                                   
#> [24] "diagnostics.numerical_inertia_difference = 0"                                                                                                                                                 
#> [25] "diagnostics.excluded.rows = [0 values; see metadata]"                                                                                                                                         
#> [26] "diagnostics.excluded.cols = [0 values; see metadata]"                                                                                                                                         
#> [27] "diagnostics.scale = fraction"                                                                                                                                                                 
#> [28] "diagnostics.thresholds = descriptive only"                                                                                                                                                    
#> [29] "diagnostics.inference = not performed"                                                                                                                                                        
#> [30] "diagnostics.orientation = sign arbitrary; tied axes may rotate"                                                                                                                               
#> [31] "presentation.language = pt-BR"                                                                                                                                                                
#> [32] "presentation.digits = 3"                                                                                                                                                                      
#> [33] "presentation.decimal_mark = ,"                                                                                                                                                                
#> [34] "presentation.include_individuals = FALSE"                                                                                                                                                     
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_ca"
#> 
#> $metadata$method
#> [1] "CA"
#> 
#> $metadata$engine
#> [1] "native"
#> 
#> $metadata$n_reference
#> [1] 240
#> 
#> $metadata$survey_table
#> [1] FALSE
#> 
#> $metadata$diagnostics
#> $metadata$diagnostics$method
#> [1] "CA"
#> 
#> $metadata$diagnostics$engine
#> [1] "native"
#> 
#> $metadata$diagnostics$n_reference
#> [1] 240
#> 
#> $metadata$diagnostics$survey_table
#> [1] FALSE
#> 
#> $metadata$diagnostics$axes
#> [1] 1 2
#> 
#> $metadata$diagnostics$retained_axes
#> [1] 1 2
#> 
#> $metadata$diagnostics$top_n
#> [1] 10
#> 
#> $metadata$diagnostics$min_mass
#> NULL
#> 
#> $metadata$diagnostics$min_cos2
#> NULL
#> 
#> $metadata$diagnostics$min_contribution
#> NULL
#> 
#> $metadata$diagnostics$sparse_mass
#> [1] 0.01
#> 
#> $metadata$diagnostics$expected_cutoff
#> [1] 5
#> 
#> $metadata$diagnostics$frequency_type
#> [1] "integer"
#> 
#> $metadata$diagnostics$is_subset
#> [1] FALSE
#> 
#> $metadata$diagnostics$reference_inertia
#> [1] 0.07521411
#> 
#> $metadata$diagnostics$selected_residual_inertia
#> [1] 0.07521411
#> 
#> $metadata$diagnostics$numerical_inertia_difference
#> [1] 0
#> 
#> $metadata$diagnostics$excluded
#> $metadata$diagnostics$excluded$rows
#> character(0)
#> 
#> $metadata$diagnostics$excluded$cols
#> character(0)
#> 
#> 
#> $metadata$diagnostics$scale
#> [1] "fraction"
#> 
#> $metadata$diagnostics$thresholds
#> [1] "descriptive only"
#> 
#> $metadata$diagnostics$inference
#> [1] "not performed"
#> 
#> $metadata$diagnostics$orientation
#> [1] "sign arbitrary; tied axes may rotate"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "pt-BR"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] ","
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
form_plot_ca(ca, type = 'symmetric', language = 'pt-BR')
```

![](v12-agronomic-case-studies_files/figure-html/case10a-soil-1.png)

``` r

# Separate optional uncertainty analysis:
ca_b <- ca_stability(ca, B = 999L, seed = 10416L,
                    backend = 'native', alignment = 'procrustes')
form_table(ca_b)
#> $raw
#> $raw$row_boot
#>        point dimension        mean         se       lower        upper   n
#> 1      never         1 -0.30350270 0.11394038 -0.53606274 -0.081283925 999
#> 2      never         2  0.20312587 0.10353103  0.01323440  0.414881253 999
#> 3 occasional         1 -0.10132186 0.06288884 -0.22428352  0.023538534 999
#> 4 occasional         2 -0.10998455 0.05586604 -0.21948128 -0.005844165 999
#> 5    regular         1  0.38185501 0.09789305  0.19131232  0.576647912 999
#> 6    regular         2  0.05895984 0.05953343 -0.04887213  0.187411657 999
#> 
#> $raw$column_boot
#>        point dimension         mean         se        lower        upper   n
#> 1      fixed         1 -0.234500357 0.05916754 -0.350255199 -0.117717032 999
#> 2      fixed         2 -0.005119331 0.02882384 -0.060345931  0.051821259 999
#> 3 soil_based         1  0.285972159 0.09554369  0.093771992  0.467370037 999
#> 4 soil_based         2 -0.136735957 0.07085884 -0.276381595 -0.004130384 999
#> 5      mixed         1  0.260230233 0.15058742 -0.039764480  0.559898577 999
#> 6      mixed         2  0.240235272 0.12465496  0.008379496  0.490109446 999
#> 
#> $raw$row_regions
#>        point   n    center1     center2     axis1     axis2     angle
#> 1      never 999 -0.3035027  0.20312587 0.2825427 0.2493468 -160.0946
#> 2 occasional 999 -0.1013219 -0.10998455 0.1582750 0.1316995 -155.2111
#> 3    regular 999  0.3818550  0.05895984 0.2412801 0.1429529 -171.6350
#> 
#> $raw$column_regions
#>        point   n    center1      center2     axis1      axis2     angle
#> 1      fixed 999 -0.2345004 -0.005119331 0.1450999 0.06999083 -175.9882
#> 2 soil_based 999  0.2859722 -0.136735957 0.2343887 0.17273854 -174.3371
#> 3      mixed 999  0.2602302  0.240235272 0.3743329 0.29806251 -163.2504
#> 
#> 
#> $display
#> $display$row_boot
#>        point dimension   mean    se  lower  upper   n
#> 1      never         1 -0.304 0.114 -0.536 -0.081 999
#> 2      never         2  0.203 0.104  0.013  0.415 999
#> 3 occasional         1 -0.101 0.063 -0.224  0.024 999
#> 4 occasional         2 -0.110 0.056 -0.219 -0.006 999
#> 5    regular         1  0.382 0.098  0.191  0.577 999
#> 6    regular         2  0.059 0.060 -0.049  0.187 999
#> 
#> $display$column_boot
#>        point dimension   mean    se  lower  upper   n
#> 1      fixed         1 -0.235 0.059 -0.350 -0.118 999
#> 2      fixed         2 -0.005 0.029 -0.060  0.052 999
#> 3 soil_based         1  0.286 0.096  0.094  0.467 999
#> 4 soil_based         2 -0.137 0.071 -0.276 -0.004 999
#> 5      mixed         1  0.260 0.151 -0.040  0.560 999
#> 6      mixed         2  0.240 0.125  0.008  0.490 999
#> 
#> $display$row_regions
#>        point   n center1 center2 axis1 axis2    angle
#> 1      never 999  -0.304   0.203 0.283 0.249 -160.095
#> 2 occasional 999  -0.101  -0.110 0.158 0.132 -155.211
#> 3    regular 999   0.382   0.059 0.241 0.143 -171.635
#> 
#> $display$column_regions
#>        point   n center1 center2 axis1 axis2    angle
#> 1      fixed 999  -0.235  -0.005 0.145 0.070 -175.988
#> 2 soil_based 999   0.286  -0.137 0.234 0.173 -174.337
#> 3      mixed 999   0.260   0.240 0.374 0.298 -163.250
#> 
#> 
#> $captions
#>                      row_boot                   column_boot 
#>    "Row coordinate bootstrap" "Column coordinate bootstrap" 
#>                   row_regions                column_regions 
#>     "Approximate row regions"  "Approximate column regions" 
#> 
#> $notes
#>  [1] "Coordinate intervals and regions are conditional and not coverage-calibrated; external raw backend regions are not converted automatically."
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."                                
#>  [3] "source_class = agri_ca_stability"                                                                                                           
#>  [4] "bootstrap.backend = native"                                                                                                                 
#>  [5] "bootstrap.region_source = approximate bootstrap dispersion ellipse on first two axes"                                                       
#>  [6] "bootstrap.successful = 999"                                                                                                                 
#>  [7] "bootstrap.failed = 0"                                                                                                                       
#>  [8] "bootstrap.B = 999"                                                                                                                          
#>  [9] "bootstrap.conf_level = 0.95"                                                                                                                
#> [10] "bootstrap.seed = 10416"                                                                                                                     
#> [11] "bootstrap.type = total"                                                                                                                     
#> [12] "bootstrap.alignment = procrustes"                                                                                                           
#> [13] "bootstrap.resampling = multinomial"                                                                                                         
#> [14] "bootstrap.fit_backend = native"                                                                                                             
#> [15] "bootstrap.min_success = 0.8"                                                                                                                
#> [16] "bootstrap.min_success_applied = TRUE"                                                                                                       
#> [17] "bootstrap.adequate = TRUE"                                                                                                                  
#> [18] "bootstrap.interval_method = conditional percentile; not coverage-calibrated"                                                                
#> [19] "method = CA"                                                                                                                                
#> [20] "presentation.language = en"                                                                                                                 
#> [21] "presentation.digits = 3"                                                                                                                    
#> [22] "presentation.decimal_mark = ."                                                                                                              
#> [23] "presentation.include_individuals = FALSE"                                                                                                   
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_ca_stability"
#> 
#> $metadata$bootstrap
#> $metadata$bootstrap$backend
#> [1] "native"
#> 
#> $metadata$bootstrap$region_source
#> [1] "approximate bootstrap dispersion ellipse on first two axes"
#> 
#> $metadata$bootstrap$successful
#> [1] 999
#> 
#> $metadata$bootstrap$failed
#> [1] 0
#> 
#> $metadata$bootstrap$B
#> [1] 999
#> 
#> $metadata$bootstrap$conf_level
#> [1] 0.95
#> 
#> $metadata$bootstrap$seed
#> [1] 10416
#> 
#> $metadata$bootstrap$type
#> [1] "total"
#> 
#> $metadata$bootstrap$alignment
#> [1] "procrustes"
#> 
#> $metadata$bootstrap$resampling
#> [1] "multinomial"
#> 
#> $metadata$bootstrap$fit_backend
#> [1] "native"
#> 
#> $metadata$bootstrap$min_success
#> [1] 0.8
#> 
#> $metadata$bootstrap$min_success_applied
#> [1] TRUE
#> 
#> $metadata$bootstrap$adequate
#> [1] TRUE
#> 
#> $metadata$bootstrap$interval_method
#> [1] "conditional percentile; not coverage-calibrated"
#> 
#> 
#> $metadata$method
#> [1] "CA"
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
```

The soil-testing frequency and fertilizer-planning variables have three
categories each. Inspect expected frequencies, residuals and effect
magnitude before interpreting the CA map. Bootstrap regions describe
conditional uncertainty, not certified nominal coverage. Repeated
analyses are exploratory.

``` r

fit <- form_regression(train,
  adoption ~ extension + soil_testing + area_ha + experience_years,
  family = 'binary', engine = 'ML')
form_table(fit, language = 'en')
#> $raw
#> $raw$reg_coefficients
#>                     term category     estimate         se    p_value
#> 1            (Intercept)     <NA> -1.107001253 0.46217543 0.01661143
#> 2        extensionpublic     <NA>  0.564300520 0.32076409 0.07853701
#> 3       extensionprivate     <NA>  0.321107928 0.35242152 0.36221776
#> 4 soil_testingoccasional     <NA>  0.494285715 0.36894284 0.18033144
#> 5    soil_testingregular     <NA>  0.963942496 0.41406773 0.01991302
#> 6                area_ha     <NA>  0.038429108 0.01675511 0.02181491
#> 7       experience_years     <NA> -0.009161262 0.01434438 0.52304041
#>         upper        lower  role
#> 1 -0.20115405 -2.012848458 logit
#> 2  1.19298658 -0.064385536 logit
#> 3  1.01184142 -0.369625568 logit
#> 4  1.21740038 -0.228828954 logit
#> 5  1.77550033  0.152384666 logit
#> 6  0.07126852  0.005589692 logit
#> 7  0.01895320 -0.037275725 logit
#> 
#> $raw$reg_fit
#>        AIC      BIC    logLik
#> 1 329.0889 353.4534 -157.5445
#> 
#> $raw$reg_counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $raw$reg_audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              7      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> 
#> $display
#> $display$reg_coefficients
#>                     term category estimate    se p_value  upper  lower  role
#> 1            (Intercept)       NA   -1.107 0.462   0.017 -0.201 -2.013 logit
#> 2        extensionpublic       NA    0.564 0.321   0.079  1.193 -0.064 logit
#> 3       extensionprivate       NA    0.321 0.352   0.362  1.012 -0.370 logit
#> 4 soil_testingoccasional       NA    0.494 0.369   0.180  1.217 -0.229 logit
#> 5    soil_testingregular       NA    0.964 0.414   0.020  1.776  0.152 logit
#> 6                area_ha       NA    0.038 0.017   0.022  0.071  0.006 logit
#> 7       experience_years       NA   -0.009 0.014   0.523  0.019 -0.037 logit
#> 
#> $display$reg_fit
#>       AIC     BIC   logLik
#> 1 329.089 353.453 -157.544
#> 
#> $display$reg_counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $display$reg_audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              7      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> 
#> $captions
#>                          reg_coefficients 
#> "Regression coefficients on engine scale" 
#>                                   reg_fit 
#>           "Likelihood criteria (ML only)" 
#>                                reg_counts 
#>            "Observed response categories" 
#>                                 reg_audit 
#>                        "Regression audit" 
#> 
#> $notes
#>  [1] "Non-survey intervals are asymptotic Wald; survey binary intervals use residual design degrees of freedom when available; survey ordinal reports engine SE. Thresholds are not odds ratios."
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."                                                                               
#>  [3] "source_class = agri_form_regression"                                                                                                                                                       
#>  [4] "regression.engine = glm"                                                                                                                                                                   
#>  [5] "regression.family = binary"                                                                                                                                                                
#>  [6] "regression.response = adoption"                                                                                                                                                            
#>  [7] "regression.levels = no, yes"                                                                                                                                                               
#>  [8] "regression.cluster = NULL"                                                                                                                                                                 
#>  [9] "regression.missing = error"                                                                                                                                                                
#> [10] "regression.conf_level = 0.95"                                                                                                                                                              
#> [11] "regression.weighted = FALSE"                                                                                                                                                               
#> [12] "regression.partial_odds = FALSE"                                                                                                                                                           
#> [13] "presentation.language = en"                                                                                                                                                                
#> [14] "presentation.digits = 3"                                                                                                                                                                   
#> [15] "presentation.decimal_mark = ."                                                                                                                                                             
#> [16] "presentation.include_individuals = FALSE"                                                                                                                                                  
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_regression"
#> 
#> $metadata$regression
#> $metadata$regression$engine
#> [1] "glm"
#> 
#> $metadata$regression$family
#> [1] "binary"
#> 
#> $metadata$regression$response
#> [1] "adoption"
#> 
#> $metadata$regression$levels
#> [1] "no"  "yes"
#> 
#> $metadata$regression$cluster
#> NULL
#> 
#> $metadata$regression$missing
#> [1] "error"
#> 
#> $metadata$regression$conf_level
#> [1] 0.95
#> 
#> $metadata$regression$weighted
#> [1] FALSE
#> 
#> $metadata$regression$partial_odds
#> [1] FALSE
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
external <- form_regression_validate(fit, test, assessment = 'external', bins = 5)
form_plot_regression(external, language = 'pt-BR')
```

![](v12-agronomic-case-studies_files/figure-html/case10a-adoption-1.png)

``` r

none <- public <- test
none$extension[] <- 'none'; public$extension[] <- 'public'
scenarios <- form_marginal_effects(fit, none, public)
form_table(scenarios, language = 'pt-BR')
#> $raw
#> $raw$reg_contrast
#>     category  baseline comparison difference
#> no        no 0.5825642  0.4480789 -0.1344853
#> yes      yes 0.4174358  0.5519211  0.1344853
#> 
#> 
#> $display
#> $display$reg_contrast
#>     category baseline comparison difference
#> no        no    0,583      0,448     -0,134
#> yes      yes    0,417      0,552      0,134
#> 
#> 
#> $captions
#>                                       reg_contrast 
#> "Contrastes descritivos pareados de probabilidade" 
#> 
#> $notes
#>  [1] "Sem intervalos de incerteza ou interpretação causal."                                                                         
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."
#>  [3] "source_class = agri_form_marginal"                                                                                            
#>  [4] "regression.n = 160"                                                                                                           
#>  [5] "regression.mixed = error"                                                                                                     
#>  [6] "regression.weighted_average = FALSE"                                                                                          
#>  [7] "regression.estimand = paired scenario average probability difference; descriptive"                                            
#>  [8] "presentation.language = pt-BR"                                                                                                
#>  [9] "presentation.digits = 3"                                                                                                      
#> [10] "presentation.decimal_mark = ,"                                                                                                
#> [11] "presentation.include_individuals = FALSE"                                                                                     
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_marginal"
#> 
#> $metadata$regression
#> $metadata$regression$n
#> [1] 160
#> 
#> $metadata$regression$mixed
#> [1] "error"
#> 
#> $metadata$regression$weighted_average
#> [1] FALSE
#> 
#> $metadata$regression$estimand
#> [1] "paired scenario average probability difference; descriptive"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "pt-BR"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] ","
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
```

The event is `yes`, the second factor level. Model fit, assessment and
scenario contrasts address different questions. The scenario contrast is
a descriptive model-based average on the assessment covariates, not a
treatment effect. A Brier score for this adapter sums squared errors
over both binary categories; its value is twice the positive-class-only
Brier score. The assessment file was generated independently with the
same mechanism, not collected in a new agricultural population.

### 10A.3. Common indicators for MCA, LCA and typologies

``` r

mca <- mca_fit(train, active = case_items, method = 'indicator', nd = 3)
ward <- form_typology(mca, dims = 1:2, k = 2, k_range = 2:4)
lca <- form_lca(train, items = case_items, k = 2, nrep = 30, seed = 10412L)
form_table(form_lca_diagnostics(lca), language = 'en')
#> $raw
#> $raw$lca_dependence
#>            item1           item2  discrepancy min_expected zero_expected
#> 1         advice       soil_test 0.2551634668     27.75241             0
#> 2         advice   nutrient_plan 0.1939117995     35.59258             0
#> 3         advice      cover_crop 0.1682307049     33.47037             0
#> 4         advice erosion_control 0.6768533442     34.07328             0
#> 5      soil_test   nutrient_plan 0.1719311793     30.49112             0
#> 6      soil_test      cover_crop 0.4826176710     36.48175             0
#> 7      soil_test erosion_control 0.0003252108     29.06395             0
#> 8  nutrient_plan      cover_crop 1.5807944183     35.37350             0
#> 9  nutrient_plan erosion_control 1.0971654086     40.85712             0
#> 10    cover_crop erosion_control 0.1190771181     34.25739             0
#>      status
#> 1  computed
#> 2  computed
#> 3  computed
#> 4  computed
#> 5  computed
#> 6  computed
#> 7  computed
#> 8  computed
#> 9  computed
#> 10 computed
#> 
#> $raw$lca_classes
#>        class proportion modal_n mean_assigned_probability
#> class1     1   0.579706     141                 0.9352971
#> class2     2   0.420294      99                 0.9267419
#> 
#> $raw$lca_criteria
#>   k   n npar    logLik      AIC      BIC    SABIC   entropy mean_max_posterior
#> 1 2 240   11 -727.5419 1477.084 1515.371 1480.503 0.7707929           0.931768
#>   smallest_proportion best_repeated converged_starts higher_unconverged
#> 1            0.420294            30               30              FALSE
#>   boundary_probabilities
#> 1                      0
#> 
#> 
#> $display
#> $display$lca_dependence
#>            item1           item2 discrepancy min_expected zero_expected
#> 1         advice       soil_test       0.255       27.752             0
#> 2         advice   nutrient_plan       0.194       35.593             0
#> 3         advice      cover_crop       0.168       33.470             0
#> 4         advice erosion_control       0.677       34.073             0
#> 5      soil_test   nutrient_plan       0.172       30.491             0
#> 6      soil_test      cover_crop       0.483       36.482             0
#> 7      soil_test erosion_control   3.252e-04       29.064             0
#> 8  nutrient_plan      cover_crop       1.581       35.374             0
#> 9  nutrient_plan erosion_control       1.097       40.857             0
#> 10    cover_crop erosion_control       0.119       34.257             0
#>      status
#> 1  computed
#> 2  computed
#> 3  computed
#> 4  computed
#> 5  computed
#> 6  computed
#> 7  computed
#> 8  computed
#> 9  computed
#> 10 computed
#> 
#> $display$lca_classes
#>        class proportion modal_n mean_assigned_probability
#> class1     1      0.580     141                     0.935
#> class2     2      0.420      99                     0.927
#> 
#> $display$lca_criteria
#>   k   n npar   logLik      AIC      BIC    SABIC entropy mean_max_posterior
#> 1 2 240   11 -727.542 1477.084 1515.371 1480.503   0.771              0.932
#>   smallest_proportion best_repeated converged_starts higher_unconverged
#> 1               0.420            30               30              FALSE
#>   boundary_probabilities
#> 1                      0
#> 
#> 
#> $captions
#>                                lca_dependence 
#>              "Descriptive pair discrepancies" 
#>                                   lca_classes 
#> "Class shares and classification uncertainty" 
#>                                  lca_criteria 
#>             "Fit and classification criteria" 
#> 
#> $notes
#>  [1] "Independent respondents; no survey inference. Class labels are arbitrary; classification is uncertain. No automatic class selection."
#>  [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."                         
#>  [3] "source_class = agri_form_lca_diagnostics"                                                                                            
#>  [4] "lca.engine = poLCA"                                                                                                                  
#>  [5] "lca.engine_version = 1.6.0.2"                                                                                                        
#>  [6] "lca.k = 2"                                                                                                                           
#>  [7] "lca.n_total = 240"                                                                                                                   
#>  [8] "lca.n_complete = 240"                                                                                                                
#>  [9] "lca.nrep = 30"                                                                                                                       
#> [10] "lca.maxiter = 3000"                                                                                                                  
#> [11] "lca.tol = 1e-08"                                                                                                                     
#> [12] "lca.start_tol = 1e-04"                                                                                                               
#> [13] "lca.calc_se = FALSE"                                                                                                                 
#> [14] "lca.missing = error"                                                                                                                 
#> [15] "lca.covariates = [0 values; see metadata]"                                                                                           
#> [16] "lca.nominal = TRUE"                                                                                                                  
#> [17] "lca.seed = 10412"                                                                                                                    
#> [18] "presentation.language = en"                                                                                                          
#> [19] "presentation.digits = 3"                                                                                                             
#> [20] "presentation.decimal_mark = ."                                                                                                       
#> [21] "presentation.include_individuals = FALSE"                                                                                            
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_lca_diagnostics"
#> 
#> $metadata$lca
#> $metadata$lca$engine
#> [1] "poLCA"
#> 
#> $metadata$lca$engine_version
#> [1] "1.6.0.2"
#> 
#> $metadata$lca$k
#> [1] 2
#> 
#> $metadata$lca$n_total
#> [1] 240
#> 
#> $metadata$lca$n_complete
#> [1] 240
#> 
#> $metadata$lca$nrep
#> [1] 30
#> 
#> $metadata$lca$maxiter
#> [1] 3000
#> 
#> $metadata$lca$tol
#> [1] 1e-08
#> 
#> $metadata$lca$start_tol
#> [1] 1e-04
#> 
#> $metadata$lca$calc_se
#> [1] FALSE
#> 
#> $metadata$lca$missing
#> [1] "error"
#> 
#> $metadata$lca$covariates
#> character(0)
#> 
#> $metadata$lca$nominal
#> [1] TRUE
#> 
#> $metadata$lca$seed
#> [1] 10412
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
form_table(form_lca_typology(lca, list(MCA_Ward = ward$cluster)))
#> $raw
#> $raw$lca_agreement
#>   method1  method2   n       ARI
#> 1     LCA MCA_Ward 240 0.8088406
#> 
#> $raw$lca_cross_1
#>   Var1 Var2 Freq
#> 1    1    1  141
#> 2    2    1   12
#> 3    1    2    0
#> 4    2    2   87
#> 
#> 
#> $display
#> $display$lca_agreement
#>   method1  method2   n   ARI
#> 1     LCA MCA_Ward 240 0.809
#> 
#> $display$lca_cross_1
#>   Var1 Var2 Freq
#> 1    1    1  141
#> 2    2    1   12
#> 3    1    2    0
#> 4    2    2   87
#> 
#> 
#> $captions
#>         lca_agreement           lca_cross_1 
#> "Partition agreement"     "LCA vs MCA_Ward" 
#> 
#> $notes
#> [1] "Independent respondents; no survey inference. Class labels are arbitrary; classification is uncertain. No automatic class selection."
#> [2] "Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result."                         
#> [3] "source_class = agri_form_lca_typology"                                                                                               
#> [4] "lca.n_complete = 240"                                                                                                                
#> [5] "presentation.language = en"                                                                                                          
#> [6] "presentation.digits = 3"                                                                                                             
#> [7] "presentation.decimal_mark = ."                                                                                                       
#> [8] "presentation.include_individuals = FALSE"                                                                                            
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_lca_typology"
#> 
#> $metadata$lca
#> $metadata$lca$n_complete
#> [1] 240
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "en"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] "."
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
form_plot_lca(lca, 'profiles', language = 'pt-BR')
```

![](v12-agronomic-case-studies_files/figure-html/case10a-profiles-1.png)

The same five indicators and the same respondent order are used. The
two-class solution is prescribed by the teaching generator; do not infer
that two classes exist in a real population. Adoption and derived copies
of the active indicators are not active variables. The ARI quantifies
agreement, not accuracy. Class labels may switch. Inspect starting
solutions, residual dependence and classification uncertainty before
interpreting a class. For optional bootstrap, inspect the number of
successful refits and alignment ambiguity.

### 10A.4. Independent exploratory and confirmatory measurement samples

``` r

explore <- case_data('scale_exploration')
confirm <- case_data('scale_confirmation')
stopifnot(!length(intersect(explore$respondent_id, confirm$respondent_id)))
efa <- form_efa(explore, items = unlist(case_constructs, use.names = FALSE),
  nfactors = 2, reverse = c('q4','q8'), correlation = 'polychoric',
  rotation = 'oblimin', parallel_B = 199, seed = 10413L)
cfa <- form_cfa(confirm, constructs = case_constructs,
  reverse = c('q4','q8'), estimator = 'WLSMV', validity = FALSE)
rel <- form_reliability(explore, items = case_constructs$Access,
  reverse = 'q4', correlation = 'polychoric', omega = TRUE, B = 0)
form_table(cfa, language = 'pt-BR')
form_plot_factor(efa, 'loadings')
```

Check admissibility, convergence, category counts, loading patterns,
residuals and factor correlations. Reverse scoring is explicit and
occurs exactly once. The two-factor specification is prespecified from
the synthetic instrument, not chosen by optimizing fit on the
confirmation data. Reliability is block-specific; latent ordinal
coefficients are not reliability of the observed sum. The hypothetical
instrument has no demonstrated content or criterion validity. The
optional validity indices require further model review and `semTools`;
they are not produced by the basic example.

### 10A.5. Publication workflow

The local runner generates numeric CSVs, bilingual HTML tables,
deterministic interpretation text, PNG figures at 600 dpi, vector PDF
figures, Markdown reports, optional self-contained CA/MCA widgets and a
stage-level status log. Optional dependencies are reported explicitly.
Run from the extracted source root after installing the matching source
version:

``` sh
R CMD INSTALL .
Rscript tools/run_agronomic_10A.R --out=validation/cases_no_boot
Rscript tools/run_agronomic_10A.R --bootstrap --interactive --out=validation/cases_boot
```

The default omits bootstrap; `--bootstrap` requests 199 draws and
`--full` requests 999 draws (including repeated LCA starts, potentially
expensive). `--strict` treats dependency skips and blocked stages as
failures. No files are written over existing output directories. Review
`run_status.csv` and the session information before citing or reusing
any output. Markdown indexes point only to generated files. The examples
are intentionally not evaluated in this appendix until the local
validation is run. No pre-rendered R results are represented as executed
results.

**Interpretação em português.** As bases são exclusivamente sintéticas.
A análise entre frequência de análise de solo e planejamento da adubação
descreve associação, não causalidade. A tipologia por ACM e o modelo de
classes latentes utilizam os mesmos indicadores, mas suas partições não
representam populações naturais comprovadas. A regressão usa uma base
independente de avaliação, proveniente do mesmo mecanismo simulado. Os
contrastes de probabilidade são cenários descritivos, sem interpretação
causal. A AFE e a AFC utilizam amostras distintas; a inversão dos itens
q4 e q8 é explícita. A confiabilidade deve ser interpretada por bloco e
em conjunto com a adequação do modelo de mensuração. Os resultados dos
exemplos não são evidência agronômica de campo.

### 10B. Advanced synthetic agronomic workflows

The following cases extend the fixed synthetic examples above, without
changing previous data or estimators. The files in
`inst/examples/agronomy/advanced` are documented in their bilingual
dictionary. No result should be interpreted as an empirical finding
about real agricultural populations.

``` r

source(system.file('examples','agronomy','advanced','load_advanced.R',
  package='agriFormFlow',mustWork=TRUE))
source(system.file('examples','agronomy','load_cases.R',
  package='agriFormFlow',mustWork=TRUE))
```

#### 10B.1. Probability and voluntary surveys

The synthetic frame has 720 farms in 36 clusters. The stratified sample
selects 4, 6 and 8 of 12 PSUs per stratum, with a census within each
selected PSU. The inclusion weights and finite population correction are
therefore known. Voluntary respondents come from the same frame, with a
different selection mechanism. Do not use ordinary random-sample
intervals for them.

``` r

p <- advanced_data('probability'); p$psu_total <- 12L
z <- form_design(p, weights='weight', strata='region',
                 cluster='psu', fpc='psu_total')
assoc_test(assoc_table(z,'region','adoption'),method='rao_scott')
#> Association test: rao_scott 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 5.1994, ndf = 1.7087, ddf = 25.6312, p-value = 0.01623
v <- advanced_data('voluntary'); pop <- advanced_data('population_totals')
ps <- form_nonprob_poststrat(v,'adoption01','region',
  setNames(pop$N,as.character(pop$region)),caps=c(.9,.95))
form_table(ps,language='pt-BR')
#> $raw
#> $raw$nonprob_estimates
#>               method  estimate se lower upper
#> 1         unweighted 0.4500000 NA    NA    NA
#> 2 poststratification 0.4453617 NA    NA    NA
#> 
#> $raw$nonprob_balance
#>   variable category        kind    target       raw  adjusted    raw_smd
#> 1   region  agreste categorical 0.3333333 0.2692308 0.3333333 -0.1359821
#> 2   region    brejo categorical 0.3333333 0.5538462 0.3333333  0.4677783
#> 3   region   sertao categorical 0.3333333 0.1769231 0.3333333 -0.3317963
#>   adjusted_smd target_outside_range
#> 1 0.000000e+00                    0
#> 2 1.177569e-16                    0
#> 3 0.000000e+00                    0
#> 
#> $raw$nonprob_weights
#>     n n_positive n_zero kish_ess  fraction unequal_weighting_effect
#> 1 260        260      0 209.4519 0.8055843                 1.241335
#>   max_weight_share
#> 1      0.007246377
#> 
#> $raw$nonprob_sensitivity
#>   quantile      cap n_capped weighted_mean kish_ess change
#> 1     0.90 5.217391        0     0.4453617 209.4519      0
#> 2     0.95 5.217391        0     0.4453617 209.4519      0
#> 
#> 
#> $display
#> $display$nonprob_estimates
#>               method estimate se lower upper
#> 1         unweighted    0,450 NA    NA    NA
#> 2 poststratification    0,445 NA    NA    NA
#> 
#> $display$nonprob_balance
#>   variable category        kind target   raw adjusted raw_smd adjusted_smd
#> 1   region  agreste categorical  0,333 0,269    0,333  -0,136        0,000
#> 2   region    brejo categorical  0,333 0,554    0,333   0,468    1,178e-16
#> 3   region   sertao categorical  0,333 0,177    0,333  -0,332        0,000
#>   target_outside_range
#> 1                0,000
#> 2                0,000
#> 3                0,000
#> 
#> $display$nonprob_weights
#>     n n_positive n_zero kish_ess fraction unequal_weighting_effect
#> 1 260        260      0  209,452    0,806                    1,241
#>   max_weight_share
#> 1            0,007
#> 
#> $display$nonprob_sensitivity
#>   quantile   cap n_capped weighted_mean kish_ess change
#> 1    0,900 5,217        0         0,445  209,452  0,000
#> 2    0,950 5,217        0         0,445  209,452  0,000
#> 
#> 
#> $captions
#>                                  nonprob_estimates 
#>                "Estimativas da amostra voluntária" 
#>                                    nonprob_balance 
#>                      "Balanceamento de auxiliares" 
#>                                    nonprob_weights 
#>     "Dispersão de pesos e tamanho efetivo de Kish" 
#>                                nonprob_sensitivity 
#> "Sensibilidade descritiva ao truncamento de pesos" 
#> 
#> $notes
#>  [1] "O ajuste não comprova representatividade; pesos truncados não são recalibrados nem usados para inferência duplamente resistente."
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."   
#>  [3] "source_class = agri_nonprob"                                                                                                     
#>  [4] "nonprob.method = poststratification"                                                                                             
#>  [5] "nonprob.outcome = adoption01"                                                                                                    
#>  [6] "nonprob.target_N = 720"                                                                                                          
#>  [7] "nonprob.scope = point estimates; no design-based inference"                                                                      
#>  [8] "presentation.language = pt-BR"                                                                                                   
#>  [9] "presentation.digits = 3"                                                                                                         
#> [10] "presentation.decimal_mark = ,"                                                                                                   
#> [11] "presentation.include_individuals = FALSE"                                                                                        
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_nonprob"
#> 
#> $metadata$nonprob
#> $metadata$nonprob$method
#> [1] "poststratification"
#> 
#> $metadata$nonprob$outcome
#> [1] "adoption01"
#> 
#> $metadata$nonprob$target_N
#> [1] 720
#> 
#> $metadata$nonprob$scope
#> [1] "point estimates; no design-based inference"
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "pt-BR"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] ","
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
```

#### 10B.2. Missingness and sparse counts

Deterministically masked area values illustrate an
observed-covariate-based missingness mechanism. In real data, observed
patterns alone do not establish MAR. The delta example uses log area so
the original area remains positive. Use a zero-delta normal model as the
comparator for the nonzero scenarios; PMM is a separate working model.
Inspect events and chain traces before pooling.

``` r

d <- advanced_missing(case_data('farm_development'))
v <- c('adoption','extension','area_ha','experience_years')
mi <- form_impute_multiple(d,v,m=20,maxit=20,seed=10503L)
form_plot_missing(mi)
```

![](v12-agronomic-case-studies_files/figure-html/case10b-mi-1.png)

``` r

form_mi_regression(mi,adoption~extension+area_ha+experience_years)
#> $pooled
#>               term category  role     estimate         se       lower
#> 1      (Intercept)     <NA> logit -0.402221039 0.37016789 -1.13173534
#> 2  extensionpublic     <NA> logit  0.676998867 0.31251621  0.06127735
#> 3 extensionprivate     <NA> logit  0.527023770 0.33665679 -0.13625953
#> 4          area_ha     <NA> logit  0.016967262 0.01849997 -0.01953846
#> 5 experience_years     <NA> logit -0.009940689 0.01411252 -0.03774534
#>        upper       df    p_value       within      between total_variance
#> 1 0.32729326 220.8018 0.27840246 0.1319442078 4.838154e-03   0.1370242698
#> 2 1.29272038 232.7953 0.03130495 0.0975711412 9.070582e-05   0.0976663823
#> 3 1.19030707 232.8053 0.11883262 0.1132320568 1.007039e-04   0.1133377958
#> 4 0.05347299 179.2679 0.36029590 0.0003022487 3.809550e-05   0.0003422490
#> 5 0.01786396 232.6881 0.48189567 0.0001988801 2.697072e-07   0.0001991633
#>           fmi
#> 1 0.045679341
#> 2 0.009448831
#> 3 0.009406615
#> 4 0.126565191
#> 5 0.009895636
#> 
#> $complete_case
#>               term category     estimate         se   p_value      upper
#> 1      (Intercept)     <NA> -0.433066816 0.40816530 0.2886861 0.36692248
#> 2  extensionpublic     <NA>  0.603874849 0.33772016 0.0737611 1.26579419
#> 3 extensionprivate     <NA>  0.459115588 0.36020769 0.2024559 1.16510970
#> 4          area_ha     <NA>  0.020603533 0.01880022 0.2731139 0.05745128
#> 5 experience_years     <NA> -0.006301264 0.01560750 0.6864090 0.02428888
#>         lower  role
#> 1 -1.23305611 logit
#> 2 -0.05804449 logit
#> 3 -0.24687852 logit
#> 4 -0.01624422 logit
#> 5 -0.03689140 logit
#> 
#> $complete_case_warning
#> [1] NA
#> 
#> $complete_case_error
#> [1] NA
#> 
#> $fits
#> $fits[[1]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.450735          0.676584          0.525038          0.021346  
#> experience_years  
#>        -0.009807  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324   AIC: 334
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.450734512 0.36652117 0.21878552 0.26763378
#> 2  extensionpublic     <NA>  0.676584401 0.31233686 0.03029584 1.28875340
#> 3 extensionprivate     <NA>  0.525038107 0.33653303 0.11872717 1.18463072
#> 4          area_ha     <NA>  0.021345923 0.01773718 0.22879969 0.05611015
#> 5 experience_years     <NA> -0.009807194 0.01411037 0.48703377 0.01784863
#>         lower  role
#> 1 -1.16910280 logit
#> 2  0.06441540 logit
#> 3 -0.13455451 logit
#> 4 -0.01341831 logit
#> 5 -0.03746301 logit
#> 
#> $fit_statistics
#>        AIC     BIC    logLik
#> 1 333.9528 351.356 -161.9764
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   11.32             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    3.32             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    5.29             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   11.11             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    3.93             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none   14.60             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   12.75             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    5.68             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   17.36             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   18.46             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    8.38              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    6.58             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    5.91             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   10.96              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.80             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none   16.57             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    8.18              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    7.84             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    7.45              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    2.46             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    9.87              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    5.98             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   15.64             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   18.20             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   11.32             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    8.39              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   13.36             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none   11.20             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    8.80             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   15.04              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   20.69             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    7.16             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   10.44             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    9.25             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none   15.94             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    7.95             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   35.78             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    5.08             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    9.69             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    8.16              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    3.34              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[2]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.41494           0.67388           0.52304           0.01857  
#> experience_years  
#>         -0.01002  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.2     AIC: 334.2
#> 
#> $coefficients
#>               term category    estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.41494265 0.35991925 0.24896085 0.29048613
#> 2  extensionpublic     <NA>  0.67387651 0.31230832 0.03094896 1.28598957
#> 3 extensionprivate     <NA>  0.52304046 0.33647759 0.12007508 1.18252442
#> 4          area_ha     <NA>  0.01857166 0.01704507 0.27590611 0.05197939
#> 5 experience_years     <NA> -0.01001761 0.01409479 0.47725081 0.01760767
#>         lower  role
#> 1 -1.12037142 logit
#> 2  0.06176345 logit
#> 3 -0.13644349 logit
#> 4 -0.01483606 logit
#> 5 -0.03764288 logit
#> 
#> $fit_statistics
#>        AIC     BIC    logLik
#> 1 334.2288 351.632 -162.1144
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   18.58             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    8.11             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   11.32             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    3.93             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    8.80             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    7.50             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    2.39             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    5.70             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    8.15             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   11.32             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   11.32              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    7.93             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   11.32             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    3.83              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    7.50             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    5.70             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    7.00              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    8.11             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    4.96              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   11.32             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    7.00              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    3.87             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   12.26             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    5.70             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   18.58             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   11.20              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   15.32             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    3.32             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   11.32             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    4.41              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   19.58             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    7.50             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   50.15             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    8.80             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    7.50             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    8.11             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    7.50             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    5.08             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none   18.58             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   12.65              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    8.11              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[3]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.37618           0.67924           0.52977           0.01464  
#> experience_years  
#>         -0.01015  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.7     AIC: 334.7
#> 
#> $coefficients
#>               term category    estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.37618021 0.36389503 0.30124826 0.33704093
#> 2  extensionpublic     <NA>  0.67923806 0.31195554 0.02945407 1.29065968
#> 3 extensionprivate     <NA>  0.52977232 0.33600768 0.11487210 1.18833526
#> 4          area_ha     <NA>  0.01463702 0.01749310 0.40274370 0.04892288
#> 5 experience_years     <NA> -0.01015061 0.01407436 0.47077852 0.01743463
#>         lower  role
#> 1 -1.08940135 logit
#> 2  0.06781644 logit
#> 3 -0.12879063 logit
#> 4 -0.01964883 logit
#> 5 -0.03773585 logit
#> 
#> $fit_statistics
#>        AIC     BIC    logLik
#> 1 334.7338 352.137 -162.3669
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   18.58             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    7.50             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    8.11             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   18.58             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    7.50             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    9.25             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    4.58             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    8.80             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    1.11             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    5.70             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    9.69              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    5.91             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    7.50             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   12.05              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   18.58             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    5.70             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   18.67              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   11.32             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   18.79              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    8.80             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    9.97              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    2.57             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    2.90             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    7.50             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   18.58             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   13.74              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    8.97             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    8.15             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   18.58             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    3.70              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   18.67             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   18.58             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   22.10             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    8.80             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    5.08             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    6.50             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   18.58             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    5.68             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    4.95             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    2.97              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   18.67              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[4]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.390734          0.675306          0.526470          0.015489  
#> experience_years  
#>        -0.009625  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.6     AIC: 334.6
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.390734090 0.36578473 0.28542680 0.32619081
#> 2  extensionpublic     <NA>  0.675305936 0.31213961 0.03050474 1.28708833
#> 3 extensionprivate     <NA>  0.526469676 0.33619907 0.11736119 1.18540774
#> 4          area_ha     <NA>  0.015488791 0.01725566 0.36939530 0.04930925
#> 5 experience_years     <NA> -0.009624987 0.01411872 0.49541728 0.01804720
#>         lower  role
#> 1 -1.10765899 logit
#> 2  0.06352354 logit
#> 3 -0.13246838 logit
#> 4 -0.01833167 logit
#> 5 -0.03729717 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 334.6261 352.0293 -162.3131
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   11.32             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    8.35             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    6.50             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    3.87             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none   11.18             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    9.97             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   12.22             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    9.25             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    6.00             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    3.92             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    7.44              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    7.95             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    5.98             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    6.59              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   18.20             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    7.09             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   30.72              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    9.25             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    9.30              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    8.15             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    3.60              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   11.20             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   11.11             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   11.11             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   18.46             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    4.89              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    3.27             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none   31.01             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    6.18             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   24.04              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    2.13             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   13.54             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    5.35             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    2.57             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    6.00             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    1.74             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    3.32             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    3.32             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none   14.60             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   16.47              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   16.47              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[5]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.448650          0.670534          0.519171          0.021500  
#> experience_years  
#>        -0.009677  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324   AIC: 334
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.448649525 0.36596858 0.22022743 0.26863572
#> 2  extensionpublic     <NA>  0.670534414 0.31250576 0.03189927 1.28303444
#> 3 extensionprivate     <NA>  0.519171342 0.33677696 0.12317373 1.17924206
#> 4          area_ha     <NA>  0.021499971 0.01792149 0.23026533 0.05662544
#> 5 experience_years     <NA> -0.009676856 0.01411842 0.49308754 0.01799474
#>         lower  role
#> 1 -1.16593477 logit
#> 2  0.05803439 logit
#> 3 -0.14089938 logit
#> 4 -0.01362550 logit
#> 5 -0.03734845 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 333.9608 351.3639 -161.9804
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    5.70             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    7.50             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   11.32             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    2.39             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    8.80             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    5.70             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    9.87             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none   11.32             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   20.69             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   18.58             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    4.95              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   18.67             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   18.58             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    8.39              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.11             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    8.80             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    8.43              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    8.80             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    9.32              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   11.32             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    3.92              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   17.36             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    5.39             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   18.58             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    8.80             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   24.04              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    8.38             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    2.97             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    8.11             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   21.52              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    3.57             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    7.50             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    2.13             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    8.80             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none   11.32             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    8.80             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   11.32             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    3.30             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    8.11             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    3.92              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    9.25              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[6]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.32102           0.67590           0.52768           0.01031  
#> experience_years  
#>         -0.01047  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 325.1     AIC: 335.1
#> 
#> $coefficients
#>               term category    estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.32101544 0.35837289 0.37038193 0.38138251
#> 2  extensionpublic     <NA>  0.67590282 0.31241683 0.03050545 1.28822856
#> 3 extensionprivate     <NA>  0.52768172 0.33659188 0.11694656 1.18738968
#> 4          area_ha     <NA>  0.01030803 0.01789367 0.56456703 0.04537897
#> 5 experience_years     <NA> -0.01046753 0.01406237 0.45665616 0.01709422
#>         lower  role
#> 1 -1.02341339 logit
#> 2  0.06357708 logit
#> 3 -0.13202624 logit
#> 4 -0.02476292 logit
#> 5 -0.03802927 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 335.1094 352.5126 -162.5547
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    7.50             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    7.50             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    7.50             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    8.80             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    8.11             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    8.80             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    3.92             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    8.80             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    5.68             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   11.32             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   14.06              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    7.00             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   18.58             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    3.32              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   18.58             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    8.80             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    5.29              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    7.50             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    7.16              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   11.32             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    5.29              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    8.11             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    3.92             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   11.32             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   18.58             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   11.76              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    5.29             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    5.70             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   11.32             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    3.87              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   10.55             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    5.70             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    5.29             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none   11.32             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none   11.32             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    8.11             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    5.70             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   11.32             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    7.50             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    3.92              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   14.06              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[7]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.457596          0.661952          0.511094          0.022387  
#> experience_years  
#>        -0.009221  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 323.9     AIC: 333.9
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.457595789 0.36861032 0.21445508 0.26486716
#> 2  extensionpublic     <NA>  0.661952231 0.31289792 0.03438282 1.27522089
#> 3 extensionprivate     <NA>  0.511094047 0.33724421 0.12964550 1.17208055
#> 4          area_ha     <NA>  0.022386800 0.01847170 0.22553092 0.05859066
#> 5 experience_years     <NA> -0.009221092 0.01414013 0.51432228 0.01849305
#>         lower  role
#> 1 -1.18005874 logit
#> 2  0.04868357 logit
#> 3 -0.14989246 logit
#> 4 -0.01381706 logit
#> 5 -0.03693523 logit
#> 
#> $fit_statistics
#>       AIC      BIC   logLik
#> 1 333.924 351.3272 -161.962
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    8.80             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    8.43             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    5.29             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    3.83             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    7.84             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    5.64             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   14.14             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    5.68             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    2.97             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    7.84             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    3.28              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    9.97             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   10.55             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    8.69              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.11             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none   14.06             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    9.67              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    6.18             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    5.39              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    7.84             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none   11.76              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    6.19             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   20.69             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    5.68             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   11.32             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   15.64              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    2.81             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none   10.00             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   11.32             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   12.14              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   13.36             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    8.43             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   10.20             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    5.29             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    6.50             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none   11.11             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   14.06             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    4.96             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    5.29             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    8.94              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   11.76              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[8]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.523571          0.698472          0.545700          0.025771  
#> experience_years  
#>        -0.009561  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 323   AIC: 333
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.523571133 0.37038073 0.15747864 0.20236176
#> 2  extensionpublic     <NA>  0.698471953 0.31286649 0.02558246 1.31167901
#> 3 extensionprivate     <NA>  0.545700179 0.33693641 0.10531953 1.20608341
#> 4          area_ha     <NA>  0.025770537 0.01686773 0.12656201 0.05883069
#> 5 experience_years     <NA> -0.009560689 0.01413604 0.49882849 0.01814544
#>          lower  role
#> 1 -1.249504027 logit
#> 2  0.085264891 logit
#> 3 -0.114683052 logit
#> 4 -0.007289615 logit
#> 5 -0.037266822 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 333.0161 350.4193 -161.5081
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    4.41             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none   30.72             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   11.84             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   14.60             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    7.14             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    7.42             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   45.92             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none   13.36             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   30.72             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    2.81             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   11.54              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   11.60             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   16.47             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   18.79              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   31.01             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none   10.74             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    7.45              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   11.65             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   10.48              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   12.22             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    9.30              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    4.96             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   10.96             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   20.69             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    8.70             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   11.54              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   12.05             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    8.18             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    8.97             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   10.48              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   24.04             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    5.84             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   16.75             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    4.96             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none   12.05             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    9.32             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   12.22             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   10.20             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none   15.04             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   10.48              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   11.54              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[9]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.276465          0.686092          0.539647          0.005482  
#> experience_years  
#>        -0.010638  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 325.3     AIC: 335.3
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.276465472 0.35942495 0.44178153 0.42799449
#> 2  extensionpublic     <NA>  0.686091796 0.31163150 0.02769269 1.29687831
#> 3 extensionprivate     <NA>  0.539646711 0.33552057 0.10775058 1.19725494
#> 4          area_ha     <NA>  0.005482476 0.01707687 0.74817485 0.03895252
#> 5 experience_years     <NA> -0.010637671 0.01405801 0.44923078 0.01691553
#>         lower  role
#> 1 -0.98092544 logit
#> 2  0.07530528 logit
#> 3 -0.11796152 logit
#> 4 -0.02798757 logit
#> 5 -0.03819087 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 335.3405 352.7437 -162.6703
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   11.32             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none   18.46             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    7.50             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    5.86             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    7.00             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    6.18             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    4.22             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    8.11             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   10.20             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   11.32             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   14.06              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    5.11             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   18.46             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    2.39              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   11.32             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none   25.02             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    3.92              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   11.32             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   15.64              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   25.02             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    3.92              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   10.20             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    5.35             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   18.58             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    8.80             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    4.58              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    9.03             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    6.00             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    7.50             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    2.39              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none   16.56             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    6.18             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   16.56             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none   25.02             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none   18.20             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    7.84             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   25.02             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    6.80             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    7.84             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    8.43              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    5.29              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[10]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.262052          0.684416          0.538607          0.004222  
#> experience_years  
#>        -0.010593  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 325.4     AIC: 335.4
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.262051591 0.35779529 0.46392051 0.43921430
#> 2  extensionpublic     <NA>  0.684416015 0.31221136 0.02836824 1.29633903
#> 3 extensionprivate     <NA>  0.538607275 0.33620783 0.10915408 1.19756252
#> 4          area_ha     <NA>  0.004221518 0.01722652 0.80641053 0.03798487
#> 5 experience_years     <NA> -0.010592606 0.01406767 0.45146482 0.01697952
#>         lower  role
#> 1 -0.96331748 logit
#> 2  0.07249300 logit
#> 3 -0.12034797 logit
#> 4 -0.02954183 logit
#> 5 -0.03816473 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 335.3837 352.7869 -162.6918
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   11.32             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none   11.32             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   11.32             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    8.11             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none   18.58             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    5.68             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    1.88             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none   11.32             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    3.87             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    8.80             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   11.11              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    5.64             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    5.70             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    5.56              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    7.50             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    8.80             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    4.02              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   18.58             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    2.13              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    8.80             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    2.46              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    5.29             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    9.22             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    7.50             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   11.32             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    5.11              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    8.15             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    5.64             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   18.58             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   10.20              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    3.30             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   11.32             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    8.15             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    7.50             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    6.18             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none   18.46             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    5.70             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    5.29             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    8.80             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    3.87              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   35.78              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[11]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.391911          0.678647          0.528996          0.015875  
#> experience_years  
#>        -0.009974  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.5     AIC: 334.5
#> 
#> $coefficients
#>               term category    estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.39191062 0.35763311 0.27314642 0.30903740
#> 2  extensionpublic     <NA>  0.67864725 0.31204970 0.02964473 1.29025343
#> 3 extensionprivate     <NA>  0.52899595 0.33606221 0.11546404 1.18766577
#> 4          area_ha     <NA>  0.01587548 0.01606228 0.32297133 0.04735696
#> 5 experience_years     <NA> -0.00997441 0.01409874 0.47927552 0.01765861
#>         lower  role
#> 1 -1.09285864 logit
#> 2  0.06704107 logit
#> 3 -0.12967387 logit
#> 4 -0.01560601 logit
#> 5 -0.03760743 logit
#> 
#> $fit_statistics
#>        AIC     BIC    logLik
#> 1 334.4538 351.857 -162.2269
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    5.98             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    3.87             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    7.16             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    3.57             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    3.32             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    4.02             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   10.00             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    7.16             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    4.62             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   15.32             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    9.25              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   20.45             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   11.76             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    4.91              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    7.09             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    8.94             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   10.55              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    7.16             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    3.83              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    5.91             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    8.43              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   17.45             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    8.80             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   50.15             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    2.39             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   31.01              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   30.82             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    2.40             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   12.26             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    8.70              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    1.74             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    9.67             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    6.32             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    7.93             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    3.93             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    4.02             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    7.93             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    6.43             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none   35.78             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   10.55              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    8.43              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[12]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.34434           0.67465           0.52529           0.01271  
#> experience_years  
#>         -0.01053  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.9     AIC: 334.9
#> 
#> $coefficients
#>               term category    estimate         se   p_value      upper
#> 1      (Intercept)     <NA> -0.34433807 0.35558694 0.3328619 0.35259953
#> 2  extensionpublic     <NA>  0.67465031 0.31227033 0.0307364 1.28668892
#> 3 extensionprivate     <NA>  0.52528779 0.33644846 0.1184594 1.18471467
#> 4          area_ha     <NA>  0.01271234 0.01736015 0.4640030 0.04673761
#> 5 experience_years     <NA> -0.01052763 0.01406377 0.4541202 0.01703686
#>         lower  role
#> 1 -1.04127568 logit
#> 2  0.06261170 logit
#> 3 -0.13413908 logit
#> 4 -0.02131293 logit
#> 5 -0.03809212 logit
#> 
#> $fit_statistics
#>        AIC      BIC   logLik
#> 1 334.9019 352.3051 -162.451
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    6.19             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none   11.20             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   31.01             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    2.39             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none   11.20             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    1.11             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    2.57             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    8.97             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    5.91             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   14.60             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    4.55              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   11.18             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   11.20             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    4.02              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   17.36             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    3.83             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    4.55              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   22.10             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   11.11              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    8.70             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    2.39              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   11.18             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    9.67             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    7.95             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   17.36             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    4.02              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   11.76             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    3.32             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    6.80             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    2.46              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    9.67             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    7.26             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   16.57             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    4.96             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    4.62             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    9.69             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    4.91             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   12.26             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    3.83             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   12.26              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none   19.58              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[13]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.425946          0.666749          0.515508          0.020099  
#> experience_years  
#>        -0.009907  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.2     AIC: 334.2
#> 
#> $coefficients
#>               term category     estimate         se   p_value      upper
#> 1      (Intercept)     <NA> -0.425945556 0.36377463 0.2416369 0.28703962
#> 2  extensionpublic     <NA>  0.666749062 0.31263940 0.0329538 1.27951102
#> 3 extensionprivate     <NA>  0.515507850 0.33696518 0.1260526 1.17594746
#> 4          area_ha     <NA>  0.020099007 0.01823118 0.2702652 0.05583147
#> 5 experience_years     <NA> -0.009907132 0.01409220 0.4820419 0.01771308
#>         lower  role
#> 1 -1.13893073 logit
#> 2  0.05398710 logit
#> 3 -0.14493176 logit
#> 4 -0.01563346 logit
#> 5 -0.03752734 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 334.1942 351.5974 -162.0971
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    7.50             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    6.50             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   18.58             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   11.76             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none   10.55             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    6.15             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    5.84             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    8.11             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    2.39             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   11.32             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   11.65              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    6.00             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    5.08             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   18.79              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    5.70             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    3.93             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    8.60              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   11.32             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    7.45              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   10.55             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    8.60              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    4.60             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    5.84             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    8.80             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   11.32             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   10.48              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    8.18             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none   19.23             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   18.58             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   11.54              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    3.34             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    9.66             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    8.60             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    4.95             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    8.70             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    6.58             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    9.25             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   15.32             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    7.16             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   12.22              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    5.39              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[14]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.418860          0.685737          0.537193          0.016509  
#> experience_years  
#>        -0.009243  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.5     AIC: 334.5
#> 
#> $coefficients
#>               term category    estimate         se   p_value     upper
#> 1      (Intercept)     <NA> -0.41885978 0.37197214 0.2601437 0.3101922
#> 2  extensionpublic     <NA>  0.68573710 0.31190100 0.0279083 1.2970518
#> 3 extensionprivate     <NA>  0.53719274 0.33581348 0.1096705 1.1953751
#> 4          area_ha     <NA>  0.01650916 0.01674313 0.3241205 0.0493251
#> 5 experience_years     <NA> -0.00924258 0.01415081 0.5136606 0.0184925
#>         lower  role
#> 1 -1.14791177 logit
#> 2  0.07442237 logit
#> 3 -0.12098959 logit
#> 4 -0.01630678 logit
#> 5 -0.03697766 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 334.4571 351.8603 -162.2286
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    8.35             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    7.38             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   31.01             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    3.83             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    5.11             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    8.69             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   12.22             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    7.95             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    8.38             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   11.20             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   13.23              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   16.56             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   16.28             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   12.05              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    5.63             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    2.40             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   24.17              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    7.95             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   24.04              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   30.82             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none   24.17              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    5.56             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    9.87             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   14.60             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    4.75             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   16.75              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    4.58             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    7.38             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    3.30             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   13.48              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    4.96             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   20.69             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none   12.14             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    3.54             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    7.14             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    8.69             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    2.97             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   31.01             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    2.39             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   24.17              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    5.84              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[15]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.35615           0.67990           0.53105           0.01282  
#> experience_years  
#>         -0.01023  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.9     AIC: 334.9
#> 
#> $coefficients
#>               term category    estimate         se   p_value      upper
#> 1      (Intercept)     <NA> -0.35614791 0.36147296 0.3244922 0.35232608
#> 2  extensionpublic     <NA>  0.67989518 0.31190408 0.0292707 1.29121593
#> 3 extensionprivate     <NA>  0.53105483 0.33591575 0.1138971 1.18943759
#> 4          area_ha     <NA>  0.01281973 0.01709064 0.4531930 0.04631676
#> 5 experience_years     <NA> -0.01022564 0.01408221 0.4677537 0.01737498
#>         lower  role
#> 1 -1.06462190 logit
#> 2  0.06857442 logit
#> 3 -0.12732794 logit
#> 4 -0.02067730 logit
#> 5 -0.03782626 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 334.8753 352.2785 -162.4376
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   18.58             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none   11.32             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    8.80             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    9.66             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    7.50             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none   18.20             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   10.20             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    7.50             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   11.20             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   18.58             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    5.64              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    3.30             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   18.58             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    5.39              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    7.50             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    8.80             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    2.46              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    8.80             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    3.34              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    5.70             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none   35.78              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    9.22             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   30.82             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    7.50             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    7.50             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    5.43              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    8.97             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    3.30             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    7.50             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    8.69              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    6.19             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   11.32             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    8.97             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none   18.58             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    4.95             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none   14.06             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none   11.32             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   16.57             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none   12.65             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    3.28              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    3.28              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[16]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.438588          0.653833          0.503361          0.021365  
#> experience_years  
#>        -0.009228  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324   AIC: 334
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.438587781 0.36309385 0.22707861 0.27306308
#> 2  extensionpublic     <NA>  0.653833315 0.31342573 0.03697075 1.26813645
#> 3 extensionprivate     <NA>  0.503360635 0.33779738 0.13619113 1.16543134
#> 4          area_ha     <NA>  0.021365090 0.01812788 0.23856697 0.05689509
#> 5 experience_years     <NA> -0.009227872 0.01413301 0.51380116 0.01847232
#>         lower  role
#> 1 -1.15023865 logit
#> 2  0.03953018 logit
#> 3 -0.15871007 logit
#> 4 -0.01416491 logit
#> 5 -0.03692806 logit
#> 
#> $fit_statistics
#>        AIC     BIC    logLik
#> 1 334.0118 351.415 -162.0059
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   11.32             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    3.93             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    5.29             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    2.39             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    5.29             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none   11.66             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    7.14             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    5.68             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   16.56             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    5.29             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    4.41              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    8.80             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    4.02             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   21.52              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.80             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    6.50             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   17.36              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    5.68             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    6.08              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    5.60             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    8.97              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   15.94             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    7.44             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    5.29             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   11.32             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    5.84              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    2.90             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    1.74             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   11.32             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   13.48              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    2.03             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    3.28             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    2.13             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    5.29             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none   15.32             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    3.30             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    3.92             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    4.75             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    7.93             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    6.19              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    6.19              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[17]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.50755           0.67867           0.52279           0.02819  
#> experience_years  
#>         -0.01076  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 322.8     AIC: 332.8
#> 
#> $coefficients
#>               term category    estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.50754555 0.36138357 0.16018457 0.20075323
#> 2  extensionpublic     <NA>  0.67867237 0.31294421 0.03010783 1.29203176
#> 3 extensionprivate     <NA>  0.52278985 0.33736002 0.12122562 1.18400334
#> 4          area_ha     <NA>  0.02818736 0.01779712 0.11323563 0.06306907
#> 5 experience_years     <NA> -0.01075769 0.01411517 0.44597848 0.01690754
#>          lower  role
#> 1 -1.215844333 logit
#> 2  0.065312977 logit
#> 3 -0.138423641 logit
#> 4 -0.006694352 logit
#> 5 -0.038422925 logit
#> 
#> $fit_statistics
#>       AIC      BIC    logLik
#> 1 332.813 350.2162 -161.4065
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   31.01             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    5.14             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none    8.80             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   18.79             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    5.56             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    2.90             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    7.45             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none   10.00             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   11.54             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    9.97             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    4.58              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   18.79             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    2.40             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    9.30              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.97             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    5.14             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    4.67              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   10.00             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    9.30              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   10.44             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    4.96              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   18.79             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   18.79             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   10.00             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   14.60             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    9.30              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    7.45             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none   18.79             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    6.80             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   18.79              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    7.45             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   16.28             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    9.30             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none   30.82             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    2.90             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none   12.43             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    6.32             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   18.79             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none   11.84             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   15.64              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    4.96              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[18]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>         -0.34395           0.67296           0.52413           0.01245  
#> experience_years  
#>         -0.01030  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 325   AIC: 335
#> 
#> $coefficients
#>               term category    estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.34395380 0.35952313 0.33872148 0.36069859
#> 2  extensionpublic     <NA>  0.67295678 0.31248142 0.03127236 1.28540912
#> 3 extensionprivate     <NA>  0.52413305 0.33667622 0.11952115 1.18400631
#> 4          area_ha     <NA>  0.01245179 0.01788392 0.48626867 0.04750363
#> 5 experience_years     <NA> -0.01029999 0.01406610 0.46401203 0.01726906
#>         lower  role
#> 1 -1.04860619 logit
#> 2  0.06050444 logit
#> 3 -0.13574022 logit
#> 4 -0.02260006 logit
#> 5 -0.03786904 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 334.9537 352.3569 -162.4769
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    8.80             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    5.29             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   11.32             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   18.58             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    5.70             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none   10.22             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    1.88             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none   11.32             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    3.92             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   18.58             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   10.20              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    8.11             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    4.95             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none    7.14              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none   11.32             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    5.29             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none    8.69              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    7.50             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   16.47              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    7.50             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none   15.64              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none   11.32             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    3.30             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   11.32             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none   18.58             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none    6.43              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none    2.46             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    6.18             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none   11.32             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none    4.58              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    2.57             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    8.43             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    6.50             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    8.80             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    7.09             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    7.16             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    7.50             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    8.80             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    5.08             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   12.75              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    8.69              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[19]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.436469          0.681509          0.530566          0.019606  
#> experience_years  
#>        -0.009853  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 323.9     AIC: 333.9
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.436468897 0.35856912 0.22350843 0.26631366
#> 2  extensionpublic     <NA>  0.681508513 0.31225492 0.02906978 1.29351691
#> 3 extensionprivate     <NA>  0.530565600 0.33630476 0.11464987 1.18971083
#> 4          area_ha     <NA>  0.019605647 0.01589379 0.21737387 0.05075690
#> 5 experience_years     <NA> -0.009852773 0.01410874 0.48496123 0.01779985
#>         lower  role
#> 1 -1.13925145 logit
#> 2  0.06950012 logit
#> 3 -0.12857963 logit
#> 4 -0.01154561 logit
#> 5 -0.03750540 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 333.8906 351.2938 -161.9453
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none   10.22             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none   35.78             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   16.57             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none   10.48             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    2.57             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none    5.60             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none    4.89             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    3.87             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none   13.74             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none   16.57             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none    5.29              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none    6.59             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none    2.46             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   21.34              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.15             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none   35.78             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   10.55              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none   11.76             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none    2.74              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none   35.78             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none    5.29              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    9.32             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none    3.70             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none    3.87             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    3.32             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   24.04              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   10.96             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none   45.92             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    7.93             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   21.34              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    3.70             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none    3.28             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    3.70             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    9.66             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    3.93             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none    5.64             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    2.57             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none    7.45             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    5.08             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none    9.25              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    9.25              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[20]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)   extensionpublic  extensionprivate           area_ha  
#>        -0.458722          0.684953          0.535365          0.020007  
#> experience_years  
#>        -0.009041  
#> 
#> Degrees of Freedom: 239 Total (i.e. Null);  235 Residual
#> Null Deviance:       332.1 
#> Residual Deviance: 324.1     AIC: 334.1
#> 
#> $coefficients
#>               term category     estimate         se    p_value      upper
#> 1      (Intercept)     <NA> -0.458722418 0.37442985 0.22052908 0.27514660
#> 2  extensionpublic     <NA>  0.684953329 0.31212933 0.02820282 1.29671558
#> 3 extensionprivate     <NA>  0.535365267 0.33614658 0.11123779 1.19420046
#> 4          area_ha     <NA>  0.020006915 0.01728096 0.24696889 0.05387698
#> 5 experience_years     <NA> -0.009041215 0.01415740 0.52306947 0.01870678
#>         lower  role
#> 1 -1.19259144 logit
#> 2  0.07319108 logit
#> 3 -0.12346993 logit
#> 4 -0.01386315 logit
#> 5 -0.03678921 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 334.0717 351.4749 -162.0359
#> 
#> $counts
#>   category   n
#> 1       no 126
#> 2      yes 114
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     240        240              5      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension area_ha experience_years
#> 1         no      none    7.50             34.5
#> 2         no      none    6.15              5.1
#> 3         no      none    3.83              3.8
#> 4         no      none    8.94             19.5
#> 5         no      none   18.20             27.1
#> 6         no    public   15.64              3.0
#> 7         no   private    8.16              3.9
#> 8         no      none   12.65             29.9
#> 9         no      none   25.02             27.4
#> 10       yes      none   17.36             17.3
#> 11        no   private   11.84             13.0
#> 12        no    public    2.40              9.3
#> 13        no      none    3.30             10.2
#> 14        no   private    7.95             21.3
#> 15       yes    public    4.96             34.9
#> 16       yes   private   15.04             13.2
#> 17        no    public    6.50             33.7
#> 18       yes      none    2.46             33.4
#> 19       yes      none   13.36             13.2
#> 20        no   private    3.18             26.5
#> 21        no      none   13.54              6.3
#> 22       yes    public    6.80             26.6
#> 23        no      none    9.25             22.5
#> 24       yes   private   21.34             14.9
#> 25       yes   private   12.05             15.3
#> 26        no      none   11.32             31.6
#> 27       yes    public   21.40             17.9
#> 28       yes      none   11.11              5.9
#> 29       yes    public   10.00             31.7
#> 30        no      none   14.60             12.7
#> 31       yes   private   11.60             25.9
#> 32        no    public    5.91             27.5
#> 33        no    public    5.86             14.7
#> 34        no      none    5.29             21.4
#> 35       yes    public    7.45              1.5
#> 36        no      none    4.55              8.0
#> 37       yes      none   21.34             13.7
#> 38       yes    public   11.13             15.0
#> 39        no      none    5.68             28.5
#> 40        no      none    7.50             33.3
#> 41        no      none    8.11             28.5
#> 42       yes   private    9.32             10.0
#> 43        no      none   18.46             28.8
#> 44       yes      none    9.87              2.8
#> 45       yes      none    2.03             20.5
#> 46        no    public    5.35              7.7
#> 47       yes   private    6.59             10.7
#> 48       yes      none    5.43              5.9
#> 49       yes      none    7.93             31.1
#> 50       yes    public    6.08              7.7
#> 51        no      none    8.80             28.8
#> 52       yes   private   13.48             17.1
#> 53        no    public    7.16             25.5
#> 54        no      none    4.95             25.9
#> 55        no   private    7.38             14.1
#> 56        no   private    7.26             24.2
#> 57        no    public    8.94             29.9
#> 58        no      none    7.00             30.9
#> 59        no      none   11.11              6.3
#> 60        no      none    9.67             13.9
#> 61        no      none    4.91              3.2
#> 62       yes      none   30.82             23.7
#> 63        no    public   17.38              9.0
#> 64       yes    public    5.39             19.7
#> 65       yes    public   10.74             15.2
#> 66        no      none   15.32              9.3
#> 67        no   private   10.44             15.5
#> 68       yes      none    8.20             12.3
#> 69       yes   private    7.14             25.7
#> 70        no      none   11.76             19.1
#> 71        no    public   11.20             18.1
#> 72       yes      none    9.69             24.3
#> 73       yes    public    4.58             23.0
#> 74        no    public   14.14              7.3
#> 75       yes      none    4.75             24.8
#> 76        no    public    9.22             22.3
#> 77        no   private   15.94             20.1
#> 78       yes      none   18.79              5.1
#> 79        no      none    3.30              5.2
#> 80        no      none    9.25             21.1
#> 81        no      none    8.11             32.3
#> 82       yes    public   30.82             30.1
#> 83        no   private   51.23             12.9
#> 84        no      none    5.29             27.7
#> 85        no      none    4.02             16.6
#> 86        no      none    9.67             19.7
#> 87       yes      none   19.01              6.7
#> 88       yes    public   10.20             30.4
#> 89        no    public    8.38              5.9
#> 90        no    public   16.28              8.8
#> 91       yes    public   19.23             29.0
#> 92        no      none   35.78             16.4
#> 93       yes    public   19.45              4.6
#> 94        no    public    9.28             21.1
#> 95        no      none   16.47              2.7
#> 96        no    public    8.70             17.9
#> 97       yes    public    5.14             28.2
#> 98        no   private   12.75              7.3
#> 99       yes      none   11.65             11.7
#> 100       no    public    6.32             10.6
#> 101      yes    public    7.44             21.1
#> 102      yes    public    8.39              8.5
#> 103      yes    public    2.03             24.4
#> 104       no    public    3.87             29.9
#> 105      yes    public   22.10             34.3
#> 106      yes    public   16.47             15.2
#> 107       no      none   14.06             24.6
#> 108       no      none    8.11             27.6
#> 109      yes      none   18.67             15.9
#> 110       no   private    4.60             19.7
#> 111      yes   private    6.43             29.0
#> 112       no      none    6.18             28.5
#> 113      yes   private    4.67             27.0
#> 114      yes      none   18.79              2.1
#> 115       no      none   50.15             11.2
#> 116       no      none    2.57             15.7
#> 117      yes   private    4.89             12.0
#> 118       no      none    6.50             21.8
#> 119      yes    public   17.45             27.0
#> 120      yes      none    8.80             16.1
#> 121      yes   private    7.42             10.5
#> 122       no      none   11.11             19.8
#> 123       no      none   16.75              3.0
#> 124       no      none   10.55             22.3
#> 125       no      none    6.58              4.3
#> 126      yes      none    5.86             25.4
#> 127      yes      none    1.74             15.5
#> 128       no      none    3.93             18.0
#> 129      yes   private    2.39             29.6
#> 130      yes      none   16.75             14.7
#> 131      yes      none    9.03             13.3
#> 132       no      none   12.26              8.5
#> 133       no      none   25.02             27.6
#> 134       no      none    5.60             19.3
#> 135       no      none    5.70             31.0
#> 136       no      none    8.11             33.5
#> 137       no   private    3.27             12.7
#> 138       no      none    4.41              3.3
#> 139      yes   private   18.79              3.0
#> 140      yes   private   12.22             23.6
#> 141      yes      none   10.22             30.2
#> 142      yes      none   18.79              6.2
#> 143      yes      none   31.01             19.1
#> 144      yes      none    4.96              6.8
#> 145       no   private    6.00             16.2
#> 146      yes      none   12.22             18.1
#> 147      yes    public    2.74             10.4
#> 148      yes      none    2.13             10.3
#> 149      yes      none    8.60              5.6
#> 150      yes      none    5.56             23.2
#> 151       no    public    4.62             10.3
#> 152      yes      none   11.18             30.3
#> 153      yes    public   16.56             28.0
#> 154       no   private   30.72              1.7
#> 155      yes   private   20.69             32.0
#> 156       no      none    8.11             31.0
#> 157      yes   private    3.70             11.7
#> 158       no      none    7.50             32.3
#> 159      yes    public   16.75             13.2
#> 160       no      none    8.43             22.1
#> 161       no      none   25.02             30.2
#> 162       no   private    2.90             12.2
#> 163      yes      none   10.48              6.4
#> 164      yes   private   24.17             17.9
#> 165      yes      none    8.97             18.6
#> 166      yes   private   13.74             11.3
#> 167      yes      none    9.66             34.2
#> 168      yes      none    8.16             17.1
#> 169      yes      none    3.60              1.3
#> 170       no      none    5.64             18.8
#> 171       no      none   11.18             18.3
#> 172      yes      none    5.63             24.4
#> 173      yes      none   10.20             14.4
#> 174      yes      none    7.14             18.5
#> 175      yes    public   13.23             16.2
#> 176       no      none    3.92             21.7
#> 177      yes    public   21.52              9.4
#> 178       no      none   16.57             13.8
#> 179       no   private    8.35             27.7
#> 180       no    public    7.09             23.1
#> 181      yes    public    9.97             31.6
#> 182       no      none    3.92             24.3
#> 183      yes   private   11.54              3.6
#> 184      yes   private   13.33             12.8
#> 185      yes      none    6.80             18.5
#> 186       no    public    5.98             22.2
#> 187       no    public    3.28             31.3
#> 188      yes      none    4.62             24.4
#> 189       no    public    2.46             31.5
#> 190      yes    public    4.62             13.2
#> 191       no      none    6.19             11.6
#> 192      yes    public   11.09              2.7
#> 193       no   private    3.54             19.2
#> 194       no      none    5.08             17.0
#> 195      yes    public    4.22             26.5
#> 196      yes      none    3.57              7.4
#> 197       no      none   31.01             12.5
#> 198       no   private    2.81             15.2
#> 199      yes    public    4.12              2.9
#> 200      yes      none    5.56             14.6
#> 201      yes    public    6.19             32.4
#> 202       no   private   11.08              2.6
#> 203       no      none    3.32             11.9
#> 204       no    public    8.69              2.8
#> 205       no      none    5.60             22.0
#> 206      yes    public    8.18             18.0
#> 207       no      none   11.76             14.5
#> 208      yes      none    8.15             30.7
#> 209      yes      none   11.66             31.0
#> 210      yes   private   31.38              9.0
#> 211       no      none    2.39              8.1
#> 212       no      none   11.66             11.3
#> 213      yes   private   10.48              6.4
#> 214       no    public   14.60             15.2
#> 215       no   private    1.11             25.3
#> 216      yes   private   10.96             11.2
#> 217      yes    public   16.66              1.8
#> 218       no    public   20.45              8.5
#> 219      yes    public   45.92              5.3
#> 220       no      none    5.26             15.1
#> 221      yes      none    3.34              2.6
#> 222       no      none   18.58             32.8
#> 223      yes   private    5.84             17.2
#> 224      yes   private   12.05              8.7
#> 225       no      none   13.48              2.1
#> 226       no    public   19.58             23.9
#> 227       no   private    2.97             16.1
#> 228      yes    public    9.87             19.0
#> 229       no   private   13.11              9.8
#> 230       no      none    8.80             32.3
#> 231       no    public    4.82              6.8
#> 232      yes      none    1.88             25.3
#> 233      yes   private   24.04             14.5
#> 234       no      none    4.62              2.7
#> 235       no   private    5.26             25.9
#> 236      yes   private   12.14             27.7
#> 237      yes      none   12.43             10.4
#> 238      yes    public    9.30              1.2
#> 239       no   private    5.11             17.3
#> 240       no      none    7.84             28.0
#> 
#> $formula
#> adoption ~ extension + area_ha + experience_years
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> 
#> $metadata
#> $metadata$m
#> [1] 20
#> 
#> $metadata$n
#> [1] 240
#> 
#> $metadata$k
#> [1] 5
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$assumption
#> [1] "MAR working model"
#> 
#> $metadata$delta
#> NULL
#> 
#> 
#> attr(,"class")
#> [1] "agri_mi_regression"
form_small_exact(advanced_small())
#> $summary
#>    n    p_value expected_min expected_lt5  B exceedances mcse mc_lower mc_upper
#> 1 18 0.01522007            4            2 NA          NA   NA       NA       NA
#>   odds_ratio    lower    upper
#> 1   21.39941 1.533351 1396.017
#> 
#> $observed
#>          adoption
#> extension no yes
#>       no   8   2
#>       yes  1   7
#> 
#> $expected
#>          adoption
#> extension no yes
#>       no   5   5
#>       yes  4   4
#> 
#> $test
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  a
#> p-value = 0.01522
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>     1.533351 1396.017102
#> sample estimates:
#> odds ratio 
#>   21.39941 
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "exact"
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$workspace
#> [1] 200000
#> 
#> $metadata$scope
#> [1] "fixed-margin independent integer counts"
#> 
#> 
#> attr(,"class")
#> [1] "agri_small_exact"
```

#### 10B.3. Open responses and psychometric networks

Lexical counts are descriptive, not independent token observations.
Topic labels require substantive interpretation; artificial short
answers are not a validated topic corpus. Reverse score q4 and q8
exactly once. Centrality and EGA are exploratory and cannot establish
causation or construct validity.

``` r

t <- advanced_data('open_responses')
c <- form_text(t,'response',language='pt',stopwords=FALSE)
form_plot_text(form_text_summary(c),'frequency')
```

![](v12-agronomic-case-studies_files/figure-html/case10b-text-network-1.png)

``` r

form_text_ca(c,t$region)
#> $fit
#> Correspondence analysis
#> Backend: native | n: 352 
#>   Dimension Eigenvalue  Percent
#> 1         1  0.3754516 53.59168
#> 2         2  0.3251265 46.40832
#> Total inertia 0.700578 | chi-square/n 0.700578
#> 
#> $groups
#>           group documents tokens
#> agreste agreste        29    116
#> brejo     brejo        30    120
#> sertao   sertao        29    116
#> 
#> $metadata
#> $metadata$text
#> [1] "response"
#> 
#> $metadata$language
#> [1] "pt"
#> 
#> $metadata$stopwords
#> [1] FALSE
#> 
#> $metadata$custom_removed
#> [1] 0
#> 
#> $metadata$ngrams
#> [1] 1
#> 
#> $metadata$min_docfreq
#> [1] 2
#> 
#> $metadata$min_termfreq
#> [1] 2
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive token-count CA; no independent-token inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_text_ca"
s <- case_data('scale_exploration')
e <- form_ega(s,paste0('q',1:8),reverse=c('q4','q8'))
form_table(e,language='pt-BR')
#> $raw
#> $raw$ega_membership
#>   item community
#> 1   q1         1
#> 2   q2         1
#> 3   q3         1
#> 4   q4         1
#> 5   q5         2
#> 6   q6         2
#> 7   q7         2
#> 8   q8         2
#> 
#> $raw$ega_dimensions
#>   dimensions
#> 1          2
#> 
#> 
#> $display
#> $display$ega_membership
#>   item community
#> 1   q1         1
#> 2   q2         1
#> 3   q3         1
#> 4   q4         1
#> 5   q5         2
#> 6   q6         2
#> 7   q7         2
#> 8   q8         2
#> 
#> $display$ega_dimensions
#>   dimensions
#> 1          2
#> 
#> 
#> $captions
#>                             ega_membership 
#> "Pertencimento às dimensões exploratórias" 
#>                             ega_dimensions 
#>                      "Número de dimensões" 
#> 
#> $notes
#>  [1] "Casos completos independentes. Redes e comunidades são exploratórias; sem decisão causal ou exclusão automática. Resumos bootstrap condicionados aos ajustes bem-sucedidos."
#>  [2] "Identificadores técnicos preservados; NA indica indisponibilidade. O arredondamento de exibição não altera o resultado bruto."                                              
#>  [3] "source_class = agri_form_ega"                                                                                                                                               
#>  [4] "network.correlation = polychoric"                                                                                                                                           
#>  [5] "network.model = glasso"                                                                                                                                                     
#>  [6] "network.algorithm = walktrap"                                                                                                                                               
#>  [7] "network.npd = error"                                                                                                                                                        
#>  [8] "network.correct = 0.5"                                                                                                                                                      
#>  [9] "network.n_total = 320"                                                                                                                                                      
#> [10] "network.n_complete = 320"                                                                                                                                                   
#> [11] "network.n_items = 8"                                                                                                                                                        
#> [12] "network.n_dimensions = 2"                                                                                                                                                   
#> [13] "network.seed = 123"                                                                                                                                                         
#> [14] "network.warning = NA"                                                                                                                                                       
#> [15] "network.repaired = FALSE"                                                                                                                                                   
#> [16] "network.repair_max = 0"                                                                                                                                                     
#> [17] "presentation.language = pt-BR"                                                                                                                                              
#> [18] "presentation.digits = 3"                                                                                                                                                    
#> [19] "presentation.decimal_mark = ,"                                                                                                                                              
#> [20] "presentation.include_individuals = FALSE"                                                                                                                                   
#> 
#> $metadata
#> $metadata$source_class
#> [1] "agri_form_ega"
#> 
#> $metadata$network
#> $metadata$network$correlation
#> [1] "polychoric"
#> 
#> $metadata$network$model
#> [1] "glasso"
#> 
#> $metadata$network$algorithm
#> [1] "walktrap"
#> 
#> $metadata$network$npd
#> [1] "error"
#> 
#> $metadata$network$correct
#> [1] 0.5
#> 
#> $metadata$network$n_total
#> [1] 320
#> 
#> $metadata$network$n_complete
#> [1] 320
#> 
#> $metadata$network$n_items
#> [1] 8
#> 
#> $metadata$network$n_dimensions
#> [1] 2
#> 
#> $metadata$network$seed
#> [1] 123
#> 
#> $metadata$network$warning
#> [1] NA
#> 
#> $metadata$network$repaired
#> [1] FALSE
#> 
#> $metadata$network$repair_max
#> [1] 0
#> 
#> 
#> $metadata$presentation
#> $metadata$presentation$language
#> [1] "pt-BR"
#> 
#> $metadata$presentation$digits
#> [1] 3
#> 
#> $metadata$presentation$decimal_mark
#> [1] ","
#> 
#> $metadata$presentation$include_individuals
#> [1] FALSE
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_tables"
```

#### 10B.4. Stated preferences and repeated visits

Tasks are nested within respondents. The conditional logit accounts for
respondent clustering in coefficient uncertainty. The hypothetical WTP
is per benefit point, not observed spending. Missing visits do not
justify connecting nonadjacent waves. A Markov scenario is not a
validated prediction.

``` r

d <- advanced_data('choice')
f <- form_choice(d,'id','task','alternative',c('cost_brl','benefit'),'chosen')
form_choice_value(f,'cost_brl',ranges=c(cost_brl=300,benefit=3))
#> $wtp
#>   attribute estimate       se    lower    upper
#> 1   benefit 84.46764 10.70273 63.49067 105.4446
#> 
#> $importance
#>   attribute range utility_range importance
#> 1  cost_brl   300      2.034536  0.5421005
#> 2   benefit     3      1.718524  0.4578995
#> 
#> $metadata
#> $metadata$cost
#> [1] "cost_brl"
#> 
#> $metadata$cost_interval_excludes_zero
#> cost_brl 
#>     TRUE 
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> 
#> attr(,"class")
#> [1] "agri_choice_value"
p <- advanced_data('panel')
t <- form_transitions(p,'id','wave',1:4,'adoption')
form_plot_longitudinal(t,language='pt-BR')
```

![](v12-agronomic-case-studies_files/figure-html/case10b-preference-panel-1.png)

``` r

form_longitudinal_fit(p,'id','wave',1:4,adoption~wave+extension,
  engine='gee',missing='complete')
#> $backend_fit
#> 
#> Call:
#> geepack::geeglm(formula = formula, family = fam, data = d, na.action = stats::na.fail, 
#>     id = .aff_long_id, waves = .aff_long_wave, corstr = corstr, 
#>     std.err = "san.se")
#> 
#> Coefficients:
#> (Intercept)        wave   extension 
#> -0.84077249  0.07823725  0.53708349 
#> 
#> Degrees of Freedom: 364 Total (i.e. Null);  361 Residual
#> 
#> Scale Link:                   identity
#> Estimated Scale Parameters:  [1] 1.00014
#> 
#> Correlation:  Structure = exchangeable    Link = identity 
#> Estimated Correlation Parameters:
#>     alpha 
#> 0.3484804 
#> 
#> Number of clusters:   100   Maximum cluster size: 4 
#> 
#> 
#> $coefficients
#>          term    estimate        se       lower      upper     role
#> 1 (Intercept) -0.84077249 0.3411700 -1.50945347 -0.1720915 location
#> 2        wave  0.07823725 0.1001266 -0.11800736  0.2744819 location
#> 3   extension  0.53708349 0.2954680 -0.04202322  1.1161902 location
#> 
#> $audit
#>   records_total records_used respondents_total respondents_used converged
#> 1           372          364               100              100      TRUE
#>   singular warning
#> 1       NA    <NA>
#> 
#> $metadata
#> $metadata$engine
#> [1] "gee"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$corstr
#> [1] "exchangeable"
#> 
#> $metadata$estimand
#> [1] "population-average"
#> 
#> $metadata$missing
#> [1] "complete"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_fit"
```

#### 10B.5. Predictive assessment

The fixed logistic model uses the development sample and is assessed on
the independent 10A validation sample. Nested CV compares candidates
only in the development sample. Do not choose a winner from the
independent assessment and then report it as unbiased final performance.
For repeated measures use grouped folds; grouped CV does not establish
temporal forecast validity.

``` r

a <- case_data('farm_development'); b <- case_data('farm_validation')
p <- c('extension','soil_testing','area_ha','experience_years')
f <- form_ml_fit(a,'adoption',p,'yes',engine='glm')
v <- form_ml_validate(f,b,bins=5)
form_plot_ml(v,'calibration',language='pt-BR')
```

![](v12-agronomic-case-studies_files/figure-html/case10b-ml-1.png)

**Interpretação em português.** As estimativas da amostra probabilística
devem respeitar a estratificação, os conglomerados e a correção para
população finita. A pós-estratificação da participação voluntária
corrige as margens conhecidas, mas pode deixar viés dentro dos estratos.
A imputação não transforma dados sintéticos em observações reais. A
análise de texto, redes, preferências e transições é condicionada às
escolhas metodológicas descritas. A comparação preditiva não constitui
evidência causal sobre a adoção de tecnologias.

The complete local runner is `tools/run_agronomic_10B.R`. It provides 32
named stages with explicit skips, failures and warnings, aggregate
bilingual tables, PNG at 600 dpi, vector PDF and an optional interactive
lexical network. Use `--bootstrap` for 199 draws, `--full` for 999,
`--sensitivity` for DR and MNAR, `--interactive` for the widget, and
`--strict` to fail on dependency skips or blocked stages. All appendix
chunks are intentionally not evaluated here. Consult the run log and
original diagnostics before publication. Independent Python reference
values do not certify execution of the R engines.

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

Firth, David. 1993. “Bias Reduction of Maximum Likelihood Estimates.”
*Biometrika*, ahead of print. <https://doi.org/10.1093/biomet/80.1.27>.

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Halekoh, Ulrich, Søren Højsgaard, and Jun Yan. 2006. “The R Package
geepack for Generalized Estimating Equations.” *Journal of Statistical
Software*, ahead of print. <https://doi.org/10.18637/jss.v015.i02>.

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

Sarrias, Mauricio, and Ricardo Daziano. 2017. “Multinomial Logit Models
with Continuous and Discrete Individual Heterogeneity in R: The gmnl
Package.” *Journal of Statistical Software*, ahead of print.
<https://doi.org/10.18637/jss.v079.i02>.

Turner, Heather L., Jacob van Etten, David Firth, and Ioannis Kosmidis.
2020. “Modelling Rankings in R: The PlackettLuce Package.”
*Computational Statistics*, ahead of print.
<https://doi.org/10.1007/s00180-020-00959-3>.

Varma, Sudhir, and Richard Simon. 2006. “Bias in Error Estimation When
Using Cross-Validation for Model Selection.” *BMC Bioinformatics*, ahead
of print. <https://doi.org/10.1186/1471-2105-7-91>.
