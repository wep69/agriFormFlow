# Correspondence analysis with explicit Greenacre-style diagnostics

Correspondence analysis with explicit Greenacre-style diagnostics

## Usage

``` r
ca_fit(
  data,
  x = NULL,
  y = NULL,
  nd = 2,
  backend = c("auto", "ca", "native"),
  suprow = NA,
  supcol = NA,
  subsetrow = NA,
  subsetcol = NA
)
```

## Arguments

- data:

  Two-way table/matrix, an \`agri_assoc_table\`, or raw data.

- x, y:

  Variable names when raw data are supplied.

- nd:

  Number of dimensions.

- backend:

  \`auto\`, \`ca\`, or \`native\`.

- suprow, supcol:

  Supplementary row/column indices or names. Supplementary points are
  projected without contributing to the active geometry.

- subsetrow, subsetcol:

  Active subset indices or names for subset CA (ca backend only; cannot
  be combined with supplementary points).

## Value

An \`agri_ca\` object containing profiles, masses, chi-square geometry,
coordinates, contributions, cos-squared values, inertia, and the backend
fit.

## Details

The reference table excludes supplementary and zero-mass margins. `n`,
`expected` and `chisq` refer to that table; `table` preserves the input
with generated labels if needed. Subset CA retains reference masses
without renormalization. The full spectrum includes numerical zero
eigenvalues, but coordinates are only available for retained positive
axes. Zero-distance cos2 is undefined. Fractional frequencies are
permitted for descriptive geometry, not count inference.

## References

Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC
Press. Nenadic O, Greenacre M (2007). Journal of Statistical Software
20(3), 1-13.

## Examples

``` r
tab <- matrix(c(30,10,5,15,20,25), nrow=3, byrow=TRUE,
  dimnames=list(c("North","Central","South"), c("Adopt","No")))
ca_fit(tab,backend="native")
#> Correspondence analysis
#> Backend: native | n: 105 
#>   Dimension Eigenvalue Percent
#> 1         1  0.1462121     100
#> Total inertia 0.146212 | chi-square/n 0.146212
if(requireNamespace("ca",quietly=TRUE)) ca_fit(tab,backend="ca")
#> Correspondence analysis
#> Backend: ca | n: 105 
#>   Dimension Eigenvalue Percent
#> 1         1  0.1462121     100
#> Total inertia 0.146212 | chi-square/n 0.146212
d <- data.frame(region=rep(c("N","S"), each=20),
                adopt=rep(c("yes","no"),20))
ca_fit(d, "region", "adopt")
#> Correspondence analysis
#> Backend: ca | n: 40 
#>   Dimension Eigenvalue Percent
#> 1         1          0      NA
#> Total inertia 0.000000 | chi-square/n 0.000000
```
