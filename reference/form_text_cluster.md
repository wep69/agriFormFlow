# Cluster documents using cosine distance and average linkage

Cluster documents using cosine distance and average linkage.

## Usage

``` r
form_text_cluster(x,k=2L,max_mb=128)
```

## Arguments

- x:

  A form_text result.

- k:

  Number of clusters.

- max_mb:

  Maximum approximate dense pairwise matrix storage in MiB.

## Value

An agri_text_cluster object with cluster sizes and private row
assignments.

## Details

Uses count TF-IDF; documents with zero TF-IDF are rejected. No automatic
cluster naming or validation of true classes.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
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
  # Example 1: cosine-distance document clusters
  form_text_cluster(x, k = 3)
  # Example 2: two clusters
  form_text_cluster(x, k = 2)
}
#> $sizes
#>   cluster documents
#> 1       1        44
#> 2       2        16
#> 
#> $assignments
#>    row cluster
#> 1    1       1
#> 2    2       1
#> 3    3       1
#> 4    4       2
#> 5    5       1
#> 6    6       1
#> 7    7       1
#> 8    8       2
#> 9    9       1
#> 10  10       1
#> 11  11       1
#> 12  12       1
#> 13  13       1
#> 14  14       1
#> 15  15       1
#> 16  16       1
#> 17  17       1
#> 18  18       1
#> 19  19       1
#> 20  20       2
#> 21  21       1
#> 22  22       2
#> 23  23       2
#> 24  24       2
#> 25  25       1
#> 26  26       1
#> 27  27       1
#> 28  28       1
#> 29  29       1
#> 30  30       1
#> 31  31       2
#> 32  32       1
#> 33  33       2
#> 34  34       1
#> 35  35       1
#> 36  36       1
#> 37  37       1
#> 38  38       1
#> 39  39       2
#> 40  40       2
#> 41  41       1
#> 42  42       1
#> 43  43       2
#> 44  44       1
#> 45  45       1
#> 46  46       1
#> 47  47       1
#> 48  48       2
#> 49  49       1
#> 50  50       1
#> 51  51       2
#> 52  52       1
#> 53  53       1
#> 54  54       1
#> 55  55       1
#> 56  56       2
#> 57  57       2
#> 58  58       2
#> 59  59       1
#> 60  60       1
#> 
#> $metadata
#> $metadata$k
#> [1] 2
#> 
#> $metadata$method
#> [1] "average linkage; cosine distance on TF-IDF"
#> 
#> 
#> attr(,"class")
#> [1] "agri_text_cluster"
```
