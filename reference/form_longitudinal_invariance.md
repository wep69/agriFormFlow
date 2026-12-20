# Stagewise ordinal longitudinal invariance

Stagewise ordinal longitudinal invariance.

## Usage

``` r
form_longitudinal_invariance(data, occasion_items,
  stage = c("configural", "thresholds", "loadings", "intercepts", "residuals"),
  fit = FALSE)
```

## Arguments

- data:

  Wide data with one row per independent respondent.

- occasion_items:

  Named list of corresponding ordered indicators in matching order at
  each occasion.

- stage:

  Cumulative equality-constraint stage.

- fit:

  Fit the generated syntax if TRUE; otherwise only generate syntax.

## Value

Generated syntax, item mapping, optional fit indices and admissibility
audit. Wu-Estabrook identification, theta parameterization and WLSMV.
Complete ordered items with at least three categories; no automatic
decision.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("lavaan", quietly = TRUE) && requireNamespace("semTools", quietly = TRUE)) {
  set.seed(18)
  d <- as.data.frame(matrix(sample(1:3,600,TRUE),100,6))
  names(d) <- letters[1:6]; d[] <- lapply(d,ordered,levels=1:3)
  form_longitudinal_invariance(d,list(t1=letters[1:3],t2=letters[4:6]),
    stage="thresholds",fit=FALSE)$syntax
}
#> [1] "## LOADINGS:\n\nlatent1 =~ NA*item1 + lambda.1_1*item1\nlatent1 =~ NA*item2 + lambda.2_1*item2\nlatent1 =~ NA*item3 + lambda.3_1*item3\nlatent2 =~ NA*item4 + lambda.4_2*item4\nlatent2 =~ NA*item5 + lambda.5_2*item5\nlatent2 =~ NA*item6 + lambda.6_2*item6\n\n## THRESHOLDS:\n\nitem1 | NA*t1 + item1.thr1*t1\nitem1 | NA*t2 + item1.thr2*t2\nitem2 | NA*t1 + item2.thr1*t1\nitem2 | NA*t2 + item2.thr2*t2\nitem3 | NA*t1 + item3.thr1*t1\nitem3 | NA*t2 + item3.thr2*t2\nitem4 | NA*t1 + item1.thr1*t1\nitem4 | NA*t2 + item1.thr2*t2\nitem5 | NA*t1 + item2.thr1*t1\nitem5 | NA*t2 + item2.thr2*t2\nitem6 | NA*t1 + item3.thr1*t1\nitem6 | NA*t2 + item3.thr2*t2\n\n## INTERCEPTS:\n\nitem1 ~ 0*1 + nu.1*1\nitem2 ~ 0*1 + nu.2*1\nitem3 ~ 0*1 + nu.3*1\nitem4 ~ NA*1 + nu.4*1\nitem5 ~ NA*1 + nu.5*1\nitem6 ~ NA*1 + nu.6*1\n\n## UNIQUE-FACTOR VARIANCES:\n\nitem1 ~~ 1*item1 + theta.1_1*item1\nitem2 ~~ 1*item2 + theta.2_2*item2\nitem3 ~~ 1*item3 + theta.3_3*item3\nitem4 ~~ NA*item4 + theta.4_4*item4\nitem5 ~~ NA*item5 + theta.5_5*item5\nitem6 ~~ NA*item6 + theta.6_6*item6\n\n## UNIQUE-FACTOR COVARIANCES:\n\nitem1 ~~ NA*item4 + theta.4_1*item4\nitem2 ~~ NA*item5 + theta.5_2*item5\nitem3 ~~ NA*item6 + theta.6_3*item6\n\n## LATENT MEANS/INTERCEPTS:\n\nlatent1 ~ 0*1 + alpha.1*1\nlatent2 ~ 0*1 + alpha.2*1\n\n## COMMON-FACTOR VARIANCES:\n\nlatent1 ~~ 1*latent1 + psi.1_1*latent1\nlatent2 ~~ 1*latent2 + psi.2_2*latent2\n\n## COMMON-FACTOR COVARIANCES:\n\nlatent1 ~~ NA*latent2 + psi.2_1*latent2\n"
```
