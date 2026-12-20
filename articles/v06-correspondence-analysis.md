# Correspondence Analysis in Practice: Profiles, Inertia, Contributions, Stability, and Interpretation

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
solution when the backend supports supplementary points.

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

A subset analysis answers a new focused geometric question. It should
not be presented as if the omitted categories never existed in the
original survey.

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

The permutation procedure asks whether observed inertia/dimension
structure is unusually large under the implemented null randomization.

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

head(stab$regions)
#> NULL
```

Large regions indicate positional uncertainty. Overlapping regions are
not automatically a formal test of equality between categories; they are
uncertainty summaries for the estimated map locations.

## 25. Optional `cabootcrs` backend

The `cabootcrs` ecosystem provides bootstrap confidence regions for
correspondence-analysis coordinates. `agriFormFlow` can delegate
stability calculations when that backend is installed.

``` r

ca_stability(
  tab,
  B = 999,
  seed = 18,
  backend = "cabootcrs"
)
```

Because backend conventions can differ, report which backend generated
the stability result.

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
ca_fit1 <- ca_fit(tab$observed, backend = "native", nd = 2)
diag <- ca_diagnostics(ca_fit1, axes = 1:2)

# 4. Statistical strength and coordinate stability.
perm <- ca_permute(tab$observed, B = 999, seed = 260822)
stab <- ca_stability(tab$observed, B = 999, seed = 260822)

# 5. Plot and interpret.
print(diag)
print(autoplot_form(ca_fit1))
cat(paste(interpret(ca_fit1), collapse = "\n"))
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

## 32. Final perspective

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

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.
