# Drill down from an association map to one pair

Drill down from an association map to one pair

## Usage

``` r
drill_down(x, var1, var2, ...)
```

## Arguments

- x:

  An \`agri_assoc_matrix\` or raw data.

- var1, var2:

  Variable names.

- ...:

  Passed to \`assoc_test\`.

## Value

List containing contingency table, test, effect, and residuals for
categorical pairs.

## Examples

``` r
d <- data.frame(a=factor(c("x","x","y","y")),b=factor(c("m","n","m","n")))
m <- assoc_matrix(d); drill_down(m,"a","b")
#> $table
#> Contingency table: a x b (n = 4.0)
#>    uy
#> ux  m n
#>   x 1 1
#>   y 1 1
#> Expected counts: min 1.00; 100.0% below 5
#> 
#> $test
#> Association test: fisher 
#> Reason: Small expected/observed counts in a 2 x 2 table. 
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  tab
#> p-value = 1
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  6.412991e-03 1.559335e+02
#> sample estimates:
#> odds ratio 
#>          1 
#> 
#> 
#> $effect
#> Cramer's V = 0.000 (95.0% CI 0.000 to 1.000; multinomial bootstrap)
#> Odds ratio = 1.000
#> 
#> $residuals
#>   row column observed expected residual contribution_chisq p_value p_adjusted
#> 1   x      m        1        1        0                  0       1          1
#> 2   y      m        1        1        0                  0       1          1
#> 3   x      n        1        1        0                  0       1          1
#> 4   y      n        1        1        0                  0       1          1
#>     direction
#> 1 as expected
#> 2 as expected
#> 3 as expected
#> 4 as expected
#> 
drill_down(d,"a","b")
#> $table
#> Contingency table: a x b (n = 4.0)
#>    uy
#> ux  m n
#>   x 1 1
#>   y 1 1
#> Expected counts: min 1.00; 100.0% below 5
#> 
#> $test
#> Association test: fisher 
#> Reason: Small expected/observed counts in a 2 x 2 table. 
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  tab
#> p-value = 1
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  6.412991e-03 1.559335e+02
#> sample estimates:
#> odds ratio 
#>          1 
#> 
#> 
#> $effect
#> Cramer's V = 0.000 (95.0% CI 0.000 to 1.000; multinomial bootstrap)
#> Odds ratio = 1.000
#> 
#> $residuals
#>   row column observed expected residual contribution_chisq p_value p_adjusted
#> 1   x      m        1        1        0                  0       1          1
#> 2   y      m        1        1        0                  0       1          1
#> 3   x      n        1        1        0                  0       1          1
#> 4   y      n        1        1        0                  0       1          1
#>     direction
#> 1 as expected
#> 2 as expected
#> 3 as expected
#> 4 as expected
#> 
drill_down(m,"b","a",method="chisq")
#> $table
#> Contingency table: b x a (n = 4.0)
#>    uy
#> ux  x y
#>   m 1 1
#>   n 1 1
#> Expected counts: min 1.00; 100.0% below 5
#> 
#> $test
#> Association test: chisq 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 0, df = 1, p-value = 1
#> 
#> 
#> $effect
#> Cramer's V = 0.000 (95.0% CI 0.000 to 1.000; multinomial bootstrap)
#> Odds ratio = 1.000
#> 
#> $residuals
#>   row column observed expected residual contribution_chisq p_value p_adjusted
#> 1   m      x        1        1        0                  0       1          1
#> 2   n      x        1        1        0                  0       1          1
#> 3   m      y        1        1        0                  0       1          1
#> 4   n      y        1        1        0                  0       1          1
#>     direction
#> 1 as expected
#> 2 as expected
#> 3 as expected
#> 4 as expected
#> 
```
