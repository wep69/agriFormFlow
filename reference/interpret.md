# Interpret an agriFormFlow result using deterministic rules

Interpret an agriFormFlow result using deterministic rules

## Usage

``` r
interpret(x, ...)
```

## Arguments

- x:

  A supported agriFormFlow result object.

- ...:

  Additional arguments for class-specific methods, including named
  `language` (`"en"` or `"pt-BR"`).

## Value

Character vector containing a reproducible interpretation.

## Details

CA and MCA narratives use contribution and representation-quality
diagnostics. Diagnostic results from
[`ca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/ca_diagnostics.md),
[`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md),
[`mca_inertia()`](https://wep69.github.io/agriFormFlow/reference/mca_inertia.md),
[`form_arch()`](https://wep69.github.io/agriFormFlow/reference/form_arch.md)
and
[`form_catpca()`](https://wep69.github.io/agriFormFlow/reference/form_catpca.md)
are also supported. Interpretations are exploratory, not tests of causal
or confirmatory claims.

## Examples

``` r
d<-data.frame(a=factor(c("x","x","y","y","x","y")),b=factor(c("m","m","n","n","m","n")))
interpret(assoc_test(d,"a","b"))
#> [1] "Method: fisher. Small expected/observed counts in a 2 x 2 table."                                      
#> [2] "p = 0.1. The data do not provide strong evidence against the null association model at the 0.05 level."
#> [3] "Statistical association alone should not be interpreted as causation."                                 
interpret(assoc_effect(assoc_table(d,"a","b"),B=19))
#> [1] "Bias-corrected Cramer's V is 1.000 with a 95% interval from 1.000 to 1.000."                                        
#> [2] "Directional nominal measures are available; interpret their direction relative to the row/column prediction target."
interpret(form_plan(d,outcome="b"))
#> [1] "The analysis goal is 'explore'."                                                                                                                                                                            
#> [2] "quality: form_audit. Rationale: Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis."                                                   
#> [3] "association: Pearson/exact/permutation selected by table diagnostics. Rationale: Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection."
#> [4] "dimension: CA. Rationale: A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality."                                      
```
