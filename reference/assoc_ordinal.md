# Ordinal association measures and trend inference

Ordinal association measures and trend inference

## Usage

``` r
assoc_ordinal(
  data,
  x = NULL,
  y = NULL,
  conf_level = 0.95,
  somers_direction = c("row", "column")
)
```

## Arguments

- data:

  Raw data, an \`agri_assoc_table\`, or a two-way table.

- x, y:

  Variable names when raw data are supplied.

- conf_level:

  Confidence level for ordinal association measures.

- somers_direction:

  Direction for the primary Somers' D estimate.

## Value

An \`agri_assoc_ordinal\` object containing Gamma, Somers' D, Kendall
tau-b, Stuart tau-c, and an ordered linear-by-linear test when raw
paired observations are available.

## Examples

``` r
lev <- c("low","medium","high")
d <- data.frame(farm_size=ordered(c("low","medium","high","medium","high","low"),
  levels=lev),
  adoption=ordered(c("low","medium","high","high","high","medium"),levels=lev))
assoc_ordinal(d,"farm_size","adoption")
#> Ordinal association measures
#>                measure  estimate  conf_low conf_high
#>  Goodman-Kruskal gamma 1.0000000 1.0000000 1.0000000
#>    Somers D row|column 0.8181818 0.4854311 1.0000000
#>    Somers D column|row 0.7500000 0.5190160 0.9809840
#>          Kendall tau-b 0.7833495 0.5958265 0.9708724
#>           Stuart tau-c 0.7500000 0.5190160 0.9809840
#> 
#>  Asymptotic Linear-by-Linear Association Test
#> 
#> data:  .y (ordered) by .x (low < medium < high)
#> Z = 1.8371, p-value = 0.06619
#> alternative hypothesis: two.sided
#> 
assoc_ordinal(d,"farm_size","adoption",somers_direction="column")
#> Ordinal association measures
#>                measure  estimate  conf_low conf_high
#>  Goodman-Kruskal gamma 1.0000000 1.0000000 1.0000000
#>    Somers D row|column 0.8181818 0.4854311 1.0000000
#>    Somers D column|row 0.7500000 0.5190160 0.9809840
#>          Kendall tau-b 0.7833495 0.5958265 0.9708724
#>           Stuart tau-c 0.7500000 0.5190160 0.9809840
#> 
#>  Asymptotic Linear-by-Linear Association Test
#> 
#> data:  .y (ordered) by .x (low < medium < high)
#> Z = 1.8371, p-value = 0.06619
#> alternative hypothesis: two.sided
#> 
tab <- matrix(c(20,5,2,4,18,6,1,5,19),3,byrow=TRUE)
assoc_ordinal(tab,conf_level=.90)
#> Ordinal association measures
#>                measure  estimate  conf_low conf_high
#>  Goodman-Kruskal gamma 0.8371532 0.7275452 0.9467612
#>    Somers D row|column 0.6513374 0.5320649 0.7706099
#>    Somers D column|row 0.6513374 0.5321192 0.7705556
#>          Kendall tau-b 0.6513374 0.5321660 0.7705088
#>           Stuart tau-c 0.6506250 0.5307243 0.7705257
```
