# Summarize term frequencies and document cooccurrences

Summarize term frequencies and document cooccurrences.

## Usage

``` r
form_text_summary(x,top_n=30L,min_cooccur=2L)
```

## Arguments

- x:

  A form_text result.

- top_n:

  Number of features used in the summary and cooccurrence network.

- min_cooccur:

  Minimum number of shared documents per edge.

## Value

An agri_text_summary with term counts, document frequency, mean TF-IDF
and edges (document presence, not a window).

## Details

TF-IDF uses quanteda defaults, count TF and log10 inverse document
frequency. Jaccard is shared documents divided by union. Terms and edges
may disclose sensitive information. No significance tests are made.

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
  # Example 1: term frequencies and cooccurrences
  form_text_summary(x, top_n = 10, min_cooccur = 2)
  # Example 2: top five terms
  form_text_summary(x, top_n = 5, min_cooccur = 3)
}
#> $terms
#>         term frequency documents document_prop mean_tfidf
#> 1     matter        34        20     0.3333333  0.2703687
#> 2      water        32        17     0.2833333  0.2921079
#> 3 irrigation        31        17     0.2833333  0.2829795
#> 4  fertility        30        19     0.3166667  0.2496988
#> 5       rain        27        15     0.2500000  0.2709270
#> 
#> $edges
#>         from         to documents   jaccard
#> 1      water irrigation        13 0.6190476
#> 2     matter  fertility        16 0.6956522
#> 3      water       rain        11 0.5238095
#> 4 irrigation       rain        11 0.5238095
#> 
#> $audit
#>                   status  n
#> 1              protected  0
#> 2                missing  0
#> 3                  blank  0
#> 4 empty_after_processing  0
#> 5               retained 60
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
#> $metadata$top_n
#> [1] 5
#> 
#> $metadata$min_cooccur
#> [1] 3
#> 
#> $metadata$n_documents
#> [1] 60
#> 
#> $metadata$n_features
#> [1] 15
#> 
#> 
#> attr(,"class")
#> [1] "agri_text_summary"
```
