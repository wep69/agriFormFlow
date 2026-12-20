# Plot latent class profiles, selection criteria or bootstrap uncertainty

Plot latent class profiles, selection criteria or bootstrap uncertainty.

## Usage

``` r
form_plot_lca(x,type=c("profiles","criteria","classes","dependence","uncertainty"),
  language=c("en","pt-BR"))
```

## Arguments

- x:

  LCA fit, comparison, diagnostics or bootstrap object.

- type:

  Plot type: profiles, criteria, classes, dependence or uncertainty.

- language:

  English or Brazilian Portuguese.

## Value

Editable ggplot2 object; no individual identifiers shown.

## See also

Worked usage in
[`vignette("v10-farmer-typologies")`](https://wep69.github.io/agriFormFlow/articles/v10-farmer-typologies.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
d <- as.data.frame(lapply(1:5, function(j) {
  factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
                  probs[[2]][j] * (class == 2), "yes", "no"),
         levels = c("no", "yes"))
}))
names(d) <- paste0("q", 1:5)
d$area <- rnorm(n, 10, 3)

if (requireNamespace("poLCA", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
  # Example 1: class profiles
  form_plot_lca(fit, "profiles")
  # Example 2: class sizes in Portuguese
  form_plot_lca(fit, "classes", language = "pt-BR")
  # Example 3: profiles with Portuguese labels
  form_plot_lca(fit, "profiles", language = "pt-BR")
}
```
