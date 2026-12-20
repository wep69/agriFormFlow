# Prepare a sparse document-feature matrix from open responses

Prepare a sparse document-feature matrix from open responses.

## Usage

``` r
form_text(data,text,language=c("pt","en"),stopwords=FALSE,remove_terms=character(),
  ngrams=1L,min_docfreq=2L,min_termfreq=2L)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- text:

  One character response column.

- language:

  Token stopword language, pt or en.

- stopwords:

  Remove language stopwords explicitly (default FALSE).

- remove_terms:

  Additional literal tokens to remove.

- ngrams:

  Positive integer n-gram size. N-grams use the retained token sequence
  after punctuation removal and can cross punctuation; token removal is
  limited to unigrams.

- min_docfreq:

  Minimum number of documents containing a feature.

- min_termfreq:

  Minimum total token count.

## Value

An agri_text object containing a sparse count matrix, aggregate audit
and retained row positions. Treat it as potentially identifying.

## Details

No raw response text is returned. Token counts, row positions and model
objects may still reveal the original text or identities; they are not
anonymized. Protected, missing, blank and empty-after-processing rows
are counted separately. Accents are preserved; URLs, punctuation and
symbols are removed; numbers are kept. Review sensitive content before
sharing any outputs. No stemming or translation is performed. Survey
weights are not used.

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
  # Example 1: sparse document-feature matrix from open responses
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  x
  # Example 2: bigrams
  form_text(d, "response", language = "en", ngrams = 2,
            min_docfreq = 2, min_termfreq = 2)
}
#> $dfm
#> dfm of 60 documents x 66 features (290 occurrences, 93.13% sparsity).
#>       features
#> docs   matter_soil soil_soil soil_fertility fertility_organic organic_fertility
#>   doc1           1         1              1                 1                 1
#>   doc2           0         0              0                 0                 0
#>   doc3           0         0              0                 0                 0
#>   doc4           0         0              0                 0                 0
#>   doc5           0         0              0                 0                 0
#>   doc6           0         0              0                 0                 0
#>       features
#> docs   water_rain rain_water water_well well_rain rain_irrigation
#>   doc1          0          0          0         0               0
#>   doc2          1          1          1         1               1
#>   doc3          0          0          0         0               0
#>   doc4          0          0          0         0               0
#>   doc5          0          0          0         0               0
#>   doc6          0          0          0         2               1
#> [ reached max_ndoc ... 54 more documents, reached max_nfeat ... 56 more
#> features ]
#> 
#> $rows
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50
#> [51] 51 52 53 54 55 56 57 58 59 60
#> 
#> $n_input
#> [1] 60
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
#> [1] 2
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
#> 
#> attr(,"class")
#> [1] "agri_text"
```
