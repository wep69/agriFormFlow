# Multiple Correspondence Analysis for Agricultural Questionnaires: From Indicator Coding to Stable Axis Interpretation

## 1. Why MCA is useful for agricultural forms

Agricultural questionnaires frequently contain several categorical
variables that describe different parts of the same production system:
region, farm-size class, extension access, irrigation, soil testing,
credit, market channel, adoption, and management practices. Pairwise
contingency tables can study these relationships one at a time, but they
cannot easily summarize the joint categorical structure of all
respondents.

Multiple correspondence analysis (MCA) creates a low-dimensional
geometric representation of a set of categorical variables. It can be
understood as correspondence analysis applied to indicator-coded
categorical information, with important qualifications about inertia and
coding ([Le Roux and Rouanet 2010](#ref-lerouxRouanet2010); [Nenadić and
Greenacre 2007](#ref-nenadic2007)). `FactoMineR` and other
geometric-data-analysis systems provide complementary implementations
([Lê et al. 2008](#ref-le2008)).

The goal of MCA is not to find “the significant variables” or to
maximize a predictive score. It is exploratory: identify major contrasts
among response profiles, determine which categories define those
contrasts, evaluate how well points are represented, and assess whether
the geometry is stable enough to support a substantive interpretation.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  explain how complete disjunctive coding underlies indicator MCA;
2.  distinguish indicator MCA from adjusted MCA;
3.  interpret eigenvalues and inertia without copying PCA language
    mechanically;
4.  separate category contribution from cos2 representation quality;
5.  use
    [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
    to make axis labels auditable;
6.  project supplementary variables without allowing them to define the
    active solution;
7.  interpret an MCA map cautiously using diagnostics rather than visual
    proximity alone;
8.  use permutation to assess global/dimensional structure;
9.  use bootstrap stability and regions to evaluate coordinate
    robustness;
10. report an MCA workflow transparently in an agronomic study.

## 3. Teaching problem: technology-adoption profiles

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

form_summary(farmer_adoption, vars)
#> Categorical summary
#>    variable     category   n proportion  conf_low conf_high
#>      region Coastal zone  71  0.2958333 0.2380897 0.3535769
#>      region     Highland  94  0.3916667 0.3299117 0.4534216
#>      region     Interior  75  0.3125000 0.2538587 0.3711413
#>   farm_size        small 129  0.5375000 0.4744206 0.6005794
#>   farm_size       medium  72  0.3000000 0.2420235 0.3579765
#>   farm_size        large  39  0.1625000 0.1158274 0.2091726
#>   extension  cooperative  54  0.2250000 0.1721695 0.2778305
#>   extension         none  49  0.2041667 0.1531695 0.2551638
#>   extension      private  50  0.2083333 0.1569535 0.2597132
#>   extension       public  87  0.3625000 0.3016814 0.4233186
#>    adoption           no 110  0.4583333 0.3952958 0.5213709
#>    adoption          yes 130  0.5416667 0.4786291 0.6047042
#>   soil_test           no  72  0.3000000 0.2420235 0.3579765
#>   soil_test          yes 168  0.7000000 0.6420235 0.7579765
#>  irrigation         drip  41  0.1708333 0.1232177 0.2184490
#>  irrigation      rainfed 131  0.5458333 0.4828421 0.6088246
#>  irrigation    sprinkler  68  0.2833333 0.2263235 0.3403432
```

The scientific question is broader than a single association:

> **Which combinations of farm context, extension access, management,
> and adoption categories define the main differences among
> respondents?**

The variables are categorical and can therefore define an MCA space.
`farm_size` is ordered in the dataset, but ordinary indicator MCA treats
its levels as categories rather than imposing an ordered metric.
`v08-advanced-mca.Rmd` discusses when ordered MCA is preferable.

## 4. Plan before fitting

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

Before accepting the recommendation, verify:

- all selected variables belong to the scientific question;
- category labels have been audited;
- semantic missing values are handled appropriately;
- rare categories are not accidental coding fragments;
- respondent identifiers and free-text fields are excluded.

## 5. Indicator MCA

``` r

m_ind <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 3
)
m_ind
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

Indicator MCA is based on the complete disjunctive representation: each
category becomes an indicator column, and each respondent has one active
category per variable.

This coding makes the geometry interpretable in terms of category
profiles but also produces an inertia structure with well-known
properties. Raw MCA inertia percentages should not automatically be
interpreted like PCA variance percentages ([Le Roux and Rouanet
2010](#ref-lerouxRouanet2010)).

## 6. Inspect the indicator solution before plotting

``` r

diag_ind <- mca_diagnostics(
  m_ind,
  axes = 1:2
)
diag_ind
#> $method
#> [1] "indicator"
#> 
#> $inertia
#>    dimension     value   percent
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
#> 
#> $category_contrib
#>                               [,1]         [,2]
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
#> 
#> $category_cos2
#>                               [,1]         [,2]
#> region:Coastal zone   0.0013935476 0.2117597626
#> region:Highland       0.0131614091 0.0025712860
#> region:Interior       0.0248293216 0.1597829293
#> farm_size:small       0.1466663214 0.1780034884
#> farm_size:medium      0.0010463235 0.1654582088
#> farm_size:large       0.3111158711 0.0042164384
#> extension:cooperative 0.1241059471 0.0838429129
#> extension:none        0.3764271697 0.0551253044
#> extension:private     0.0002373222 0.5057461884
#> extension:public      0.0490428699 0.0232235240
#> adoption:no           0.2118754724 0.0015482123
#> adoption:yes          0.2118754724 0.0015482123
#> soil_test:no          0.4650088182 0.0459670021
#> soil_test:yes         0.4650088182 0.0459670021
#> irrigation:drip       0.0128035502 0.2484825613
#> irrigation:rainfed    0.0966974495 0.0002691793
#> irrigation:sprinkler  0.0620411319 0.1585724570
#> 
#> $passive
#> character(0)
```

The diagnostic object provides eigen information, category
contributions, and representation quality.

## 7. Adjusted MCA

Adjusted MCA attempts to reduce the inflation in raw inertia caused by
disjunctive coding. `agriFormFlow` delegates this variant to the
established `ca` machinery.

``` r

m_adj <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "adjusted",
  nd = 3
)
m_adj
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value     Percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
```

``` r

diag_adj <- mca_diagnostics(
  m_adj,
  axes = 1:2
)
diag_adj
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension        value     percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
#> 
#> $category_contrib
#>                               [,1]         [,2]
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
#> 
#> $category_cos2
#>                               [,1]         [,2]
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
#> 
#> $passive
#> character(0)
```

## 8. Indicator and adjusted MCA answer the same substantive question with different inertia conventions

Compare the retained dimension summaries:

``` r

diag_ind$eigen
#> NULL
diag_adj$eigen
#> NULL
```

The coordinates and inertia summaries are not expected to be identical
under every MCA variant. Report the method explicitly rather than
writing simply “an MCA was performed.”

## 9. Contribution: which categories define the axis?

``` r

diag_adj$category_contrib
#>                               [,1]         [,2]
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
```

A high contribution means that a category has substantial influence on
the orientation of that axis.

When naming Dimension 1, look for a coherent set of high-contribution
categories. If the main positive side contains `extension=public`,
`soil_test=yes`, and `adoption=yes`, while the negative side contains
`extension=none` and `soil_test=no`, an “access to technical support and
management adoption” interpretation may be plausible **if** those
categories are also well represented and stable.

Do not label the axis from one category alone.

## 10. Cos2: is the category represented well enough to interpret?

``` r

diag_adj$category_cos2
#>                               [,1]         [,2]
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

Cos2 measures representation quality. A category can lie far from the
origin on a plot yet have low cos2 on the displayed plane, meaning that
much of its geometry lies in dimensions not shown.

A disciplined interpretation uses both:

- **contribution** to identify axis-defining categories;
- **cos2** to determine whether displayed coordinates are trustworthy
  summaries of those categories.

## 11. Filter diagnostics when teaching or reporting

``` r

mca_diagnostics(
  m_adj,
  axes = 1:2,
  min_contribution = 0.05,
  min_cos2 = 0.20
)
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension        value     percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
#> 
#> $category_contrib
#>                               [,1]         [,2]
#> region:Coastal zone   0.0006297297 1.101646e-01
#> region:Interior       0.0109545481 8.115701e-02
#> farm_size:small       0.0435310405 6.082235e-02
#> farm_size:medium      0.0004700250 8.556760e-02
#> farm_size:large       0.1672106341 2.608877e-03
#> extension:cooperative 0.0617235942 4.800550e-02
#> extension:none        0.1922471894 3.241127e-02
#> extension:private     0.0001205695 2.957999e-01
#> adoption:no           0.0736494836 6.195632e-04
#> adoption:yes          0.0623187938 5.242458e-04
#> soil_test:no          0.2088892739 2.377208e-02
#> soil_test:yes         0.0895239745 1.018803e-02
#> irrigation:drip       0.0068128551 1.522161e-01
#> irrigation:rainfed    0.0281829978 9.031917e-05
#> irrigation:sprinkler  0.0285334200 8.395913e-02
#> 
#> $category_cos2
#>                               [,1]         [,2]
#> region:Coastal zone   0.0086277784 0.6053666494
#> region:Interior       0.1785767138 0.5306256507
#> farm_size:small       0.4473620156 0.2507004471
#> farm_size:medium      0.0103982455 0.7592421133
#> farm_size:large       0.7598336731 0.0047548850
#> extension:cooperative 0.5157728886 0.1608904117
#> extension:none        0.6915725368 0.0467633553
#> extension:private     0.0006409505 0.6306910958
#> adoption:no           0.8690091167 0.0029320546
#> adoption:yes          0.8690091167 0.0029320546
#> soil_test:no          0.6288357251 0.0287025238
#> soil_test:yes         0.6288357251 0.0287025238
#> irrigation:drip       0.0596830057 0.5348279326
#> irrigation:rainfed    0.7218294975 0.0009278104
#> irrigation:sprinkler  0.3253333684 0.3839498840
#> 
#> $passive
#> character(0)
```

Thresholds are descriptive filters, not universal significance cutoffs.
They can help focus a table or figure but should not be tuned merely to
support a preferred narrative.

## 12. Make axis labeling auditable with `mca_dimdesc()`

Subjective axis naming is a common weakness in MCA reporting.
[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
uses the stored respondent coordinates to rank variables and categories
associated with each axis.

``` r

desc <- mca_dimdesc(
  m_ind,
  axes = 1:2,
  top = 8,
  engine = "native"
)

desc$variables
#>     dimension   variable        eta2      p_value
#> 1.5         1  soil_test 0.465008818 3.553491e-34
#> 1.3         1  extension 0.427208108 2.244648e-28
#> 1.2         1  farm_size 0.329125142 2.864308e-21
#> 1.4         1   adoption 0.211875472 5.475843e-14
#> 1.6         1 irrigation 0.098995847 4.316433e-06
#> 1.1         1     region 0.026057972 4.376966e-02
#> 2.3         2  extension 0.524036208 8.031989e-38
#> 2.6         2 irrigation 0.319799304 1.470595e-20
#> 2.1         2     region 0.260529129 2.931885e-16
#> 2.2         2  farm_size 0.201678627 2.558964e-12
#> 2.5         2  soil_test 0.045967002 8.285512e-04
#> 2.4         2   adoption 0.001548212 5.441040e-01
desc$categories
#>      dimension   variable     category   n mean_coordinate     v_test
#> 1.13         1  soil_test           no  72       0.5308415  10.520173
#> 1.14         1  soil_test          yes 168      -0.2275035 -10.520173
#> 1.8          1  extension         none  49       0.6173125   9.465265
#> 1.6          1  farm_size        large  39      -0.6453164  -8.605049
#> 1.12         1   adoption          yes 130      -0.2157799  -7.101214
#> 1.11         1   adoption           no 110       0.2550126   7.101214
#> 1.4          1  farm_size        small 129       0.1810413   5.908231
#> 1.7          1  extension  cooperative  54      -0.3331976  -5.434863
#> 2.9          2  extension      private  50       0.6584473  10.971313
#> 2.15         2 irrigation         drip  41       0.5216095   7.690246
#> 2.1          2     region Coastal zone  71      -0.3372087  -7.099275
#> 2.4          2  farm_size        small 129       0.1858848   6.508884
#> 2.5          2  farm_size       medium  72      -0.2951178  -6.275328
#> 2.3          2     region     Interior  75       0.2816044   6.166766
#> 2.17         2 irrigation    sprinkler  68      -0.3008060  -6.143363
#> 2.7          2  extension  cooperative  54      -0.2552441  -4.467098
cat(paste(interpret(desc), collapse = "\n"))
#> MCA dimensions were described from the stored individual geometry (1, 2).
#> Dimension 1: soil_test has eta-squared 0.465.
#> Dimension 1: extension has eta-squared 0.427.
#> Dimension 1: farm_size has eta-squared 0.329.
#> Dimension 2: extension has eta-squared 0.524.
#> Dimension 2: irrigation has eta-squared 0.320.
#> Dimension 2: region has eta-squared 0.261.
```

The native routine describes the existing MCA rather than silently
fitting a different model solely to obtain axis labels.

## 13. What the dimension description means

At variable level, the workflow asks how strongly category membership
differentiates respondent coordinates along the axis. At category level,
standardized deviations identify categories located characteristically
on positive or negative portions of the dimension.

This does not make the dimension “causal.” It provides a reproducible
description of which questionnaire variables are structurally aligned
with the axis.

## 14. Optional GDAtools engine

`GDAtools` provides dimension-description tools rooted in geometric data
analysis ([Le Roux and Rouanet 2005](#ref-lerouxRouanet2005); [Robette
2025](#ref-gdatools2025)). When available, it can serve as a backend or
cross-check.

``` r

mca_dimdesc(
  m_ind,
  axes = 1:2,
  top = 8,
  engine = "GDAtools"
)
```

The backend used should be reported because implementation details can
differ.

## 15. Plot the category map only after diagnostics

``` r

autoplot_form(m_adj)
```

![](v07-mca_files/figure-html/category-map-1.png)

The map is a visual summary, not an independent source of evidence.

## 16. How to interpret category positions

Useful statements concern contrasts supported by contributions and
coordinates. Less defensible statements include:

- “these two categories are close, therefore one causes the other”;
- “the farthest point is the most important”;
- “all points shown on the first two dimensions are well represented”;
- “the first two axes explain only 40%, therefore MCA failed.”

MCA inertia behaves differently from PCA variance, and the substantive
value of a map depends on the coherence of its category contrasts ([Le
Roux and Rouanet 2010](#ref-lerouxRouanet2010)).

## 17. Supplementary variables preserve contextual information without defining the axes

Suppose region is useful context but the scientific target is management
behavior. Fit management variables actively and project region
supplementarily.

``` r

m_sup <- mca_fit(
  farmer_adoption,
  active = c(
    "farm_size", "extension", "adoption",
    "soil_test", "irrigation"
  ),
  supplementary = "region",
  method = "adjusted",
  nd = 2
)
m_sup
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension       Value  Percent
#> 1         1 0.018893492 57.51086
#> 2         2 0.004628028 14.08749
#> 3         3 0.001684978  5.12899
```

Region can now help describe the established active geometry without
determining the dimensions.

## 18. Active versus supplementary is a scientific choice

A variable should be supplementary when it is contextual, explanatory
for interpretation, or otherwise not intended to define respondent
distance.

Do not reclassify a variable as supplementary after seeing an
inconvenient active result unless the scientific rationale is stated
independently.

## 19. Row weights in MCA

When row weights are scientifically justified,
[`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md)
accepts them. Weighted MCA changes the respondent masses and therefore
the geometry.

``` r

m_weighted <- mca_fit(
  survey_data,
  active = vars,
  method = "indicator",
  row_weights = survey_data$analysis_weight,
  nd = 3
)
```

A generic row-weighted MCA should not automatically be interpreted as
full complex-survey inference. Clustering, stratification, and
uncertainty require additional design-specific methods. Weighting a
geometry and performing design-based inference are different problems.

## 20. Permutation inference

``` r

pm <- mca_permute(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 99,
  seed = 81,
  nd = 2
)
pm
#> MCA permutation test
#>   axis    p
#> 1    1 0.01
#> 2    2 0.01
```

The implemented permutation scheme disrupts the joint association
structure under its null while preserving relevant marginal information.
The result asks whether observed dimensional structure is stronger than
expected under that randomization.

For final inferential work, increase `B` to obtain adequate Monte Carlo
resolution.

## 21. What permutation does not validate

A significant first dimension does not prove that every plotted category
is stable or well represented. The permutation result concerns the
dimension structure globally.

Coordinate robustness requires bootstrap analysis.

## 22. Bootstrap stability

``` r

st <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 49,
  seed = 81,
  backend = "native"
)
st
#> MCA bootstrap stability
#> Backend: native | B: 49 
#> Successful: 49
head(st$summary)
#>              category dimension         mean        se      lower     upper
#> 1 region:Coastal zone         1  0.005771834 0.4139145 -0.6726319 0.7885709
#> 2 region:Coastal zone         2 -0.477200614 0.3568055 -0.9976046 0.2271766
#> 3     region:Highland         1 -0.143237021 0.2788047 -0.6004421 0.4329686
#> 4     region:Highland         2  0.019586870 0.3285637 -0.5267978 0.5631416
#> 5     region:Interior         1  0.179791250 0.3518302 -0.5901687 0.7611446
#> 6     region:Interior         2  0.409537633 0.3586173 -0.6279123 0.8453644
```

A category with a large bootstrap spread deserves cautious
interpretation, especially when its observed frequency is small.

## 23. Two-dimensional bootstrap regions

``` r

head(st$regions)
#>                 point  n      center1     center2     axis1     axis2
#> 1 region:Coastal zone 49  0.005771834 -0.47720061 1.0431191 0.8373564
#> 2     region:Highland 49 -0.143237021  0.01958687 0.8052752 0.6812223
#> 3     region:Interior 49  0.179791250  0.40953763 0.8831304 0.8557287
#> 4     farm_size:small 49  0.263013453  0.30830396 0.6806759 0.6060781
#> 5    farm_size:medium 49  0.136740651 -0.48268955 0.9503484 0.7723304
#> 6     farm_size:large 49 -1.100283532 -0.16879552 1.4397374 0.9068805
#>        angle
#> 1  156.48253
#> 2   84.54729
#> 3  116.33753
#> 4  132.87319
#> 5 -140.59210
#> 6  105.24495
```

The native backend reports parameters describing the bootstrap cloud in
two dimensions, including center, ellipse semi-axes, and angle when
estimable.

These regions summarize coordinate uncertainty. They are not
automatically formal pairwise category-comparison tests.

## 24. Optional stability backends

The package can integrate established bootstrap geometry where
available:

``` r

mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 81,
  backend = "GDAtools"
)

mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 81,
  backend = "cabootcrs"
)
```

Report the backend and resampling count.

## 25. A practical axis-interpretation sequence

For each retained dimension:

1.  report the MCA variant;
2.  report the corresponding inertia/eigen summary;
3.  list the strongest variable/category contributors;
4.  retain only categories with adequate representation quality for the
    displayed plane;
5.  inspect
    [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
    rankings;
6.  connect positive and negative category configurations to
    questionnaire meaning;
7.  verify that the interpretation persists under bootstrap resampling;
8.  avoid a causal or predictive interpretation unless another
    design/model supports it.

## 26. Example of a defensible narrative

A results paragraph might take this structure:

> The first MCA dimension was primarily defined by categories related to
> extension access, soil testing, and adoption, whereas the opposing
> side was characterized by absence of technical assistance and lower
> management adoption. The categories used to interpret the axis had
> above-average contributions and adequate cos2 on the displayed plane.
> Dimension-description statistics identified the same variables among
> the strongest differentiators of respondent scores. Bootstrap
> resampling indicated that the principal category positions were
> reasonably stable, while rarer categories showed greater coordinate
> uncertainty.

The exact categories must be taken from the fitted output. This is a
reporting template, not a substitute for reading the results.

## 27. Sensitivity to variable selection

MCA geometry depends on the active variable set. Adding many redundant
questions from one thematic block can cause that block to dominate the
solution.

Compare a focused set with the broader set:

``` r

focused_vars <- c(
  "extension", "adoption", "soil_test", "irrigation"
)

m_focused <- mca_fit(
  farmer_adoption,
  active = focused_vars,
  method = "indicator",
  nd = 2
)

mca_diagnostics(m_focused, axes = 1:2)
#> $method
#> [1] "indicator"
#> 
#> $inertia
#>   dimension     value   percent
#> 1         1 0.3577065 20.440373
#> 2         2 0.3058320 17.476113
#> 3         3 0.2646828 15.124729
#> 4         4 0.2346763 13.410076
#> 5         5 0.2315599 13.231995
#> 6         6 0.1931876 11.039289
#> 7         7 0.1623549  9.277425
#> 
#> $category_contrib
#>                              [,1]         [,2]
#> extension:cooperative 0.016804905 0.0139933919
#> extension:none        0.281579784 0.0057521667
#> extension:private     0.003143601 0.3801433848
#> extension:public      0.064312645 0.1006769224
#> adoption:no           0.088311934 0.0001685245
#> adoption:yes          0.074725482 0.0001425976
#> soil_test:no          0.303678497 0.0011314166
#> soil_test:yes         0.130147927 0.0004848928
#> irrigation:drip       0.013206377 0.3465173405
#> irrigation:rainfed    0.016325544 0.0026903347
#> irrigation:sprinkler  0.007763303 0.1482990275
#> 
#> $category_cos2
#>                              [,1]         [,2]
#> extension:cooperative 0.031025672 0.0220883965
#> extension:none        0.506251355 0.0088420351
#> extension:private     0.005681617 0.5874189777
#> extension:public      0.144345429 0.1931935562
#> adoption:no           0.233278190 0.0003806044
#> adoption:yes          0.233278190 0.0003806044
#> soil_test:no          0.620730168 0.0019772764
#> soil_test:yes         0.620730168 0.0019772764
#> irrigation:drip       0.022789181 0.5112414204
#> irrigation:rainfed    0.051432693 0.0072465944
#> irrigation:sprinkler  0.015499447 0.2531418752
#> 
#> $passive
#> character(0)
```

If the substantive story changes radically when one reasonable variable
is removed, the original axis interpretation may be fragile.

## 28. Rare categories can dominate visually

A rare category has low mass. If its profile is unusual, it may lie far
from the origin and attract attention on the map.

Before interpreting it:

- inspect its frequency;
- inspect contribution;
- inspect cos2;
- inspect bootstrap stability;
- verify that the category is not a coding artifact.

Do not automatically collapse it. A rare irrigation technology may be
substantively important even if its coordinates are unstable.

## 29. MCA and typology are separate analytical steps

MCA creates a factor space.
[`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
can subsequently cluster respondents in selected dimensions. That does
not mean that MCA necessarily implies discrete farmer types.

Clustering adds new decisions: number of dimensions, number of clusters,
algorithm, and stability. These are developed in
`v10-farmer-typologies.Rmd`.

## 30. Complete MCA workflow

``` r

library(agriFormFlow)
data(farmer_adoption)

vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

# 1. Audit and plan.
form_audit(farmer_adoption)
form_plan(farmer_adoption, variables = vars, goal = "dimension")

# 2. Fit adjusted MCA.
m <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "adjusted",
  nd = 3
)

# 3. Diagnose dimensions and categories.
diag <- mca_diagnostics(m, axes = 1:2)
desc <- mca_dimdesc(m, axes = 1:2, top = 8)

# 4. Plot only after diagnostics.
print(diag)
print(desc)
print(autoplot_form(m))

# 5. Assess structure and stability.
perm <- mca_permute(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 260822
)

stab <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 260822
)

print(perm)
print(stab)
```

## 31. Common mistakes

### 31.1 Treating MCA as PCA on category codes

MCA uses indicator/categorical geometry. Arbitrary integer coding is not
equivalent.

### 31.2 Calling raw inertia “variance explained” without qualification

MCA coding changes the inertia baseline. State the variant and
method-specific summary.

### 31.3 Naming dimensions from one visually striking category

Use contributions, cos2, and
[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md).

### 31.4 Interpreting all category proximity as direct association

Map scaling and geometric relationships matter.

### 31.5 Ignoring rare-category instability

Check frequency and bootstrap results.

### 31.6 Making a contextual variable active simply because it is available

Active variables define respondent distances. Variable selection is part
of the scientific model.

### 31.7 Treating a significant permutation result as validation of every coordinate

Global dimension evidence and local stability are separate.

### 31.8 Using a typology as if MCA automatically revealed natural classes

Clustering is a distinct modeling step.

## 32. Reporting checklist

For a reproducible MCA report, document:

active variables and category coding;

ordered variables and whether ordinary or ordered MCA was used;

missing/passive category strategy;

supplementary variables;

MCA variant (`indicator`, `adjusted`, etc.);

backend;

number of dimensions retained;

method-specific inertia/eigen summaries;

strongest contributors to interpreted axes;

cos2/representation criteria;

dimension-description procedure;

permutation count and seed, if used;

bootstrap count, seed, and backend, if used;

caveats for rare categories;

no causal language from geometric position alone.

## 33. Function-selection guide

| Need | Function | Role |
|----|----|----|
| fit standard MCA | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md) | indicator/adjusted/Burt/JCA/specific variants |
| diagnose categories | [`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md) | contribution and cos2 |
| describe dimensions | [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md) | auditable variable/category axis description |
| plot categories | [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md) | map |
| project context | `mca_fit(..., supplementary=)` | supplementary variables |
| test dimension structure | [`mca_permute()`](https://wep69.github.io/agriFormFlow/reference/mca_permute.md) | permutation evidence |
| assess coordinate stability | [`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md) | bootstrap summary/regions |
| honor category order | [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md) | ordered MCA |
| assess predefined groups | [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md) | between-class MCA |
| build exploratory groups | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | clustering after factor-space construction |

## 34. Axis-labeling exercise

Suppose Dimension 1 has strong positive contributions from
`soil_test=yes`, `extension=public`, and `adoption=yes`, and strong
negative contributions from `soil_test=no`, `extension=none`, and
`adoption=no`. Three candidate labels are proposed:

1.  “Modern farmers”;
2.  “Technical-support and management-adoption gradient”;
3.  “Extension causes adoption.”

The second is the most defensible because it describes the observed
response configuration without adding an unmeasured value judgment or a
causal mechanism. The first introduces a broad normative concept that
was not measured. The third confuses geometric association with
causality.

A good MCA axis label is therefore **descriptive, compact, and traceable
to several high-contribution categories**.

## 35. Contribution baseline exercise

If an MCA contains 20 active categories, an equal-contribution benchmark
is roughly `1/20 = 0.05` on an axis. A category contributing 0.12 is
above that simple benchmark. This does not create a significance test,
but it helps readers understand why some categories are emphasized in
interpretation.

The number of categories matters: a fixed contribution threshold cannot
be transported mechanically from one MCA to another with very different
category counts.

## 36. Supplementary-variable interpretation exercise

If region is supplementary and the Coastal barycentre lies near the
positive side of a management axis, it is appropriate to say that
Coastal respondents are **projected toward** that response profile. It
is not appropriate to claim that region defined the dimension, because
supplementary variables did not contribute to the active geometry.

This wording distinction should appear in manuscripts: active variables
define the factor space; supplementary variables help describe it.

## 37. Stability decision exercise

Imagine a category has high contribution and high cos2 but a wide
bootstrap region. The category is important in the observed sample, but
its exact position is unstable under resampling. A cautious report can
retain the category as axis-defining while avoiding fine claims about
its exact proximity to other categories.

Conversely, a category with narrow bootstrap spread but low contribution
may be stably located without being central to the axis interpretation.
Contribution, representation quality, and stability answer different
questions and should not be collapsed into one “importance” label.

## 38. Variable-block imbalance exercise

Imagine an adoption questionnaire with eight nearly redundant
extension-access items but only one irrigation item and one market item.
Ordinary MCA gives every active variable a role in defining respondent
distance. The large extension block can therefore dominate the geometry
even if the scientific question intended balanced thematic
representation.

Possible responses include selecting a nonredundant subset, treating
some variables as supplementary, or using a block-oriented method such
as MFA when mixed or grouped structures justify it. The solution is not
to reinterpret a dominated MCA after the fact.

## 39. Reporting dimension retention

There is no universal rule that the first two MCA dimensions are
sufficient merely because they can be plotted. Retain dimensions
according to eigen/inertia structure, interpretability, stability, and
the downstream purpose. If a typology uses dimensions 1:4 while a figure
displays only 1:2, say so explicitly.

## 34. Final perspective

MCA is most informative when it is treated as a structured workflow
rather than a map-making procedure. The active variables define the
geometry; the chosen MCA variant defines the inertia convention;
contributions identify axis-defining categories; cos2 determines whether
those categories are adequately represented; dimension description makes
labels auditable; and resampling evaluates whether the story is stable.

The recommended sequence is:

**audit variables -\> choose active/supplementary roles -\> fit MCA -\>
inspect inertia -\> contribution -\> cos2 -\> dimension description -\>
map -\> permutation -\> bootstrap stability -\> substantive
interpretation.**

Continue to `v08-advanced-mca.Rmd` for JCA, specific MCA, passive
categories, subset CA, ordered MCA, and between-class MCA—methods that
solve specific questionnaire structures rather than merely adding
complexity.

Le Roux, Brigitte, and Henry Rouanet. 2005. *Geometric Data Analysis:
From Correspondence Analysis to Structured Data Analysis*. Springer.
<https://doi.org/10.1007/1-4020-2236-0>.

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.

Robette, Nicolas. 2025. *GDAtools: Geometric Data Analysis*.
<https://doi.org/10.32614/CRAN.package.GDAtools>.
