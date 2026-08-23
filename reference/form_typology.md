# Create exploratory farmer or farm typologies

Create exploratory farmer or farm typologies

## Usage

``` r
form_typology(
  x,
  active = NULL,
  dims = 1:2,
  k = NULL,
  k_range = 2:6,
  method = c("ward", "kmeans"),
  seed = 123
)
```

## Arguments

- x:

  An \`agri_mca\` or \`agri_mixed\` object, or raw form data.

- active:

  Active categorical variables when raw data are supplied.

- dims:

  Dimensions used for clustering.

- k:

  Number of clusters. If \`NULL\`, candidate values are compared by mean
  silhouette.

- k_range:

  Candidate cluster counts.

- method:

  \`ward\` or \`kmeans\`.

- seed:

  Random seed.

## Value

An \`agri_typology\` object with clusters and selection diagnostics.

## Examples

``` r
set.seed(3)
d <- data.frame(a=factor(sample(letters[1:3],80,TRUE)),
  b=factor(sample(c("yes","no"),80,TRUE)),
  c=factor(sample(c("low","mid","high"),80,TRUE)))
if(requireNamespace("ca",quietly=TRUE)) form_typology(d,k=3)
#> Exploratory typology
#> Method: ward | k: 3 | dimensions: 1,2 
#>  k silhouette
#>  2  0.3777758
#>  3  0.5285759
#>  4  0.5869267
#>  5  0.6743405
#>  6  0.7990283
if (requireNamespace("ca", quietly=TRUE)) {
  m <- mca_fit(d, method="indicator")
  form_typology(m, k=2, dims=1:2)
}
#> Exploratory typology
#> Method: ward | k: 2 | dimensions: 1,2 
#>  k silhouette
#>  2  0.3777758
#>  3  0.5285759
#>  4  0.5869267
#>  5  0.6743405
#>  6  0.7990283
if (requireNamespace("ca", quietly=TRUE) &&
    requireNamespace("cluster", quietly=TRUE))
  form_typology(d, k=NULL, k_range=2:4)
#> Exploratory typology
#> Method: ward | k: 4 | dimensions: 1,2 
#>  k silhouette
#>  2  0.3777758
#>  3  0.5285759
#>  4  0.5869267
```
