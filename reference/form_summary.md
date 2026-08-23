# Summarize form variables

Summarize form variables

## Usage

``` r
form_summary(data, variables = NULL, conf_level = 0.95)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- variables:

  Optional variables.

- conf_level:

  Confidence level for binomial category proportions.

## Value

An \`agri_form_summary\` object with categorical and quantitative
summaries.

## Examples

``` r
d <- data.frame(region=c("A","B","A"), area=c(2,5,4))
form_summary(d)
#> Categorical summary
#>  variable category n proportion conf_low conf_high
#>    region        A 2  0.6666667 0.133232  1.000000
#>    region        B 1  0.3333333 0.000000  0.866768
#> 
#> Quantitative summary
#>  variable n     mean       sd median q1  q3 min max
#>      area 3 3.666667 1.527525      4  3 4.5   2   5
form_summary(d, variables="region")
#> Categorical summary
#>  variable category n proportion conf_low conf_high
#>    region        A 2  0.6666667 0.133232  1.000000
#>    region        B 1  0.3333333 0.000000  0.866768
form_summary(d, conf_level=.90)
#> Categorical summary
#>  variable category n proportion  conf_low conf_high
#>    region        A 2  0.6666667 0.2189942 1.0000000
#>    region        B 1  0.3333333 0.0000000 0.7810058
#> 
#> Quantitative summary
#>  variable n     mean       sd median q1  q3 min max
#>      area 3 3.666667 1.527525      4  3 4.5   2   5
```
