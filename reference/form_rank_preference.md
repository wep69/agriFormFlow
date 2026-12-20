# Bradley-Terry and Plackett-Luce preferences

Bradley-Terry and Plackett-Luce preferences.

## Usage

``` r
form_rank_preference(rankings, model = c("plackett_luce", "bradley_terry"), npseudo = 0)
```

## Arguments

- rankings:

  Numeric matrix of independent rankings; zero means item not
  offered/ranked in the subset; positive integer ranks may tie.

- model:

  Plackett-Luce or strict paired Bradley-Terry.

- npseudo:

  Nonnegative pseudo-ranking weight; default zero.

## Value

Engine and normalized worths conditional on model. Not top-k censoring;
no repeated respondent adjustment.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("PlackettLuce", quietly = TRUE)) {
  r <- rbind(c(1,2,0),c(2,1,0),c(1,0,2),c(2,0,1),c(0,1,2),c(0,2,1))
  colnames(r) <- c("a","b","c")
  form_rank_preference(r,"bradley_terry")$worth
}
#>   item     worth
#> 1    a 0.3333333
#> 2    b 0.3333333
#> 3    c 0.3333333
```
