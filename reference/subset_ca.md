# Subset correspondence analysis

Subset correspondence analysis

## Usage

``` r
subset_ca(x, rows = NULL, cols = NULL, nd = 2)
```

## Arguments

- x:

  An \`agri_ca\` object or a two-way table.

- rows, cols:

  Row and column indices/names retained as the active subset.

- nd:

  Number of dimensions.

## Value

An \`agri_ca\` subset solution using the \`ca\` backend.

## Examples

``` r
tab<-matrix(c(20,10,5,12,25,8,9,7,18),3,dimnames=list(c("A","B","Other"),c("yes","no",
  "DK")))
if(requireNamespace("ca",quietly=TRUE)) subset_ca(tab,rows=c("A","B"),cols=c("yes","no"))
#> Correspondence analysis
#> Backend: ca | n: 114 
#>   Dimension Eigenvalue  Percent
#> 1         1 0.07921801 87.05533
#> 2         2 0.01177930 12.94467
#> Total inertia 0.090997 | reference chi-square/n 0.224249
if(requireNamespace("ca",quietly=TRUE)) subset_ca(tab,rows=1:2,cols=1:2)
#> Correspondence analysis
#> Backend: ca | n: 114 
#>   Dimension Eigenvalue  Percent
#> 1         1 0.07921801 87.05533
#> 2         2 0.01177930 12.94467
#> Total inertia 0.090997 | reference chi-square/n 0.224249
if(requireNamespace("ca",quietly=TRUE)) subset_ca(ca_fit(tab),rows=1:2,cols=1:2,nd=1)
#> Correspondence analysis
#> Backend: ca | n: 114 
#>   Dimension Eigenvalue  Percent
#> 1         1 0.07921801 87.05533
#> 2         2 0.01177930 12.94467
#> Total inertia 0.090997 | reference chi-square/n 0.224249
```
