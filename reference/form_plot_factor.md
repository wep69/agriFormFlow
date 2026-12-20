# Factor loadings, CFA diagram and parallel analysis plots

Factor loadings, CFA diagram and parallel analysis plots

## Usage

``` r
form_plot_factor(x,type=c("loadings","parallel","diagram"),language=c("en","pt-BR"))
```

## Arguments

- x:

  An agri_form_efa or agri_form_cfa result.

- type:

  Loadings, parallel analysis (EFA) or simplified diagram (CFA).

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot2 object.

## Details

The CFA diagram depicts standardized measurement loadings only;
thresholds, residuals and factor covariances are omitted. The EFA
loadings plot shows the pattern matrix. Parallel analysis plots the
observed and permutation quantile of the reduced matrix eigenvalues.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("ggplot2", quietly = TRUE) &&
    requireNamespace("psych", quietly = TRUE)) {
  efa <- form_efa(items, paste0("q", 1:6), nfactors = 1,
                  correlation = "pearson", parallel_B = 10, seed = 42)
  # Example 1: loadings plot
  form_plot_factor(efa, "loadings")
  # Example 2: parallel analysis plot
  form_plot_factor(efa, "parallel")
  # Example 3: CFA diagram when lavaan is available
  if (requireNamespace("lavaan", quietly = TRUE)) {
    cfa <- form_cfa(items, list(Access = paste0("q", 1:3),
                                Usefulness = paste0("q", 4:6)),
                    validity = FALSE)
    form_plot_factor(cfa, "diagram")
  }
}
```
