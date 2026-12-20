# Compare EGA and EFA item allocations descriptively

Compare EGA and EFA item allocations descriptively.

## Usage

``` r
form_ega_compare(ega,efa)
```

## Arguments

- ega:

  A form_ega result.

- efa:

  A form_efa result fitted to the same substantive sample and items.

## Value

An agri_network_compare with allocations and adjusted Rand index for
assigned items.

## Details

Requires same item set and complete-case count but cannot verify
identical respondents; analyst must confirm. EFA uses largest absolute
pattern loading, with ties unassigned. Does not select a superior
method.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

if (requireNamespace("EGAnet", quietly = TRUE) &&
    requireNamespace("psych", quietly = TRUE)) {
  ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
  efa <- form_efa(d, names(d), nfactors = 2, correlation = "pearson")
  # Example 1: descriptive comparison of item allocations
  form_ega_compare(ega, efa)
}
#> $allocations
#>   item EGA EFA
#> 1    a   1   2
#> 2    b   1   2
#> 3    c   1   2
#> 4    e   2   1
#> 5    f   2   1
#> 6    g   2   1
#> 
#> $comparison
#>   n_assigned ega_dimensions efa_factors ARI
#> 1          6              2           2   1
#> 
#> attr(,"class")
#> [1] "agri_network_compare"
```
