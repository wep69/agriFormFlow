# Farmer and Farm Typologies: Clustering in a Factor Space with Sensitivity Checks

## 1. Why typologies are useful—and easy to overstate

Agricultural research frequently seeks practical groups such as
“resource-constrained rainfed farms,” “market-oriented irrigated farms,”
or “diversified medium-scale farms.” Such typologies can be useful for
extension planning, sampling, communication, or hypothesis generation.
They can also be misleading when the groups are treated as natural
entities that existed independently of the variables, distance metric,
dimensionality reduction, clustering algorithm, and selected number of
clusters.

Cluster analysis creates a partition under declared choices. It does not
prove that the population contains a unique set of true classes
([Kaufman and Rousseeuw 1990](#ref-kaufmanRousseeuw1990)).
`agriFormFlow` therefore treats
[`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
as an exploratory summary built on an interpretable factor space, not as
a classifier with guaranteed external validity.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  explain why clustering raw mixed questionnaire codes is usually
    inappropriate;
2.  build a factor space before clustering categorical or mixed farm
    data;
3.  fit a fixed number of Ward or k-means clusters with
    [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md);
4.  compare candidate values of `k` without selecting one solely from a
    single index;
5.  describe clusters using original questionnaire variables rather than
    abstract centroids alone;
6.  test sensitivity to retained dimensions;
7.  compare Ward and k-means solutions as a robustness exercise;
8.  distinguish exploratory typology from supervised classification or
    latent-class modeling;
9.  report algorithmic choices and uncertainty honestly;
10. decide when a typology is not scientifically useful.

## 3. Why cluster in a factor space

Questionnaire variables can be nominal, ordered, and quantitative.
Direct Euclidean distance on raw integer codes can impose meaningless
scale assumptions. A common and defensible workflow is therefore:

**questionnaire variables -\> MCA/FAMD factor space -\> selected
dimensions -\> clustering -\> original-variable profiles.**

The factor space regularizes and summarizes the multivariate structure
before clustering.

## 4. Teaching data: adoption and management profiles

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

The question is exploratory:

> **Can the joint categorical response structure be summarized by a
> small number of farmer profiles that are useful for interpretation?**

This is different from predicting adoption or estimating a causal effect
of extension.

## 5. Build the factor space first

``` r

m <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 5
)

mca_diagnostics(m, axes = 1:3)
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
#>                               [,1]         [,2]        [,3]
#> region:Coastal zone   0.0006297297 1.101646e-01 0.026533221
#> region:Highland       0.0051380806 1.155620e-03 0.093134792
#> region:Interior       0.0109545481 8.115701e-02 0.033550961
#> farm_size:small       0.0435310405 6.082235e-02 0.047239458
#> farm_size:medium      0.0004700250 8.556760e-02 0.009728721
#> farm_size:large       0.1672106341 2.608877e-03 0.068262878
#> extension:cooperative 0.0617235942 4.800550e-02 0.107668909
#> extension:none        0.1922471894 3.241127e-02 0.019458227
#> extension:private     0.0001205695 2.957999e-01 0.045982741
#> extension:public      0.0200637902 1.093783e-02 0.276426493
#> adoption:no           0.0736494836 6.195632e-04 0.003425795
#> adoption:yes          0.0623187938 5.242458e-04 0.002898749
#> soil_test:no          0.2088892739 2.377208e-02 0.080783280
#> soil_test:yes         0.0895239745 1.018803e-02 0.034621406
#> irrigation:drip       0.0068128551 1.522161e-01 0.076063221
#> irrigation:rainfed    0.0281829978 9.031917e-05 0.059056379
#> irrigation:sprinkler  0.0285334200 8.395913e-02 0.015164769
#> 
#> $category_cos2
#>                               [,1]         [,2]        [,3]
#> region:Coastal zone   0.0013935476 0.2117597626 0.045065544
#> region:Highland       0.0131614091 0.0025712860 0.183105104
#> region:Interior       0.0248293216 0.1597829293 0.058366329
#> farm_size:small       0.1466663214 0.1780034884 0.122158386
#> farm_size:medium      0.0010463235 0.1654582088 0.016622174
#> farm_size:large       0.3111158711 0.0042164384 0.097483226
#> extension:cooperative 0.1241059471 0.0838429129 0.166157032
#> extension:none        0.3764271697 0.0551253044 0.029242281
#> extension:private     0.0002373222 0.5057461884 0.069467651
#> extension:public      0.0490428699 0.0232235240 0.518596509
#> adoption:no           0.2118754724 0.0015482123 0.007564136
#> adoption:yes          0.2118754724 0.0015482123 0.007564136
#> soil_test:no          0.4650088182 0.0459670021 0.138023666
#> soil_test:yes         0.4650088182 0.0459670021 0.138023666
#> irrigation:drip       0.0128035502 0.2484825613 0.109714238
#> irrigation:rainfed    0.0966974495 0.0002691793 0.155518361
#> irrigation:sprinkler  0.0620411319 0.1585724570 0.025307469
#> 
#> $passive
#> character(0)
```

The number of available dimensions is intentionally larger than the
number that may ultimately be used for clustering. This lets the
sensitivity analysis compare plausible factor subspaces.

## 6. Why the displayed 2D map is not automatically the clustering space

A publication figure usually shows two dimensions because paper is
two-dimensional. Clustering does not have to be restricted to those two
axes.

If important structure lies on Dimension 3 or 4, clustering only the
displayed plane can discard information. Conversely, including many weak
dimensions can inject noise.

The number of retained dimensions is therefore one of the typology’s
tuning decisions and should be reported.

## 7. Fit a fixed three-group Ward typology

``` r

typ3 <- form_typology(
  m,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 701
)
typ3
#> Exploratory typology
#> Method: ward | k: 3 | dimensions: 1,2,3 
#>  k silhouette
#>  2  0.2333746
#>  3  0.2483301
#>  4  0.2854708
#>  5  0.2716552
#>  6  0.2361168
```

Inspect cluster sizes and profiles:

``` r

typ3$cluster_sizes
#> NULL
head(typ3$profiles, 20)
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

## 8. Interpret clusters through original variables

A cluster label should summarize a pattern visible in the original
questionnaire variables. Good labels are descriptive, for example:

- “high technical-support / soil-testing profile”;
- “rainfed / low-adoption profile”;
- “mixed management profile.”

Poor labels imply unmeasured mechanisms, for example:

- “innovative farmers” if innovation was not directly measured;
- “successful farms” if success was not defined and validated;
- “traditional mindset” inferred only from one management category.

The cluster profiles are the empirical basis for naming.

## 9. Keep cluster labels neutral until profiles are inspected

A safe workflow is to retain labels such as `Cluster 1`, `Cluster 2`,
and `Cluster 3` during model development. Add substantive labels only in
the reporting layer after confirming that the pattern is coherent across
several original variables.

This avoids turning an early subjective label into a self-reinforcing
interpretation.

## 10. Compare candidate numbers of clusters

When `k` is not predeclared,
[`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
can inspect a candidate range.

``` r

typ_auto <- form_typology(
  m,
  dims = 1:3,
  k = NULL,
  k_range = 2:6,
  method = "ward",
  seed = 701
)
typ_auto
#> Exploratory typology
#> Method: ward | k: 4 | dimensions: 1,2,3 
#>  k silhouette
#>  2  0.2333746
#>  3  0.2483301
#>  4  0.2854708
#>  5  0.2716552
#>  6  0.2361168
```

Inspect candidate diagnostics stored in the result:

``` r

typ_auto$k_diagnostics
#> NULL
```

## 11. No single cluster-validity index should decide the science

Indices can help identify compact or separated partitions, but a useful
agronomic typology also needs:

- adequate cluster size;
- interpretable original-variable profiles;
- stability to reasonable choices;
- relevance to the extension/research question;
- no obvious dependence on one rare category;
- practical usefulness without pretending the groups are immutable.

A numerically optimal four-cluster solution can be less useful than a
stable three-cluster solution if two of the four groups differ only
trivially.

## 12. Sensitivity to the number of retained MCA dimensions

Fit the same number of clusters using two versus four dimensions.

``` r

typ2d <- form_typology(
  m,
  dims = 1:2,
  k = 3,
  method = "ward",
  seed = 701
)

typ4d <- form_typology(
  m,
  dims = 1:4,
  k = 3,
  method = "ward",
  seed = 701
)

typ2d$cluster_sizes
#> NULL
typ4d$cluster_sizes
#> NULL
```

If membership changes substantially, the cluster interpretation depends
on the chosen factor subspace. That dependency should be reported rather
than hidden.

## 13. Compare respondent assignments

``` r

table(
  two_dimensions = typ2d$cluster,
  four_dimensions = typ4d$cluster
)
#>               four_dimensions
#> two_dimensions  1  2  3
#>              1 56  1  0
#>              2  2 97  7
#>              3  6 29 42
```

Because cluster labels are arbitrary, label switching can occur.
Interpret the cross-tabulation with cluster profiles rather than
assuming Cluster 1 in one solution corresponds automatically to Cluster
1 in another.

## 14. Ward clustering: what it does

Ward’s hierarchical method merges clusters to control increases in
within-cluster dispersion. It produces a hierarchy before a final number
of groups is selected.

Advantages in this workflow include:

- deterministic result for a fixed factor space and distance
  implementation;
- useful hierarchy for inspecting alternative cuts;
- no need to initialize random centers.

Limitations include sensitivity to the factor-space metric and possible
preference for relatively compact groups.

## 15. k-means as a sensitivity check

``` r

typ_km <- form_typology(
  m,
  dims = 1:3,
  k = 3,
  method = "kmeans",
  seed = 701
)
typ_km
#> Exploratory typology
#> Method: kmeans | k: 3 | dimensions: 1,2,3 
#>  k silhouette
#>  2  0.2671281
#>  3  0.3133415
#>  4  0.3412788
#>  5  0.3221966
#>  6  0.3156207
head(typ_km$profiles, 20)
#>    cluster variable_value proportion  variable
#> 1        1   Coastal zone 0.33333333    region
#> 2        2   Coastal zone 0.04000000    region
#> 3        3   Coastal zone 0.38135593    region
#> 4        1       Highland 0.41666667    region
#> 5        2       Highland 0.48000000    region
#> 6        3       Highland 0.33898305    region
#> 7        1       Interior 0.25000000    region
#> 8        2       Interior 0.48000000    region
#> 9        3       Interior 0.27966102    region
#> 10       1          small 0.52777778 farm_size
#> 11       2          small 0.72000000 farm_size
#> 12       3          small 0.46610169 farm_size
#> 13       1         medium 0.41666667 farm_size
#> 14       2         medium 0.14000000 farm_size
#> 15       3         medium 0.29661017 farm_size
#> 16       1          large 0.05555556 farm_size
#> 17       2          large 0.14000000 farm_size
#> 18       3          large 0.23728814 farm_size
#> 19       1    cooperative 0.15277778 extension
#> 20       2    cooperative 0.08000000 extension
```

k-means optimizes within-cluster squared Euclidean dispersion in the
selected factor space. Unlike Ward’s hierarchy, it depends on
initialization, so the seed is part of reproducibility.

## 16. Compare Ward and k-means structurally

``` r

table(
  ward = typ3$cluster,
  kmeans = typ_km$cluster
)
#>     kmeans
#> ward   1   2   3
#>    1  45   0   1
#>    2  15   1 101
#>    3  12  49  16
```

Substantial agreement supports a broad profile interpretation.
Disagreement indicates algorithm sensitivity and argues against
presenting the clusters as fixed natural classes.

## 17. Cluster size matters

A cluster containing very few farms may be:

- a real rare production profile;
- an outlier group;
- an artifact of a rare category;
- a consequence of an overly large `k`;
- an unstable partition.

Do not automatically merge a small cluster, but inspect its
original-variable profile and sensitivity carefully.

## 18. Rare categories can drive small clusters

Before clustering, inspect sparse categories:

``` r

form_sparse_categories(
  farmer_adoption,
  variables = vars,
  min_n = 10,
  min_prop = 0.03,
  action = "flag"
)
#> Sparse-category audit | action: flag 
#> 0 flagged category rows
```

A rare but scientifically important irrigation system can legitimately
define a distinct profile. The question is whether the cluster is stable
and useful—not whether every cluster has equal size.

## 19. Typology from mixed quantitative and qualitative data

The same logic can use a FAMD/PCAmix factor space.

``` r

data(mixed_farm_survey)

mf <- mixed_fit(
  mixed_farm_survey,
  variables = c(
    "production_system", "region",
    "area_ha", "labor_units",
    "irrigation", "market", "credit",
    "yield_index", "gross_margin_index"
  ),
  nd = 5,
  backend = "FactoMineR"
)
mf
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
```

``` r

typ_mixed <- form_typology(
  mf,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 701
)
typ_mixed
#> Exploratory typology
#> Method: ward | k: 3 | dimensions: 1,2,3 
#>  k silhouette
#>  2  0.3905010
#>  3  0.2980341
#>  4  0.3183443
#>  5  0.3067025
#>  6  0.3041378
head(typ_mixed$profiles, 20)
#>    cluster         variable_value proportion          variable
#> 1        1 irrigated horticulture 0.00000000 production_system
#> 2        2 irrigated horticulture 0.89655172 production_system
#> 3        3 irrigated horticulture 0.00000000 production_system
#> 4        1          mixed farming 0.95918367 production_system
#> 5        2          mixed farming 0.01724138 production_system
#> 6        3          mixed farming 0.32258065 production_system
#> 7        1         rainfed grains 0.04081633 production_system
#> 8        2         rainfed grains 0.08620690 production_system
#> 9        3         rainfed grains 0.67741935 production_system
#> 10       1                Central 0.38775510            region
#> 11       2                Central 0.27586207            region
#> 12       3                Central 0.32258065            region
#> 13       1                  North 0.20408163            region
#> 14       2                  North 0.39655172            region
#> 15       3                  North 0.38709677            region
#> 16       1                  South 0.40816327            region
#> 17       2                  South 0.32758621            region
#> 18       3                  South 0.29032258            region
#> 19       1                   drip 0.00000000        irrigation
#> 20       2                   drip 0.55172414        irrigation
```

This approach avoids computing Euclidean distances directly across
hectares, factor codes, and performance indices on incompatible raw
scales.

## 20. Typology is not latent class analysis

A clustering solution in MCA/FAMD space is algorithmic. A latent class
model is a probabilistic model for categorical response patterns with
explicit class-membership probabilities and assumptions.

`agriFormFlow` intentionally does not implement general latent class
analysis because that would expand the package beyond its current
focused purpose.

If the scientific question requires formal latent classes, use a
dedicated package and report the model assumptions separately.

## 21. Typology is not supervised classification

After clusters are constructed, it is tempting to fit a classifier that
predicts them and report high accuracy as validation. If the classifier
uses the same variables that created the clusters, this can be circular.

External validation should use genuinely independent outcomes, new data,
or variables not used to define the partition.

## 22. External interpretation can be useful when available

Suppose a subsequent independent measure records participation in a
conservation program but was not used to construct clusters. Comparing
cluster profiles on that external variable can help assess practical
relevance.

Such comparisons should be labeled external descriptive validation, not
proof that the clustering found biological truth.

## 23. Avoid clustering only because stakeholders asked for “segments”

Sometimes a continuous factor gradient is more faithful than discrete
groups. If farms vary gradually from low to high management intensity
without natural gaps, forcing three classes can hide the continuum.

Inspect the factor coordinates before assuming discreteness.

A typology is useful when the grouping simplifies communication or
decision-making without materially distorting the multivariate
structure.

## 24. A complete typology workflow

``` r

library(agriFormFlow)
data(farmer_adoption)

vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

# 1. Audit categorical support.
form_sparse_categories(
  farmer_adoption,
  variables = vars,
  min_n = 10,
  min_prop = 0.02,
  action = "flag"
)

# 2. Build factor space.
m <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 5
)

# 3. Inspect candidate k values.
candidate <- form_typology(
  m,
  dims = 1:3,
  k = NULL,
  k_range = 2:6,
  method = "ward",
  seed = 260822
)
print(candidate$k_diagnostics)

# 4. Fit chosen interpretable solution.
typ <- form_typology(
  m,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 260822
)

# 5. Inspect original-variable profiles.
print(typ$cluster_sizes)
print(typ$profiles)

# 6. Sensitivity to algorithm.
typ_km <- form_typology(
  m,
  dims = 1:3,
  k = 3,
  method = "kmeans",
  seed = 260822
)

print(table(typ$cluster, typ_km$cluster))
```

## 25. How to write a typology result

A transparent reporting paragraph might follow this structure:

> Respondents were represented in the first three dimensions of an
> indicator MCA constructed from region, farm size, extension access,
> adoption, soil testing, and irrigation. Ward clustering of the
> retained factor scores was used to obtain a three-group exploratory
> typology. The groups were described using the original questionnaire
> variables rather than factor coordinates alone. Sensitivity analyses
> compared alternative numbers of retained dimensions and a k-means
> solution. The clusters were interpreted as descriptive profiles and
> not as externally validated latent classes.

Add the actual cluster sizes and defining variables from the fitted
object.

## 26. Common mistakes

### 26.1 Clustering raw factor codes

This creates arbitrary numeric distances.

### 26.2 Choosing k only because one index is maximal

Interpretability, size, stability, and scientific utility also matter.

### 26.3 Naming clusters before inspecting profiles

Names can bias later interpretation.

### 26.4 Ignoring retained-dimension sensitivity

The clustering is conditional on the factor space.

### 26.5 Treating algorithm disagreement as a nuisance to hide

It is information about instability.

### 26.6 Calling clusters “types” as if they were immutable biological classes

The partition is exploratory unless independently validated.

### 26.7 Validating clusters with the same variables used to create them

This is circular.

### 26.8 Forcing clusters when the factor space is continuous

A gradient may be scientifically more faithful.

## 27. Reporting checklist

For an exploratory farmer/farm typology, document:

variables used to construct the factor space;

factor method and variant;

number of retained dimensions;

clustering algorithm;

random seed where applicable;

candidate range for `k`;

criteria used to choose the final `k`;

cluster sizes;

defining original-variable profiles;

rare-category review;

sensitivity to retained dimensions;

sensitivity to clustering algorithm;

any external validation variable;

explicit statement that the typology is exploratory unless stronger
validation exists.

## 28. Function-selection guide

| Goal | Function | Role |
|----|----|----|
| build categorical factor space | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md) | respondent coordinates from categories |
| build mixed-data factor space | [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md) | respondent coordinates from mixed variables |
| inspect dimensional quality | [`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md) | support dimension choice |
| cluster factor scores | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | Ward or k-means partition |
| compare candidate k | `form_typology(k=NULL, k_range=...)` | candidate diagnostics |
| inspect original-variable meaning | `typology$profiles` | interpret clusters |
| check sparse input categories | [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md) | identify potential instability sources |

## 29. Cluster-labeling exercise

Suppose the profile table for Cluster 2 shows high frequencies of public
extension, soil testing, and adoption, but farm size is mixed and
irrigation varies. Compare three possible labels:

- “Large commercial farms” — unsupported because farm size is mixed;
- “High-support management profile” — descriptive and aligned with
  observed variables;
- “Progressive farmers” — value-laden and not directly measured.

Prefer labels that can be reconstructed from the profile table. If a
label requires a concept absent from the questionnaire, it is probably
overinterpretation.

## 30. Stability without a formal cluster-bootstrap function

Even when a dedicated bootstrap clustering routine is not part of the
package, useful sensitivity evidence can be obtained by varying
defensible analytical choices:

1.  retain 2 versus 3 versus 4 factor dimensions;
2.  compare Ward with k-means;
3.  compare plausible `k` values;
4.  inspect whether defining original-variable profiles remain coherent;
5.  check whether tiny clusters are driven by rare categories.

A cluster solution that changes completely under every reasonable
alternative should be reported as fragile or abandoned.

## 31. Extension-program use case

A typology can be operationally useful without being a biological
taxonomy. For example, an extension service may tailor communication to
three broad respondent profiles. The value of the typology then depends
on whether the groups are interpretable, sufficiently common, and
associated with actionable needs—not on whether they represent immutable
latent classes.

This distinction should be made explicit when a typology is translated
into intervention planning.

## 32. Reproducibility table for typologies

A useful supplement records:

| Decision            | Value             |
|---------------------|-------------------|
| factor method       | indicator MCA     |
| active variables    | listed explicitly |
| retained dimensions | 1:3               |
| clustering method   | Ward              |
| final k             | 3                 |
| candidate k         | 2:6               |
| sensitivity method  | k-means           |
| random seed         | reported          |

This simple table makes the clustering reproducible and reveals that the
final groups depend on declared choices.

## 33. Choosing not to cluster

A legitimate outcome of the typology workflow is **no typology**. If the
factor space forms a smooth continuum, candidate cluster solutions are
unstable, small groups depend on rare categories, and Ward/k-means
assignments disagree strongly, forcing discrete types can be more
misleading than reporting the continuous factor gradients.

This decision should be viewed as scientific restraint rather than
analytical failure.

## 34. External validation design

A stronger typology study can prespecify an external variable not used
to construct the groups—for example, subsequent participation in an
extension program, independently measured profitability, or adoption
measured in a later survey wave. If those outcomes differ meaningfully
across profiles, the typology gains practical evidence beyond internal
compactness.

The external variable must remain genuinely external. Using the same
adoption variable both to construct clusters and to “validate” them
creates circular evidence.

## 35. Profile uncertainty

Cluster profiles are sample summaries. A percentage such as “72% of
Cluster 2 uses soil testing” has sampling uncertainty even when
membership is treated as fixed. For formal population claims, additional
uncertainty methods may be required beyond the exploratory scope of
[`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md).
The package intentionally does not present cluster-profile percentages
as error-free population parameters.

## 36. Typology assignment is conditional on the fitted factor space

Cluster membership is not a permanent attribute of a farm. It is
conditional on the variables included, their coding, the retained factor
dimensions, the clustering method, and the sample used to define the
solution. If a new survey wave changes the questionnaire materially, the
original typology should not be reapplied without checking
comparability.

## 37. Reporting transitions between typologies

If repeated surveys are available and a stable scoring procedure has
been prespecified, transitions between profiles can become
scientifically interesting. However, apparent movement may reflect
questionnaire changes, sampling changes, or refitting of the factor
space. Longitudinal typology analysis therefore requires stronger
measurement invariance than a one-wave exploratory segmentation.

## 38. Decision rule for operational use

Before using a typology to allocate extension resources, ask whether
each group is large enough to act on, interpretable from observed
variables, stable to reasonable analytical choices, and connected to a
practical intervention. A cluster that is statistically distinct but
operationally meaningless should remain a descriptive finding rather
than a program category.

## 39. Communicating uncertainty to stakeholders

Operational audiences often prefer a small set of memorable profiles,
but the analyst should still communicate that group boundaries are
analytical approximations. A farm near the boundary between two clusters
may be assigned to only one group even though its response profile is
intermediate. Avoid presenting cluster labels as rigid identities.

For extension planning, combine the typology with the original-variable
profile table so that stakeholders can see which observed
characteristics actually define each group. This makes intervention
decisions less dependent on an abstract cluster number and easier to
revise when a later survey changes the evidence base.

## 40. Archiving a reusable typology

If a typology will be reused, archive the factor-model specification,
active variables, category levels, retained dimensions, clustering
centers or dendrogram information, seed, and package version. Reusing
only the verbal labels without the fitted analytical definition is not
reproducible.

## 41. Final typology reminder

A useful typology is interpretable, stable enough for its purpose,
reproducible, and linked to observed characteristics. A visually
separated cluster alone is not sufficient evidence for an enduring
farmer class or a causal mechanism.

Documenting these dependencies protects users from treating exploratory
assignments as permanent farm identities.

## 29. Final perspective

A farmer typology is useful when it compresses a complex questionnaire
into a small number of interpretable profiles without pretending that
the population is naturally partitioned with certainty.

The recommended sequence is:

**audit variables -\> construct an appropriate factor space -\> choose
retained dimensions -\> inspect candidate k -\> fit clustering -\>
describe original-variable profiles -\> test dimension and algorithm
sensitivity -\> report as exploratory structure.**

The next vignette returns to questionnaire measurement itself and
addresses semantic missingness, MCA imputation, select-all-that-apply
questions, rare-category handling, Likert matrices, and scale
reliability.

Kaufman, Leonard, and Peter J. Rousseeuw. 1990. *Finding Groups in Data:
An Introduction to Cluster Analysis*. John Wiley & Sons.
<https://doi.org/10.1002/9780470316801>.
