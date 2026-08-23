# Diagnostics and interpretation quantities for correspondence analysis

Diagnostics and interpretation quantities for correspondence analysis

## Usage

``` r
ca_diagnostics(x, axes = seq_along(x$eigen))
```

## Arguments

- x:

  An \`agri_ca\` object.

- axes:

  Axes to retain in contribution/cos2 tables.

## Value

List of eigenvalues, inertia identity, row and column diagnostics.

## Examples

``` r
z<-ca_fit(matrix(c(20,10,8,22),2),backend="native")
ca_diagnostics(z)
#> $eigen
#>   dimension eigenvalue percent cumulative
#> 1         1  0.1607143     100        100
#> 
#> $total_inertia
#> [1] 0.1607143
#> 
#> $chisq_over_n
#> [1] 0.1607143
#> 
#> $inertia_difference
#> [1] -5.551115e-17
#> 
#> $row_contrib
#>           Dim1
#> [1,] 0.5333333
#> [2,] 0.4666667
#> 
#> $row_cos2
#>      Dim1
#> [1,]    1
#> [2,]    1
#> 
#> $col_contrib
#>      Dim1
#> [1,]  0.5
#> [2,]  0.5
#> 
#> $col_cos2
#>      Dim1
#> [1,]    1
#> [2,]    1
#> 
ca_diagnostics(z,axes=1)
#> $eigen
#>   dimension eigenvalue percent cumulative
#> 1         1  0.1607143     100        100
#> 
#> $total_inertia
#> [1] 0.1607143
#> 
#> $chisq_over_n
#> [1] 0.1607143
#> 
#> $inertia_difference
#> [1] -5.551115e-17
#> 
#> $row_contrib
#>           Dim1
#> [1,] 0.5333333
#> [2,] 0.4666667
#> 
#> $row_cos2
#>      Dim1
#> [1,]    1
#> [2,]    1
#> 
#> $col_contrib
#>      Dim1
#> [1,]  0.5
#> [2,]  0.5
#> 
#> $col_cos2
#>      Dim1
#> [1,]    1
#> [2,]    1
#> 
ca_diagnostics(z,axes=c(1,2))
#> $eigen
#>   dimension eigenvalue percent cumulative
#> 1         1  0.1607143     100        100
#> 
#> $total_inertia
#> [1] 0.1607143
#> 
#> $chisq_over_n
#> [1] 0.1607143
#> 
#> $inertia_difference
#> [1] -5.551115e-17
#> 
#> $row_contrib
#>           Dim1
#> [1,] 0.5333333
#> [2,] 0.4666667
#> 
#> $row_cos2
#>      Dim1
#> [1,]    1
#> [2,]    1
#> 
#> $col_contrib
#>      Dim1
#> [1,]  0.5
#> [2,]  0.5
#> 
#> $col_cos2
#>      Dim1
#> [1,]    1
#> [2,]    1
#> 
```
