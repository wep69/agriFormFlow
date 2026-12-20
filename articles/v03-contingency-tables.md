# Contingency Tables, Ordinal Association, Paired Responses, and Stratified Inference

## 1. Why contingency-table analysis needs more than a chi-squared test

Two-way tables are among the most common analytical objects in
agricultural surveys. Researchers ask whether soil testing is associated
with fertilizer planning, whether extension contact differs by adoption
status, whether irrigation type varies among regions, or whether
perceptions of erosion are related to management intensity.

The mechanics are easy: count observations and compute a test. The
scientific reasoning is harder. A complete analysis must distinguish the
observed pattern, the null expectation, the strength of association, the
cells driving the pattern, the measurement scale, dependence among
repeated responses, and possible stratification. Methods for nominal,
ordinal, paired, stratified, and complex-sample data are not
interchangeable ([Agresti 2018](#ref-agresti2018)).

This vignette develops the inferential core of `agriFormFlow`. Effect
sizes and post-hoc residual interpretation are expanded further in
`v04-effect-sizes.Rmd`; survey-adjusted categorical inference is
developed in `v05-complex-surveys.Rmd`.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  construct an auditable contingency table with observed, expected,
    row, and column summaries;
2.  distinguish the null hypothesis tested by Pearson chi-squared,
    Fisher exact, and Monte Carlo procedures;
3.  understand the logic of automatic test selection without p-value
    shopping;
4.  recognize sparse expected counts and select a defensible
    alternative;
5.  analyze genuinely ordered categories using ordinal association
    measures;
6.  distinguish symmetric from directional ordinal coefficients;
7.  analyze paired binary, paired multicategory, and repeated binary
    responses;
8.  control a predefined categorical stratum with Mantel-Haenszel/CMH
    logic;
9.  detect heterogeneity that makes a single common odds ratio
    misleading;
10. visualize a categorical table with a residual-shaded mosaic;
11. understand what a log-linear model contributes to a multiway table;
12. report categorical evidence without implying causality.

## 3. A scientific workflow for a two-way table

A useful two-way analysis can be organized as:

**scientific question -\> observed table -\> expected table -\> test
choice -\> effect magnitude -\> cell diagnostics -\> visualization -\>
interpretation -\> sensitivity.**

The order matters. Starting from the p-value makes it easy to lose the
actual response pattern.

## 4. Case study: soil testing and fertilizer planning

The synthetic `soil_practices` dataset represents 220 farms and includes
region, soil-testing frequency, fertilizer planning, liming, cover
crops, no-till, and ordered erosion perception.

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
form_summary(
  soil_practices,
  variables = c("soil_testing", "fertilizer_plan", "region", "erosion_perception")
)
#> Categorical summary
#>            variable           category   n proportion  conf_low conf_high
#>        soil_testing annual_or_biennial 108  0.4909091 0.4248496 0.5569685
#>        soil_testing      rare_or_never 112  0.5090909 0.4430315 0.5751504
#>     fertilizer_plan fixed_or_empirical 107  0.4863636 0.4203178 0.5524094
#>     fertilizer_plan         soil_based 113  0.5136364 0.4475906 0.5796822
#>              region       Dry interior  77  0.3500000 0.2869729 0.4130271
#>              region       Humid upland  72  0.3272727 0.2652699 0.3892755
#>              region         Transition  71  0.3227273 0.2609489 0.3845056
#>  erosion_perception                low  60  0.2727273 0.2138768 0.3315777
#>  erosion_perception           moderate 103  0.4681818 0.4022454 0.5341183
#>  erosion_perception               high  57  0.2590909 0.2011953 0.3169865
```

The focal question is:

> **Is soil-testing frequency associated with whether fertilizer
> planning is soil-based rather than fixed or empirical?**

This is an association question. The synthetic survey is not a
randomized experiment, so the analysis cannot establish that soil
testing causes a farmer to adopt a soil-based fertilizer plan.

## 5. Construct the table before testing

``` r

tab <- assoc_table(
  soil_practices,
  "soil_testing",
  "fertilizer_plan"
)
tab
#> Contingency table: soil_testing x fertilizer_plan (n = 220.0)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial                 40         68
#>   rare_or_never                      67         45
#> Expected counts: min 52.53; 0.0% below 5
```

Inspect expected counts:

``` r

round(tab$expected, 2)
#>                    fixed_or_empirical soil_based
#> annual_or_biennial              52.53      55.47
#> rare_or_never                   54.47      57.53
```

Inspect row percentages:

``` r

round(tab$row_percent, 3)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial              0.370      0.630
#>   rare_or_never                   0.598      0.402
```

Inspect column percentages:

``` r

round(tab$col_percent, 3)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial              0.374      0.602
#>   rare_or_never                   0.626      0.398
```

### 5.1 Which percentage should be reported?

The denominator should match the scientific question.

If the question is “Among farms with frequent versus rare soil testing,
how does fertilizer planning differ?”, row percentages are often natural
because soil-testing category defines the conditioning groups.

If the question is “Among farms using each fertilizer-planning strategy,
how common is soil testing?”, column percentages answer a different
descriptive question.

Neither percentage is universally correct. State the denominator
explicitly.

## 6. Pearson chi-squared inference

The Pearson test evaluates whether the observed counts depart from
expected counts under independence.

``` r

chi <- assoc_test(tab, method = "chisq")
chi
#> Association test: chisq 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 11.426, df = 1, p-value = 0.0007244
cat(paste(interpret(chi), collapse = "\n"))
#> Method: chisq.
#> p = 0.000724. The data provide evidence against the null association model at the 0.05 level.
#> Statistical association alone should not be interpreted as causation.
```

The test statistic aggregates discrepancies across cells. A significant
result therefore says that the table is inconsistent with independence
under the reference model. It does not say which cells differ, how large
the association is, or whether the difference is agronomically
important.

## 7. Automatic test selection

``` r

auto <- assoc_test(tab, method = "auto")
auto
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 11.426, df = 1, p-value = 0.0007244
```

The automatic route is a deterministic rule based on table structure and
sparsity. It is designed to avoid a bad workflow such as:

1.  run chi-squared;
2.  run Fisher;
3.  run Monte Carlo;
4.  report whichever p-value is smallest.

That practice changes the method after seeing the result and makes the
reported significance level difficult to interpret.

Instead, decide the method from design and table properties.

## 8. Sparse tables: exact and Monte Carlo alternatives

Create a deliberately small 2 x 2 example:

``` r

d_sparse <- data.frame(
  practice = factor(c(rep("yes", 9), "no")),
  adoption = factor(c(rep("yes", 8), "no", "no"))
)

sparse_tab <- assoc_table(d_sparse, "practice", "adoption")
sparse_tab
#> Contingency table: practice x adoption (n = 10.0)
#>      uy
#> ux    no yes
#>   no   1   0
#>   yes  1   8
#> Expected counts: min 0.20; 75.0% below 5
round(sparse_tab$expected, 2)
#>      no yes
#> no  0.2 0.8
#> yes 1.8 7.2
```

Automatic choice:

``` r

assoc_test(
  d_sparse,
  "practice",
  "adoption",
  method = "auto"
)
#> Association test: fisher 
#> Reason: Small expected/observed counts in a 2 x 2 table. 
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  tab
#> p-value = 0.2
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.102564      Inf
#> sample estimates:
#> odds ratio 
#>        Inf
```

Explicit Fisher exact test:

``` r

assoc_test(
  d_sparse,
  "practice",
  "adoption",
  method = "fisher"
)
#> Association test: fisher 
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  tab
#> p-value = 0.2
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.102564      Inf
#> sample estimates:
#> odds ratio 
#>        Inf
```

For larger sparse tables, Monte Carlo simulation can approximate the
null distribution:

``` r

assoc_test(
  tab,
  method = "montecarlo",
  B = 999
)
#> Association test: montecarlo 
#> 
#>  Pearson's Chi-squared test with simulated p-value (based on 999
#>  replicates)
#> 
#> data:  tab
#> X-squared = 11.426, df = NA, p-value = 0.002
```

For final work, use a sufficiently large simulation count for the
required Monte Carlo precision and set a reproducible seed at the
project level when the backend uses random simulation.

## 9. Why expected counts matter

The chi-squared approximation is asymptotic. Very sparse expected tables
can make the reference approximation unreliable. This does not create a
universal “expected count must exceed 5 in every cell” law; rather, it
signals that the approximation should be assessed in context ([Agresti
2018](#ref-agresti2018)).

A defensible response to sparsity might be:

- exact inference in a small 2 x 2 table;
- Monte Carlo inference in a larger table;
- a scientifically justified aggregation defined before testing;
- descriptive reporting without strong asymptotic claims;
- redesigning a future survey to improve support for rare combinations.

Deleting rare farms merely to make expected counts larger changes the
analytical population and is generally not a neutral operation.

## 10. The global test is only one layer

Add effect size and residual diagnostics:

``` r

eff <- assoc_effect(tab, B = 499, seed = 303)
res <- assoc_residuals(tab, p_adjust = "BH")

eff
#> Cramer's V = 0.218 (95.0% CI 0.085 to 0.340; multinomial bootstrap)
#> Odds ratio = 0.397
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

The interpretation now has three distinct levels:

1.  **global evidence:** is independence plausible?
2.  **magnitude:** how strong is the observed association?
3.  **local pattern:** which cell combinations depart most strongly from
    the null expectation?

`v04-effect-sizes.Rmd` develops these layers in detail.

## 11. Ordered association: preserve ranking information

`erosion_perception` in `soil_practices` is ordered
(`low < moderate < high`). If another response is also genuinely
ordered, a nominal-only measure such as Cramer’s V ignores whether high
values tend to occur with high or low values.

Construct an agronomic teaching example in which management intensity
and erosion concern are ordered.

``` r

set.seed(14)
concern_levels <- c("low", "moderate", "high")
management_levels <- c("low", "medium", "high")

d_ord <- data.frame(
  concern = ordered(
    rep(concern_levels, each = 40),
    levels = concern_levels
  ),
  management_intensity = ordered(
    c(
      sample(management_levels, 40, TRUE, prob = c(.65, .25, .10)),
      sample(management_levels, 40, TRUE, prob = c(.25, .50, .25)),
      sample(management_levels, 40, TRUE, prob = c(.10, .30, .60))
    ),
    levels = management_levels
  )
)

table(d_ord)
#>           management_intensity
#> concern    low medium high
#>   low       23     12    5
#>   moderate   9     19   12
#>   high       2     11   27
```

Analyze the ordered relationship:

``` r

ord <- assoc_ordinal(
  d_ord,
  "concern",
  "management_intensity"
)
ord
#> Ordinal association measures
#>                measure  estimate  conf_low conf_high
#>  Goodman-Kruskal gamma 0.6913688 0.5443109 0.8384267
#>    Somers D row|column 0.4985331 0.3701587 0.6269075
#>    Somers D column|row 0.4956250 0.3679193 0.6233307
#>          Kendall tau-b 0.4970769 0.3695290 0.6246249
#>           Stuart tau-c 0.4956250 0.3679193 0.6233307
#> 
#>  Asymptotic Linear-by-Linear Association Test
#> 
#> data:  .y (ordered) by .x (low < moderate < high)
#> Z = 5.9701, p-value = 2.371e-09
#> alternative hypothesis: two.sided
ord$measures
#>                 measure  estimate  conf_low conf_high
#> 1 Goodman-Kruskal gamma 0.6913688 0.5443109 0.8384267
#> 2   Somers D row|column 0.4985331 0.3701587 0.6269075
#> 3   Somers D column|row 0.4956250 0.3679193 0.6233307
#> 4         Kendall tau-b 0.4970769 0.3695290 0.6246249
#> 5          Stuart tau-c 0.4956250 0.3679193 0.6233307
cat(paste(interpret(ord), collapse = "\n"))
#> Goodman-Kruskal gamma = 0.691 (0.544 to 0.838).
#> Kendall tau-b = 0.497 (0.370 to 0.625).
#> The linear-by-linear ordered association test has p = 2.37e-09.
```

## 12. How to read ordinal coefficients

[`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md)
reports complementary measures because they answer related but not
identical questions.

### 12.1 Goodman-Kruskal gamma

Gamma is based on concordant and discordant pairs and ignores tied
pairs. It is useful when the ordering is meaningful, but it can appear
relatively large when ties are common because ties do not enter the
denominator in the same way as some tau measures.

### 12.2 Somers’ D

Somers’ D is directional. Predicting management category from concern is
not mathematically identical to predicting concern from management.
Direction matters when one variable has a conceptual outcome role.

Use `somers_direction` deliberately:

``` r

assoc_ordinal(
  d_ord,
  "concern",
  "management_intensity",
  somers_direction = "row"
)
#> Ordinal association measures
#>                measure  estimate  conf_low conf_high
#>  Goodman-Kruskal gamma 0.6913688 0.5443109 0.8384267
#>    Somers D row|column 0.4985331 0.3701587 0.6269075
#>    Somers D column|row 0.4956250 0.3679193 0.6233307
#>          Kendall tau-b 0.4970769 0.3695290 0.6246249
#>           Stuart tau-c 0.4956250 0.3679193 0.6233307
#> 
#>  Asymptotic Linear-by-Linear Association Test
#> 
#> data:  .y (ordered) by .x (low < moderate < high)
#> Z = 5.9701, p-value = 2.371e-09
#> alternative hypothesis: two.sided

assoc_ordinal(
  d_ord,
  "concern",
  "management_intensity",
  somers_direction = "column"
)
#> Ordinal association measures
#>                measure  estimate  conf_low conf_high
#>  Goodman-Kruskal gamma 0.6913688 0.5443109 0.8384267
#>    Somers D row|column 0.4985331 0.3701587 0.6269075
#>    Somers D column|row 0.4956250 0.3679193 0.6233307
#>          Kendall tau-b 0.4970769 0.3695290 0.6246249
#>           Stuart tau-c 0.4956250 0.3679193 0.6233307
#> 
#>  Asymptotic Linear-by-Linear Association Test
#> 
#> data:  .y (ordered) by .x (low < moderate < high)
#> Z = 5.9701, p-value = 2.371e-09
#> alternative hypothesis: two.sided
```

### 12.3 Kendall tau-b and Stuart tau-c

Tau-b adjusts for ties and is particularly natural for square or nearly
square ordinal tables. Tau-c is scaled differently and is often used for
rectangular ordinal tables.

No coefficient should be interpreted before confirming the declared
level order.

## 13. An order reversal changes the sign

This sensitivity demonstration is intentionally simple.

``` r

d_rev <- d_ord
d_rev$management_intensity <- ordered(
  d_rev$management_intensity,
  levels = rev(management_levels)
)

assoc_ordinal(
  d_rev,
  "concern",
  "management_intensity"
)$measures
#>                 measure   estimate   conf_low  conf_high
#> 1 Goodman-Kruskal gamma -0.6913688 -0.8384267 -0.5443109
#> 2   Somers D row|column -0.4985331 -0.6265664 -0.3704998
#> 3   Somers D column|row -0.4956250 -0.6233307 -0.3679193
#> 4         Kendall tau-b -0.4970769 -0.6246249 -0.3695290
#> 5          Stuart tau-c -0.4956250 -0.6233307 -0.3679193
```

If the category order is reversed, directional measures can reverse
sign. That is not a software problem; it is the consequence of changing
the measurement scale.

## 14. Extend the ordinary effect-size object with ordinal information

``` r

ord_tab <- assoc_table(
  d_ord,
  "concern",
  "management_intensity"
)

ord_eff <- assoc_effect(
  ord_tab,
  B = 0,
  include_ordinal = "yes",
  include_directional = TRUE
)
ord_eff
#> Cramer's V = 0.391
ord_eff$ordinal_measures
#>                        estimate    lwr.ci    upr.ci
#> Kendall Tau-b         0.4970769 0.3695290 0.6246249
#> Goodman Kruskal Gamma 0.6913688 0.5443109 0.8384267
#> Stuart Tau-c          0.4956250 0.3679193 0.6233307
#> Somers D C|R          0.4956250 0.3679193 0.6233307
#> Somers D R|C          0.4985331 0.3701587 0.6269075
ord_eff$directional_measures
#>                         estimate     lwr.ci    upr.ci
#> Lambda C|R             0.3289474 0.16667716 0.4912176
#> Lambda R|C             0.3625000 0.20723682 0.5177632
#> Lambda sym             0.3461538 0.20406409 0.4882436
#> Uncertainty Coeff. C|R 0.1580442 0.07192590 0.2441624
#> Uncertainty Coeff. R|C 0.1571844 0.07118183 0.2431870
#> Uncertainty Coeff. sym 0.1576131 0.07156342 0.2436628
#> Mutual Information     0.2491314         NA        NA
```

This lets a report retain Cramer’s V for comparability across
categorical pairs while adding order-aware measures where scientifically
appropriate.

## 15. Paired responses: before and after are not independent samples

Extension programs often assess the same farmer before and after
training. The unit is the farmer, so the two responses are dependent.

Consider a 2 x 2 paired table of whether a recommended soil-sampling
practice was used before and after training.

``` r

paired <- matrix(
  c(35, 10,
    4, 31),
  2,
  byrow = TRUE,
  dimnames = list(
    before = c("yes", "no"),
    after = c("yes", "no")
  )
)
paired
#>       after
#> before yes no
#>    yes  35 10
#>    no    4 31
```

Automatic paired analysis:

``` r

assoc_paired(paired)
#> Paired categorical analysis | mcnemar 
#> 
#>  McNemar's Chi-squared test with continuity correction
#> 
#> data:  tab
#> McNemar's chi-squared = 1.7857, df = 1, p-value = 0.1814
```

The McNemar statistic is driven by the discordant pairs. Respondents who
say `yes` at both occasions or `no` at both occasions do not provide
evidence about a change in marginal proportion in the same way that a
`no -> yes` or `yes -> no` transition does.

## 16. Exact McNemar for small discordant counts

``` r

small_paired <- matrix(
  c(12, 1,
    6, 15),
  2,
  byrow = TRUE,
  dimnames = list(
    before = c("yes", "no"),
    after = c("yes", "no")
  )
)

assoc_paired(
  small_paired,
  method = "mcnemar_exact"
)
#> Paired categorical analysis | mcnemar_exact 
#> 
#>  Exact conditional McNemar test
#> 
#> data:  paired contingency table
#> discordant = 7, p-value = 0.125
#> alternative hypothesis: true paired odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.003623378 1.373736206
#> sample estimates:
#> paired odds ratio 
#>         0.1666667
```

The exact procedure uses the conditional binomial distribution of
discordant pairs rather than relying on the large-sample chi-squared
approximation.

## 17. Paired multicategory responses

Suppose farmers classify their main fertilizer-planning approach as
`fixed`, `experience`, or `soil_based` before and after an advisory
intervention.

``` r

set.seed(330)
paired_multi <- data.frame(
  before = factor(
    sample(c("fixed", "experience", "soil_based"), 90, TRUE,
           prob = c(.45, .35, .20))
  )
)

paired_multi$after <- factor(
  sample(c("fixed", "experience", "soil_based"), 90, TRUE,
         prob = c(.25, .30, .45)),
  levels = levels(paired_multi$before)
)

table(paired_multi$before, paired_multi$after)
#>             
#>              experience fixed soil_based
#>   experience          8    10         22
#>   fixed               9    10         20
#>   soil_based          5     2          4
```

Stuart-Maxwell marginal homogeneity:

``` r

assoc_paired(
  paired_multi,
  before = "before",
  after = "after",
  method = "stuart_maxwell"
)
#> Paired categorical analysis | stuart_maxwell 
#> 
#>  Stuart-Maxwell test
#> 
#> data:  tab
#> chi-squared = 25.053, df = 2, p-value = 3.629e-06
```

Bowker symmetry:

``` r

assoc_paired(
  paired_multi,
  before = "before",
  after = "after",
  method = "bowker"
)
#> Paired categorical analysis | bowker 
#> 
#>  Bowker test of symmetry
#> 
#> data:  paired contingency table
#> X-squared = 25.484, df = 3, p-value = 1.223e-05
```

These tests are related but not identical. Marginal homogeneity asks
whether the marginal distributions are the same across occasions.
Symmetry asks whether off-diagonal transition frequencies are symmetric.

## 18. More than two repeated binary occasions: Cochran’s Q

``` r

training <- data.frame(
  baseline = c(0,0,1,0,1,0,1,0,1,0,0,1),
  month3   = c(0,1,1,1,1,0,1,0,1,1,0,1),
  month6   = c(1,1,1,1,1,0,1,1,1,1,0,1)
)

assoc_paired(
  training,
  variables = c("baseline", "month3", "month6"),
  method = "cochran_q"
)
#> Paired categorical analysis | cochran_q 
#> 
#>  Cochran's Q test
#> 
#> data:  y
#> Q = 7.6, df = 2, p-value = 0.02237
```

Cochran’s Q is an omnibus test. If the scientific goal includes pairwise
time comparisons, those should be preplanned and multiplicity-controlled
rather than inferred from the omnibus p-value alone.

## 19. Stratified association: control a predefined categorical context

A pooled relationship between extension and adoption may differ across
regions.
[`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md)
retains the contingency-table framework while controlling a declared
stratum.

Use the package teaching data directly:

``` r

data(farmer_adoption)
st <- assoc_stratified(
  farmer_adoption,
  x = "soil_test",
  y = "adoption",
  strata = "region"
)
st
#> Stratified categorical association
#>            Chisq Df        Prob
#> cor     8.145163  1 0.004317618
#> rmeans  8.145163  1 0.004317618
#> cmeans  8.145163  1 0.004317618
#> general 8.145163  1 0.004317618
#> 
#>  Mantel-Haenszel chi-squared test without continuity correction
#> 
#> data:  tab
#> Mantel-Haenszel X-squared = 8.1452, df = 1, p-value = 0.004318
#> alternative hypothesis: true common odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  1.289594 3.999498
#> sample estimates:
#> common odds ratio 
#>          2.271064 
#> 
#> 
#>  Breslow-Day test on Homogeneity of Odds Ratios
#> 
#> data:  tab
#> X-squared = 0.7042, df = 2, p-value = 0.7032
st$stratum_odds_ratios
#>        stratum odds_ratio  conf_low conf_high haldane_correction
#> 1 Coastal zone   2.280702 0.8175375  6.362522              FALSE
#> 2     Highland   1.782857 0.7427753  4.279328              FALSE
#> 3     Interior   3.246377 1.0847173  9.715861              FALSE
cat(paste(interpret(st), collapse = "\n"))
#> After controlling for region, the general CMH statistic is 8.145 (df 1, p = 0.00432).
#> For the 2 x 2 x K structure, the common Mantel-Haenszel odds ratio is 2.271.
#> The Breslow-Day test did not provide strong evidence of heterogeneous stratum-specific odds ratios.
```

For a 2 x 2 x K structure, the result can include a common
Mantel-Haenszel odds ratio and a homogeneity assessment.

## 20. Why homogeneity matters

A common odds ratio is a summary across strata. It is most useful when
stratum-specific odds ratios are sufficiently compatible with one
another.

If a Breslow-Day-type homogeneity test provides evidence of major
heterogeneity, reporting only the pooled common odds ratio can conceal
scientifically relevant effect modification.

For example, soil testing might be strongly associated with adoption in
the Coastal zone but weakly related in the Interior because extension
infrastructure, cropping systems, or irrigation opportunities differ.

The response to heterogeneity is not to force a common effect. Report
the stratum-specific pattern and consider whether a model outside the
core scope of `agriFormFlow` is required for a more elaborate adjusted
analysis.

## 21. Multiple strata

Several categorical stratifiers can be supplied and are combined into an
explicit interaction of strata rather than treated as continuous
regression covariates.

``` r

multi_strata <- expand.grid(
  region = factor(c("North", "South", "Central")),
  farm_size = factor(c("small", "large")),
  soil_test = factor(c("no", "yes")),
  adoption = factor(c("no", "yes")),
  replicate = 1:4
)

assoc_stratified(
  multi_strata,
  x = "soil_test",
  y = "adoption",
  strata = c("region", "farm_size")
)
#> Stratified categorical association
#>         Chisq Df Prob
#> cor         0  1    1
#> rmeans      0  1    1
#> cmeans      0  1    1
#> general     0  1    1
#> 
#>  Mantel-Haenszel chi-squared test without continuity correction
#> 
#> data:  tab
#> Mantel-Haenszel X-squared = 0, df = 1, p-value = 1
#> alternative hypothesis: true common odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.4492607 2.2258791
#> sample estimates:
#> common odds ratio 
#>                 1 
#> 
#> 
#>  Breslow-Day test on Homogeneity of Odds Ratios
#> 
#> data:  tab
#> X-squared = 0, df = 5, p-value = 1
```

Adding strata can quickly create sparse cells. Audit support before
escalating the number of conditioning variables.

## 22. Mosaic displays show table structure rather than just percentages

``` r

assoc_mosaic(
  tab,
  shade = TRUE,
  main = "Soil testing and fertilizer planning"
)
```

![](v03-contingency-tables_files/figure-html/mosaic-1.png)

Residual shading links visualization to the independence model. A large
positive residual corresponds to an observed cell count above its null
expectation; a large negative residual corresponds to an observed count
below expectation.

The plot should be read together with numeric residuals and effect size.
Visual area can overemphasize large marginal groups if interpreted
without those diagnostics.

## 23. Multiway dependence with log-linear models

A two-way table cannot represent all possible relationships among
region, soil testing, and fertilizer planning. Log-linear models
describe dependence structure in a multiway contingency table.

``` r

ll <- assoc_loglinear(
  soil_practices,
  ~ region * soil_testing +
    soil_testing * fertilizer_plan
)
ll
#> Hierarchical log-linear model
#>  ~region * soil_testing + soil_testing * fertilizer_plan 
#> Likelihood-ratio G2 = 4.539, df = 4, p = 0.338
```

This model encodes associations between region and soil testing, and
between soil testing and fertilizer planning, without necessarily
including a direct region-by-fertilizer-planning interaction.

## 24. How to interpret a log-linear model

Log-linear modeling treats the cell counts as the response and describes
associations among categorical dimensions. It is particularly useful
when no single variable has a privileged outcome role.

It should not be casually translated into causal language. It also does
not automatically account for survey weights, clustering, or
stratification in a complex sample.

For more elaborate prediction of a designated outcome, generalized
linear modeling may be appropriate, but that belongs outside the
intentionally focused scope of this package.

## 25. A complete nominal-to-special-structure workflow

``` r

library(agriFormFlow)
data(soil_practices)

# 1. Describe.
form_summary(
  soil_practices,
  c("soil_testing", "fertilizer_plan")
)
#> Categorical summary
#>         variable           category   n proportion  conf_low conf_high
#>     soil_testing annual_or_biennial 108  0.4909091 0.4248496 0.5569685
#>     soil_testing      rare_or_never 112  0.5090909 0.4430315 0.5751504
#>  fertilizer_plan fixed_or_empirical 107  0.4863636 0.4203178 0.5524094
#>  fertilizer_plan         soil_based 113  0.5136364 0.4475906 0.5796822

# 2. Build table and inspect support.
tab <- assoc_table(
  soil_practices,
  "soil_testing",
  "fertilizer_plan"
)
print(tab)
#> Contingency table: soil_testing x fertilizer_plan (n = 220.0)
#>                     uy
#> ux                   fixed_or_empirical soil_based
#>   annual_or_biennial                 40         68
#>   rare_or_never                      67         45
#> Expected counts: min 52.53; 0.0% below 5
print(tab$expected)
#>                    fixed_or_empirical soil_based
#> annual_or_biennial           52.52727   55.47273
#> rare_or_never                54.47273   57.52727

# 3. Choose inferential procedure from structure.
test <- assoc_test(tab, method = "auto")

# 4. Quantify magnitude.
effect <- assoc_effect(tab, B = 1999, seed = 260822)

# 5. Identify cells driving the association.
residuals <- assoc_residuals(tab, p_adjust = "BH")

# 6. Visualize.
if (requireNamespace("vcd", quietly = TRUE)) {
  assoc_mosaic(tab, shade = TRUE)
}
```

![](v03-contingency-tables_files/figure-html/complete-workflow-1.png)

``` r


# 7. Report separately.
print(test)
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 11.426, df = 1, p-value = 0.0007244
print(effect)
#> Cramer's V = 0.218 (95.0% CI 0.073 to 0.358; multinomial bootstrap)
#> Odds ratio = 0.397
print(residuals)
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

## 26. Common mistakes

### 26.1 Using chi-squared because the table is “large enough overall”

A large total N can coexist with sparse expected cells.

### 26.2 Treating Fisher exact as a universally more rigorous replacement

Exact procedures answer the same null question under different
conditioning/reference logic and may be computationally impractical in
large tables. Choose method from structure, not prestige.

### 26.3 Calling a directional ordinal relationship from alphabetically sorted labels

Order must come from the instrument. Alphabetical factor order is not
evidence of scientific rank.

### 26.4 Comparing before and after as if they were independent groups

The same respondent creates dependence. Use paired procedures.

### 26.5 Reporting a common odds ratio when strata are heterogeneous

Inspect stratum-specific estimates and homogeneity before summarizing.

### 26.6 Interpreting a mosaic plot without residuals

Area and color reflect multiple aspects of the table. Numeric
diagnostics anchor the visual interpretation.

### 26.7 Claiming causality from a cross-sectional association

Association methods quantify co-occurrence patterns, not intervention
effects.

## 27. Reporting checklist

For a categorical association analysis, report:

unit of observation and study design;

variables and category order, when relevant;

observed table and meaningful row or column percentages;

expected-count diagnostics;

test selected and reason for selection;

exact or Monte Carlo settings when used;

effect size and confidence interval;

multiplicity-adjusted cell residuals if interpreted;

paired structure and paired test when responses repeat within subject;

stratum definition, common effect, stratum-specific effects, and
homogeneity when stratified;

explicit statement that association is not causal evidence unless design
supports that inference.

## 28. Function-selection guide

| Data structure | Primary function | Main inferential target |
|----|----|----|
| ordinary two-way nominal table | [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md) | independence |
| sparse 2 x 2 | `assoc_test(method="fisher")` | exact independence association |
| larger sparse table | `assoc_test(method="montecarlo")` | simulated null reference |
| two ordered variables | [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md) | concordance/direction |
| paired binary | [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md) | marginal change via McNemar |
| small paired binary | `assoc_paired(method="mcnemar_exact")` | exact discordant-pair inference |
| paired multicategory | [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md) | marginal homogeneity or symmetry |
| \>=3 repeated binary measures | `assoc_paired(method="cochran_q")` | omnibus repeated response difference |
| 2 x 2 conditioned on strata | [`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md) | CMH/common OR/homogeneity |
| multiway nominal dependence | [`assoc_loglinear()`](https://wep69.github.io/agriFormFlow/reference/assoc_loglinear.md) | contingency dependence structure |
| complex probability sample | `assoc_test(..., method="rao_scott")` | design-adjusted independence |

## 29. Interpretation exercise: same p-value, different scientific story

Consider two hypothetical 2 x 2 studies that both return approximately
the same global p-value. In Study A, adoption differs from 49% to 54%
between groups in a very large sample. In Study B, adoption differs from
25% to 55% in a small sample with a wider interval.

The p-values alone cannot communicate the difference between these
studies. A complete result needs the observed proportions, effect-size
estimate, and uncertainty. This is why `v03` and `v04` are intentionally
separate: the test identifies evidence against independence, while
effect-size reporting tells the reader what the difference looks like.

## 30. Pre-analysis choice exercise

Before running
[`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md),
classify each question below:

1.  `region x irrigation`: ordinary nominal association;
2.  `erosion concern x adoption stage`, both ordered: ordinal
    association;
3.  `practice before x practice after` on the same farmer: paired
    response;
4.  `extension x adoption | region`: stratified association;
5.  `region x soil test x fertilizer plan`: multiway dependence;
6.  weighted `extension x adoption` from a stratified cluster sample:
    survey-adjusted association.

The correct function follows from these structural statements. If the
method cannot be chosen without seeing the p-values, the analysis plan
is not yet sufficiently defined.

## 31. Final perspective

Categorical inference is strongest when the test is a consequence of the
data structure rather than a menu choice after looking at p-values.

For ordinary nominal tables, begin with observed and expected counts.
For ordered categories, use the ordering. For repeated responses,
preserve pairing. For a scientifically relevant stratifier, condition on
it and inspect heterogeneity. For multiway dependence, consider
log-linear structure. For complex survey samples, move to design-based
methods.

The next vignette focuses on what should accompany the global test:
effect magnitude, confidence intervals, directional coefficients,
adjusted residuals, cell diagnostics, and questionnaire-wide association
maps.

Agresti, Alan. 2018. *An Introduction to Categorical Data Analysis*. 3rd
ed. Wiley Series in Probability and Statistics. John Wiley & Sons.
