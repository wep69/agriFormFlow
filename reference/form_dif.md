# Differential item functioning with explicit anchors

Differential item functioning with explicit anchors.

## Usage

``` r
form_dif(data, items, group, anchors, reference, model=c("2PL", "GRM"), levels=list(),
  reverse=character(), adjust=c("holm", "BH", "BY", "bonferroni", "none"), cycles=1000L,
  seed=123L)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- items:

  Distinct item names.

- group:

  Group column name.

- anchors:

  At least two substantively justified anchor items, not tested.

- reference:

  Explicit reference group label.

- model:

  2PL or GRM.

- levels:

  Named ordered levels.

- reverse:

  Explicit reverse-scoring keys.

- adjust:

  Multiplicity adjustment over all candidate items.

- cycles:

  Maximum iteration count per fit.

- seed:

  Local random seed.

## Value

An agri_form_dif object containing baseline fit, joint DIF tests and
failure log.

## Details

Independent complete cases; two or more groups. Baseline constrains only
anchors and frees focal means and variances. Each nested fit
additionally constrains all parameters of one candidate.
Likelihood-ratio tests are asymptotic and conditional on the specified
anchors. No automatic anchor purification, item removal,
uniform/nonuniform separation or bias classification.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 200
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE)) {
  # Example 1: DIF with three declared anchor items
  fit <- form_dif(items, paste0("q", 1:6), group = "region",
                  anchors = c("q1", "q2", "q3"), reference = "A")
  fit
  # Example 2: plain-language summary
  interpret(fit)
}
#> [1] "Joint DIF tests are conditional on explicit anchors and asymptotic inference; significance is not proof of item bias."
```
