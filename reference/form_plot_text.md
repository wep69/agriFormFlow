# Plot aggregate text analysis results

Plot aggregate text analysis results.

## Usage

``` r
form_plot_text(x,type=c("auto","frequency","network","topics","groups","clusters",
  "map"),language=c("en","pt-BR"),interactive=FALSE)
```

## Arguments

- x:

  Text summary, lexical CA, cluster or topic result.

- type:

  Plot type: auto, frequency, network, topics, groups, clusters, or map.

- language:

  English or Brazilian Portuguese.

- interactive:

  Return a plotly widget instead of ggplot.

## Value

A ggplot or plotly object. Review labels for sensitive content before
export.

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
topics <- list(
  c("soil", "fertility", "lime", "organic", "matter"),
  c("water", "irrigation", "drought", "rain", "well"),
  c("credit", "market", "price", "cooperative", "transport"))
d <- data.frame(
  region = factor(rep(c("dry", "humid"), each = 30)),
  response = vapply(1:60, function(i) {
    tp <- topics[[sample(3, 1)]]
    paste(sample(tp, 6, TRUE), collapse = " ")
  }, character(1)))

if (requireNamespace("quanteda", quietly = TRUE) &&
    requireNamespace("ggplot2", quietly = TRUE)) {
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  s <- form_text_summary(x, top_n = 10, min_cooccur = 2)
  # Example 1: term frequencies
  form_plot_text(s, "frequency")
  # Example 2: cooccurrence network in Portuguese
  form_plot_text(s, "network", language = "pt-BR")
  # Example 3: lexical map by region
  form_plot_text(form_text_ca(x, d$region, min_group = 5), "map")
}
```
