# Advanced MCA: JCA, Specific and Ordered MCA, Passive Categories, Subset CA, and Between-Class Geometry

## 1. Why advanced MCA variants exist

Standard MCA is appropriate when several categorical variables are
active and all their categories contribute to the geometry in the usual
way. Agricultural questionnaires often violate that simple situation.
Some categories represent “don’t know” or “not applicable,” some
response scales are truly ordered, some variables are contextual rather
than active, and some scientific questions concern predefined groups
such as regions rather than respondent clustering.

Advanced correspondence methods solve these specific problems. They
should not be selected because one map appears cleaner or because an
advanced label sounds more rigorous. The methodological tradition of
geometric data analysis emphasizes that the coding, active cloud, and
structured comparisons define the question being answered ([Le Roux and
Rouanet 2005](#ref-lerouxRouanet2005), [2010](#ref-lerouxRouanet2010)).

This vignette develops five distinct extensions:

- Joint Correspondence Analysis (JCA);
- specific MCA with passive categories;
- subset CA;
- ordered MCA;
- between-class MCA.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  distinguish ordinary/adjusted MCA from JCA;
2.  preserve semantic nonresponse while preventing selected categories
    from defining active geometry;
3.  fit specific MCA using metadata-derived or explicitly named passive
    categories;
4.  understand why subset CA is not equivalent to deleting rows/columns
    and running ordinary CA;
5.  use ordered MCA only when category order is substantively defined;
6.  recognize the current conservative constraints of the `MCAvariants`
    adapter;
7.  distinguish between-class MCA from clustering;
8.  interpret a between-class inertia ratio descriptively rather than
    causally;
9.  use resampling and diagnostic checks to protect against unstable
    advanced solutions;
10. select the MCA variant from the scientific question before
    inspecting the preferred map.

## 3. Starting data and ordinary MCA baseline

``` r

data(farmer_adoption)

vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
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

Fit a standard adjusted MCA as a baseline:

``` r

m0 <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "adjusted",
  nd = 2
)
m0
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value     Percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
mca_diagnostics(m0, axes = 1:2)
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

Every advanced variant should be understood relative to the question
answered by this baseline.

## 4. Joint Correspondence Analysis

JCA focuses on the off-diagonal pairwise association structure
represented in the Burt matrix rather than treating the full diagonal
structure in the same way as ordinary MCA. It is useful when the joint
pairwise association representation is the intended target ([Greenacre
2017](#ref-greenacre2017); [Nenadić and Greenacre
2007](#ref-nenadic2007)).

``` r

jca <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "JCA",
  nd = 2
)
jca
#> Multiple correspondence analysis
#> Method: JCA | Engine: ca::mjca 
#>   Dimension       Value    Percent
#> 1         1 0.018401334 55.4710202
#> 2         2 0.010121092 30.5101410
#> 3         3 0.002286268  6.8919796
#> 4         4 0.000224585  0.6770141
cat(paste(interpret(jca), collapse = "\n"))
#> The MCA method is JCA using ca::mjca.
#> Dimension 1 accounts for 55.5% of the method-specific total inertia. Largest category contributors: soil_test:no, extension:none, soil_test:yes, farm_size:large, extension:cooperative.
#> Categories with cos-squared below 0.10 on dimension 1 should not be strongly interpreted on that axis: region:Coastal zone, region:Highland, region:Interior, farm_size:small, farm_size:medium, farm_size:large, extension:cooperative, extension:private.
#> Dimension 2 accounts for 30.5% of the method-specific total inertia. Largest category contributors: extension:private, extension:cooperative, irrigation:drip, region:Coastal zone, irrigation:sprinkler.
#> Categories with cos-squared below 0.10 on dimension 2 should not be strongly interpreted on that axis: region:Coastal zone, region:Highland, region:Interior, farm_size:small, farm_size:medium, farm_size:large, extension:cooperative, extension:none.
```

## 5. Compare JCA with the baseline without choosing by appearance

``` r

mca_diagnostics(jca, axes = 1:2)
#> $method
#> [1] "JCA"
#> 
#> $inertia
#>   dimension       value    percent
#> 1         1 0.018401334 55.4710202
#> 2         2 0.010121092 30.5101410
#> 3         3 0.002286268  6.8919796
#> 4         4 0.000224585  0.6770141
#> 
#> $category_contrib
#>                               [,1]         [,2]
#> region:Coastal zone   0.0003985566 6.368648e-02
#> region:Highland       0.0006436163 2.442158e-03
#> region:Interior       0.0022873340 3.618179e-02
#> farm_size:small       0.0214291745 3.108200e-02
#> farm_size:medium      0.0010352970 3.629335e-02
#> farm_size:large       0.0960712918 3.817997e-03
#> extension:cooperative 0.0481672063 1.025083e-01
#> extension:none        0.1955055266 2.524925e-02
#> extension:private     0.0016166210 4.952918e-01
#> extension:public      0.0358744829 2.625490e-02
#> adoption:no           0.0448958000 2.010170e-04
#> adoption:yes          0.0379887539 1.700913e-04
#> soil_test:no          0.3422466405 1.913215e-02
#> soil_test:yes         0.1466771316 8.199494e-03
#> irrigation:drip       0.0022047179 9.524126e-02
#> irrigation:rainfed    0.0110214362 2.382063e-05
#> irrigation:sprinkler  0.0119364128 5.422410e-02
#> 
#> $category_cos2
#>                               [,1]         [,2]
#> region:Coastal zone   0.0003609513 3.172371e-02
#> region:Highland       0.0006862006 1.432108e-03
#> region:Interior       0.0021328113 1.855628e-02
#> farm_size:small       0.0284544549 2.270031e-02
#> farm_size:medium      0.0009566536 1.844569e-02
#> farm_size:large       0.0691911367 1.512413e-03
#> extension:cooperative 0.0389240415 4.556208e-02
#> extension:none        0.1439344800 1.022427e-02
#> extension:private     0.0012423463 2.093503e-01
#> extension:public      0.0351027843 1.413007e-02
#> adoption:no           0.0518713315 1.277417e-04
#> adoption:yes          0.0518713315 1.277417e-04
#> soil_test:no          0.2750672607 8.457492e-03
#> soil_test:yes         0.2750672607 8.457492e-03
#> irrigation:drip       0.0016751687 3.980235e-02
#> irrigation:rainfed    0.0155751071 1.851502e-05
#> irrigation:sprinkler  0.0105504818 2.636142e-02
#> 
#> $passive
#> character(0)
```

The baseline and JCA may have different inertia summaries and
coordinates because they optimize different geometric representations.

A defensible analysis decides whether JCA is conceptually appropriate
**before** comparing figures. Choosing whichever result produces the
most separated groups introduces outcome-driven method selection.

## 6. Semantic nonresponse is not an ordinary category by default

The `missing_questionnaire` dataset contains `DK`, `NAP`, and `REF`.

``` r

data(missing_questionnaire)
str(missing_questionnaire)
#> 'data.frame':    180 obs. of  5 variables:
#>  $ region         : Factor w/ 3 levels "A","B","C": 2 2 2 3 3 2 1 1 2 2 ...
#>  $ soil_advice    : chr  "yes" "yes" "yes" "REF" ...
#>  $ irrigation_need: chr  "high" "low" "low" "moderate" ...
#>  $ credit_access  : chr  "no" "yes" "yes" "yes" ...
#>  $ climate_concern: chr  "high" "high" "high" "high" ...
```

Define their meanings:

``` r

rules <- list(
  soil_advice = list(
    dont_know = "DK",
    not_applicable = "NAP",
    refused = "REF"
  ),
  irrigation_need = list(
    dont_know = "DK",
    not_applicable = "NAP"
  ),
  credit_access = list(
    dont_know = "DK",
    refused = "REF"
  ),
  climate_concern = list(
    dont_know = "DK"
  )
)
```

Create passive metadata:

``` r

passive_form <- form_missing(
  missing_questionnaire,
  rules,
  strategy = "passive"
)

passive_form$passive_categories
#> [1] "soil_advice:[dont_know]"          "soil_advice:[not_applicable]"    
#> [3] "soil_advice:[refused]"            "irrigation_need:[dont_know]"     
#> [5] "irrigation_need:[not_applicable]" "credit_access:[dont_know]"       
#> [7] "credit_access:[refused]"          "climate_concern:[dont_know]"
```

## 7. Why passive categories can be preferable to deleting respondents

Suppose a farmer answers `NAP` to irrigation need because the farm is
strictly rainfed. Deleting that farmer from the entire MCA would also
delete the person’s valid credit, climate, and soil-advice responses.

Specific MCA offers another option: retain the respondent but prevent
selected categories from defining the active geometry ([Le Roux and
Rouanet 2010](#ref-lerouxRouanet2010)).

This is conceptually different from imputation. The passive category is
not predicted or replaced; it remains part of the respondent’s recorded
questionnaire context.

## 8. Specific MCA from semantic metadata

``` r

sp <- mca_fit(
  passive_form,
  active = c(
    "soil_advice",
    "irrigation_need",
    "credit_access",
    "climate_concern"
  ),
  method = "specific",
  nd = 2
)
sp
#> Multiple correspondence analysis
#> Method: specific | Engine: GDAtools::speMCA 
#>    Dimension      Value   Percent
#> 1          1 0.31721747 19.160787
#> 2          2 0.27418280 16.561377
#> 3          3 0.26252344 15.857121
#> 4          4 0.24454340 14.771078
#> 5          5 0.21123781 12.759331
#> 6          6 0.19667717 11.879829
#> 7          7 0.04819729  2.911246
#> 8          8 0.04391558  2.652619
#> 9          9 0.02927960  1.768566
#> 10        10 0.02778100  1.678047
#> Passive categories: soil_advice:[dont_know], soil_advice:[not_applicable], soil_advice:[refused], irrigation_need:[dont_know], irrigation_need:[not_applicable], credit_access:[dont_know], credit_access:[refused], climate_concern:[dont_know]
mca_diagnostics(sp, axes = 1:2)
#> $method
#> [1] "specific"
#> 
#> $inertia
#>    dimension      value   percent
#> 1          1 0.31721747 19.160787
#> 2          2 0.27418280 16.561377
#> 3          3 0.26252344 15.857121
#> 4          4 0.24454340 14.771078
#> 5          5 0.21123781 12.759331
#> 6          6 0.19667717 11.879829
#> 7          7 0.04819729  2.911246
#> 8          8 0.04391558  2.652619
#> 9          9 0.02927960  1.768566
#> 10        10 0.02778100  1.678047
#> 
#> $category_contrib
#>                               dim.1      dim.2
#> soil_advice.no           0.18555361 0.11032308
#> soil_advice.yes          0.13534756 0.04070553
#> irrigation_need.high     0.02541743 0.07141985
#> irrigation_need.low      0.22684993 0.09372873
#> irrigation_need.moderate 0.04723883 0.00676983
#> credit_access.no         0.00001864 0.33497479
#> credit_access.yes        0.00379504 0.30314703
#> climate_concern.high     0.01361141 0.00793493
#> climate_concern.low      0.26258522 0.00002826
#> climate_concern.moderate 0.09958233 0.03096797
#> 
#> $category_cos2
#>                             dim.1    dim.2
#> soil_advice.no           0.333699 0.171489
#> soil_advice.yes          0.355321 0.092365
#> irrigation_need.high     0.043323 0.105217
#> irrigation_need.low      0.378188 0.135059
#> irrigation_need.moderate 0.088436 0.010954
#> credit_access.no         0.000041 0.642019
#> credit_access.yes        0.008582 0.592522
#> climate_concern.high     0.029892 0.015062
#> climate_concern.low      0.410778 0.000038
#> climate_concern.moderate 0.173620 0.046667
#> 
#> $passive
#> [1] "soil_advice:[dont_know]"          "soil_advice:[not_applicable]"    
#> [3] "soil_advice:[refused]"            "irrigation_need:[dont_know]"     
#> [5] "irrigation_need:[not_applicable]" "credit_access:[dont_know]"       
#> [7] "credit_access:[refused]"          "climate_concern:[dont_know]"
```

`GDAtools` provides geometric methods for specific MCA and structured
categorical analysis ([Robette 2025](#ref-gdatools2025); [Le Roux and
Rouanet 2005](#ref-lerouxRouanet2005)).

## 9. Explicit passive-category control

Passive categories can also be declared directly.

``` r

d <- data.frame(
  soil = factor(c(
    "tested", "tested", "not", "DK",
    "not", "tested", "DK", "not",
    "tested", "not", "tested", "DK"
  )),
  extension = factor(c(
    "public", "private", "none", "public",
    "none", "private", "none", "public",
    "private", "none", "public", "none"
  )),
  adoption = factor(c(
    "yes", "yes", "no", "no",
    "no", "yes", "no", "yes",
    "yes", "no", "yes", "no"
  ))
)
```

``` r

sp2 <- mca_fit(
  d,
  method = "specific",
  passive = "soil:DK",
  nd = 2
)
sp2
#> Multiple correspondence analysis
#> Method: specific | Engine: GDAtools::speMCA 
#>   Dimension        Value      Percent
#> 1         1 8.407894e-01 5.934984e+01
#> 2         2 3.418091e-01 2.412770e+01
#> 3         3 1.657195e-01 1.169785e+01
#> 4         4 5.160453e-02 3.642673e+00
#> 5         5 1.674408e-02 1.181935e+00
#> 6         6 4.003085e-33 2.825707e-31
#> 7         7 7.476284e-34 5.277377e-32
#> Passive categories: soil:DK
```

The naming rule makes the excluded category auditable in the script.

## 10. When specific MCA is defensible

Specific MCA is particularly useful when categories are predefined as
structurally different from substantive response levels, for example:

- `Don't know`;
- `Refused`;
- `Not applicable`;
- administrative coding categories;
- transitional response options that should be displayed but not define
  distances.

It should not be used to make undesirable categories disappear because
they weaken a preferred pattern.

## 11. Compare deletion with passive treatment conceptually

Deleting every respondent with a nonresponse category changes the
respondent cloud and potentially changes the masses of all other
categories. Passive treatment preserves those respondents while changing
which categories define the metric.

These are different estimands. A sensitivity analysis may compare them,
but the primary strategy should follow questionnaire semantics.

## 12. Subset CA solves a different problem

Subset CA focuses on declared rows and/or columns while preserving the
original chi-squared metric structure through the `ca` subset machinery.

Construct a small table:

``` r

tab <- matrix(
  c(
    32, 14, 5,
    18, 28, 7,
     9, 11,16
  ),
  nrow = 3,
  byrow = TRUE,
  dimnames = list(
    region = c("High adoption", "Low adoption", "Other"),
    response = c("yes", "no", "DK")
  )
)
tab
#>                response
#> region          yes no DK
#>   High adoption  32 14  5
#>   Low adoption   18 28  7
#>   Other           9 11 16
```

Focus on the two principal adoption groups and substantive yes/no
responses:

``` r

sub <- subset_ca(
  tab,
  rows = c("High adoption", "Low adoption"),
  cols = c("yes", "no"),
  nd = 1
)
sub
#> Correspondence analysis
#> Backend: ca | n: 140 
#>   Dimension  Eigenvalue   Percent
#> 1         1 0.069320458 91.765355
#> 2         2 0.006220532  8.234645
#> Total inertia 0.075541 | chi-square/n 0.201588
```

## 13. Why subset CA is not “delete and refit ordinary CA”

If rows/columns are physically removed first, the table margins are
renormalized and the chi-squared metric is rebuilt from the reduced
table.

Subset CA instead asks a focused question within the geometry linked to
the original table. Because that geometry differs, the usual full-table
identity between total inertia and `chi-square / n` should not be
reported as if nothing changed.

## 14. When subset CA is useful

Examples include:

- focusing on substantive response categories while retaining the
  influence of the original margins;
- comparing two production systems within a broader region-by-management
  table;
- excluding an “Other” category from the displayed decomposition while
  maintaining original mass structure;
- sensitivity analysis of a large table after the full CA has already
  been reported.

Always state which rows and columns are in the subset and why.

## 15. Ordered MCA: use order only when it is real

Standard MCA treats categories as nominal. Many agricultural
questionnaires include ordered items such as:

- soil-testing frequency: `never < sometimes < often`;
- scouting frequency: `never < monthly < weekly`;
- adoption stage: `none < trial < partial < full`;
- confidence: `very low < low < moderate < high < very high`.

Ordered MCA can exploit that structure.
[`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md)
delegates to `MCAvariants`, which implements ordered MCA variants based
on orthogonal-polynomial ideas ([Lombardo and Beh
2023](#ref-mcavariants2023); [Beh and Lombardo
2014](#ref-behLombardo2014)).

## 16. Build an ordered agronomic dataset

``` r

set.seed(84)
lev <- c("never", "sometimes", "often")

ord_data <- data.frame(
  soil_testing = ordered(
    sample(lev, 120, TRUE, prob = c(.35,.40,.25)),
    levels = lev
  ),
  pest_monitoring = ordered(
    sample(lev, 120, TRUE, prob = c(.30,.45,.25)),
    levels = lev
  ),
  record_keeping = ordered(
    sample(lev, 120, TRUE, prob = c(.40,.35,.25)),
    levels = lev
  )
)
str(ord_data)
#> 'data.frame':    120 obs. of  3 variables:
#>  $ soil_testing   : Ord.factor w/ 3 levels "never"<"sometimes"<..: 3 2 3 3 2 2 2 2 1 2 ...
#>  $ pest_monitoring: Ord.factor w/ 3 levels "never"<"sometimes"<..: 2 1 3 1 2 3 2 3 1 1 ...
#>  $ record_keeping : Ord.factor w/ 3 levels "never"<"sometimes"<..: 1 3 1 2 1 1 1 2 1 1 ...
```

Fit ordered MCA:

``` r

om <- mca_ordered(
  ord_data,
  nd = 2
)
om
#> Ordered MCA | MCAvariants::MCAvariants(catype='omca') 
#> Active: soil_testing, pest_monitoring, record_keeping 
#>  dimension adjusted_inertia percent cumulative
#>          1            0.019    64.7       64.7
#>          2            0.010    35.3      100.0
head(om$categories$coord)
#>                                  Dim1         Dim2
#> soil_testing:never         0.36434053 -0.110800776
#> soil_testing:sometimes    -0.02256977  0.006863765
#> soil_testing:often        -0.40948006  0.124528305
#> pest_monitoring:never      0.38514443  0.046296150
#> pest_monitoring:sometimes -0.10652931 -0.012805318
#> pest_monitoring:often     -0.59820306 -0.071906786
cat(paste(interpret(om), collapse = "\n"))
#> Ordered MCA used MCAvariants::MCAvariants(catype='omca') on 3 ordered variables.
#> The first retained adjusted dimension accounts for 64.7% of adjusted inertia.
#> Category order was preserved in numeric coding; no nominal-MCA fallback was used.
```

## 17. The factor order is part of the model

If the level order is wrong, the ordered decomposition is wrong.
Alphabetical order must not be accepted implicitly when the
questionnaire scale has a different progression.

Use explicit [`ordered()`](https://rdrr.io/r/base/factor.html)
declarations before fitting.

## 18. Conservative safeguards in `mca_ordered()`

The validated `MCAvariants` backend has configurations in which mixed
ordered/nominal or binary structures can behave inconsistently.
`agriFormFlow` therefore uses a deliberately conservative adapter:

- all active variables must be explicit ordered factors;
- each active variable must have at least three observed levels under
  the currently validated path;
- unsupported mixed ordered/nominal configurations are rejected;
- the wrapper never silently substitutes ordinary MCA.

This protects the scientific distinction between an ordered method and a
nominal fallback.

## 19. A safeguard demonstration

The following is intentionally not evaluated as a successful analysis:

``` r

bad_order <- data.frame(
  soil_testing = factor(c("never", "sometimes", "often")),
  monitoring = factor(c("never", "sometimes", "often"))
)

# Expected to fail because the variables are not declared ordered.
mca_ordered(bad_order)
```

A clear failure is preferable to an unnoticed change of method.

## 20. Compare ordered and nominal MCA as a sensitivity analysis

A useful advanced workflow can compare the substantive interpretation of
an ordered solution with an ordinary nominal MCA fitted to the same
labels.

``` r

nominal_copy <- data.frame(
  lapply(ord_data, function(x) factor(as.character(x), levels = levels(x)))
)

m_nom <- mca_fit(
  nominal_copy,
  active = names(nominal_copy),
  method = "indicator",
  nd = 2
)

mca_diagnostics(m_nom, axes = 1:2)
#> $method
#> [1] "indicator"
#> 
#> $inertia
#>   dimension     value  percent
#> 1         1 0.4240443 21.20221
#> 2         2 0.4002886 20.01443
#> 3         3 0.3330811 16.65405
#> 4         4 0.3045020 15.22510
#> 5         5 0.2771639 13.85820
#> 6         6 0.2609201 13.04601
#> 
#> $category_contrib
#>                                 [,1]       [,2]
#> soil_testing:never        0.19013906 0.01408190
#> soil_testing:sometimes    0.05170414 0.20379138
#> soil_testing:often        0.05470841 0.12395402
#> pest_monitoring:never     0.18853068 0.02451443
#> pest_monitoring:sometimes 0.03577804 0.21226549
#> pest_monitoring:often     0.14297012 0.11656018
#> record_keeping:never      0.19110659 0.03599451
#> record_keeping:sometimes  0.02925725 0.16937190
#> record_keeping:often      0.11580570 0.09946619
#> 
#> $category_cos2
#>                                 [,1]       [,2]
#> soil_testing:never        0.37695919 0.02635398
#> soil_testing:sometimes    0.09991069 0.37173582
#> soil_testing:often        0.09942338 0.21264590
#> pest_monitoring:never     0.42955714 0.05272574
#> pest_monitoring:sometimes 0.06827163 0.38235352
#> pest_monitoring:often     0.23467998 0.18061048
#> record_keeping:never      0.38898075 0.06915931
#> record_keeping:sometimes  0.06290554 0.34376265
#> record_keeping:often      0.18806838 0.15248366
#> 
#> $passive
#> character(0)
```

The comparison should ask whether using the order materially changes the
scientific story, not which map looks better.

## 21. Between-class MCA answers a predefined-group question

Clustering asks the data to create groups. Between-class MCA starts with
groups that already exist and asks how much of the categorical space is
structured between those groups.

Examples of predefined groups include:

- agroecological region;
- production system;
- extension-program membership;
- sampling stratum;
- irrigation regime defined independently of the active questionnaire
  variables.

## 22. Between-class MCA by region

Use region as a predefined grouping variable while management/adoption
variables define the active space.

``` r

bc <- mca_between(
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
bc
#> Between-class MCA | GDAtools::bcMCA 
#> Group: region | Between-class inertia ratio: 2.24%
bc$group_coord
#>                    Dim 1       Dim 2
#> Coastal zone  0.12969767 -0.04041466
#> Highland     -0.01496123  0.08010450
#> Interior     -0.10402905 -0.06213844
bc$between_ratio
#> [1] 0.02241186
cat(paste(interpret(bc), collapse = "\n"))
#> Between-class MCA used GDAtools::bcMCA to compare barycentres of 'region'.
#> Between-class structure represents 2.24% of the total MCA inertia.
#> Interpret group separation descriptively unless supported by a separately specified inferential design.
```

## 23. Interpret the between-class ratio carefully

The between-class inertia ratio describes the fraction of the active
categorical geometry associated with separation among group barycentres.

It does **not** by itself prove:

- that the groups are statistically different under a design-based test;
- that region causes the management profiles;
- that individual respondents can be classified accurately by region;
- that within-region heterogeneity is negligible.

It is a geometric descriptive summary.

## 24. Group coordinates

``` r

bc$group_coord
#>                    Dim 1       Dim 2
#> Coastal zone  0.12969767 -0.04041466
#> Highland     -0.01496123  0.08010450
#> Interior     -0.10402905 -0.06213844
```

Group barycentres identify how predefined groups occupy the active MCA
space. Interpret them in conjunction with active category contributions
and the underlying respondent data.

## 25. Plot the between-class result

``` r

autoplot_form(bc)
```

![](v08-advanced-mca_files/figure-html/between-plot-1.png)

Again, the figure is a communication layer. The between ratio and group
coordinates are the numerical core.

## 26. Between-class MCA versus typology

These methods answer different questions:

| Method | Group source | Main question |
|----|----|----|
| [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md) | predefined external label | how much geometry lies between known groups? |
| [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | algorithmic clustering | can respondents be summarized into exploratory groups? |

Do not use between-class MCA to validate clusters created on the same
data without acknowledging the circularity.

## 27. Stability remains relevant in advanced MCA

Advanced variants do not remove sampling variability. Rare categories,
small groups, or sparse response combinations can still produce unstable
geometry.

For an ordinary indicator representation of the same active information,
a bootstrap stability check can provide a useful sensitivity reference:

``` r

set.seed(42)
d2 <- data.frame(
  region = factor(sample(c("North", "South", "Central"), 120, TRUE)),
  extension = factor(sample(c("none", "public", "private"), 120, TRUE)),
  soil = factor(sample(c("tested", "not"), 120, TRUE)),
  adoption = factor(sample(c("yes", "no"), 120, TRUE))
)

st <- mca_stability(
  d2,
  active = names(d2),
  method = "indicator",
  B = 29,
  seed = 42
)
st
#> MCA bootstrap stability
#> Backend: native | B: 29 
#> Successful: 29
```

Where a specific advanced backend lacks a directly comparable resampling
procedure, report that limitation rather than treating ordinary-MCA
stability as a formal confidence statement for another geometry.

## 28. Decision guide

| Scientific structure | Preferred starting method | Why |
|----|----|----|
| all categories substantive | indicator/adjusted MCA | ordinary joint categorical geometry |
| pairwise off-diagonal association structure is target | JCA | focus on joint pairwise associations |
| selected categories should not define distances | specific MCA | passive/excluded category geometry |
| focused rows/columns within original table metric | subset CA | preserve original chi-squared metric context |
| all active variables truly ordered | ordered MCA | exploit declared ordinal structure |
| predefined external groups are central | between-class MCA | decompose geometry between group barycentres |
| groups should be discovered exploratorily | typology after factor space | separate clustering problem |

## 29. An integrated advanced workflow

``` r

library(agriFormFlow)

# A. Semantic nonresponse -> specific MCA.
data(missing_questionnaire)
rules <- list(
  soil_advice = list(dont_know = "DK", not_applicable = "NAP", refused = "REF"),
  irrigation_need = list(dont_know = "DK", not_applicable = "NAP"),
  credit_access = list(dont_know = "DK", refused = "REF"),
  climate_concern = list(dont_know = "DK")
)

p <- form_missing(missing_questionnaire, rules, strategy = "passive")
sp <- mca_fit(
  p,
  active = c("soil_advice", "irrigation_need", "credit_access", "climate_concern"),
  method = "specific",
  nd = 2
)
print(mca_diagnostics(sp))

# B. Ordered block -> ordered MCA.
# Ensure every active field is explicitly ordered before fitting.
# om <- mca_ordered(ordered_items, nd = 2)

# C. Predefined groups -> between-class MCA.
data(farmer_adoption)
bc <- mca_between(
  farmer_adoption,
  active = c("farm_size", "extension", "adoption", "soil_test", "irrigation"),
  group = "region"
)
print(bc$between_ratio)
```

## 30. Common mistakes

### 30.1 Selecting the MCA variant after comparing plots

Method choice should follow the scientific structure, not visual
attractiveness.

### 30.2 Treating `DK` as just another substantive attitude

Nonresponse semantics can alter active geometry. Preserve them
explicitly.

### 30.3 Deleting every respondent with a passive category

This changes the respondent cloud and may waste valid information from
other questions.

### 30.4 Calling subset CA ordinary CA on a smaller table

Its metric is tied to the original table structure.

### 30.5 Running ordered MCA on nominal categories that merely have numeric codes

Order must be scientifically meaningful and declared.

### 30.6 Silently falling back to nominal MCA when ordered MCA is unsupported

`agriFormFlow` deliberately rejects unsupported configurations.

### 30.7 Treating between-class inertia as a causal or classification statistic

It is a descriptive geometric decomposition.

### 30.8 Using cluster labels as predefined groups without acknowledging reuse of the same data

That can create circular validation.

## 31. Reporting checklist

For advanced MCA, report:

scientific reason for selecting the variant;

active variables and levels;

passive/supplementary categories and rationale;

semantic treatment of `DK`, `REF`, and `NAP`;

JCA/specific/ordered/between-class backend;

ordered level sequence for every ordered variable;

any unsupported configurations explicitly excluded;

subset rows/columns and original-table context;

between-class grouping variable and why it was predefined;

between-class inertia ratio as descriptive, not causal;

relevant diagnostic or stability limitations;

sensitivity comparison with a simpler geometry when informative.

## 32. Method-selection exercise

For each questionnaire problem, choose the geometry before seeing a
plot:

- A standard technology-adoption questionnaire with all substantive
  nominal categories: ordinary or adjusted MCA.
- A block containing `DK` and `NAP` that should remain visible but not
  define distances: specific MCA with passive categories.
- Three management-frequency items with explicit
  `never < sometimes < often` ordering: ordered MCA.
- A question about whether predefined agroecological regions structure a
  management profile: between-class MCA.
- A large contingency table where the scientific target is a declared
  subset but original margins should define the metric: subset CA.
- A question centered on joint pairwise associations represented in the
  Burt matrix: JCA.

This exercise reinforces that advanced variants are **different models
of the geometry**, not interchangeable display styles.

## 33. Sensitivity matrix for advanced MCA

A useful methods supplement can summarize sensitivity explicitly:

| Primary method | Sensitivity comparison | Main question |
|----|----|----|
| specific MCA | ordinary MCA including passive levels | do excluded levels dominate the story? |
| ordered MCA | nominal indicator MCA | does using rank materially change structure? |
| between-class MCA | ordinary active MCA | how much structure is specifically between groups? |
| subset CA | full CA | is the focused pattern consistent with full-table context? |
| JCA | adjusted MCA | is interpretation dependent on association representation? |

The objective is not to demand identical solutions. It is to identify
which conclusions depend on the chosen geometry.

## 34. Predefined-group discipline

Before using
[`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md),
write one sentence explaining why the grouping variable existed
independently of the active analysis. “Region was recorded by sampling
location” is defensible. “Groups were created from the same MCA
coordinates because they looked separated” is circular.

If the groups were obtained by clustering the same factor space, a
between-class follow-up may be descriptive visualization, but it should
not be presented as independent validation.

## 35. Ordered-factor discipline

For ordered MCA, preserve the original category sequence in the data
dictionary. If one survey wave used
`never / rarely / sometimes / often / always` and another collapsed to
`never / sometimes / always`, an ordered longitudinal analysis requires
an explicit harmonization decision. The fact that both are ordered does
not make the scales automatically equivalent.

## 36. Advanced-method reporting language

Use wording that reflects the changed geometry. For specific MCA, say
that declared passive categories were excluded from defining active
distances while respondents were retained. For ordered MCA, state the
exact category order and that an order-sensitive decomposition was used.
For between-class MCA, state that predefined group barycentres were
analyzed and report the between-inertia ratio as a geometric summary.

Avoid generic wording such as “an advanced MCA was performed.” The
variant is part of the method and determines what the result means.

## 37. Failure as a scientific safeguard

An error such as “active variables must be ordered factors” can be
scientifically valuable. It forces the analyst to declare order
explicitly instead of allowing an implementation to infer it from
alphabetical labels or integer codes. In statistical software, a
transparent failure can protect the estimand better than a permissive
automatic coercion.

## 32. Final perspective

Advanced MCA is not a ladder of increasingly sophisticated techniques.
Each variant changes the question.

- JCA changes the association representation.
- Specific MCA changes which categories define the active geometry.
- Subset CA changes the focused portion of the table while preserving
  original metric context.
- Ordered MCA changes how category order is used.
- Between-class MCA changes the target from overall respondent geometry
  to predefined group separation.

The safest rule is:

> **Choose the geometry from the questionnaire structure and scientific
> question before looking at the map.**

The next vignette turns from purely categorical data to mixed
questionnaires containing both qualitative and quantitative farm
variables, using FAMD/PCAmix and MFA rather than forcing all fields into
one inappropriate scale.

Beh, Eric J., and Rosaria Lombardo, eds. 2014. *Correspondence Analysis:
Theory, Practice and New Strategies*. John Wiley & Sons.
<https://doi.org/10.1002/9781118762875>.

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Le Roux, Brigitte, and Henry Rouanet. 2005. *Geometric Data Analysis:
From Correspondence Analysis to Structured Data Analysis*. Springer.
<https://doi.org/10.1007/1-4020-2236-0>.

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Lombardo, Rosaria, and Eric J. Beh. 2023. *MCAvariants: Multiple
Correspondence Analysis Variants*.
<https://doi.org/10.32614/CRAN.package.MCAvariants>.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.

Robette, Nicolas. 2025. *GDAtools: Geometric Data Analysis*.
<https://doi.org/10.32614/CRAN.package.GDAtools>.
