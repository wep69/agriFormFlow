# Diagnose an MCA solution

Diagnose an MCA solution

## Usage

``` r
mca_diagnostics(
  x,
  axes = 1:min(2, ncol(x$categories$coord)),
  min_contribution = NULL,
  min_cos2 = NULL
)
```

## Arguments

- x:

  An \`agri_mca\` object.

- axes:

  Axes to summarize.

- min_contribution:

  Optional minimum contribution for highlighted categories.

- min_cos2:

  Optional minimum cos-squared quality.

## Value

List containing inertia and category diagnostics.

## Examples

``` r
set.seed(71)
d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
              b=factor(sample(c("m","n"),120,TRUE)),
              c=factor(sample(c("u","v","w"),120,TRUE)),
              q=factor(sample(c("p","q"),120,TRUE)))
if(requireNamespace("ca",quietly=TRUE)){z<-mca_fit(d,method="adjusted");mca_diagnostics(z)}
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension       value   percent
#> 1         1 0.014852214 54.162285
#> 2         2 0.002376803  8.667602
#> 3         3 0.001212137  4.420357
#> 
#> $category_contrib
#>            [,1]        [,2]
#> a:a 0.199920021 0.068001726
#> a:b 0.086613164 0.091765909
#> a:c 0.009270473 0.275941549
#> b:m 0.008248455 0.211497016
#> b:n 0.006979462 0.178959014
#> c:u 0.016100343 0.013992328
#> c:v 0.134386190 0.110482950
#> c:w 0.219400994 0.042169871
#> q:p 0.175494494 0.003954300
#> q:q 0.143586404 0.003235337
#> 
#> $category_cos2
#>           [,1]       [,2]
#> a:a 0.70231417 0.03822936
#> a:b 0.70960265 0.12031359
#> a:c 0.09376246 0.44662823
#> b:m 0.06968550 0.28594072
#> b:n 0.06968550 0.28594072
#> c:u 0.14084198 0.01958795
#> c:v 0.56612694 0.07448287
#> c:w 0.61923047 0.01904662
#> q:p 0.76668099 0.00276454
#> q:q 0.76668099 0.00276454
#> 
#> $passive
#> character(0)
#> 
if (requireNamespace("ca", quietly=TRUE)) {
  z <- mca_fit(d, method="indicator")
  mca_diagnostics(z, axes=1)
}
#> $method
#> [1] "indicator"
#> 
#> $inertia
#>   dimension     value  percent
#> 1         1 0.3414022 22.76015
#> 2         2 0.2865643 19.10429
#> 3         3 0.2761118 18.40745
#> 4         4 0.2336021 15.57347
#> 5         5 0.1960974 13.07316
#> 6         6 0.1662221 11.08147
#> 
#> $category_contrib
#>            [,1]
#> a:a 0.199920021
#> a:b 0.086613164
#> a:c 0.009270473
#> b:m 0.008248455
#> b:n 0.006979462
#> c:u 0.016100343
#> c:v 0.134386190
#> c:w 0.219400994
#> q:p 0.175494494
#> q:q 0.143586404
#> 
#> $category_cos2
#>           [,1]
#> a:a 0.37656907
#> a:b 0.18433202
#> a:c 0.01998922
#> b:m 0.02079538
#> b:n 0.02079538
#> c:u 0.03217577
#> c:v 0.27187998
#> c:w 0.46693398
#> q:p 0.43573974
#> q:q 0.43573974
#> 
#> $passive
#> character(0)
#> 
if (requireNamespace("ca", quietly=TRUE)) {
  z <- mca_fit(d, method="adjusted")
  mca_diagnostics(z, min_cos2=.2)
}
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension       value   percent
#> 1         1 0.014852214 54.162285
#> 2         2 0.002376803  8.667602
#> 3         3 0.001212137  4.420357
#> 
#> $category_contrib
#>            [,1]        [,2]
#> a:a 0.199920021 0.068001726
#> a:b 0.086613164 0.091765909
#> a:c 0.009270473 0.275941549
#> b:m 0.008248455 0.211497016
#> b:n 0.006979462 0.178959014
#> c:v 0.134386190 0.110482950
#> c:w 0.219400994 0.042169871
#> q:p 0.175494494 0.003954300
#> q:q 0.143586404 0.003235337
#> 
#> $category_cos2
#>           [,1]       [,2]
#> a:a 0.70231417 0.03822936
#> a:b 0.70960265 0.12031359
#> a:c 0.09376246 0.44662823
#> b:m 0.06968550 0.28594072
#> b:n 0.06968550 0.28594072
#> c:v 0.56612694 0.07448287
#> c:w 0.61923047 0.01904662
#> q:p 0.76668099 0.00276454
#> q:q 0.76668099 0.00276454
#> 
#> $passive
#> character(0)
#> 
```
