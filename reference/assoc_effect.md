# Association effect sizes with bootstrap confidence intervals

Association effect sizes with bootstrap confidence intervals

## Usage

``` r
assoc_effect(
  x,
  conf_level = 0.95,
  B = 999,
  seed = 123,
  bias_correct = TRUE,
  include_ordinal = c("auto", "yes", "no"),
  include_directional = TRUE
)
```

## Arguments

- x:

  An \`agri_assoc_table\` or matrix/table.

- conf_level:

  Confidence level.

- B:

  Bootstrap replicates. Set to zero to skip intervals.

- seed:

  Random seed.

- bias_correct:

  Apply bias-corrected Cramer's V.

- include_ordinal:

  \`auto\`, \`yes\`, or \`no\`. In \`auto\`, ordinal measures are added
  when an \`agri_assoc_table\` records both variables as ordinal.

- include_directional:

  Include Goodman-Kruskal lambda and uncertainty coefficients from
  \`DescTools::Assocs\` when available.

## Value

An \`agri_assoc_effect\` object.

## Examples

``` r
tab <- matrix(c(30,10,12,28),2,byrow=TRUE)
assoc_effect(tab,B=99)
#> Cramer's V = 0.439 (95.0% CI 0.238 to 0.619; multinomial bootstrap)
#> Odds ratio = 6.805
assoc_effect(tab,B=0)
#> Cramer's V = 0.439
#> Odds ratio = 6.805
assoc_effect(tab,B=49,bias_correct=FALSE)
#> Cramer's V = 0.451 (95.0% CI 0.235 to 0.623; multinomial bootstrap)
#> Odds ratio = 6.805
```
