# Mixed Questionnaire Data, FAMD, PCAmix, and Multiple Factor Analysis

## 1. Why mixed questionnaire data need their own geometry

Agricultural forms often combine genuinely different measurement scales.
A farm survey may record production system, region, irrigation type,
market channel, and access to credit together with cultivated area,
labor units, yield index, and gross-margin index. Converting every
category to an integer and applying ordinary PCA imposes arbitrary
numeric distances. Converting every quantitative variable to categories
discards measured information.

Factor Analysis of Mixed Data (FAMD) and PCAmix were designed for this
mixed setting. They create a common factor representation while
respecting the different roles of quantitative and qualitative
variables. `FactoMineR` provides FAMD, and `PCAmixdata` provides a
closely related mixed-data framework ([Lê et al. 2008](#ref-le2008);
[Chavent et al. 2022](#ref-chavent2022)). Multiple Factor Analysis (MFA)
extends the idea when variables are organized into conceptually
meaningful blocks.

`agriFormFlow` wraps these methods because mixed farm questionnaires are
a natural continuation of categorical survey analysis. It does not turn
the package into a general PCA suite.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  identify when a questionnaire is genuinely mixed rather than purely
    categorical;
2.  explain why numeric coding of nominal categories is not equivalent
    to quantitative measurement;
3.  fit FAMD through
    [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md);
4.  use `PCAmixdata` as an independent implementation for sensitivity or
    preference;
5.  restrict the variable set to a coherent scientific question;
6.  distinguish a single mixed-data factor analysis from MFA with
    thematic blocks;
7.  construct homogeneous MFA groups and understand when mixed blocks
    require explicit opt-in;
8.  interpret dimensions using both quantitative and qualitative
    contributors;
9.  avoid comparing axis percentages mechanically across different
    methods;
10. report mixed-data dimensional results as exploratory structure
    rather than causal evidence.

## 3. Teaching dataset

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
```

The dataset contains 200 synthetic farms.

| Variable             | Type         | Example scientific role |
|----------------------|--------------|-------------------------|
| `production_system`  | categorical  | structural farm type    |
| `region`             | categorical  | geographic context      |
| `area_ha`            | quantitative | farm scale              |
| `labor_units`        | quantitative | labor input             |
| `irrigation`         | categorical  | water-management system |
| `market`             | categorical  | marketing channel       |
| `credit`             | categorical  | finance access          |
| `yield_index`        | quantitative | production performance  |
| `gross_margin_index` | quantitative | economic performance    |

Inspect observed summaries:

``` r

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

## 4. Why ordinary PCA on category codes would be wrong

Imagine coding production system as:

``` text
1 = irrigated horticulture
2 = mixed farming
3 = rainfed grains
```

PCA would treat the difference between codes 1 and 2 as the same numeric
distance as between 2 and 3, and it would imply that code 3 is
quantitatively “larger” than code 1. Neither statement follows from the
questionnaire.

FAMD/PCAmix instead construct a geometry that respects categorical
membership while standardizing quantitative variables appropriately
([Chavent et al. 2022](#ref-chavent2022)).

## 5. Plan the analysis from the scientific question

Suppose the question is:

> **Which combinations of farm structure, production system, market
> access, and performance define the main multivariate contrasts among
> farms?**

This is a mixed-data dimensional question rather than an association
between one pair of variables.

``` r

form_plan(
  mixed_farm_survey,
  variables = names(mixed_farm_survey),
  goal = "dimension"
)
#> agriFormFlow analysis plan
#> Goal: dimension 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                           FAMD / PCAmix
#>                                                                                                                      reason
#>    Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>  Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>                                                     The selected form contains both categorical and quantitative variables.
```

## 6. FAMD with `FactoMineR`

``` r

famd <- mixed_fit(
  mixed_farm_survey,
  nd = 3,
  backend = "FactoMineR"
)
famd
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
cat(paste(interpret(famd), collapse = "\n"))
#> Mixed-data factor analysis used FactoMineR::FAMD with 4 quantitative and 5 categorical variables.
#> Interpret dimensions from variable/category contributions and representation quality, not from axis position alone.
```

FAMD balances contributions from quantitative and qualitative variables
so that neither scale type dominates merely because of arbitrary coding.

## 7. Interpret the factor space, not just the first-axis percentage

A defensible dimension interpretation asks:

- Which quantitative variables correlate strongly with the dimension?
- Which categorical variables/categories contribute strongly?
- Which categories are well represented?
- Does the contrast correspond to a coherent agronomic concept?
- Is that concept robust to a reasonable change in the selected
  variables?

For example, a dimension jointly aligned with larger `area_ha`, higher
`labor_units`, wholesale marketing, and public credit could represent a
farm-scale/commercialization contrast. That label is justified only if
the fitted diagnostics support it.

## 8. Use a focused variable set when the scientific question is narrower

Including every available field can dilute interpretation. Suppose the
question concerns farm structure and performance rather than region and
market.

``` r

farm_structure <- mixed_fit(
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
farm_structure
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, irrigation
```

Variable selection should be driven by the construct or descriptive
target, not by whether a variable improves visual separation.

## 9. Sensitivity to variable composition

Compare the broad and focused analyses conceptually. If the first
dimension changes from a region/market contrast to a scale/performance
contrast after removing contextual variables, that is evidence that the
original geometry depended strongly on variable composition.

This is not necessarily a problem. Factor methods summarize the
variables supplied to them. The analyst must state which variable set
defines the question.

## 10. PCAmix as an independent backend

`PCAmixdata` implements mixed-data analysis using a unified framework
for quantitative and qualitative variables ([Chavent et al.
2022](#ref-chavent2022), [2017](#ref-pcamixdata2017)).

``` r

pcmix <- mixed_fit(
  mixed_farm_survey,
  nd = 3,
  backend = "PCAmixdata"
)
pcmix
#> Mixed-data factor analysis
#> Engine: PCAmixdata::PCAmix 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
```

`agriFormFlow` uses `rename.level=TRUE` where appropriate because
agricultural questionnaires frequently reuse labels such as `yes`, `no`,
or `none` in several variables. Prefixing or otherwise disambiguating
category labels protects interpretation.

## 11. Why two valid backends need not produce identical printed objects

FAMD and PCAmix share a mixed-data goal but may use different object
structures, normalizations, and presentation conventions. A sensitivity
comparison should focus on substantive invariants:

- similar respondent contrasts;
- similar major variable contributors;
- similar qualitative interpretation of the first dimensions.

Do not demand identical coordinate numbers across methods that are not
mathematically identical implementations.

## 12. When one mixed-data factor analysis is enough

Use
[`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md)
when the scientific target is one joint representation of selected
quantitative and categorical variables.

Examples:

- characterize overall farm structure and management;
- visualize how production system aligns with area, labor, and
  performance;
- build a factor space before exploratory typology;
- summarize a mixed survey without privileging one variable block.

## 13. Why thematic blocks sometimes need balanced influence

Questionnaires often contain unequal numbers of variables per domain.
Suppose a survey contains:

- 10 economic-performance indicators;
- 3 farm-structure indicators;
- 4 management variables;
- 2 market-access variables.

A single mixed-data analysis may allow the large economic block to
dominate simply because it contains many correlated variables.

Multiple Factor Analysis (MFA) balances predefined groups so that
thematic blocks can contribute on a more comparable footing ([Lê et al.
2008](#ref-le2008)).

## 14. Define homogeneous MFA groups

For the teaching data, construct one quantitative structural/performance
group and one nominal management/market group.

``` r

groups <- list(
  structure = c(
    "area_ha",
    "labor_units",
    "yield_index",
    "gross_margin_index"
  ),
  management = c(
    "production_system",
    "region",
    "irrigation",
    "market",
    "credit"
  )
)
groups
#> $structure
#> [1] "area_ha"            "labor_units"        "yield_index"       
#> [4] "gross_margin_index"
#> 
#> $management
#> [1] "production_system" "region"            "irrigation"       
#> [4] "market"            "credit"
```

The first group is quantitative; the second is nominal.

## 15. Fit MFA

``` r

mfa <- mfa_fit(
  mixed_farm_survey,
  groups = groups,
  types = c("s", "n"),
  nd = 2
)
mfa
#> Multiple factor analysis
#> Groups: structure, management 
#>        eigenvalue percentage of variance cumulative percentage of variance
#> comp 1   1.479912               17.91708                          17.91708
#> comp 2   0.963500               11.66496                          29.58204
```

The group types are explicit because MFA needs to know how each block
should be processed.

## 16. Why `mfa_fit()` rejects internally mixed groups

Suppose a group called “farm structure” included both `area_ha` and
`production_system`. That block would be internally mixed and requires a
mixed-group engine and explicit opt-in.

By default `agriFormFlow` requires homogeneous declared groups. For a
thematic domain with numeric and categorical variables, use
`allow_mixed = TRUE` for FactoMineR type `m`, split into homogeneous
subgroups, or use
[`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md)
when the overall mixed representation is the real target.

A clear error is safer than silently applying the wrong preprocessing.

## 17. MFA and FAMD answer different organizational questions

| Method | Variable organization | Main purpose |
|----|----|----|
| FAMD / PCAmix | one mixed set | joint representation of variables/respondents |
| MFA | predefined homogeneous blocks | balance block influence and compare thematic structures |

The choice should come from questionnaire design. Do not select MFA
because its first axis explains a larger percentage.

## 18. Interpret group contributions in MFA

MFA can reveal whether the same dimension is supported mainly by
structural/performance variables, management variables, or both.

A strong dimension supported by both groups may represent an integrated
production-system contrast. A dimension dominated by one block may
indicate that the thematic groups encode different respondent
structures.

The group-level interpretation is one of MFA’s main advantages over a
single undifferentiated mixed analysis.

## 19. Missing data require a declared strategy

Neither FAMD nor MFA should receive a mixture of accidental missingness,
“not applicable,” and refusal codes without preparation.

For truly missing mixed-data values, use an appropriate imputation
strategy before fitting if complete cases would be scientifically
unacceptable. For categorical MCA-focused blocks,
[`form_impute_mca()`](https://wep69.github.io/agriFormFlow/reference/form_impute_mca.md)
integrates `missMDA` ([Josse and Husson 2016](#ref-josse2016)).
Mixed-data imputation may require method-specific tools beyond that
function.

Do not impute semantic nonresponse merely to obtain a rectangular factor
analysis.

## 20. Scaling quantitative variables

Mixed-data methods internally standardize quantitative variables
according to their methodology. This prevents a variable measured in
hectares from dominating simply because its raw numerical range is
larger than an index measured around 100.

Therefore, do not manually rescale variables to arbitrary ranges unless
there is a substantive reason and the method’s assumptions are
understood.

## 21. Category frequency still matters

Rare categorical levels can create extreme coordinates or unstable
contributions. The same audit principles used in MCA apply:

``` r

form_sparse_categories(
  mixed_farm_survey,
  variables = c(
    "production_system", "region",
    "irrigation", "market", "credit"
  ),
  min_n = 10,
  min_prop = 0.03,
  action = "flag"
)
#> Sparse-category audit | action: flag 
#> 0 flagged category rows
```

Flag first; collapse only with a defensible mapping.

## 22. A mixed-data workflow for agronomic interpretation

A useful sequence is:

1.  identify the scientific domain;
2.  separate nominal, ordered, and quantitative variables correctly;
3.  inspect distributions and sparse levels;
4.  decide between one mixed analysis and thematic MFA;
5.  fit the factor model;
6.  identify quantitative and categorical contributors;
7.  inspect representation quality;
8.  compare with a reasonable alternative variable set/backend;
9.  only then use the factor space for typology or further exploratory
    summaries.

## 23. Integrated case: production structure and performance

``` r

vars_case <- c(
  "production_system",
  "region",
  "area_ha",
  "labor_units",
  "irrigation",
  "market",
  "credit",
  "yield_index",
  "gross_margin_index"
)

case_fit <- mixed_fit(
  mixed_farm_survey,
  variables = vars_case,
  nd = 3,
  backend = "FactoMineR"
)
case_fit
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
cat(paste(interpret(case_fit), collapse = "\n"))
#> Mixed-data factor analysis used FactoMineR::FAMD with 4 quantitative and 5 categorical variables.
#> Interpret dimensions from variable/category contributions and representation quality, not from axis position alone.
```

A report should explain the first dimensions using both variable types.
For example, if large area and labor align with a particular production
system and market channel, describe that joint profile rather than
reporting only numerical axis percentages.

## 24. Do not infer causality from a factor dimension

If credit access and gross-margin index align in the same factor space,
FAMD does not establish that credit caused higher margin. Both may be
related to farm scale, production system, market orientation, or other
unmeasured variables.

Factor methods are structural/descriptive unless embedded in a design
that supports stronger inference.

## 25. Using mixed-data space before clustering

A mixed-data factor space can be an appropriate input to exploratory
typology because it avoids computing arbitrary distances on raw mixed
variables.

However, the factor analysis and clustering are separate decisions. The
next vignette develops:

- number of retained dimensions;
- number of clusters;
- Ward versus k-means;
- sensitivity analysis;
- profile interpretation.

## 26. Complete FAMD script

``` r

library(agriFormFlow)
data(mixed_farm_survey)

vars <- c(
  "production_system", "region",
  "area_ha", "labor_units",
  "irrigation", "market", "credit",
  "yield_index", "gross_margin_index"
)

# 1. Audit.
form_audit(mixed_farm_survey)
#> agriFormFlow data audit
#>  Rows: 200 | Variables: 9 | Duplicate rows: 0
#>            variable         type n_nonmissing missing_n missing_pct unique_n
#>   production_system      nominal          200         0           0        3
#>              region      nominal          200         0           0        3
#>             area_ha quantitative          200         0           0      155
#>         labor_units quantitative          200         0           0        7
#>          irrigation      nominal          200         0           0        3
#>              market      nominal          200         0           0        3
#>              credit      nominal          200         0           0        3
#>         yield_index quantitative          200         0           0      175
#>  gross_margin_index quantitative          200         0           0      164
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
form_sparse_categories(
  mixed_farm_survey,
  variables = c("production_system", "region", "irrigation", "market", "credit")
)
#> Sparse-category audit | action: flag 
#> 0 flagged category rows

# 2. Fit mixed factor model.
fit <- mixed_fit(
  mixed_farm_survey,
  variables = vars,
  nd = 3,
  backend = "FactoMineR"
)

# 3. Interpret stored result.
print(fit)
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
cat(paste(interpret(fit), collapse = "\n"))
#> Mixed-data factor analysis used FactoMineR::FAMD with 4 quantitative and 5 categorical variables.
#> Interpret dimensions from variable/category contributions and representation quality, not from axis position alone.

# 4. Optional backend sensitivity.
if (requireNamespace("PCAmixdata", quietly = TRUE)) {
  fit2 <- mixed_fit(
    mixed_farm_survey,
    variables = vars,
    nd = 3,
    backend = "PCAmixdata"
  )
  print(fit2)
}
#> Mixed-data factor analysis
#> Engine: PCAmixdata::PCAmix 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, region, irrigation, market, credit
```

## 27. Complete MFA script

``` r

library(agriFormFlow)
data(mixed_farm_survey)

groups <- list(
  structure = c("area_ha", "labor_units", "yield_index", "gross_margin_index"),
  management = c("production_system", "region", "irrigation", "market", "credit")
)

fit_mfa <- mfa_fit(
  mixed_farm_survey,
  groups = groups,
  types = c("s", "n"),
  nd = 3
)
print(fit_mfa)
#> Multiple factor analysis
#> Groups: structure, management 
#>        eigenvalue percentage of variance cumulative percentage of variance
#> comp 1  1.4799116               17.91708                          17.91708
#> comp 2  0.9635000               11.66496                          29.58204
#> comp 3  0.8291709               10.03866                          39.62069
```

## 28. Common mistakes

### 28.1 Coding categories as integers before PCA

This invents metric distances that are not part of the questionnaire.

### 28.2 Categorizing continuous variables only to make everything suitable for MCA

This throws away information and can create threshold artifacts.

### 28.3 Including every form field without a scientific target

Multivariate geometry summarizes what you feed it. Irrelevant variables
can dominate or obscure the intended construct.

### 28.4 Declaring an MFA block that mixes incompatible types

Split the block or use FAMD/PCAmix.

### 28.5 Selecting a method because the first axis percentage is larger

Methods use different normalizations and answer different organizational
questions.

### 28.6 Ignoring rare categories

They can destabilize qualitative coordinates and should be audited.

### 28.7 Treating a factor axis as a causal pathway

It is a descriptive multivariate contrast.

## 29. Reporting checklist

For a mixed-data factor analysis, document:

scientific reason for including each variable;

which variables were quantitative versus categorical;

missing-data strategy;

rare-category review;

backend (`FactoMineR` or `PCAmixdata`);

number of retained dimensions;

major quantitative and qualitative contributors;

whether a focused variable-set sensitivity analysis was performed;

if MFA: thematic groups and declared group types;

if MFA: why groups were defined before analysis;

clear statement that the representation is exploratory/descriptive.

## 30. Function-selection guide

| Data structure | Start with | Main reason |
|----|----|----|
| one mixed qualitative/quantitative set | [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md) | balanced mixed-data factor representation |
| need FactoMineR FAMD | `mixed_fit(..., backend="FactoMineR")` | standard FAMD implementation |
| need independent mixed backend | `mixed_fit(..., backend="PCAmixdata")` | PCAmix implementation |
| variables belong to homogeneous thematic blocks | [`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md) | balance group influence |
| purely categorical variables | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md) | categorical geometry |
| exploratory respondent groups after factor reduction | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | clustering in factor space |

## 31. Worked exercise: one question, two valid factor strategies

Suppose a farm survey contains four quantitative performance variables
and eight management questions. Two analyses can both be valid but
answer different questions.

**Strategy A; FAMD/PCAmix:** treat all selected variables as one mixed
set. This asks for the main respondent contrasts across the complete
variable collection.

**Strategy B; MFA:** define a performance block and a management block,
then balance their influence. This asks how respondent structure is
shared or contrasted across thematic domains.

The methods should not be compared by asking which first axis explains
the larger percentage. Instead ask which data organization matches the
questionnaire and scientific interpretation.

## 32. Scale-type review exercise

Classify the following fields before fitting:

| Field                                     | Appropriate role               |
|-------------------------------------------|--------------------------------|
| farm area in hectares                     | quantitative                   |
| farm-size class (small/medium/large)      | ordered categorical            |
| irrigation system                         | nominal categorical            |
| market distance in km                     | quantitative                   |
| main market channel                       | nominal categorical            |
| yield index with meaningful numeric scale | quantitative                   |
| region code 1/2/3                         | nominal after restoring labels |

This table illustrates why storage type cannot determine method. A
numeric region code and a numeric yield index can both be stored as
`double` while requiring completely different treatment.

## 33. Interpretation exercise across variable types

If Dimension 1 is positively correlated with `area_ha` and
`gross_margin_index` and also associated with
`production_system=irrigated` and `market=wholesale`, the axis can be
described as a **farm-scale/commercialization configuration** if those
features jointly define the dimension. Do not say that irrigation
increases gross margin unless a causal or regression design supports
that claim.

The factor axis is a joint descriptive contrast. Its value lies in
integrating qualitative and quantitative evidence without forcing them
into one arbitrary raw scale.

## 34. MFA group-balance warning

MFA balances predefined groups, but a poorly designed group definition
can still mislead. If one “management” group mixes unrelated constructs
merely because they appear on the same page of the questionnaire, group
balancing gives that arbitrary bundle a formal role in the analysis. The
thematic blocks should therefore come from instrument design or a
prespecified scientific rationale.

## 35. Worked variable-selection exercise

Suppose the data frame also contains respondent age, interviewer ID,
municipality code, GPS latitude/longitude, and a free-text note. Their
mere presence does not make them suitable active variables in a
farm-structure FAMD. Interviewer ID is an administrative identifier,
free text needs a different analytical framework, and coordinates
describe spatial location rather than the intended mixed management
construct unless spatial context is part of the question.

A good active set is therefore **scientifically curated**, not
automatically equal to all nonmissing columns.

## 36. Cross-backend comparison table

When comparing FactoMineR and PCAmixdata, summarize agreement
qualitatively:

| Feature                    | FAMD      | PCAmix    | Interpretation            |
|----------------------------|-----------|-----------|---------------------------|
| first respondent contrast  | inspect   | inspect   | broadly concordant?       |
| top quantitative variables | inspect   | inspect   | same substantive drivers? |
| defining categories        | inspect   | inspect   | same management profile?  |
| axis sign                  | arbitrary | arbitrary | align before comparison   |

The objective is substantive robustness, not identical printed
coordinates.

## 37. Mixed-data analysis and downstream prediction

FAMD, PCAmix, and MFA are exploratory dimension-reduction tools in this
package. Their axes can be useful as descriptive summaries or as inputs
to a typology, but they should not automatically be used as predictors
in a supervised model without a separate validation plan. If prediction
is the scientific objective, define an outcome, a validation scheme, and
leakage controls explicitly.

This distinction keeps exploratory structure discovery separate from
predictive performance claims.

## 38. Reporting numeric and categorical drivers together

When a dimension is defined jointly by quantitative variables and
categories, report both. A sentence such as “Dimension 1 contrasted
larger farms with higher gross-margin index against rainfed farms
serving local markets” is more faithful to mixed-data geometry than
reporting only the largest numeric loading or only the most distant
category.

## 39. Sensitivity to dominant quantitative variables

Although FAMD and related methods standardize quantitative variables,
one thematic construct may still be represented by several strongly
related measurements. If cultivated area, planted area, harvested area,
and farm revenue all encode a similar farm-scale gradient, the
scientific interpretation can become dominated by that construct. Review
redundancy before fitting and consider whether the variable set reflects
the intended conceptual balance.

A good sensitivity analysis removes or consolidates clearly redundant
variables for a scientifically justified reason and checks whether the
principal interpretation changes. The goal is not to search for the most
attractive factor map but to understand dependence on variable design.

## 40. Final mixed-data reminder

Always preserve the original scale and category definitions in the
dictionary so that factor-space interpretations can be traced back to
the questionnaire.

## 41. Final perspective

Mixed-data methods solve a measurement problem before they solve a
visualization problem. They preserve quantitative information without
imposing numeric distances on nominal categories.

The recommended sequence is:

**define the scientific variable set -\> preserve scale types -\> audit
missing/rare levels -\> choose FAMD/PCAmix or block-based MFA -\>
interpret quantitative and categorical contributors together -\> test
sensitivity -\> only then consider typologies.**

The next vignette uses these factor spaces to construct exploratory
farm/farmer typologies while emphasizing that cluster solutions depend
on retained dimensions, number of groups, and algorithmic choices.

## 42. Large questionnaires and declared thematic blocks

For complete categorical blocks,
[`form_indicator()`](https://wep69.github.io/agriFormFlow/reference/form_indicator.md)
can store the disjunctive matrix using the optional Matrix engine. The
number of nonzero entries is `n * Q`, rather than `n * J` allocated
entries in a dense representation. The full-spectrum calculation in
[`mca_inertia()`](https://wep69.github.io/agriFormFlow/reference/mca_inertia.md)
can use a smaller Gram matrix; it still has quadratic memory
requirements in the smaller dimension. This optimization does not change
the fitting engines in
[`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md).

``` r

z <- form_indicator(d, active = c("soil", "irrig"), storage = "sparse")
z$object_bytes
# fit must be an ordinary unweighted MCA result
mca_inertia(fit, storage = "sparse", max_mb = 512)
```

Declare nonoverlapping thematic groups before testing. For independent
respondents,
[`form_assoc_batch()`](https://wep69.github.io/agriFormFlow/reference/form_assoc_batch.md)
records every planned comparison, including ineligible or unsuccessful
tests, and uses Holm by default. BY is available for general dependence;
BH requires its corresponding assumptions. Do not select the family
after inspecting p-values. High Cramer’s V flags prompt a substantive
review of item overlap, not automatic deletion. Pairwise eligible counts
may differ. Ordinal items are treated nominally by this function;
separate ordinal and multiple-response methods remain available.

``` r

blocks <- list(management = c("soil", "irrig"), extension = c("advice", "training"))
batch <- form_assoc_batch(d, variables = unlist(blocks, use.names = FALSE),
                          groups = blocks, scope = "between", adjust = "holm")
batch$pairs
batch$metadata
```

MFA requires explicitly named disjoint blocks and compatible group
types. The optional `allow_mixed = TRUE` enables mixed groups via
FactoMineR type `m`; ordinal variables in these blocks are categorical,
not ordinal-scaled. This option is not an automatic fallback. Resolve
missingness and passive categories before fitting. Checkbox items
grouped thematically are not a substitute for multiple-response
inference. Complex surveys require separate design-aware methods.

Chavent, Marie, Vanessa Kuentz, Amaury Labenne, Benoit Liquet, and
Jerome Saracco. 2017. *PCAmixdata: Multivariate Analysis of Mixed Data*.
<https://doi.org/10.32614/CRAN.package.PCAmixdata>.

Chavent, Marie, Vanessa Kuentz-Simonet, Amaury Labenne, and Jérôme
Saracco. 2022. “Multivariate Analysis of Mixed Data. The r Package
PCAmixdata.” *Electronic Journal of Applied Statistical Analysis* 15
(3): 606–45. <https://doi.org/10.1285/i20705948v15n3p606>.

Josse, Julie, and François Husson. 2016. “missMDA: A Package for
Handling Missing Values in Multivariate Data Analysis.” *Journal of
Statistical Software* 70 (1): 1–31.
<https://doi.org/10.18637/jss.v070.i01>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.
