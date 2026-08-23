# Stratified association analysis

Analyze association between two categorical variables while controlling
one or more stratifying variables. General Cochran-Mantel-Haenszel
statistics are reported, and 2 x 2 x K tables additionally receive a
common odds ratio, stratum-specific odds ratios, and a Breslow-Day
homogeneity test.

## Usage

``` r
assoc_stratified(data, x, y, strata, conf_level = 0.95, correction = FALSE)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- x, y:

  Names of the two categorical variables.

- strata:

  One or more stratifying variable names.

- conf_level:

  Confidence level for stratum-specific odds ratios.

- correction:

  Continuity correction passed to \`stats::mantelhaen.test\` and the
  Breslow-Day test for 2 x 2 x K tables.

## Value

An \`agri_assoc_stratified\` object.

## Examples

``` r
set.seed(101)
d <- data.frame(training=factor(sample(c("yes","no"),180,TRUE)),
  adoption=factor(sample(c("yes","no"),180,TRUE)),
  region=factor(sample(c("Coast","Plateau","Valley"),180,TRUE)))
assoc_stratified(d,"training","adoption","region")
#> Registered S3 methods overwritten by 'vcdExtra':
#>   method      from
#>   pairs.table vcd 
#>   print.Kappa vcd 
#> Stratified categorical association
#>             Chisq Df      Prob
#> cor     0.0749314  1 0.7842875
#> rmeans  0.0749314  1 0.7842875
#> cmeans  0.0749314  1 0.7842875
#> general 0.0749314  1 0.7842875
#> 
#>  Mantel-Haenszel chi-squared test without continuity correction
#> 
#> data:  tab
#> Mantel-Haenszel X-squared = 0.074931, df = 1, p-value = 0.7843
#> alternative hypothesis: true common odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.6004208 1.9671103
#> sample estimates:
#> common odds ratio 
#>          1.086781 
#> 
#> 
#>  Breslow-Day test on Homogeneity of Odds Ratios
#> 
#> data:  tab
#> X-squared = 1.2018, df = 2, p-value = 0.5483
#> 
assoc_stratified(d,"training","adoption","region",conf_level=.90)
#> Stratified categorical association
#>             Chisq Df      Prob
#> cor     0.0749314  1 0.7842875
#> rmeans  0.0749314  1 0.7842875
#> cmeans  0.0749314  1 0.7842875
#> general 0.0749314  1 0.7842875
#> 
#>  Mantel-Haenszel chi-squared test without continuity correction
#> 
#> data:  tab
#> Mantel-Haenszel X-squared = 0.074931, df = 1, p-value = 0.7843
#> alternative hypothesis: true common odds ratio is not equal to 1
#> 90 percent confidence interval:
#>  0.6605184 1.7881319
#> sample estimates:
#> common odds ratio 
#>          1.086781 
#> 
#> 
#>  Breslow-Day test on Homogeneity of Odds Ratios
#> 
#> data:  tab
#> X-squared = 1.2018, df = 2, p-value = 0.5483
#> 
d$system <- factor(sample(c("irrigated","rainfed"),180,TRUE))
assoc_stratified(d,"training","adoption",c("region","system"))
#> Stratified categorical association
#>             Chisq Df    Prob
#> cor     0.1051885  1 0.74569
#> rmeans  0.1051885  1 0.74569
#> cmeans  0.1051885  1 0.74569
#> general 0.1051885  1 0.74569
#> 
#>  Mantel-Haenszel chi-squared test without continuity correction
#> 
#> data:  tab
#> Mantel-Haenszel X-squared = 0.10519, df = 1, p-value = 0.7457
#> alternative hypothesis: true common odds ratio is not equal to 1
#> 95 percent confidence interval:
#>  0.6079361 2.0074881
#> sample estimates:
#> common odds ratio 
#>          1.104728 
#> 
#> 
#>  Breslow-Day test on Homogeneity of Odds Ratios
#> 
#> data:  tab
#> X-squared = 2.8823, df = 5, p-value = 0.7181
#> 
```
