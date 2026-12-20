# Explore lexical correspondence between respondent groups

Explore lexical correspondence between respondent groups.

## Usage

``` r
form_text_ca(x,group,min_group=5L,nd=2L,max_mb=128)
```

## Arguments

- x:

  A form_text result.

- group:

  Categorical vector aligned to original rows; mask protected group
  values before supplying it.

- min_group:

  Minimum retained documents per group.

- nd:

  Number of CA axes.

- max_mb:

  Maximum approximate dense group-feature table storage in MiB (not peak
  memory).

## Value

An agri_text_ca object with descriptive CA, group counts and metadata.

## Details

Uses aggregate token counts, not independent respondents. No chi-square
p-values or bootstrap inference for tokens. Long responses contribute
more tokens.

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

if (requireNamespace("quanteda", quietly = TRUE)) {
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  # Example 1: lexical correspondence between regions
  form_text_ca(x, d$region, min_group = 5)
}
#> $fit
#> Correspondence analysis
#> Backend: native | n: 360 
#>   Dimension Eigenvalue Percent
#> 1         1 0.06623835     100
#> Total inertia 0.066238 | chi-square/n 0.066238
#> 
#> $groups
#>       group documents tokens
#> dry     dry        30    180
#> humid humid        30    180
#> 
#> $metadata
#> $metadata$text
#> [1] "response"
#> 
#> $metadata$language
#> [1] "en"
#> 
#> $metadata$stopwords
#> [1] FALSE
#> 
#> $metadata$custom_removed
#> [1] 0
#> 
#> $metadata$ngrams
#> [1] 1
#> 
#> $metadata$min_docfreq
#> [1] 2
#> 
#> $metadata$min_termfreq
#> [1] 2
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive token-count CA; no independent-token inference"
#> 
#> 
#> attr(,"class")
#> [1] "agri_text_ca"
```
