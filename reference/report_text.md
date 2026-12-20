# Produce publication-oriented text from a result

Produce publication-oriented text from a result

## Usage

``` r
report_text(x, style = c("article", "plain"), collapse = TRUE,
  language = c("en", "pt-BR"), ...)
```

## Arguments

- x:

  A supported agriFormFlow object.

- style:

  \`article\` or \`plain\`.

- collapse:

  Collapse sentences into one paragraph.

- language:

  Narrative language, English or Brazilian Portuguese.

- ...:

  Additional arguments forwarded to
  [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md).

## Value

Character text derived only from stored results.

## Examples

``` r
d<-data.frame(a=factor(c("x","x","y","y","x","y")),b=factor(c("m","m","n","n","m","n")))
report_text(assoc_test(d,"a","b"))
#> [1] "Method: fisher. Small expected/observed counts in a 2 x 2 table. p = 0.1. The data do not provide strong evidence against the null association model at the 0.05 level. Statistical association alone should not be interpreted as causation."
report_text(assoc_effect(assoc_table(d,"a","b"),B=19),style="article")
#> [1] "Bias-corrected Cramer's V is 1.000 with a 95% interval from 1.000 to 1.000. Directional nominal measures are available; interpret their direction relative to the row/column prediction target."
report_text(form_plan(d,outcome="b"),collapse=FALSE)
#> [1] "The analysis goal is 'explore'."                                                                                                                                                                            
#> [2] "quality: form_audit. Rationale: Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis."                                                   
#> [3] "association: Pearson/exact/permutation selected by table diagnostics. Rationale: Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection."
#> [4] "dimension: CA. Rationale: A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality."                                      
```
