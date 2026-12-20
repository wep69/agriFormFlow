# Construct assessment folds

Stratify independent rows or keep whole groups together. Grouped folds
balance row counts, not class prevalence.

## Usage

``` r
form_ml_folds(outcome, k = 5L, groups = NULL, seed = 123L)
```

## Arguments

- outcome:

  Complete binary factor.

- k:

  Fold count.

- groups:

  Optional grouping IDs.

- seed:

  Random seed.

## Value

Integer fold for each row.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
y <- factor(rep(c("no","yes"),10))
form_ml_folds(y,k=5,seed=123)
#>  [1] 2 5 3 5 1 3 5 1 4 2 5 2 3 4 4 4 1 3 2 1
```
