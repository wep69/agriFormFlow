# Correspondence Analysis in Practice with Profiles, Inertia, Contributions, Stability, and Interpretation

## 1. Why correspondence analysis deserves more than a map

Correspondence analysis (CA) is often introduced as a way to plot a
contingency table. That description is incomplete. CA is a geometric
decomposition of the departure from independence in a contingency table.
Row profiles, column profiles, masses, chi-squared distances, singular
values, contributions, and representation quality all exist before the
figure is drawn ([Greenacre 2017](#ref-greenacre2017); [Nenadić and
Greenacre 2007](#ref-nenadic2007)).

This matters in applied agricultural research because attractive maps
can invite overly simple stories. A region may appear near a
fertilizer-planning category, but the meaning of that apparent proximity
depends on the chosen scaling, quality of representation, category mass,
and barycentric relationships. A category can also look extreme because
it is rare, not because it defines a stable agronomic pattern.

`agriFormFlow` provides a transparent native CA implementation for core
diagnostics and integrates the established `ca` package for broader
functionality. The native decomposition is intentionally auditable: it
exposes the quantities needed to verify the geometry rather than hiding
them behind a plotting function.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  explain CA as chi-squared geometry rather than generic
    dimensionality reduction;
2.  distinguish row/column profiles from masses;
3.  verify the identity between total inertia and Pearson chi-squared
    divided by sample size;
4.  interpret eigenvalues as decomposition of table inertia;
5.  separate axis contribution from squared-cosine representation
    quality;
6.  read a CA map without treating arbitrary Euclidean row-column
    distance as a universal association measure;
7.  compare the native and `ca` backends using invariant quantities;
8.  understand why singular-vector signs are arbitrary;
9.  distinguish permutation evidence from bootstrap stability;
10. use bootstrap regions as uncertainty summaries for map coordinates;
11. report enough information for a CA result to be scientifically
    auditable.

## 3. When CA is appropriate

CA is naturally suited to a two-way frequency table in which both
dimensions are categorical. Typical agricultural examples include:

- region x irrigation system;
- soil-testing frequency x fertilizer-planning approach;
- production system x market channel;
- extension-source category x technology-adoption stage;
- cultivar preference x agroecological zone.

CA is particularly useful when each variable has more than two
categories and the analyst wants to understand **how** the association
is structured after establishing that the table is worth exploring.

CA is not automatically preferable to a contingency-table test. The test
answers whether independence is plausible; CA decomposes the pattern of
departure from independence. They are complementary.

## 4. Teaching table: region and fertilizer planning

``` r

data(soil_practices)

form_summary(
  soil_practices,
  variables = c("region", "fertilizer_plan")
)
#> Categorical summary
#>         variable           category   n proportion  conf_low conf_high
#>           region       Dry interior  77  0.3500000 0.2869729 0.4130271
#>           region       Humid upland  72  0.3272727 0.2652699 0.3892755
#>           region         Transition  71  0.3227273 0.2609489 0.3845056
#>  fertilizer_plan fixed_or_empirical 107  0.4863636 0.4203178 0.5524094
#>  fertilizer_plan         soil_based 113  0.5136364 0.4475906 0.5796822
```

Construct the same table that a conventional association analysis would
use:

``` r

tab <- table(
  soil_practices$region,
  soil_practices$fertilizer_plan
)
tab
#>               
#>                fixed_or_empirical soil_based
#>   Dry interior                 31         46
#>   Humid upland                 32         40
#>   Transition                   44         27
```

Before CA, inspect the ordinary association evidence:

``` r

atab <- assoc_table(
  soil_practices,
  "region",
  "fertilizer_plan"
)
assoc_test(atab, method = "auto")
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 7.7235, df = 2, p-value = 0.02103
assoc_effect(atab, B = 199, seed = 610)
#> Cramer's V = 0.162 (95.0% CI 0.000 to 0.313; multinomial bootstrap)
```

The CA that follows should be interpreted as a geometric description of
this same contingency structure, not as an unrelated analysis.

## 5. Fit a transparent native decomposition

``` r

ca0 <- ca_fit(
  tab,
  backend = "native",
  nd = 2
)
ca0
#> Correspondence analysis
#> Backend: native | n: 220 
#>   Dimension Eigenvalue Percent
#> 1         1 0.03510681     100
#> Total inertia 0.035107 | chi-square/n 0.035107
```

The object retains the original table, profiles, masses, eigenvalues,
row/column coordinates, and diagnostics needed by the package.

## 6. Row profiles answer conditional composition questions

``` r

round(ca0$row_profiles, 3)
#>               
#>                fixed_or_empirical soil_based
#>   Dry interior              0.403      0.597
#>   Humid upland              0.444      0.556
#>   Transition                0.620      0.380
```

A row profile divides each cell in a row by the row total. For a region,
it answers:

> Within this region, how are farms distributed across
> fertilizer-planning categories?

Two regions are close in row-profile space if their fertilizer-planning
compositions are similar after accounting for the chi-squared metric.

## 7. Column profiles reverse the conditioning direction

``` r

round(ca0$col_profiles, 3)
#>               
#>                fixed_or_empirical soil_based
#>   Dry interior              0.290      0.407
#>   Humid upland              0.299      0.354
#>   Transition                0.411      0.239
```

A column profile answers:

> Within this fertilizer-planning category, how are observations
> distributed across regions?

Row and column profiles describe the same table from different
conditional perspectives. Do not confuse either profile with the
marginal percentage of the full sample.

## 8. Masses determine geometric weight

``` r

ca0$row$mass
#> Dry interior Humid upland   Transition 
#>    0.3500000    0.3272727    0.3227273
ca0$col$mass
#> fixed_or_empirical         soil_based 
#>          0.4863636          0.5136364
```

A row mass is the row marginal proportion. A column mass is the column
marginal proportion. Common categories therefore carry more mass than
rare categories.

This has an important visual consequence: a rare category can appear far
from the origin but contribute little to an axis, or it can be highly
influential if its profile differs strongly from expectation. Distance
alone is insufficient for interpretation.

## 9. CA starts from independence

Under independence, the expected relative-frequency matrix is the outer
product of row and column masses. CA analyzes standardized departures
from that model.

The total inertia for ordinary CA satisfies:

``` math
I = \frac{\chi^2}{n},
```

where `n` is the grand total and `chi^2` is the Pearson chi-squared
statistic for independence ([Greenacre 2017](#ref-greenacre2017)).

``` r

diag_ca <- ca_diagnostics(ca0)

diag_ca$total_inertia
#> [1] 0.03510681
diag_ca$chisq_over_n
#> [1] 0.03510681
diag_ca$inertia_difference
#> [1] 0
```

The near-zero difference is a useful software-validation identity and
also provides an intuitive bridge from classical contingency analysis to
CA.

## 10. Eigenvalues decompose the departure from independence

``` r

diag_ca$eigen
#>   dimension eigenvalue percent cumulative
#> 1         1 0.03510681     100        100
```

Each CA dimension explains part of the total inertia. The dimensions are
ordered from the strongest to weaker orthogonal contrasts in chi-squared
geometry.

A common mistake is to read the first-axis percentage as if it were
automatically comparable to a PCA percentage of variance. In ordinary CA
the quantity is a proportion of table inertia. Its scientific importance
depends on how much association exists and how coherently the categories
define the axis.

## 11. Contributions answer “what defines this dimension?”

``` r

diag_ca$row_contrib
#>                    Dim1
#> Dry interior 0.28002565
#> Humid upland 0.06557336
#> Transition   0.65440099
diag_ca$col_contrib
#>                         Dim1
#> fixed_or_empirical 0.5136364
#> soil_based         0.4863636
```

A point with high contribution helps determine the orientation of an
axis. Contributions are therefore the natural first diagnostic when
assigning a substantive label such as “soil-information planning
contrast” or “regional management pattern.”

A point that is visually far from the origin but contributes little
should not be used as the sole basis for naming a dimension.

## 12. Squared cosine answers “how well is this point represented?”

``` r

diag_ca$row_cos2
#>              Dim1
#> Dry interior    1
#> Humid upland    1
#> Transition      1
diag_ca$col_cos2
#>                    Dim1
#> fixed_or_empirical    1
#> soil_based            1
```

Squared cosine (`cos2`) measures how much of a point’s total chi-squared
distance from the average profile is represented by a particular axis or
selected set of axes.

Contribution and cos2 are complementary:

| Diagnostic   | Main question                                  |
|--------------|------------------------------------------------|
| Contribution | How much does this point help define the axis? |
| Cos2         | How well does this axis represent this point?  |

A category can contribute strongly but have substantial structure on
another dimension. Conversely, a category can be well represented on an
axis without being one of its strongest defining contributors.

## 13. The CA map

``` r

autoplot_form(ca0)
```

![](v06-correspondence-analysis_files/figure-html/map-1.png)

The figure is a compressed view of the diagnostics already computed.

## 14. How to read the map safely

A disciplined map interpretation proceeds as follows:

1.  inspect eigenvalues and decide which dimensions are worth
    discussing;
2.  identify row and column categories with substantial contribution;
3.  check whether those categories have adequate cos2 on the displayed
    plane;
4.  examine the signs and coordinates that define the main contrast;
5.  return to the original row/column profiles to verify the proposed
    story;
6.  assess stability before treating small positional differences as
    substantive.

This sequence is more reliable than beginning with the visual
arrangement and inventing a narrative afterward.

## 15. Do not treat row-column Euclidean distance as a universal association measure

One of the most common CA interpretation errors is to state that a row
category is “most associated” with whichever column label is visually
closest on the page.

Row and column coordinates may be displayed in different scalings. The
barycentric structure of CA is meaningful, but arbitrary Euclidean
distances between row and column points on a symmetric map are not
universally interpretable as direct similarity ([Greenacre
2017](#ref-greenacre2017)).

Use profiles, coordinates, contribution, and quality of representation
together.

## 16. Deterministic interpretation helper

``` r

cat(paste(interpret(ca0), collapse = "\n"))
#> Correspondence analysis used the native backend.
#> Total inertia: 0.0351.
#> Ordinary CA: chi-square/n = 0.0351; numerical inertia difference = 0.00000000.
#> Dimension 1: 100.0% of total inertia.
#> Rows, largest contributors: Transition (CTR 65.4%; cos² 1.000); Dry interior (CTR 28.0%; cos² 1.000); Humid upland (CTR 6.6%; cos² 1.000).
#> Columns, largest contributors: fixed_or_empirical (CTR 51.4%; cos² 1.000); soil_based (CTR 48.6%; cos² 1.000).
#> Rankings reflect the stored filters. Contribution measures axis formation; cos-squared measures representation quality. Distances depend on scaling. Axis signs are arbitrary; any substantive axis label is a hypothesis, not a fact.
```

[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
summarizes stored numerical diagnostics. It does not replace the
analyst’s responsibility to connect the geometry with the questionnaire
and agronomic context.

## 17. Cross-check with the established `ca` backend

The R package `ca` is a standard implementation of correspondence
analysis ([Nenadić and Greenacre 2007](#ref-nenadic2007)). Fit the same
table:

``` r

ca1 <- ca_fit(
  tab,
  backend = "ca",
  nd = 2
)
ca1
#> Correspondence analysis
#> Backend: ca | n: 220 
#>   Dimension Eigenvalue Percent
#> 1         1 0.03510681     100
#> Total inertia 0.035107 | chi-square/n 0.035107
```

Compare eigenvalues:

``` r

all.equal(
  ca0$eigen,
  ca1$eigen,
  tolerance = 1e-10
)
#> [1] TRUE
```

Agreement in invariant quantities is an important implementation check.

## 18. Why coordinate signs may disagree across correct implementations

Singular vectors are sign-indeterminate. If `u` is a valid singular
vector, `-u` is equally valid. Therefore one implementation may place a
category on the positive side of an axis while another places all
coordinates for that axis on the negative side.

That sign reversal does not change:

- distances within the same point set;
- eigenvalues;
- contributions;
- cos2;
- geometric interpretation of contrasts.

Software validation should therefore compare invariant quantities or
align axis signs before comparing coordinates.

## 19. Supplementary rows and columns

Contextual categories can be projected without determining the active
solution with either the native or ca backend. The active reference
table excludes supplementary rows and columns; their masses and
contributions are undefined (NA). Profiles with no positive mass on the
active opposite margin cannot be projected and are flagged as
unprojectable.

A schematic use is:

``` r

ca_sup <- ca_fit(
  my_table,
  backend = "ca",
  nd = 2,
  suprow = 4,
  supcol = 3
)
```

Supplementary points are useful when a category is scientifically
interesting for interpretation but should not shape the axes. They
should be declared before fitting, not designated as supplementary only
because their active position was inconvenient.

## 20. Subset CA for a focused table question

[`subset_ca()`](https://wep69.github.io/agriFormFlow/reference/subset_ca.md)
can focus a CA result on declared row or column subsets.

``` r

ca_subset <- subset_ca(
  ca0,
  rows = rownames(tab)[1:2],
  cols = colnames(tab),
  nd = 2
)
ca_subset
#> Correspondence analysis
#> Backend: ca | n: 220 
#>   Dimension Eigenvalue Percent
#> 1         1 0.01213288     100
#> Total inertia 0.012133 | reference chi-square/n 0.035107
```

A subset analysis answers a new focused geometric question. The subset
uses the selected block of the standardized residual matrix with
reference masses, rather than renormalizing a smaller contingency table.
Its inertia is not the chi-square divided by n of the reference table.
The ca backend is required; simultaneous subset and supplementary
analysis is not supported in the current adapter.

For ordinary CA, `n`, `expected` and `chisq` describe the active
reference table, while `table` and `original_n` preserve the input and
its total. Zero active margins are recorded in `excluded`. Fractional
frequencies are permitted for descriptive CA, but not for count-table
permutation or bootstrap. The full spectrum is stored in `eigen`;
coordinate matrices contain only retained positive axes (`nd_retained`).
When rank is zero, no axes are available and percentages of zero total
inertia are undefined.

## 21. Permutation inference: is the structure stronger than a null table?

``` r

perm <- ca_permute(
  tab,
  B = 99,
  seed = 18,
  nd = 2
)
perm
#> CA permutation test
#> Total inertia p = 0.05 
#>   axis    p
#> 1    1 0.05
```

The permutation procedure compares the total inertia and ordered
eigenvalues under global independence conditional on both margins. It is
not a sequential test of dimensionality. `p_axis_holm` adjusts the
selected axis family; the global test is separate. If any replicate
fails, p-values are withheld.

For teaching, `B=99` is sufficient to demonstrate the workflow. A final
analysis should use more permutations so that the Monte Carlo resolution
of the p-value is adequate.

## 22. What permutation does not tell you

A small permutation p-value does not prove that every plotted category
relation is stable. It provides evidence that the table structure is
stronger than expected under the null randomization.

Coordinate stability is a separate question.

## 23. Bootstrap stability

``` r

stab <- ca_stability(
  tab,
  B = 99,
  seed = 18,
  backend = "native"
)
stab
#> CA bootstrap stability
#> Backend: native | B: 99 
#> Successful: 99
head(stab$row)
#>          point dimension        mean        se       lower     upper  n
#> 1 Dry interior         1 -0.16399104 0.1000425 -0.34745930 0.0305667 99
#> 2 Humid upland         1 -0.08399261 0.1042739 -0.25220281 0.1148281 99
#> 3   Transition         1  0.27220596 0.1105118  0.06667054 0.4615267 99
```

Bootstrap resampling asks how the estimated geometry changes under
repeated samples from the empirical distribution.

A category whose coordinate changes substantially across bootstrap
samples should be interpreted cautiously, even if the global CA inertia
is clearly non-null.

## 24. Bootstrap regions on the first two axes

When two dimensions are available, the native stability workflow can
summarize a bootstrap cloud using region parameters such as center,
semi-axis lengths, and orientation.

``` r

head(stab$row_regions)
#> NULL
head(stab$col_regions)
#> NULL
```

Native regions approximate bootstrap dispersion on the first two
retained axes; their population coverage has not been calibrated. Large
regions indicate positional uncertainty. Overlapping regions are not
automatically a formal test of equality between categories; they are
uncertainty summaries for the estimated map locations.

## 25. Optional `cabootcrs` backend

The `cabootcrs` ecosystem provides bootstrap confidence regions for
correspondence-analysis coordinates. `agriFormFlow` can delegate
stability calculations when that backend is installed.

``` r

# The cabootcrs adapter requires at least a 3 x 3 table with two
# positive axes, so use an explicit 4 x 4 teaching table here.
tab44 <- matrix(c(52, 12, 8, 4, 11, 46, 13, 7,
                  7, 9, 48, 13, 4, 8, 12, 39), nrow = 4,
                dimnames = list(LETTERS[1:4], letters[1:4]))
ca_stability(
  tab44,
  B = 999,
  seed = 18,
  backend = "cabootcrs"
)
#> CA bootstrap stability
#> Backend: cabootcrs | B: 999
```

Because backend conventions can differ, report which backend generated
the stability result. The optional engine receives the requested
confidence level (90, 95 or 99 percent), seed and explicit sampling
scheme. Its own alignment and region calculations are not substituted by
native estimates.

### Total and partial bootstrap

``` r

partial <- ca_stability(tab, B = 99, seed = 18, type = "partial")
head(partial$row)
#>          point dimension        mean        se       lower      upper  n
#> 1 Dry interior         1 -0.16300099 0.1190299 -0.38481913 0.06479683 99
#> 2 Humid upland         1 -0.08315022 0.1161498 -0.27921740 0.17267643 99
#> 3   Transition         1  0.27221599 0.1325801  0.05162109 0.50292314 99
head(stab$replicate_log)
#>   replicate success error warning
#> 1         1    TRUE  <NA>    <NA>
#> 2         2    TRUE  <NA>    <NA>
#> 3         3    TRUE  <NA>    <NA>
#> 4         4    TRUE  <NA>    <NA>
#> 5         5    TRUE  <NA>    <NA>
#> 6         6    TRUE  <NA>    <NA>
```

Total bootstrap refits the geometry. Partial bootstrap projects
resampled profiles onto fixed reference axes and omits uncertainty in
the estimated axes. The two answer different questions. For total
bootstrap, `alignment = "procrustes"` uses one orthogonal transformation
for both clouds; these coordinates are not replicate eigenaxes. Ordered
eigenvalue draws remain separate. If the retained eigenvalues are close,
interpret the joint map rather than individual axis intervals. Inspect
the eigengaps and the failure log. Native summaries are conditional on
successful replicates and withheld below `min_success`. Choose
multinomial, Poisson, rowsfixed or columnsfixed sampling only when the
sampling design justifies it. Count-table methods are not appropriate
for survey weights, paired observations or clusters.

Em português, o bootstrap total reajusta a geometria, enquanto o parcial
projeta os perfis reamostrados nos eixos fixos. Os resumos dependem das
réplicas bem-sucedidas e não garantem cobertura populacional nominal. A
escolha da reamostragem deve respeitar o delineamento.

## 26. Permutation and bootstrap answer different questions

| Procedure | Question | Typical interpretation |
|----|----|----|
| [`ca_permute()`](https://wep69.github.io/agriFormFlow/reference/ca_permute.md) | Is observed structure stronger than null random association? | evidence for non-random inertia/dimensions |
| [`ca_stability()`](https://wep69.github.io/agriFormFlow/reference/ca_stability.md) | How variable are coordinates across resamples? | robustness of map interpretation |

A strong permutation result can coexist with unstable rare-category
coordinates. Conversely, a stable small pattern may have limited global
inferential strength in a small dataset.

## 27. Case interpretation workflow

For the region-by-fertilizer-planning example, a scientific
interpretation should be constructed from the numerical output in this
order:

1.  state whether the ordinary contingency table shows evidence of
    association;
2.  report total inertia and the fraction represented by displayed
    dimensions;
3.  identify categories with high axis contributions;
4.  retain only categories adequately represented by the displayed axes;
5.  describe profile contrasts in substantive terms;
6.  verify that conclusions persist under bootstrap stability;
7.  avoid treating visual proximity alone as an association coefficient.

## 28. A full CA script

``` r

library(agriFormFlow)
data(soil_practices)

# 1. Create the focal table.
tab <- assoc_table(
  soil_practices,
  "region",
  "fertilizer_plan"
)

# 2. Classical association layer.
test <- assoc_test(tab)
effect <- assoc_effect(tab, B = 1999, seed = 260822)

# 3. CA geometry.
ca_fit1 <- ca_fit(tab$table, backend = "native", nd = 2)
diag <- ca_diagnostics(ca_fit1, axes = 1:2)

# 4. Statistical strength and coordinate stability.
perm <- ca_permute(tab$table, B = 999, seed = 260822)
stab <- ca_stability(tab$table, B = 999, seed = 260822)

# 5. Plot and interpret.
print(diag)
#> $eigen
#>   dimension eigenvalue percent cumulative
#> 1         1 0.03510681     100        100
#> 
#> $total_inertia
#> [1] 0.03510681
#> 
#> $chisq_over_n
#> [1] 0.03510681
#> 
#> $inertia_difference
#> [1] 0
#> 
#> $row_contrib
#>                    Dim1
#> Dry interior 0.28002565
#> Humid upland 0.06557336
#> Transition   0.65440099
#> 
#> $row_cos2
#>              Dim1
#> Dry interior    1
#> Humid upland    1
#> Transition      1
#> 
#> $col_contrib
#>                         Dim1
#> fixed_or_empirical 0.5136364
#> soil_based         0.4863636
#> 
#> $col_cos2
#>                    Dim1
#> fixed_or_empirical    1
#> soil_based            1
#> 
#> $row_points
#>                     point status      mass   distance2     inertia
#> Dry interior Dry interior active 0.3500000 0.028088020 0.009830807
#> Humid upland Humid upland active 0.3272727 0.007034107 0.002302071
#> Transition     Transition active 0.3227273 0.071186825 0.022973930
#>              inertia_share inertia_retained inertia_selected
#> Dry interior    0.28002565      0.009830807      0.009830807
#> Humid upland    0.06557336      0.002302071      0.002302071
#> Transition      0.65440099      0.022973930      0.022973930
#>              contribution_selected cos2_retained cos2_selected
#> Dry interior            0.28002565             1             1
#> Humid upland            0.06557336             1             1
#> Transition              0.65440099             1             1
#>              mean_contribution above_mean_inertia low_mass
#> Dry interior         0.3333333              FALSE    FALSE
#> Humid upland         0.3333333              FALSE    FALSE
#> Transition           0.3333333               TRUE    FALSE
#> 
#> $col_points
#>                                 point status      mass  distance2    inertia
#> fixed_or_empirical fixed_or_empirical active 0.4863636 0.03707541 0.01803213
#> soil_based                 soil_based active 0.5136364 0.03324273 0.01707467
#>                    inertia_share inertia_retained inertia_selected
#> fixed_or_empirical     0.5136364       0.01803213       0.01803213
#> soil_based             0.4863636       0.01707467       0.01707467
#>                    contribution_selected cos2_retained cos2_selected
#> fixed_or_empirical             0.5136364             1             1
#> soil_based                     0.4863636             1             1
#>                    mean_contribution above_mean_inertia low_mass
#> fixed_or_empirical               0.5               TRUE    FALSE
#> soil_based                       0.5              FALSE    FALSE
#> 
#> $row_axes
#>          point axis status      mass  coordinate contribution cos2
#> 1 Dry interior    1 active 0.3500000 -0.16759481   0.28002565    1
#> 2 Humid upland    1 active 0.3272727 -0.08386958   0.06557336    1
#> 3   Transition    1 active 0.3227273  0.26680859   0.65440099    1
#>   mean_contribution low_mass above_mean     side
#> 1         0.3333333    FALSE      FALSE negative
#> 2         0.3333333    FALSE      FALSE negative
#> 3         0.3333333    FALSE       TRUE positive
#> 
#> $col_axes
#>                point axis status      mass coordinate contribution cos2
#> 1 fixed_or_empirical    1 active 0.4863636  0.1925498    0.5136364    1
#> 2         soil_based    1 active 0.5136364 -0.1823259    0.4863636    1
#>   mean_contribution low_mass above_mean     side
#> 1               0.5    FALSE       TRUE positive
#> 2               0.5    FALSE      FALSE negative
#> 
#> $row_top_axes
#>          point axis status      mass  coordinate contribution cos2
#> 3   Transition    1 active 0.3227273  0.26680859   0.65440099    1
#> 1 Dry interior    1 active 0.3500000 -0.16759481   0.28002565    1
#> 2 Humid upland    1 active 0.3272727 -0.08386958   0.06557336    1
#>   mean_contribution low_mass above_mean     side rank
#> 3         0.3333333    FALSE       TRUE positive    1
#> 1         0.3333333    FALSE      FALSE negative    2
#> 2         0.3333333    FALSE      FALSE negative    3
#> 
#> $col_top_axes
#>                point axis status      mass coordinate contribution cos2
#> 1 fixed_or_empirical    1 active 0.4863636  0.1925498    0.5136364    1
#> 2         soil_based    1 active 0.5136364 -0.1823259    0.4863636    1
#>   mean_contribution low_mass above_mean     side rank
#> 1               0.5    FALSE       TRUE positive    1
#> 2               0.5    FALSE      FALSE negative    2
#> 
#> $row_top_total
#>                     point status      mass   distance2     inertia
#> Transition     Transition active 0.3227273 0.071186825 0.022973930
#> Dry interior Dry interior active 0.3500000 0.028088020 0.009830807
#> Humid upland Humid upland active 0.3272727 0.007034107 0.002302071
#>              inertia_share inertia_retained inertia_selected
#> Transition      0.65440099      0.022973930      0.022973930
#> Dry interior    0.28002565      0.009830807      0.009830807
#> Humid upland    0.06557336      0.002302071      0.002302071
#>              contribution_selected cos2_retained cos2_selected
#> Transition              0.65440099             1             1
#> Dry interior            0.28002565             1             1
#> Humid upland            0.06557336             1             1
#>              mean_contribution above_mean_inertia low_mass rank
#> Transition           0.3333333               TRUE    FALSE    1
#> Dry interior         0.3333333              FALSE    FALSE    2
#> Humid upland         0.3333333              FALSE    FALSE    3
#> 
#> $col_top_total
#>                                 point status      mass  distance2    inertia
#> fixed_or_empirical fixed_or_empirical active 0.4863636 0.03707541 0.01803213
#> soil_based                 soil_based active 0.5136364 0.03324273 0.01707467
#>                    inertia_share inertia_retained inertia_selected
#> fixed_or_empirical     0.5136364       0.01803213       0.01803213
#> soil_based             0.4863636       0.01707467       0.01707467
#>                    contribution_selected cos2_retained cos2_selected
#> fixed_or_empirical             0.5136364             1             1
#> soil_based                     0.4863636             1             1
#>                    mean_contribution above_mean_inertia low_mass rank
#> fixed_or_empirical               0.5               TRUE    FALSE    1
#> soil_based                       0.5              FALSE    FALSE    2
#> 
#> $row_top_selected
#>                     point status      mass   distance2     inertia
#> Transition     Transition active 0.3227273 0.071186825 0.022973930
#> Dry interior Dry interior active 0.3500000 0.028088020 0.009830807
#> Humid upland Humid upland active 0.3272727 0.007034107 0.002302071
#>              inertia_share inertia_retained inertia_selected
#> Transition      0.65440099      0.022973930      0.022973930
#> Dry interior    0.28002565      0.009830807      0.009830807
#> Humid upland    0.06557336      0.002302071      0.002302071
#>              contribution_selected cos2_retained cos2_selected
#> Transition              0.65440099             1             1
#> Dry interior            0.28002565             1             1
#> Humid upland            0.06557336             1             1
#>              mean_contribution above_mean_inertia low_mass rank
#> Transition           0.3333333               TRUE    FALSE    1
#> Dry interior         0.3333333              FALSE    FALSE    2
#> Humid upland         0.3333333              FALSE    FALSE    3
#> 
#> $col_top_selected
#>                                 point status      mass  distance2    inertia
#> fixed_or_empirical fixed_or_empirical active 0.4863636 0.03707541 0.01803213
#> soil_based                 soil_based active 0.5136364 0.03324273 0.01707467
#>                    inertia_share inertia_retained inertia_selected
#> fixed_or_empirical     0.5136364       0.01803213       0.01803213
#> soil_based             0.4863636       0.01707467       0.01707467
#>                    contribution_selected cos2_retained cos2_selected
#> fixed_or_empirical             0.5136364             1             1
#> soil_based                     0.4863636             1             1
#>                    mean_contribution above_mean_inertia low_mass rank
#> fixed_or_empirical               0.5               TRUE    FALSE    1
#> soil_based                       0.5              FALSE    FALSE    2
#> 
#> $cells
#>            row             column observed expected pearson_residual
#> 1 Dry interior fixed_or_empirical       31 37.45000       -1.0539835
#> 2 Humid upland fixed_or_empirical       32 35.01818       -0.5100334
#> 3   Transition fixed_or_empirical       44 34.53182        1.6112275
#> 4 Dry interior         soil_based       46 39.55000        1.0256200
#> 5 Humid upland         soil_based       40 36.98182        0.4963080
#> 6   Transition         soil_based       27 36.46818       -1.5678681
#>   chisq_component     inertia reference_share selected selected_share
#> 1       1.1108812 0.005049460      0.14383136     TRUE     0.14383136
#> 2       0.2601341 0.001182428      0.03368086     TRUE     0.03368086
#> 3       2.5960541 0.011800246      0.33612414     TRUE     0.33612414
#> 4       1.0518963 0.004781347      0.13619430     TRUE     0.13619430
#> 5       0.2463216 0.001119644      0.03189250     TRUE     0.03189250
#> 6       2.4582105 0.011173684      0.31827684     TRUE     0.31827684
#>   low_expected
#> 1        FALSE
#> 2        FALSE
#> 3        FALSE
#> 4        FALSE
#> 5        FALSE
#> 6        FALSE
#> 
#> $cell_top_reference
#>            row             column observed expected pearson_residual
#> 3   Transition fixed_or_empirical       44 34.53182        1.6112275
#> 6   Transition         soil_based       27 36.46818       -1.5678681
#> 1 Dry interior fixed_or_empirical       31 37.45000       -1.0539835
#> 4 Dry interior         soil_based       46 39.55000        1.0256200
#> 2 Humid upland fixed_or_empirical       32 35.01818       -0.5100334
#> 5 Humid upland         soil_based       40 36.98182        0.4963080
#>   chisq_component     inertia reference_share selected selected_share
#> 3       2.5960541 0.011800246      0.33612414     TRUE     0.33612414
#> 6       2.4582105 0.011173684      0.31827684     TRUE     0.31827684
#> 1       1.1108812 0.005049460      0.14383136     TRUE     0.14383136
#> 4       1.0518963 0.004781347      0.13619430     TRUE     0.13619430
#> 2       0.2601341 0.001182428      0.03368086     TRUE     0.03368086
#> 5       0.2463216 0.001119644      0.03189250     TRUE     0.03189250
#>   low_expected rank
#> 3        FALSE    1
#> 6        FALSE    2
#> 1        FALSE    3
#> 4        FALSE    4
#> 2        FALSE    5
#> 5        FALSE    6
#> 
#> $cell_top_selected
#>            row             column observed expected pearson_residual
#> 3   Transition fixed_or_empirical       44 34.53182        1.6112275
#> 6   Transition         soil_based       27 36.46818       -1.5678681
#> 1 Dry interior fixed_or_empirical       31 37.45000       -1.0539835
#> 4 Dry interior         soil_based       46 39.55000        1.0256200
#> 2 Humid upland fixed_or_empirical       32 35.01818       -0.5100334
#> 5 Humid upland         soil_based       40 36.98182        0.4963080
#>   chisq_component     inertia reference_share selected selected_share
#> 3       2.5960541 0.011800246      0.33612414     TRUE     0.33612414
#> 6       2.4582105 0.011173684      0.31827684     TRUE     0.31827684
#> 1       1.1108812 0.005049460      0.14383136     TRUE     0.14383136
#> 4       1.0518963 0.004781347      0.13619430     TRUE     0.13619430
#> 2       0.2601341 0.001182428      0.03368086     TRUE     0.03368086
#> 5       0.2463216 0.001119644      0.03189250     TRUE     0.03189250
#>   low_expected rank
#> 3        FALSE    1
#> 6        FALSE    2
#> 1        FALSE    3
#> 4        FALSE    4
#> 2        FALSE    5
#> 5        FALSE    6
#> 
#> $metadata
#> $metadata$method
#> [1] "CA"
#> 
#> $metadata$engine
#> [1] "native"
#> 
#> $metadata$n_reference
#> [1] 220
#> 
#> $metadata$survey_table
#> [1] FALSE
#> 
#> $metadata$axes
#> [1] 1
#> 
#> $metadata$retained_axes
#> [1] 1
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_mass
#> NULL
#> 
#> $metadata$min_cos2
#> NULL
#> 
#> $metadata$min_contribution
#> NULL
#> 
#> $metadata$sparse_mass
#> [1] 0.01
#> 
#> $metadata$expected_cutoff
#> [1] 5
#> 
#> $metadata$frequency_type
#> [1] "integer"
#> 
#> $metadata$is_subset
#> [1] FALSE
#> 
#> $metadata$reference_inertia
#> [1] 0.03510681
#> 
#> $metadata$selected_residual_inertia
#> [1] 0.03510681
#> 
#> $metadata$numerical_inertia_difference
#> [1] 0
#> 
#> $metadata$excluded
#> $metadata$excluded$rows
#> character(0)
#> 
#> $metadata$excluded$cols
#> character(0)
#> 
#> 
#> $metadata$scale
#> [1] "fraction"
#> 
#> $metadata$thresholds
#> [1] "descriptive only"
#> 
#> $metadata$inference
#> [1] "not performed"
#> 
#> $metadata$orientation
#> [1] "sign arbitrary; tied axes may rotate"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ca_diagnostics" "list"
print(autoplot_form(ca_fit1))
```

![](v06-correspondence-analysis_files/figure-html/full-workflow-1.png)

``` r

cat(paste(interpret(ca_fit1), collapse = "\n"))
#> Correspondence analysis used the native backend.
#> Total inertia: 0.0351.
#> Ordinary CA: chi-square/n = 0.0351; numerical inertia difference = 0.00000000.
#> Dimension 1: 100.0% of total inertia.
#> Rows, largest contributors: Transition (CTR 65.4%; cos² 1.000); Dry interior (CTR 28.0%; cos² 1.000); Humid upland (CTR 6.6%; cos² 1.000).
#> Columns, largest contributors: fixed_or_empirical (CTR 51.4%; cos² 1.000); soil_based (CTR 48.6%; cos² 1.000).
#> Rankings reflect the stored filters. Contribution measures axis formation; cos-squared measures representation quality. Distances depend on scaling. Axis signs are arbitrary; any substantive axis label is a hypothesis, not a fact.
```

## 29. Common mistakes

### 29.1 Running CA on arbitrary numeric codes

CA requires contingency structure, not numeric distances between
category codes.

### 29.2 Reporting only the map

Without profiles, contributions, cos2, and inertia, the map is difficult
to audit.

### 29.3 Naming an axis from one rare category

Check contribution, mass, cos2, and bootstrap stability.

### 29.4 Interpreting row-column visual closeness as a universal distance

Scaling and barycentric relationships matter.

### 29.5 Assuming the first axis must have a positive “good” direction

Axis sign is arbitrary.

### 29.6 Using permutation as a substitute for stability

Global structure and coordinate robustness are distinct.

### 29.7 Treating supplementary categories as active evidence

They are projected onto a geometry they did not define.

### 29.8 Calling inertia “variance explained” without context

CA inertia is tied to chi-squared departure from independence.

## 30. Reporting checklist

A CA methods/results section should identify:

the exact contingency table analyzed;

whether counts or weighted estimates were used;

CA backend and scaling convention;

total inertia and retained dimensions;

row and column masses when relevant;

major contributors to each interpreted axis;

cos2 or other representation-quality criterion;

supplementary/passive rows or columns;

permutation settings when inferential structure is discussed;

bootstrap settings/backend when stability is discussed;

explicit caution that plotted row-column distance is not a generic
association coefficient.

## 31. Function-selection guide

| Question | Function | Output |
|----|----|----|
| Fit CA | [`ca_fit()`](https://wep69.github.io/agriFormFlow/reference/ca_fit.md) | profiles, masses, coordinates, eigenvalues |
| Inspect geometry | [`ca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/ca_diagnostics.md) | inertia, contributions, cos2 |
| Plot CA | [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md) | category map |
| Generate deterministic summary | [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md) | text from stored diagnostics |
| Test structure against null | [`ca_permute()`](https://wep69.github.io/agriFormFlow/reference/ca_permute.md) | permutation evidence |
| Assess coordinate robustness | [`ca_stability()`](https://wep69.github.io/agriFormFlow/reference/ca_stability.md) | bootstrap summaries/regions |
| Focus selected rows/columns | [`subset_ca()`](https://wep69.github.io/agriFormFlow/reference/subset_ca.md) | subset geometric result |
| Use mature reference backend | `ca_fit(..., backend="ca")` | `ca`-based solution |

## 32. Hand-calculation exercise for a row profile

Take one row of the teaching table and divide each cell by that row
total. The resulting vector is the row profile. Then compare it with the
overall column masses. A row whose profile closely matches the column
masses lies near the average profile; a row whose composition differs
strongly contributes more to chi-squared distance.

This simple calculation is pedagogically important because it makes the
CA map less mysterious. Coordinates are not arbitrary plotting scores;
they arise from standardized profile deviations.

## 33. Map-reading exercise

When inspecting a CA plot, choose one row point and answer four
questions before writing a substantive sentence:

1.  What is its mass?
2.  What is its contribution to the displayed axis?
3.  What is its cos2 on the displayed plane?
4.  What does its original row profile look like?

If any of these quantities contradict the visual impression, trust the
numerical diagnostics over the apparent distance on the page.

## 34. Reporting uncertainty in CA

Bootstrap regions are especially valuable in small tables because
readers often overinterpret minor coordinate separations. A responsible
figure description can state that the map depicts point estimates while
bootstrap regions or tabulated coordinate spreads quantify sampling
variability. Avoid describing two points as meaningfully separated
solely because their labels do not overlap visually.

## 35. CA interpretation worksheet

For each interpreted axis, complete a worksheet before drafting prose:

``` text
Dimension: ______
Inertia / percentage: ______
Top row contributors: ______
Top column contributors: ______
Points with high cos2: ______
Points with low cos2 to avoid overinterpreting: ______
Profile contrast defining positive side: ______
Profile contrast defining negative side: ______
Bootstrap concerns: ______
Scientific label: ______
```

This simple discipline makes the final narrative traceable to numeric
diagnostics. It is particularly valuable for students who otherwise tend
to name axes directly from a map.

## 36. Sensitivity to collapsing categories

If two rare categories are substantively close and a collapsed analysis
is scientifically defensible, compare the full and collapsed CA as a
sensitivity exercise. A large rotation or reversal of the principal
pattern indicates that category definition materially influences the
geometry. Report that sensitivity rather than presenting the collapsed
map as if it were the only possible representation.

The collapse decision itself belongs to the audit stage; the CA
sensitivity analysis evaluates its geometric consequence.

## 37. Interpreting a low-inertia map

A low total inertia does not automatically make correspondence analysis
useless. It means the observed table is comparatively close to
independence in the chi-squared geometry. If the scientific question is
descriptive, a weak but interpretable contrast may still be worth
showing, provided the manuscript does not describe it as a strong
segmentation of the population.

Conversely, a visually attractive two-dimensional map should not be
promoted to a major substantive result when total inertia,
contributions, and bootstrap stability indicate only weak structure. The
geometry and the strength of evidence must be reported together.

## 38. One final map-reading rule

When space is limited, prefer a smaller number of defensible statements
supported by profiles, contributions, and cos2 over a long list of
visual proximities. CA is strongest when the map summarizes a table
whose numerical structure remains visible to the reader.

## 39. Final perspective

Correspondence analysis is most defensible when the map is treated as
the end of a chain of reasoning rather than the beginning. The analysis
starts with a meaningful contingency table, expresses its departure from
independence as chi-squared geometry, decomposes inertia into
dimensions, identifies contributors, checks representation quality, and
only then visualizes the structure.

The recommended sequence is:

**table -\> profiles/masses -\> inertia -\> eigenvalues -\>
contributions -\> cos2 -\> map -\> permutation -\> bootstrap stability
-\> scientific interpretation.**

The next two vignettes extend the same discipline to multiple
correspondence analysis, where several questionnaire variables generate
a much richer category space and where coding, rare categories, passive
information, and axis interpretation become even more consequential.

## Extended diagnostics and ranking

``` r

diag_ca <- ca_diagnostics(ca0, top_n = 5, min_cos2 = 0.2)
diag_ca$row_points
#>                     point status      mass   distance2     inertia
#> Dry interior Dry interior active 0.3500000 0.028088020 0.009830807
#> Humid upland Humid upland active 0.3272727 0.007034107 0.002302071
#> Transition     Transition active 0.3227273 0.071186825 0.022973930
#>              inertia_share inertia_retained inertia_selected
#> Dry interior    0.28002565      0.009830807      0.009830807
#> Humid upland    0.06557336      0.002302071      0.002302071
#> Transition      0.65440099      0.022973930      0.022973930
#>              contribution_selected cos2_retained cos2_selected
#> Dry interior            0.28002565             1             1
#> Humid upland            0.06557336             1             1
#> Transition              0.65440099             1             1
#>              mean_contribution above_mean_inertia low_mass
#> Dry interior         0.3333333              FALSE    FALSE
#> Humid upland         0.3333333              FALSE    FALSE
#> Transition           0.3333333               TRUE    FALSE
diag_ca$row_top_axes
#>          point axis status      mass  coordinate contribution cos2
#> 3   Transition    1 active 0.3227273  0.26680859   0.65440099    1
#> 1 Dry interior    1 active 0.3500000 -0.16759481   0.28002565    1
#> 2 Humid upland    1 active 0.3272727 -0.08386958   0.06557336    1
#>   mean_contribution low_mass above_mean     side rank
#> 3         0.3333333    FALSE       TRUE positive    1
#> 1         0.3333333    FALSE      FALSE negative    2
#> 2         0.3333333    FALSE      FALSE negative    3
diag_ca$col_top_total
#>                                 point status      mass  distance2    inertia
#> fixed_or_empirical fixed_or_empirical active 0.4863636 0.03707541 0.01803213
#> soil_based                 soil_based active 0.5136364 0.03324273 0.01707467
#>                    inertia_share inertia_retained inertia_selected
#> fixed_or_empirical     0.5136364       0.01803213       0.01803213
#> soil_based             0.4863636       0.01707467       0.01707467
#>                    contribution_selected cos2_retained cos2_selected
#> fixed_or_empirical             0.5136364             1             1
#> soil_based                     0.4863636             1             1
#>                    mean_contribution above_mean_inertia low_mass rank
#> fixed_or_empirical               0.5               TRUE    FALSE    1
#> soil_based                       0.5              FALSE    FALSE    2
diag_ca$cell_top_reference
#>            row             column observed expected pearson_residual
#> 3   Transition fixed_or_empirical       44 34.53182        1.6112275
#> 6   Transition         soil_based       27 36.46818       -1.5678681
#> 1 Dry interior fixed_or_empirical       31 37.45000       -1.0539835
#> 4 Dry interior         soil_based       46 39.55000        1.0256200
#> 2 Humid upland fixed_or_empirical       32 35.01818       -0.5100334
#>   chisq_component     inertia reference_share selected selected_share
#> 3       2.5960541 0.011800246      0.33612414     TRUE     0.33612414
#> 6       2.4582105 0.011173684      0.31827684     TRUE     0.31827684
#> 1       1.1108812 0.005049460      0.14383136     TRUE     0.14383136
#> 4       1.0518963 0.004781347      0.13619430     TRUE     0.13619430
#> 2       0.2601341 0.001182428      0.03368086     TRUE     0.03368086
#>   low_expected rank
#> 3        FALSE    1
#> 6        FALSE    2
#> 1        FALSE    3
#> 4        FALSE    4
#> 2        FALSE    5
```

For an active point with mass $`m_i`$, squared distance $`d_i^2`$ and
principal coordinate $`f_{i\alpha}`$, its inertia is $`m_i d_i^2`$. Its
contribution to axis $`\alpha`$ is $`m_i f_{i\alpha}^2/\lambda_\alpha`$,
while its squared cosine is $`f_{i\alpha}^2/d_i^2`$. The denominator for
the latter is the full squared distance, not just the distance visible
in the retained map. For selected axes $`A`$, the joint contribution is

``` math
\frac{m_i\sum_{\alpha\in A} f_{i\alpha}^2}{\sum_{\alpha\in A}\lambda_\alpha}.
```

All contribution and cos2 columns are fractions. The equal-share
reference $`1/K`$ (where $`K`$ counts active points in that cloud) is
descriptive. A large contribution does not guarantee good
representation; a small mass does not necessarily imply a large
contribution. Rankings do not change the fit or the unfiltered tables.
Supplementary points can have coordinates and cos2 but no active
contribution. The positive or negative side of an axis is relative to
its orientation in this fit.

For each cell, the Pearson component is $`(O-E)^2/E`$. `reference_share`
divides that component by the reference Pearson statistic;
`selected_share` uses only the chosen residual block in subset CA,
without recomputing expected counts. Fractional frequencies describe
geometry and do not by themselves justify count-based inference. Low
expected frequencies and low masses are flags, not tests or recoding
decisions.

**Leitura em português.** `row_points` e `col_points` descrevem massa,
inércia total do ponto e qualidade de representação. `row_top_axes` e
`col_top_axes` ordenam as contribuições por eixo, após os filtros
escolhidos. `cos2_retained` considera todos os eixos disponíveis, e
`cos2_selected`, apenas os solicitados. `cells` apresenta a contribuição
de cada célula ao qui-quadrado de referência. Na CA de subconjuntos,
`selected_share` usa exclusivamente o bloco selecionado. Os limites de
massa e frequência esperada são sinais descritivos; não indicam
significância nem autorizam exclusão automática de categorias.

### Bootstrap uncertainty of contributions

``` r

f <- ca_fit(matrix(c(60,15,10,20,45,15,10,20,65),3),backend="native")
b <- form_boot_metrics(f,B=999,seed=42,top_n=3)
subset(b$summary,metric=="contribution" & dimension==1)
#>    cloud point dimension       metric     estimate sparse threshold   role
#> 1    row  Row1         1 contribution 4.984552e-01  FALSE 0.3333333 active
#> 2    row  Row2         1 contribution 5.351173e-06  FALSE 0.3333333 active
#> 3    row  Row3         1 contribution 5.015395e-01  FALSE 0.3333333 active
#> 16   col  Col1         1 contribution 4.766510e-01  FALSE 0.3333333 active
#> 17   col  Col2         1 contribution 5.285315e-03  FALSE 0.3333333 active
#> 18   col  Col3         1 contribution 5.180637e-01  FALSE 0.3333333 active
#>    n_valid valid_fraction prob_above_reference     upper        lower
#> 1      999              1          0.937937938 0.6468825 2.671175e-01
#> 2      999              1          0.001001001 0.1229124 3.913267e-05
#> 3      999              1          0.922922923 0.6429856 2.582455e-01
#> 16     999              1          0.886886887 0.6469407 2.479873e-01
#> 17     999              1          0.003003003 0.1390221 4.338832e-05
#> 18     999              1          0.951951952 0.6440516 2.983873e-01
#>            se       mean prob_top_n rank_upper rank_lower rank_median
#> 1  0.09946911 0.48692805          1          2          1           2
#> 2  0.03807194 0.02539071          1          3          3           3
#> 3  0.09999872 0.48768124          1          2          1           1
#> 16 0.10970800 0.46653085          1          2          1           2
#> 17 0.04319897 0.03011510          1          3          3           3
#> 18 0.09073158 0.50335406          1          2          1           1
#>    rank_point prob_top_n_without_sparse rank_without_sparse
#> 1           2                         1                   2
#> 2           3                         1                   3
#> 3           1                         1                   1
#> 16          2                         1                   2
#> 17          3                         1                   3
#> 18          1                         1                   1
#>    n_rank_without_sparse_valid n_rank_valid
#> 1                          999          999
#> 2                          999          999
#> 3                          999          999
#> 16                         999          999
#> 17                         999          999
#> 18                         999          999
b$axis_diagnostics
#>   dimension reference_near_tie mean_abs_alignment ambiguous_fraction
#> 1         1              FALSE          0.9802013                  0
#> 2         2              FALSE          0.9789143                  0
b$replicate_log
#>     replicate success error warning
#> 1           1    TRUE  <NA>    <NA>
#> 2           2    TRUE  <NA>    <NA>
#> 3           3    TRUE  <NA>    <NA>
#> 4           4    TRUE  <NA>    <NA>
#> 5           5    TRUE  <NA>    <NA>
#> 6           6    TRUE  <NA>    <NA>
#> 7           7    TRUE  <NA>    <NA>
#> 8           8    TRUE  <NA>    <NA>
#> 9           9    TRUE  <NA>    <NA>
#> 10         10    TRUE  <NA>    <NA>
#> 11         11    TRUE  <NA>    <NA>
#> 12         12    TRUE  <NA>    <NA>
#> 13         13    TRUE  <NA>    <NA>
#> 14         14    TRUE  <NA>    <NA>
#> 15         15    TRUE  <NA>    <NA>
#> 16         16    TRUE  <NA>    <NA>
#> 17         17    TRUE  <NA>    <NA>
#> 18         18    TRUE  <NA>    <NA>
#> 19         19    TRUE  <NA>    <NA>
#> 20         20    TRUE  <NA>    <NA>
#> 21         21    TRUE  <NA>    <NA>
#> 22         22    TRUE  <NA>    <NA>
#> 23         23    TRUE  <NA>    <NA>
#> 24         24    TRUE  <NA>    <NA>
#> 25         25    TRUE  <NA>    <NA>
#> 26         26    TRUE  <NA>    <NA>
#> 27         27    TRUE  <NA>    <NA>
#> 28         28    TRUE  <NA>    <NA>
#> 29         29    TRUE  <NA>    <NA>
#> 30         30    TRUE  <NA>    <NA>
#> 31         31    TRUE  <NA>    <NA>
#> 32         32    TRUE  <NA>    <NA>
#> 33         33    TRUE  <NA>    <NA>
#> 34         34    TRUE  <NA>    <NA>
#> 35         35    TRUE  <NA>    <NA>
#> 36         36    TRUE  <NA>    <NA>
#> 37         37    TRUE  <NA>    <NA>
#> 38         38    TRUE  <NA>    <NA>
#> 39         39    TRUE  <NA>    <NA>
#> 40         40    TRUE  <NA>    <NA>
#> 41         41    TRUE  <NA>    <NA>
#> 42         42    TRUE  <NA>    <NA>
#> 43         43    TRUE  <NA>    <NA>
#> 44         44    TRUE  <NA>    <NA>
#> 45         45    TRUE  <NA>    <NA>
#> 46         46    TRUE  <NA>    <NA>
#> 47         47    TRUE  <NA>    <NA>
#> 48         48    TRUE  <NA>    <NA>
#> 49         49    TRUE  <NA>    <NA>
#> 50         50    TRUE  <NA>    <NA>
#> 51         51    TRUE  <NA>    <NA>
#> 52         52    TRUE  <NA>    <NA>
#> 53         53    TRUE  <NA>    <NA>
#> 54         54    TRUE  <NA>    <NA>
#> 55         55    TRUE  <NA>    <NA>
#> 56         56    TRUE  <NA>    <NA>
#> 57         57    TRUE  <NA>    <NA>
#> 58         58    TRUE  <NA>    <NA>
#> 59         59    TRUE  <NA>    <NA>
#> 60         60    TRUE  <NA>    <NA>
#> 61         61    TRUE  <NA>    <NA>
#> 62         62    TRUE  <NA>    <NA>
#> 63         63    TRUE  <NA>    <NA>
#> 64         64    TRUE  <NA>    <NA>
#> 65         65    TRUE  <NA>    <NA>
#> 66         66    TRUE  <NA>    <NA>
#> 67         67    TRUE  <NA>    <NA>
#> 68         68    TRUE  <NA>    <NA>
#> 69         69    TRUE  <NA>    <NA>
#> 70         70    TRUE  <NA>    <NA>
#> 71         71    TRUE  <NA>    <NA>
#> 72         72    TRUE  <NA>    <NA>
#> 73         73    TRUE  <NA>    <NA>
#> 74         74    TRUE  <NA>    <NA>
#> 75         75    TRUE  <NA>    <NA>
#> 76         76    TRUE  <NA>    <NA>
#> 77         77    TRUE  <NA>    <NA>
#> 78         78    TRUE  <NA>    <NA>
#> 79         79    TRUE  <NA>    <NA>
#> 80         80    TRUE  <NA>    <NA>
#> 81         81    TRUE  <NA>    <NA>
#> 82         82    TRUE  <NA>    <NA>
#> 83         83    TRUE  <NA>    <NA>
#> 84         84    TRUE  <NA>    <NA>
#> 85         85    TRUE  <NA>    <NA>
#> 86         86    TRUE  <NA>    <NA>
#> 87         87    TRUE  <NA>    <NA>
#> 88         88    TRUE  <NA>    <NA>
#> 89         89    TRUE  <NA>    <NA>
#> 90         90    TRUE  <NA>    <NA>
#> 91         91    TRUE  <NA>    <NA>
#> 92         92    TRUE  <NA>    <NA>
#> 93         93    TRUE  <NA>    <NA>
#> 94         94    TRUE  <NA>    <NA>
#> 95         95    TRUE  <NA>    <NA>
#> 96         96    TRUE  <NA>    <NA>
#> 97         97    TRUE  <NA>    <NA>
#> 98         98    TRUE  <NA>    <NA>
#> 99         99    TRUE  <NA>    <NA>
#> 100       100    TRUE  <NA>    <NA>
#> 101       101    TRUE  <NA>    <NA>
#> 102       102    TRUE  <NA>    <NA>
#> 103       103    TRUE  <NA>    <NA>
#> 104       104    TRUE  <NA>    <NA>
#> 105       105    TRUE  <NA>    <NA>
#> 106       106    TRUE  <NA>    <NA>
#> 107       107    TRUE  <NA>    <NA>
#> 108       108    TRUE  <NA>    <NA>
#> 109       109    TRUE  <NA>    <NA>
#> 110       110    TRUE  <NA>    <NA>
#> 111       111    TRUE  <NA>    <NA>
#> 112       112    TRUE  <NA>    <NA>
#> 113       113    TRUE  <NA>    <NA>
#> 114       114    TRUE  <NA>    <NA>
#> 115       115    TRUE  <NA>    <NA>
#> 116       116    TRUE  <NA>    <NA>
#> 117       117    TRUE  <NA>    <NA>
#> 118       118    TRUE  <NA>    <NA>
#> 119       119    TRUE  <NA>    <NA>
#> 120       120    TRUE  <NA>    <NA>
#> 121       121    TRUE  <NA>    <NA>
#> 122       122    TRUE  <NA>    <NA>
#> 123       123    TRUE  <NA>    <NA>
#> 124       124    TRUE  <NA>    <NA>
#> 125       125    TRUE  <NA>    <NA>
#> 126       126    TRUE  <NA>    <NA>
#> 127       127    TRUE  <NA>    <NA>
#> 128       128    TRUE  <NA>    <NA>
#> 129       129    TRUE  <NA>    <NA>
#> 130       130    TRUE  <NA>    <NA>
#> 131       131    TRUE  <NA>    <NA>
#> 132       132    TRUE  <NA>    <NA>
#> 133       133    TRUE  <NA>    <NA>
#> 134       134    TRUE  <NA>    <NA>
#> 135       135    TRUE  <NA>    <NA>
#> 136       136    TRUE  <NA>    <NA>
#> 137       137    TRUE  <NA>    <NA>
#> 138       138    TRUE  <NA>    <NA>
#> 139       139    TRUE  <NA>    <NA>
#> 140       140    TRUE  <NA>    <NA>
#> 141       141    TRUE  <NA>    <NA>
#> 142       142    TRUE  <NA>    <NA>
#> 143       143    TRUE  <NA>    <NA>
#> 144       144    TRUE  <NA>    <NA>
#> 145       145    TRUE  <NA>    <NA>
#> 146       146    TRUE  <NA>    <NA>
#> 147       147    TRUE  <NA>    <NA>
#> 148       148    TRUE  <NA>    <NA>
#> 149       149    TRUE  <NA>    <NA>
#> 150       150    TRUE  <NA>    <NA>
#> 151       151    TRUE  <NA>    <NA>
#> 152       152    TRUE  <NA>    <NA>
#> 153       153    TRUE  <NA>    <NA>
#> 154       154    TRUE  <NA>    <NA>
#> 155       155    TRUE  <NA>    <NA>
#> 156       156    TRUE  <NA>    <NA>
#> 157       157    TRUE  <NA>    <NA>
#> 158       158    TRUE  <NA>    <NA>
#> 159       159    TRUE  <NA>    <NA>
#> 160       160    TRUE  <NA>    <NA>
#> 161       161    TRUE  <NA>    <NA>
#> 162       162    TRUE  <NA>    <NA>
#> 163       163    TRUE  <NA>    <NA>
#> 164       164    TRUE  <NA>    <NA>
#> 165       165    TRUE  <NA>    <NA>
#> 166       166    TRUE  <NA>    <NA>
#> 167       167    TRUE  <NA>    <NA>
#> 168       168    TRUE  <NA>    <NA>
#> 169       169    TRUE  <NA>    <NA>
#> 170       170    TRUE  <NA>    <NA>
#> 171       171    TRUE  <NA>    <NA>
#> 172       172    TRUE  <NA>    <NA>
#> 173       173    TRUE  <NA>    <NA>
#> 174       174    TRUE  <NA>    <NA>
#> 175       175    TRUE  <NA>    <NA>
#> 176       176    TRUE  <NA>    <NA>
#> 177       177    TRUE  <NA>    <NA>
#> 178       178    TRUE  <NA>    <NA>
#> 179       179    TRUE  <NA>    <NA>
#> 180       180    TRUE  <NA>    <NA>
#> 181       181    TRUE  <NA>    <NA>
#> 182       182    TRUE  <NA>    <NA>
#> 183       183    TRUE  <NA>    <NA>
#> 184       184    TRUE  <NA>    <NA>
#> 185       185    TRUE  <NA>    <NA>
#> 186       186    TRUE  <NA>    <NA>
#> 187       187    TRUE  <NA>    <NA>
#> 188       188    TRUE  <NA>    <NA>
#> 189       189    TRUE  <NA>    <NA>
#> 190       190    TRUE  <NA>    <NA>
#> 191       191    TRUE  <NA>    <NA>
#> 192       192    TRUE  <NA>    <NA>
#> 193       193    TRUE  <NA>    <NA>
#> 194       194    TRUE  <NA>    <NA>
#> 195       195    TRUE  <NA>    <NA>
#> 196       196    TRUE  <NA>    <NA>
#> 197       197    TRUE  <NA>    <NA>
#> 198       198    TRUE  <NA>    <NA>
#> 199       199    TRUE  <NA>    <NA>
#> 200       200    TRUE  <NA>    <NA>
#> 201       201    TRUE  <NA>    <NA>
#> 202       202    TRUE  <NA>    <NA>
#> 203       203    TRUE  <NA>    <NA>
#> 204       204    TRUE  <NA>    <NA>
#> 205       205    TRUE  <NA>    <NA>
#> 206       206    TRUE  <NA>    <NA>
#> 207       207    TRUE  <NA>    <NA>
#> 208       208    TRUE  <NA>    <NA>
#> 209       209    TRUE  <NA>    <NA>
#> 210       210    TRUE  <NA>    <NA>
#> 211       211    TRUE  <NA>    <NA>
#> 212       212    TRUE  <NA>    <NA>
#> 213       213    TRUE  <NA>    <NA>
#> 214       214    TRUE  <NA>    <NA>
#> 215       215    TRUE  <NA>    <NA>
#> 216       216    TRUE  <NA>    <NA>
#> 217       217    TRUE  <NA>    <NA>
#> 218       218    TRUE  <NA>    <NA>
#> 219       219    TRUE  <NA>    <NA>
#> 220       220    TRUE  <NA>    <NA>
#> 221       221    TRUE  <NA>    <NA>
#> 222       222    TRUE  <NA>    <NA>
#> 223       223    TRUE  <NA>    <NA>
#> 224       224    TRUE  <NA>    <NA>
#> 225       225    TRUE  <NA>    <NA>
#> 226       226    TRUE  <NA>    <NA>
#> 227       227    TRUE  <NA>    <NA>
#> 228       228    TRUE  <NA>    <NA>
#> 229       229    TRUE  <NA>    <NA>
#> 230       230    TRUE  <NA>    <NA>
#> 231       231    TRUE  <NA>    <NA>
#> 232       232    TRUE  <NA>    <NA>
#> 233       233    TRUE  <NA>    <NA>
#> 234       234    TRUE  <NA>    <NA>
#> 235       235    TRUE  <NA>    <NA>
#> 236       236    TRUE  <NA>    <NA>
#> 237       237    TRUE  <NA>    <NA>
#> 238       238    TRUE  <NA>    <NA>
#> 239       239    TRUE  <NA>    <NA>
#> 240       240    TRUE  <NA>    <NA>
#> 241       241    TRUE  <NA>    <NA>
#> 242       242    TRUE  <NA>    <NA>
#> 243       243    TRUE  <NA>    <NA>
#> 244       244    TRUE  <NA>    <NA>
#> 245       245    TRUE  <NA>    <NA>
#> 246       246    TRUE  <NA>    <NA>
#> 247       247    TRUE  <NA>    <NA>
#> 248       248    TRUE  <NA>    <NA>
#> 249       249    TRUE  <NA>    <NA>
#> 250       250    TRUE  <NA>    <NA>
#> 251       251    TRUE  <NA>    <NA>
#> 252       252    TRUE  <NA>    <NA>
#> 253       253    TRUE  <NA>    <NA>
#> 254       254    TRUE  <NA>    <NA>
#> 255       255    TRUE  <NA>    <NA>
#> 256       256    TRUE  <NA>    <NA>
#> 257       257    TRUE  <NA>    <NA>
#> 258       258    TRUE  <NA>    <NA>
#> 259       259    TRUE  <NA>    <NA>
#> 260       260    TRUE  <NA>    <NA>
#> 261       261    TRUE  <NA>    <NA>
#> 262       262    TRUE  <NA>    <NA>
#> 263       263    TRUE  <NA>    <NA>
#> 264       264    TRUE  <NA>    <NA>
#> 265       265    TRUE  <NA>    <NA>
#> 266       266    TRUE  <NA>    <NA>
#> 267       267    TRUE  <NA>    <NA>
#> 268       268    TRUE  <NA>    <NA>
#> 269       269    TRUE  <NA>    <NA>
#> 270       270    TRUE  <NA>    <NA>
#> 271       271    TRUE  <NA>    <NA>
#> 272       272    TRUE  <NA>    <NA>
#> 273       273    TRUE  <NA>    <NA>
#> 274       274    TRUE  <NA>    <NA>
#> 275       275    TRUE  <NA>    <NA>
#> 276       276    TRUE  <NA>    <NA>
#> 277       277    TRUE  <NA>    <NA>
#> 278       278    TRUE  <NA>    <NA>
#> 279       279    TRUE  <NA>    <NA>
#> 280       280    TRUE  <NA>    <NA>
#> 281       281    TRUE  <NA>    <NA>
#> 282       282    TRUE  <NA>    <NA>
#> 283       283    TRUE  <NA>    <NA>
#> 284       284    TRUE  <NA>    <NA>
#> 285       285    TRUE  <NA>    <NA>
#> 286       286    TRUE  <NA>    <NA>
#> 287       287    TRUE  <NA>    <NA>
#> 288       288    TRUE  <NA>    <NA>
#> 289       289    TRUE  <NA>    <NA>
#> 290       290    TRUE  <NA>    <NA>
#> 291       291    TRUE  <NA>    <NA>
#> 292       292    TRUE  <NA>    <NA>
#> 293       293    TRUE  <NA>    <NA>
#> 294       294    TRUE  <NA>    <NA>
#> 295       295    TRUE  <NA>    <NA>
#> 296       296    TRUE  <NA>    <NA>
#> 297       297    TRUE  <NA>    <NA>
#> 298       298    TRUE  <NA>    <NA>
#> 299       299    TRUE  <NA>    <NA>
#> 300       300    TRUE  <NA>    <NA>
#> 301       301    TRUE  <NA>    <NA>
#> 302       302    TRUE  <NA>    <NA>
#> 303       303    TRUE  <NA>    <NA>
#> 304       304    TRUE  <NA>    <NA>
#> 305       305    TRUE  <NA>    <NA>
#> 306       306    TRUE  <NA>    <NA>
#> 307       307    TRUE  <NA>    <NA>
#> 308       308    TRUE  <NA>    <NA>
#> 309       309    TRUE  <NA>    <NA>
#> 310       310    TRUE  <NA>    <NA>
#> 311       311    TRUE  <NA>    <NA>
#> 312       312    TRUE  <NA>    <NA>
#> 313       313    TRUE  <NA>    <NA>
#> 314       314    TRUE  <NA>    <NA>
#> 315       315    TRUE  <NA>    <NA>
#> 316       316    TRUE  <NA>    <NA>
#> 317       317    TRUE  <NA>    <NA>
#> 318       318    TRUE  <NA>    <NA>
#> 319       319    TRUE  <NA>    <NA>
#> 320       320    TRUE  <NA>    <NA>
#> 321       321    TRUE  <NA>    <NA>
#> 322       322    TRUE  <NA>    <NA>
#> 323       323    TRUE  <NA>    <NA>
#> 324       324    TRUE  <NA>    <NA>
#> 325       325    TRUE  <NA>    <NA>
#> 326       326    TRUE  <NA>    <NA>
#> 327       327    TRUE  <NA>    <NA>
#> 328       328    TRUE  <NA>    <NA>
#> 329       329    TRUE  <NA>    <NA>
#> 330       330    TRUE  <NA>    <NA>
#> 331       331    TRUE  <NA>    <NA>
#> 332       332    TRUE  <NA>    <NA>
#> 333       333    TRUE  <NA>    <NA>
#> 334       334    TRUE  <NA>    <NA>
#> 335       335    TRUE  <NA>    <NA>
#> 336       336    TRUE  <NA>    <NA>
#> 337       337    TRUE  <NA>    <NA>
#> 338       338    TRUE  <NA>    <NA>
#> 339       339    TRUE  <NA>    <NA>
#> 340       340    TRUE  <NA>    <NA>
#> 341       341    TRUE  <NA>    <NA>
#> 342       342    TRUE  <NA>    <NA>
#> 343       343    TRUE  <NA>    <NA>
#> 344       344    TRUE  <NA>    <NA>
#> 345       345    TRUE  <NA>    <NA>
#> 346       346    TRUE  <NA>    <NA>
#> 347       347    TRUE  <NA>    <NA>
#> 348       348    TRUE  <NA>    <NA>
#> 349       349    TRUE  <NA>    <NA>
#> 350       350    TRUE  <NA>    <NA>
#> 351       351    TRUE  <NA>    <NA>
#> 352       352    TRUE  <NA>    <NA>
#> 353       353    TRUE  <NA>    <NA>
#> 354       354    TRUE  <NA>    <NA>
#> 355       355    TRUE  <NA>    <NA>
#> 356       356    TRUE  <NA>    <NA>
#> 357       357    TRUE  <NA>    <NA>
#> 358       358    TRUE  <NA>    <NA>
#> 359       359    TRUE  <NA>    <NA>
#> 360       360    TRUE  <NA>    <NA>
#> 361       361    TRUE  <NA>    <NA>
#> 362       362    TRUE  <NA>    <NA>
#> 363       363    TRUE  <NA>    <NA>
#> 364       364    TRUE  <NA>    <NA>
#> 365       365    TRUE  <NA>    <NA>
#> 366       366    TRUE  <NA>    <NA>
#> 367       367    TRUE  <NA>    <NA>
#> 368       368    TRUE  <NA>    <NA>
#> 369       369    TRUE  <NA>    <NA>
#> 370       370    TRUE  <NA>    <NA>
#> 371       371    TRUE  <NA>    <NA>
#> 372       372    TRUE  <NA>    <NA>
#> 373       373    TRUE  <NA>    <NA>
#> 374       374    TRUE  <NA>    <NA>
#> 375       375    TRUE  <NA>    <NA>
#> 376       376    TRUE  <NA>    <NA>
#> 377       377    TRUE  <NA>    <NA>
#> 378       378    TRUE  <NA>    <NA>
#> 379       379    TRUE  <NA>    <NA>
#> 380       380    TRUE  <NA>    <NA>
#> 381       381    TRUE  <NA>    <NA>
#> 382       382    TRUE  <NA>    <NA>
#> 383       383    TRUE  <NA>    <NA>
#> 384       384    TRUE  <NA>    <NA>
#> 385       385    TRUE  <NA>    <NA>
#> 386       386    TRUE  <NA>    <NA>
#> 387       387    TRUE  <NA>    <NA>
#> 388       388    TRUE  <NA>    <NA>
#> 389       389    TRUE  <NA>    <NA>
#> 390       390    TRUE  <NA>    <NA>
#> 391       391    TRUE  <NA>    <NA>
#> 392       392    TRUE  <NA>    <NA>
#> 393       393    TRUE  <NA>    <NA>
#> 394       394    TRUE  <NA>    <NA>
#> 395       395    TRUE  <NA>    <NA>
#> 396       396    TRUE  <NA>    <NA>
#> 397       397    TRUE  <NA>    <NA>
#> 398       398    TRUE  <NA>    <NA>
#> 399       399    TRUE  <NA>    <NA>
#> 400       400    TRUE  <NA>    <NA>
#> 401       401    TRUE  <NA>    <NA>
#> 402       402    TRUE  <NA>    <NA>
#> 403       403    TRUE  <NA>    <NA>
#> 404       404    TRUE  <NA>    <NA>
#> 405       405    TRUE  <NA>    <NA>
#> 406       406    TRUE  <NA>    <NA>
#> 407       407    TRUE  <NA>    <NA>
#> 408       408    TRUE  <NA>    <NA>
#> 409       409    TRUE  <NA>    <NA>
#> 410       410    TRUE  <NA>    <NA>
#> 411       411    TRUE  <NA>    <NA>
#> 412       412    TRUE  <NA>    <NA>
#> 413       413    TRUE  <NA>    <NA>
#> 414       414    TRUE  <NA>    <NA>
#> 415       415    TRUE  <NA>    <NA>
#> 416       416    TRUE  <NA>    <NA>
#> 417       417    TRUE  <NA>    <NA>
#> 418       418    TRUE  <NA>    <NA>
#> 419       419    TRUE  <NA>    <NA>
#> 420       420    TRUE  <NA>    <NA>
#> 421       421    TRUE  <NA>    <NA>
#> 422       422    TRUE  <NA>    <NA>
#> 423       423    TRUE  <NA>    <NA>
#> 424       424    TRUE  <NA>    <NA>
#> 425       425    TRUE  <NA>    <NA>
#> 426       426    TRUE  <NA>    <NA>
#> 427       427    TRUE  <NA>    <NA>
#> 428       428    TRUE  <NA>    <NA>
#> 429       429    TRUE  <NA>    <NA>
#> 430       430    TRUE  <NA>    <NA>
#> 431       431    TRUE  <NA>    <NA>
#> 432       432    TRUE  <NA>    <NA>
#> 433       433    TRUE  <NA>    <NA>
#> 434       434    TRUE  <NA>    <NA>
#> 435       435    TRUE  <NA>    <NA>
#> 436       436    TRUE  <NA>    <NA>
#> 437       437    TRUE  <NA>    <NA>
#> 438       438    TRUE  <NA>    <NA>
#> 439       439    TRUE  <NA>    <NA>
#> 440       440    TRUE  <NA>    <NA>
#> 441       441    TRUE  <NA>    <NA>
#> 442       442    TRUE  <NA>    <NA>
#> 443       443    TRUE  <NA>    <NA>
#> 444       444    TRUE  <NA>    <NA>
#> 445       445    TRUE  <NA>    <NA>
#> 446       446    TRUE  <NA>    <NA>
#> 447       447    TRUE  <NA>    <NA>
#> 448       448    TRUE  <NA>    <NA>
#> 449       449    TRUE  <NA>    <NA>
#> 450       450    TRUE  <NA>    <NA>
#> 451       451    TRUE  <NA>    <NA>
#> 452       452    TRUE  <NA>    <NA>
#> 453       453    TRUE  <NA>    <NA>
#> 454       454    TRUE  <NA>    <NA>
#> 455       455    TRUE  <NA>    <NA>
#> 456       456    TRUE  <NA>    <NA>
#> 457       457    TRUE  <NA>    <NA>
#> 458       458    TRUE  <NA>    <NA>
#> 459       459    TRUE  <NA>    <NA>
#> 460       460    TRUE  <NA>    <NA>
#> 461       461    TRUE  <NA>    <NA>
#> 462       462    TRUE  <NA>    <NA>
#> 463       463    TRUE  <NA>    <NA>
#> 464       464    TRUE  <NA>    <NA>
#> 465       465    TRUE  <NA>    <NA>
#> 466       466    TRUE  <NA>    <NA>
#> 467       467    TRUE  <NA>    <NA>
#> 468       468    TRUE  <NA>    <NA>
#> 469       469    TRUE  <NA>    <NA>
#> 470       470    TRUE  <NA>    <NA>
#> 471       471    TRUE  <NA>    <NA>
#> 472       472    TRUE  <NA>    <NA>
#> 473       473    TRUE  <NA>    <NA>
#> 474       474    TRUE  <NA>    <NA>
#> 475       475    TRUE  <NA>    <NA>
#> 476       476    TRUE  <NA>    <NA>
#> 477       477    TRUE  <NA>    <NA>
#> 478       478    TRUE  <NA>    <NA>
#> 479       479    TRUE  <NA>    <NA>
#> 480       480    TRUE  <NA>    <NA>
#> 481       481    TRUE  <NA>    <NA>
#> 482       482    TRUE  <NA>    <NA>
#> 483       483    TRUE  <NA>    <NA>
#> 484       484    TRUE  <NA>    <NA>
#> 485       485    TRUE  <NA>    <NA>
#> 486       486    TRUE  <NA>    <NA>
#> 487       487    TRUE  <NA>    <NA>
#> 488       488    TRUE  <NA>    <NA>
#> 489       489    TRUE  <NA>    <NA>
#> 490       490    TRUE  <NA>    <NA>
#> 491       491    TRUE  <NA>    <NA>
#> 492       492    TRUE  <NA>    <NA>
#> 493       493    TRUE  <NA>    <NA>
#> 494       494    TRUE  <NA>    <NA>
#> 495       495    TRUE  <NA>    <NA>
#> 496       496    TRUE  <NA>    <NA>
#> 497       497    TRUE  <NA>    <NA>
#> 498       498    TRUE  <NA>    <NA>
#> 499       499    TRUE  <NA>    <NA>
#> 500       500    TRUE  <NA>    <NA>
#> 501       501    TRUE  <NA>    <NA>
#> 502       502    TRUE  <NA>    <NA>
#> 503       503    TRUE  <NA>    <NA>
#> 504       504    TRUE  <NA>    <NA>
#> 505       505    TRUE  <NA>    <NA>
#> 506       506    TRUE  <NA>    <NA>
#> 507       507    TRUE  <NA>    <NA>
#> 508       508    TRUE  <NA>    <NA>
#> 509       509    TRUE  <NA>    <NA>
#> 510       510    TRUE  <NA>    <NA>
#> 511       511    TRUE  <NA>    <NA>
#> 512       512    TRUE  <NA>    <NA>
#> 513       513    TRUE  <NA>    <NA>
#> 514       514    TRUE  <NA>    <NA>
#> 515       515    TRUE  <NA>    <NA>
#> 516       516    TRUE  <NA>    <NA>
#> 517       517    TRUE  <NA>    <NA>
#> 518       518    TRUE  <NA>    <NA>
#> 519       519    TRUE  <NA>    <NA>
#> 520       520    TRUE  <NA>    <NA>
#> 521       521    TRUE  <NA>    <NA>
#> 522       522    TRUE  <NA>    <NA>
#> 523       523    TRUE  <NA>    <NA>
#> 524       524    TRUE  <NA>    <NA>
#> 525       525    TRUE  <NA>    <NA>
#> 526       526    TRUE  <NA>    <NA>
#> 527       527    TRUE  <NA>    <NA>
#> 528       528    TRUE  <NA>    <NA>
#> 529       529    TRUE  <NA>    <NA>
#> 530       530    TRUE  <NA>    <NA>
#> 531       531    TRUE  <NA>    <NA>
#> 532       532    TRUE  <NA>    <NA>
#> 533       533    TRUE  <NA>    <NA>
#> 534       534    TRUE  <NA>    <NA>
#> 535       535    TRUE  <NA>    <NA>
#> 536       536    TRUE  <NA>    <NA>
#> 537       537    TRUE  <NA>    <NA>
#> 538       538    TRUE  <NA>    <NA>
#> 539       539    TRUE  <NA>    <NA>
#> 540       540    TRUE  <NA>    <NA>
#> 541       541    TRUE  <NA>    <NA>
#> 542       542    TRUE  <NA>    <NA>
#> 543       543    TRUE  <NA>    <NA>
#> 544       544    TRUE  <NA>    <NA>
#> 545       545    TRUE  <NA>    <NA>
#> 546       546    TRUE  <NA>    <NA>
#> 547       547    TRUE  <NA>    <NA>
#> 548       548    TRUE  <NA>    <NA>
#> 549       549    TRUE  <NA>    <NA>
#> 550       550    TRUE  <NA>    <NA>
#> 551       551    TRUE  <NA>    <NA>
#> 552       552    TRUE  <NA>    <NA>
#> 553       553    TRUE  <NA>    <NA>
#> 554       554    TRUE  <NA>    <NA>
#> 555       555    TRUE  <NA>    <NA>
#> 556       556    TRUE  <NA>    <NA>
#> 557       557    TRUE  <NA>    <NA>
#> 558       558    TRUE  <NA>    <NA>
#> 559       559    TRUE  <NA>    <NA>
#> 560       560    TRUE  <NA>    <NA>
#> 561       561    TRUE  <NA>    <NA>
#> 562       562    TRUE  <NA>    <NA>
#> 563       563    TRUE  <NA>    <NA>
#> 564       564    TRUE  <NA>    <NA>
#> 565       565    TRUE  <NA>    <NA>
#> 566       566    TRUE  <NA>    <NA>
#> 567       567    TRUE  <NA>    <NA>
#> 568       568    TRUE  <NA>    <NA>
#> 569       569    TRUE  <NA>    <NA>
#> 570       570    TRUE  <NA>    <NA>
#> 571       571    TRUE  <NA>    <NA>
#> 572       572    TRUE  <NA>    <NA>
#> 573       573    TRUE  <NA>    <NA>
#> 574       574    TRUE  <NA>    <NA>
#> 575       575    TRUE  <NA>    <NA>
#> 576       576    TRUE  <NA>    <NA>
#> 577       577    TRUE  <NA>    <NA>
#> 578       578    TRUE  <NA>    <NA>
#> 579       579    TRUE  <NA>    <NA>
#> 580       580    TRUE  <NA>    <NA>
#> 581       581    TRUE  <NA>    <NA>
#> 582       582    TRUE  <NA>    <NA>
#> 583       583    TRUE  <NA>    <NA>
#> 584       584    TRUE  <NA>    <NA>
#> 585       585    TRUE  <NA>    <NA>
#> 586       586    TRUE  <NA>    <NA>
#> 587       587    TRUE  <NA>    <NA>
#> 588       588    TRUE  <NA>    <NA>
#> 589       589    TRUE  <NA>    <NA>
#> 590       590    TRUE  <NA>    <NA>
#> 591       591    TRUE  <NA>    <NA>
#> 592       592    TRUE  <NA>    <NA>
#> 593       593    TRUE  <NA>    <NA>
#> 594       594    TRUE  <NA>    <NA>
#> 595       595    TRUE  <NA>    <NA>
#> 596       596    TRUE  <NA>    <NA>
#> 597       597    TRUE  <NA>    <NA>
#> 598       598    TRUE  <NA>    <NA>
#> 599       599    TRUE  <NA>    <NA>
#> 600       600    TRUE  <NA>    <NA>
#> 601       601    TRUE  <NA>    <NA>
#> 602       602    TRUE  <NA>    <NA>
#> 603       603    TRUE  <NA>    <NA>
#> 604       604    TRUE  <NA>    <NA>
#> 605       605    TRUE  <NA>    <NA>
#> 606       606    TRUE  <NA>    <NA>
#> 607       607    TRUE  <NA>    <NA>
#> 608       608    TRUE  <NA>    <NA>
#> 609       609    TRUE  <NA>    <NA>
#> 610       610    TRUE  <NA>    <NA>
#> 611       611    TRUE  <NA>    <NA>
#> 612       612    TRUE  <NA>    <NA>
#> 613       613    TRUE  <NA>    <NA>
#> 614       614    TRUE  <NA>    <NA>
#> 615       615    TRUE  <NA>    <NA>
#> 616       616    TRUE  <NA>    <NA>
#> 617       617    TRUE  <NA>    <NA>
#> 618       618    TRUE  <NA>    <NA>
#> 619       619    TRUE  <NA>    <NA>
#> 620       620    TRUE  <NA>    <NA>
#> 621       621    TRUE  <NA>    <NA>
#> 622       622    TRUE  <NA>    <NA>
#> 623       623    TRUE  <NA>    <NA>
#> 624       624    TRUE  <NA>    <NA>
#> 625       625    TRUE  <NA>    <NA>
#> 626       626    TRUE  <NA>    <NA>
#> 627       627    TRUE  <NA>    <NA>
#> 628       628    TRUE  <NA>    <NA>
#> 629       629    TRUE  <NA>    <NA>
#> 630       630    TRUE  <NA>    <NA>
#> 631       631    TRUE  <NA>    <NA>
#> 632       632    TRUE  <NA>    <NA>
#> 633       633    TRUE  <NA>    <NA>
#> 634       634    TRUE  <NA>    <NA>
#> 635       635    TRUE  <NA>    <NA>
#> 636       636    TRUE  <NA>    <NA>
#> 637       637    TRUE  <NA>    <NA>
#> 638       638    TRUE  <NA>    <NA>
#> 639       639    TRUE  <NA>    <NA>
#> 640       640    TRUE  <NA>    <NA>
#> 641       641    TRUE  <NA>    <NA>
#> 642       642    TRUE  <NA>    <NA>
#> 643       643    TRUE  <NA>    <NA>
#> 644       644    TRUE  <NA>    <NA>
#> 645       645    TRUE  <NA>    <NA>
#> 646       646    TRUE  <NA>    <NA>
#> 647       647    TRUE  <NA>    <NA>
#> 648       648    TRUE  <NA>    <NA>
#> 649       649    TRUE  <NA>    <NA>
#> 650       650    TRUE  <NA>    <NA>
#> 651       651    TRUE  <NA>    <NA>
#> 652       652    TRUE  <NA>    <NA>
#> 653       653    TRUE  <NA>    <NA>
#> 654       654    TRUE  <NA>    <NA>
#> 655       655    TRUE  <NA>    <NA>
#> 656       656    TRUE  <NA>    <NA>
#> 657       657    TRUE  <NA>    <NA>
#> 658       658    TRUE  <NA>    <NA>
#> 659       659    TRUE  <NA>    <NA>
#> 660       660    TRUE  <NA>    <NA>
#> 661       661    TRUE  <NA>    <NA>
#> 662       662    TRUE  <NA>    <NA>
#> 663       663    TRUE  <NA>    <NA>
#> 664       664    TRUE  <NA>    <NA>
#> 665       665    TRUE  <NA>    <NA>
#> 666       666    TRUE  <NA>    <NA>
#> 667       667    TRUE  <NA>    <NA>
#> 668       668    TRUE  <NA>    <NA>
#> 669       669    TRUE  <NA>    <NA>
#> 670       670    TRUE  <NA>    <NA>
#> 671       671    TRUE  <NA>    <NA>
#> 672       672    TRUE  <NA>    <NA>
#> 673       673    TRUE  <NA>    <NA>
#> 674       674    TRUE  <NA>    <NA>
#> 675       675    TRUE  <NA>    <NA>
#> 676       676    TRUE  <NA>    <NA>
#> 677       677    TRUE  <NA>    <NA>
#> 678       678    TRUE  <NA>    <NA>
#> 679       679    TRUE  <NA>    <NA>
#> 680       680    TRUE  <NA>    <NA>
#> 681       681    TRUE  <NA>    <NA>
#> 682       682    TRUE  <NA>    <NA>
#> 683       683    TRUE  <NA>    <NA>
#> 684       684    TRUE  <NA>    <NA>
#> 685       685    TRUE  <NA>    <NA>
#> 686       686    TRUE  <NA>    <NA>
#> 687       687    TRUE  <NA>    <NA>
#> 688       688    TRUE  <NA>    <NA>
#> 689       689    TRUE  <NA>    <NA>
#> 690       690    TRUE  <NA>    <NA>
#> 691       691    TRUE  <NA>    <NA>
#> 692       692    TRUE  <NA>    <NA>
#> 693       693    TRUE  <NA>    <NA>
#> 694       694    TRUE  <NA>    <NA>
#> 695       695    TRUE  <NA>    <NA>
#> 696       696    TRUE  <NA>    <NA>
#> 697       697    TRUE  <NA>    <NA>
#> 698       698    TRUE  <NA>    <NA>
#> 699       699    TRUE  <NA>    <NA>
#> 700       700    TRUE  <NA>    <NA>
#> 701       701    TRUE  <NA>    <NA>
#> 702       702    TRUE  <NA>    <NA>
#> 703       703    TRUE  <NA>    <NA>
#> 704       704    TRUE  <NA>    <NA>
#> 705       705    TRUE  <NA>    <NA>
#> 706       706    TRUE  <NA>    <NA>
#> 707       707    TRUE  <NA>    <NA>
#> 708       708    TRUE  <NA>    <NA>
#> 709       709    TRUE  <NA>    <NA>
#> 710       710    TRUE  <NA>    <NA>
#> 711       711    TRUE  <NA>    <NA>
#> 712       712    TRUE  <NA>    <NA>
#> 713       713    TRUE  <NA>    <NA>
#> 714       714    TRUE  <NA>    <NA>
#> 715       715    TRUE  <NA>    <NA>
#> 716       716    TRUE  <NA>    <NA>
#> 717       717    TRUE  <NA>    <NA>
#> 718       718    TRUE  <NA>    <NA>
#> 719       719    TRUE  <NA>    <NA>
#> 720       720    TRUE  <NA>    <NA>
#> 721       721    TRUE  <NA>    <NA>
#> 722       722    TRUE  <NA>    <NA>
#> 723       723    TRUE  <NA>    <NA>
#> 724       724    TRUE  <NA>    <NA>
#> 725       725    TRUE  <NA>    <NA>
#> 726       726    TRUE  <NA>    <NA>
#> 727       727    TRUE  <NA>    <NA>
#> 728       728    TRUE  <NA>    <NA>
#> 729       729    TRUE  <NA>    <NA>
#> 730       730    TRUE  <NA>    <NA>
#> 731       731    TRUE  <NA>    <NA>
#> 732       732    TRUE  <NA>    <NA>
#> 733       733    TRUE  <NA>    <NA>
#> 734       734    TRUE  <NA>    <NA>
#> 735       735    TRUE  <NA>    <NA>
#> 736       736    TRUE  <NA>    <NA>
#> 737       737    TRUE  <NA>    <NA>
#> 738       738    TRUE  <NA>    <NA>
#> 739       739    TRUE  <NA>    <NA>
#> 740       740    TRUE  <NA>    <NA>
#> 741       741    TRUE  <NA>    <NA>
#> 742       742    TRUE  <NA>    <NA>
#> 743       743    TRUE  <NA>    <NA>
#> 744       744    TRUE  <NA>    <NA>
#> 745       745    TRUE  <NA>    <NA>
#> 746       746    TRUE  <NA>    <NA>
#> 747       747    TRUE  <NA>    <NA>
#> 748       748    TRUE  <NA>    <NA>
#> 749       749    TRUE  <NA>    <NA>
#> 750       750    TRUE  <NA>    <NA>
#> 751       751    TRUE  <NA>    <NA>
#> 752       752    TRUE  <NA>    <NA>
#> 753       753    TRUE  <NA>    <NA>
#> 754       754    TRUE  <NA>    <NA>
#> 755       755    TRUE  <NA>    <NA>
#> 756       756    TRUE  <NA>    <NA>
#> 757       757    TRUE  <NA>    <NA>
#> 758       758    TRUE  <NA>    <NA>
#> 759       759    TRUE  <NA>    <NA>
#> 760       760    TRUE  <NA>    <NA>
#> 761       761    TRUE  <NA>    <NA>
#> 762       762    TRUE  <NA>    <NA>
#> 763       763    TRUE  <NA>    <NA>
#> 764       764    TRUE  <NA>    <NA>
#> 765       765    TRUE  <NA>    <NA>
#> 766       766    TRUE  <NA>    <NA>
#> 767       767    TRUE  <NA>    <NA>
#> 768       768    TRUE  <NA>    <NA>
#> 769       769    TRUE  <NA>    <NA>
#> 770       770    TRUE  <NA>    <NA>
#> 771       771    TRUE  <NA>    <NA>
#> 772       772    TRUE  <NA>    <NA>
#> 773       773    TRUE  <NA>    <NA>
#> 774       774    TRUE  <NA>    <NA>
#> 775       775    TRUE  <NA>    <NA>
#> 776       776    TRUE  <NA>    <NA>
#> 777       777    TRUE  <NA>    <NA>
#> 778       778    TRUE  <NA>    <NA>
#> 779       779    TRUE  <NA>    <NA>
#> 780       780    TRUE  <NA>    <NA>
#> 781       781    TRUE  <NA>    <NA>
#> 782       782    TRUE  <NA>    <NA>
#> 783       783    TRUE  <NA>    <NA>
#> 784       784    TRUE  <NA>    <NA>
#> 785       785    TRUE  <NA>    <NA>
#> 786       786    TRUE  <NA>    <NA>
#> 787       787    TRUE  <NA>    <NA>
#> 788       788    TRUE  <NA>    <NA>
#> 789       789    TRUE  <NA>    <NA>
#> 790       790    TRUE  <NA>    <NA>
#> 791       791    TRUE  <NA>    <NA>
#> 792       792    TRUE  <NA>    <NA>
#> 793       793    TRUE  <NA>    <NA>
#> 794       794    TRUE  <NA>    <NA>
#> 795       795    TRUE  <NA>    <NA>
#> 796       796    TRUE  <NA>    <NA>
#> 797       797    TRUE  <NA>    <NA>
#> 798       798    TRUE  <NA>    <NA>
#> 799       799    TRUE  <NA>    <NA>
#> 800       800    TRUE  <NA>    <NA>
#> 801       801    TRUE  <NA>    <NA>
#> 802       802    TRUE  <NA>    <NA>
#> 803       803    TRUE  <NA>    <NA>
#> 804       804    TRUE  <NA>    <NA>
#> 805       805    TRUE  <NA>    <NA>
#> 806       806    TRUE  <NA>    <NA>
#> 807       807    TRUE  <NA>    <NA>
#> 808       808    TRUE  <NA>    <NA>
#> 809       809    TRUE  <NA>    <NA>
#> 810       810    TRUE  <NA>    <NA>
#> 811       811    TRUE  <NA>    <NA>
#> 812       812    TRUE  <NA>    <NA>
#> 813       813    TRUE  <NA>    <NA>
#> 814       814    TRUE  <NA>    <NA>
#> 815       815    TRUE  <NA>    <NA>
#> 816       816    TRUE  <NA>    <NA>
#> 817       817    TRUE  <NA>    <NA>
#> 818       818    TRUE  <NA>    <NA>
#> 819       819    TRUE  <NA>    <NA>
#> 820       820    TRUE  <NA>    <NA>
#> 821       821    TRUE  <NA>    <NA>
#> 822       822    TRUE  <NA>    <NA>
#> 823       823    TRUE  <NA>    <NA>
#> 824       824    TRUE  <NA>    <NA>
#> 825       825    TRUE  <NA>    <NA>
#> 826       826    TRUE  <NA>    <NA>
#> 827       827    TRUE  <NA>    <NA>
#> 828       828    TRUE  <NA>    <NA>
#> 829       829    TRUE  <NA>    <NA>
#> 830       830    TRUE  <NA>    <NA>
#> 831       831    TRUE  <NA>    <NA>
#> 832       832    TRUE  <NA>    <NA>
#> 833       833    TRUE  <NA>    <NA>
#> 834       834    TRUE  <NA>    <NA>
#> 835       835    TRUE  <NA>    <NA>
#> 836       836    TRUE  <NA>    <NA>
#> 837       837    TRUE  <NA>    <NA>
#> 838       838    TRUE  <NA>    <NA>
#> 839       839    TRUE  <NA>    <NA>
#> 840       840    TRUE  <NA>    <NA>
#> 841       841    TRUE  <NA>    <NA>
#> 842       842    TRUE  <NA>    <NA>
#> 843       843    TRUE  <NA>    <NA>
#> 844       844    TRUE  <NA>    <NA>
#> 845       845    TRUE  <NA>    <NA>
#> 846       846    TRUE  <NA>    <NA>
#> 847       847    TRUE  <NA>    <NA>
#> 848       848    TRUE  <NA>    <NA>
#> 849       849    TRUE  <NA>    <NA>
#> 850       850    TRUE  <NA>    <NA>
#> 851       851    TRUE  <NA>    <NA>
#> 852       852    TRUE  <NA>    <NA>
#> 853       853    TRUE  <NA>    <NA>
#> 854       854    TRUE  <NA>    <NA>
#> 855       855    TRUE  <NA>    <NA>
#> 856       856    TRUE  <NA>    <NA>
#> 857       857    TRUE  <NA>    <NA>
#> 858       858    TRUE  <NA>    <NA>
#> 859       859    TRUE  <NA>    <NA>
#> 860       860    TRUE  <NA>    <NA>
#> 861       861    TRUE  <NA>    <NA>
#> 862       862    TRUE  <NA>    <NA>
#> 863       863    TRUE  <NA>    <NA>
#> 864       864    TRUE  <NA>    <NA>
#> 865       865    TRUE  <NA>    <NA>
#> 866       866    TRUE  <NA>    <NA>
#> 867       867    TRUE  <NA>    <NA>
#> 868       868    TRUE  <NA>    <NA>
#> 869       869    TRUE  <NA>    <NA>
#> 870       870    TRUE  <NA>    <NA>
#> 871       871    TRUE  <NA>    <NA>
#> 872       872    TRUE  <NA>    <NA>
#> 873       873    TRUE  <NA>    <NA>
#> 874       874    TRUE  <NA>    <NA>
#> 875       875    TRUE  <NA>    <NA>
#> 876       876    TRUE  <NA>    <NA>
#> 877       877    TRUE  <NA>    <NA>
#> 878       878    TRUE  <NA>    <NA>
#> 879       879    TRUE  <NA>    <NA>
#> 880       880    TRUE  <NA>    <NA>
#> 881       881    TRUE  <NA>    <NA>
#> 882       882    TRUE  <NA>    <NA>
#> 883       883    TRUE  <NA>    <NA>
#> 884       884    TRUE  <NA>    <NA>
#> 885       885    TRUE  <NA>    <NA>
#> 886       886    TRUE  <NA>    <NA>
#> 887       887    TRUE  <NA>    <NA>
#> 888       888    TRUE  <NA>    <NA>
#> 889       889    TRUE  <NA>    <NA>
#> 890       890    TRUE  <NA>    <NA>
#> 891       891    TRUE  <NA>    <NA>
#> 892       892    TRUE  <NA>    <NA>
#> 893       893    TRUE  <NA>    <NA>
#> 894       894    TRUE  <NA>    <NA>
#> 895       895    TRUE  <NA>    <NA>
#> 896       896    TRUE  <NA>    <NA>
#> 897       897    TRUE  <NA>    <NA>
#> 898       898    TRUE  <NA>    <NA>
#> 899       899    TRUE  <NA>    <NA>
#> 900       900    TRUE  <NA>    <NA>
#> 901       901    TRUE  <NA>    <NA>
#> 902       902    TRUE  <NA>    <NA>
#> 903       903    TRUE  <NA>    <NA>
#> 904       904    TRUE  <NA>    <NA>
#> 905       905    TRUE  <NA>    <NA>
#> 906       906    TRUE  <NA>    <NA>
#> 907       907    TRUE  <NA>    <NA>
#> 908       908    TRUE  <NA>    <NA>
#> 909       909    TRUE  <NA>    <NA>
#> 910       910    TRUE  <NA>    <NA>
#> 911       911    TRUE  <NA>    <NA>
#> 912       912    TRUE  <NA>    <NA>
#> 913       913    TRUE  <NA>    <NA>
#> 914       914    TRUE  <NA>    <NA>
#> 915       915    TRUE  <NA>    <NA>
#> 916       916    TRUE  <NA>    <NA>
#> 917       917    TRUE  <NA>    <NA>
#> 918       918    TRUE  <NA>    <NA>
#> 919       919    TRUE  <NA>    <NA>
#> 920       920    TRUE  <NA>    <NA>
#> 921       921    TRUE  <NA>    <NA>
#> 922       922    TRUE  <NA>    <NA>
#> 923       923    TRUE  <NA>    <NA>
#> 924       924    TRUE  <NA>    <NA>
#> 925       925    TRUE  <NA>    <NA>
#> 926       926    TRUE  <NA>    <NA>
#> 927       927    TRUE  <NA>    <NA>
#> 928       928    TRUE  <NA>    <NA>
#> 929       929    TRUE  <NA>    <NA>
#> 930       930    TRUE  <NA>    <NA>
#> 931       931    TRUE  <NA>    <NA>
#> 932       932    TRUE  <NA>    <NA>
#> 933       933    TRUE  <NA>    <NA>
#> 934       934    TRUE  <NA>    <NA>
#> 935       935    TRUE  <NA>    <NA>
#> 936       936    TRUE  <NA>    <NA>
#> 937       937    TRUE  <NA>    <NA>
#> 938       938    TRUE  <NA>    <NA>
#> 939       939    TRUE  <NA>    <NA>
#> 940       940    TRUE  <NA>    <NA>
#> 941       941    TRUE  <NA>    <NA>
#> 942       942    TRUE  <NA>    <NA>
#> 943       943    TRUE  <NA>    <NA>
#> 944       944    TRUE  <NA>    <NA>
#> 945       945    TRUE  <NA>    <NA>
#> 946       946    TRUE  <NA>    <NA>
#> 947       947    TRUE  <NA>    <NA>
#> 948       948    TRUE  <NA>    <NA>
#> 949       949    TRUE  <NA>    <NA>
#> 950       950    TRUE  <NA>    <NA>
#> 951       951    TRUE  <NA>    <NA>
#> 952       952    TRUE  <NA>    <NA>
#> 953       953    TRUE  <NA>    <NA>
#> 954       954    TRUE  <NA>    <NA>
#> 955       955    TRUE  <NA>    <NA>
#> 956       956    TRUE  <NA>    <NA>
#> 957       957    TRUE  <NA>    <NA>
#> 958       958    TRUE  <NA>    <NA>
#> 959       959    TRUE  <NA>    <NA>
#> 960       960    TRUE  <NA>    <NA>
#> 961       961    TRUE  <NA>    <NA>
#> 962       962    TRUE  <NA>    <NA>
#> 963       963    TRUE  <NA>    <NA>
#> 964       964    TRUE  <NA>    <NA>
#> 965       965    TRUE  <NA>    <NA>
#> 966       966    TRUE  <NA>    <NA>
#> 967       967    TRUE  <NA>    <NA>
#> 968       968    TRUE  <NA>    <NA>
#> 969       969    TRUE  <NA>    <NA>
#> 970       970    TRUE  <NA>    <NA>
#> 971       971    TRUE  <NA>    <NA>
#> 972       972    TRUE  <NA>    <NA>
#> 973       973    TRUE  <NA>    <NA>
#> 974       974    TRUE  <NA>    <NA>
#> 975       975    TRUE  <NA>    <NA>
#> 976       976    TRUE  <NA>    <NA>
#> 977       977    TRUE  <NA>    <NA>
#> 978       978    TRUE  <NA>    <NA>
#> 979       979    TRUE  <NA>    <NA>
#> 980       980    TRUE  <NA>    <NA>
#> 981       981    TRUE  <NA>    <NA>
#> 982       982    TRUE  <NA>    <NA>
#> 983       983    TRUE  <NA>    <NA>
#> 984       984    TRUE  <NA>    <NA>
#> 985       985    TRUE  <NA>    <NA>
#> 986       986    TRUE  <NA>    <NA>
#> 987       987    TRUE  <NA>    <NA>
#> 988       988    TRUE  <NA>    <NA>
#> 989       989    TRUE  <NA>    <NA>
#> 990       990    TRUE  <NA>    <NA>
#> 991       991    TRUE  <NA>    <NA>
#> 992       992    TRUE  <NA>    <NA>
#> 993       993    TRUE  <NA>    <NA>
#> 994       994    TRUE  <NA>    <NA>
#> 995       995    TRUE  <NA>    <NA>
#> 996       996    TRUE  <NA>    <NA>
#> 997       997    TRUE  <NA>    <NA>
#> 998       998    TRUE  <NA>    <NA>
#> 999       999    TRUE  <NA>    <NA>
```

These total refits estimate ordered-axis contributions before any
Procrustes rotation. A conditional percentile interval is reported only
when the metric has enough valid draws. Ranking frequencies are not
significance levels. Compare the full ranking with the ranking omitting
reference-flagged rare points; the latter is a display sensitivity
analysis, not a refitted CA.

**Em português.** Os reajustes totais permitem comparar a estimativa
pontual, o intervalo percentil e a frequência de presença entre os
maiores contribuidores. Consulte também as falhas e a estabilidade dos
eixos. A exclusão de pontos raros do ranking não altera a geometria
ajustada.

### Publication graphics

``` r

f <- ca_fit(matrix(c(52,12,8,4,11,46,13,7,7,9,48,13,4,8,12,39),4,
  dimnames=list(LETTERS[1:4],letters[1:4])),backend="native",nd=3)
form_plot_ca(f,"scree")
form_plot_ca(f,"rowprincipal",language="pt-BR",top_n=5,repel=TRUE)
p <- form_plot_ca(f,"contribution_biplot",language="pt-BR")
form_plot_ca(f,"contribution",axes=1:3,style="lollipop",top_n=5)
form_plot_ca(f,"cos2_heatmap",axes=1:3)
form_plot_ca(f,"residual")
form_plot_ca(f,"cell_contribution")
b <- ca_stability(f,B=999,seed=42,nd=3)
form_plot_ca(b,"regions",axes=c(1,3))
form_export_figure(p,"ca-biplot.pdf")
form_export_figure(p,"ca-biplot.tiff",dpi=600)
```

Symmetric maps show both clouds in principal coordinates. Asymmetric
maps show one cloud in principal coordinates and the other in standard
coordinates. The contribution biplot uses standard coordinates
multiplied by the square root of mass for the second cloud; their
squares equal axis contributions. Do not interpret distances between
clouds as chi-square distances. The plots use equal aspect ratios and
keep label selection separate from model fitting. Native bootstrap
regions are approximate dispersion ellipses conditional on successful
draws. The full spectrum is used for scree plots. Alternate text and
precise plot data are attached to the editable ggplot object.

**Em português.** Os mapas simétricos, assimétricos e de contribuição
usam escalas distintas e explicitadas nas legendas. A seleção de rótulos
não exclui pontos do ajuste. O gráfico de contribuições inclui a
referência de participação média, que não é um teste de significância.
As elipses bootstrap representam dispersão aproximada e não têm
cobertura calibrada. A exportação PDF e SVG é vetorial; PNG e TIFF
permitem controlar a resolução. Use painéis ou mapas separados de pares
de eixos para examinar dimensões adicionais.

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.
