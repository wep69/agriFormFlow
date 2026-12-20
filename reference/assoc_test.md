# Test association between two questionnaire variables

Test association between two questionnaire variables

## Usage

``` r
assoc_test(
  data,
  x = NULL,
  y = NULL,
  method = c("auto", "chisq", "fisher", "montecarlo", "rao_scott", "kendall", "mcnemar",
    "stuart_maxwell", "mantelhaen"),
  design = NULL,
  paired = FALSE,
  strata = NULL,
  B = 9999
)
```

## Arguments

- data:

  A data frame, \`agri_form_data\`, \`agri_form_design\`,
  \`agri_assoc_table\`, or a two-way matrix/table.

- x, y:

  Variable names when \`data\` is not already a table object.

- method:

  \`auto\`, \`chisq\`, \`fisher\`, \`montecarlo\`, \`rao_scott\`,
  \`kendall\`, \`mcnemar\`, \`stuart_maxwell\`, or \`mantelhaen\`.

- design:

  Optional survey design.

- paired:

  Logical; observations are paired/repeated.

- strata:

  Optional stratifying variable for Mantel-Haenszel tests.

- B:

  Number of Monte Carlo replicates.

## Value

An \`agri_assoc_test\` object with method rationale and \`htest\`
backend result.

## Examples

``` r
d <- data.frame(a=factor(c("x","x","y","y","x","y")), b=factor(c("m","m","n","m","n",
  "n")))
assoc_test(d,"a","b")
#> Association test: fisher 
#> Reason: Small expected/observed counts in a 2 x 2 table. 
#> 
#>  Fisher's Exact Test for Count Data
#> 
#> data:  tab
#> p-value = 1
#> alternative hypothesis: true odds ratio is not equal to 1
#> 95 percent confidence interval:
#>    0.06740303 350.56148696
#> sample estimates:
#> odds ratio 
#>    3.10575 
#> 
assoc_test(d,"a","b",method="chisq")
#> Association test: chisq 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 0.66667, df = 1, p-value = 0.4142
#> 
paired <- matrix(c(35,10,4,31), 2); assoc_test(paired, method="mcnemar", paired=TRUE)
#> Association test: mcnemar 
#> 
#>  McNemar's Chi-squared test with continuity correction
#> 
#> data:  tab
#> McNemar's chi-squared = 1.7857, df = 1, p-value = 0.1814
#> 
```
