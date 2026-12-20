# Flag or explicitly collapse sparse categorical levels

Flag or explicitly collapse sparse categorical levels

## Usage

``` r
form_sparse_categories(
  data,
  variables = NULL,
  min_n = 10,
  min_prop = 0.02,
  action = c("flag", "collapse"),
  mapping = NULL
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- variables:

  Categorical variables inspected; defaults to all categorical
  variables.

- min_n:

  Minimum count before a category is flagged.

- min_prop:

  Minimum proportion before a category is flagged.

- action:

  \`flag\` or \`collapse\`. Collapsing is never automatic.

- mapping:

  Named list of named vectors \`old_level = new_level\`, required for
  \`collapse\`.

## Value

An \`agri_sparse_categories\` object with diagnostics and an updated
\`agri_form_data\` object.

## Details

Collapsing cannot change protected missingness or passive categories.

## Examples

``` r
d <- data.frame(
  irrig=factor(c(rep("drip",10),rep("rainfed",8),"other")),
  soil=factor(rep(c("tested","not"), length.out=19)))
form_sparse_categories(d,min_n=3)
#> Sparse-category audit | action: flag 
#> 1 flagged category rows
#>  variable category n proportion flag
#>     irrig    other 1 0.05263158 TRUE
form_sparse_categories(d,variables="irrig",min_prop=.10)
#> Sparse-category audit | action: flag 
#> 2 flagged category rows
#>  variable category n proportion flag
#>     irrig    other 1 0.05263158 TRUE
#>     irrig  rainfed 8 0.42105263 TRUE
form_sparse_categories(d,action="collapse",mapping=list(irrig=c(other="rainfed")),min_n=3)
#> Sparse-category audit | action: collapse 
#> 1 flagged category rows
#>  variable category n proportion flag
#>     irrig    other 1 0.05263158 TRUE
```
