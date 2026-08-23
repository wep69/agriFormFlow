# Post-hoc cell residuals after a contingency-table test

Post-hoc cell residuals after a contingency-table test

## Usage

``` r
assoc_residuals(x, type = c("adjusted", "pearson"), p_adjust = "BH")
```

## Arguments

- x:

  An \`agri_assoc_table\` object.

- type:

  \`adjusted\` or \`pearson\` residuals.

- p_adjust:

  Multiplicity correction for cell-wise two-sided normal tests.

## Value

Data frame of cells, observed/expected values, residuals, contributions,
and adjusted p-values.

## Examples

``` r
z <- assoc_table(data.frame(a=c("x","x","y","y"),b=c("m","m","n","m")),"a","b")
assoc_residuals(z)
#>   row column observed expected  residual contribution_chisq   p_value
#> 1   x      m        2      1.5  1.154701          0.1666667 0.2482131
#> 2   y      m        1      1.5 -1.154701          0.1666667 0.2482131
#> 3   x      n        0      0.5 -1.154701          0.5000000 0.2482131
#> 4   y      n        1      0.5  1.154701          0.5000000 0.2482131
#>   p_adjusted      direction
#> 1  0.2482131 above expected
#> 2  0.2482131 below expected
#> 3  0.2482131 below expected
#> 4  0.2482131 above expected
assoc_residuals(z,type="pearson")
#>   row column observed expected   residual contribution_chisq   p_value
#> 1   x      m        2      1.5  0.4082483          0.1666667 0.6830914
#> 2   y      m        1      1.5 -0.4082483          0.1666667 0.6830914
#> 3   x      n        0      0.5 -0.7071068          0.5000000 0.4795001
#> 4   y      n        1      0.5  0.7071068          0.5000000 0.4795001
#>   p_adjusted      direction
#> 1  0.6830914 above expected
#> 2  0.6830914 below expected
#> 3  0.6830914 below expected
#> 4  0.6830914 above expected
assoc_residuals(z,p_adjust="holm")
#>   row column observed expected  residual contribution_chisq   p_value
#> 1   x      m        2      1.5  1.154701          0.1666667 0.2482131
#> 2   y      m        1      1.5 -1.154701          0.1666667 0.2482131
#> 3   x      n        0      0.5 -1.154701          0.5000000 0.2482131
#> 4   y      n        1      0.5  1.154701          0.5000000 0.2482131
#>   p_adjusted      direction
#> 1  0.9928523 above expected
#> 2  0.9928523 below expected
#> 3  0.9928523 below expected
#> 4  0.9928523 above expected
```
