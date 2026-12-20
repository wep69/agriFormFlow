# Latent trait scores and conditional uncertainty

Latent trait scores and conditional uncertainty.

## Usage

``` r
form_irt_scores(x, method=c("EAP", "MAP"))
```

## Arguments

- x:

  A converged form_irt fit.

- method:

  EAP or MAP scoring.

## Value

An agri_form_irt_scores object with complete-respondent positions and
score/SE columns, not original identifiers.

## Details

Scores are conditional on estimated item parameters; standard errors
exclude calibration uncertainty. Multidimensional scores retain the
engine orientation. Individual data may remain identifiable; publication
tables omit them by default.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 300
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE)) {
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  # Example 1: EAP scores with conditional uncertainty
  scores <- form_irt_scores(fit)
  head(scores$scores)
  # Example 2: MAP scores
  head(form_irt_scores(fit, method = "MAP")$scores)
}
#>   complete_position         F1     SE_F1
#> 1                 1  0.8769612 0.6268737
#> 2                 2 -0.5006746 0.6127973
#> 3                 3  0.5153646 0.5968251
#> 4                 4 -0.1716661 0.5905169
#> 5                 5  0.1335055 0.5839473
#> 6                 6 -0.8050684 0.6430934
```
