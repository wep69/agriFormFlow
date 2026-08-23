# Analyze paired or repeated categorical responses

Selects McNemar, exact McNemar, Stuart-Maxwell, Bowker symmetry, or
Cochran's Q according to the paired response structure.

## Usage

``` r
assoc_paired(
  data,
  before = NULL,
  after = NULL,
  variables = NULL,
  method = c("auto", "mcnemar", "mcnemar_exact", "stuart_maxwell", "bowker", "cochran_q"),
  conf_level = 0.95
)
```

## Arguments

- data:

  Raw paired data or a square contingency matrix/table.

- before, after:

  Names of two paired response variables.

- variables:

  Three or more repeated binary variables for Cochran's Q.

- method:

  \`auto\`, \`mcnemar\`, \`mcnemar_exact\`, \`stuart_maxwell\`,
  \`bowker\`, or \`cochran_q\`.

- conf_level:

  Confidence level used by exact McNemar.

## Value

An \`agri_assoc_paired\` object.

## Examples

``` r
tab <- matrix(c(42,12,5,41),2,byrow=TRUE,
  dimnames=list(before=c("adopt","not"),after=c("adopt","not")))
assoc_paired(tab)
#> Paired categorical analysis | mcnemar 
#> 
#>  McNemar's Chi-squared test with continuity correction
#> 
#> data:  tab
#> McNemar's chi-squared = 2.1176, df = 1, p-value = 0.1456
#> 
d <- data.frame(pre=c("no","no","yes","no","yes","yes"),
                post=c("yes","no","yes","yes","yes","no"))
assoc_paired(d,"pre","post",method="mcnemar_exact")
#> Paired categorical analysis | mcnemar_exact 
#> 
#>  Exact conditional McNemar test
#> 
#> data:  paired contingency table
#> discordant = 3, p-value = 1
#> alternative hypothesis: true paired odds ratio is not equal to 1
#> 95 percent confidence interval:
#>    0.1041175 117.9943739
#> sample estimates:
#> paired odds ratio 
#>                 2 
#> 
q <- data.frame(t1=c(1,1,0,0,1,0),t2=c(1,0,0,1,1,0),t3=c(1,1,1,0,0,0))
assoc_paired(q,variables=c("t1","t2","t3"))
#> Paired categorical analysis | cochran_q 
#> 
#>  Cochran's Q test
#> 
#> data:  y
#> Q = 0, df = 2, p-value = 1
#> 
```
