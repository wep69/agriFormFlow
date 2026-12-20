# Describe MCA dimensions with variables and categories

Describe MCA dimensions with variables and categories

## Usage

``` r
mca_dimdesc(
  x,
  axes = 1:min(2, ncol(x$individuals$coord)),
  top = 8,
  engine = c("auto", "GDAtools", "native")
)
```

## Arguments

- x:

  An \`agri_mca\` object.

- axes:

  Dimensions to describe.

- top:

  Maximum number of variables/categories retained per dimension.

- engine:

  \`auto\`, \`GDAtools\`, or \`native\`. \`auto\` uses GDAtools only for
  compatible backend objects and otherwise describes the stored
  individual coordinates.

## Value

An \`agri_mca_dimdesc\` object.

## Details

Native summaries share the diagnostic definitions in `mca_diagnostics`.
The legacy p_value column is NA because axes are selected on the same
data. Explicit GDAtools output is preserved and its significance is
exploratory.

## Examples

``` r
set.seed(103)
d<-data.frame(irrig=factor(sample(c("drip","sprinkler","rainfed"),100,TRUE)),
  advice=factor(sample(c("yes","no"),100,TRUE)),market=factor(sample(c("easy","hard"),
    100,TRUE)))
if(requireNamespace("ca",quietly=TRUE)){m<-mca_fit(d,method="indicator");mca_dimdesc(m)}
#> MCA dimension description | coordinate-based description 
#>  dimension variable   role active_categories contribution      eta2
#>          1   market active                 2   0.49586773 0.5662938
#>          1   advice active                 2   0.35528286 0.4057422
#>          1    irrig active                 3   0.14884940 0.1699899
#>          2    irrig active                 3   0.81611943 0.8306979
#>          2   advice active                 2   0.17064500 0.1736933
#>          2   market active                 2   0.01323557 0.0134720
#>  category_count_reference above_average p_value
#>                 0.2857143          TRUE      NA
#>                 0.2857143          TRUE      NA
#>                 0.4285714         FALSE      NA
#>                 0.4285714          TRUE      NA
#>                 0.2857143         FALSE      NA
#>                 0.2857143         FALSE      NA
if(requireNamespace("ca",quietly=TRUE)) {
  m <- mca_fit(d, method="indicator")
  mca_dimdesc(m, axes=1, top=4)
}
#> MCA dimension description | coordinate-based description 
#>  dimension variable   role active_categories contribution      eta2
#>          1   market active                 2    0.4958677 0.5662938
#>          1   advice active                 2    0.3552829 0.4057422
#>          1    irrig active                 3    0.1488494 0.1699899
#>  category_count_reference above_average p_value
#>                 0.2857143          TRUE      NA
#>                 0.2857143          TRUE      NA
#>                 0.4285714         FALSE      NA
if(requireNamespace("GDAtools",quietly=TRUE)) {
  m <- mca_fit(d, method="specific")
  mca_dimdesc(m, engine="GDAtools")
}
#> MCA dimension description | GDAtools::dimdescr 
#> $dim.1
#> $dim.1$variables
#>   variable measure association
#> 1   market    Eta2       0.566
#> 2   advice    Eta2       0.406
#> 3    irrig    Eta2       0.170
#> 
#> $dim.1$categories
#>        categories avg.coord.in.cat sd.coord.in.cat sd.coord.in.dim    cor
#> 1     market.easy            0.524           0.405           0.617  0.753
#> 2       advice.no            0.341           0.481           0.617  0.637
#> 3      irrig.drip            0.377           0.586           0.617  0.400
#> 4   irrig.rainfed           -0.084           0.488           0.617 -0.098
#> 5 irrig.sprinkler           -0.234           0.606           0.617 -0.285
#> 6      advice.yes           -0.452           0.468           0.617 -0.637
#> 7     market.hard           -0.412           0.407           0.617 -0.753
#> 
#> 
#> $dim.2
#> $dim.2$variables
#>   variable measure association
#> 1    irrig    Eta2       0.831
#> 2   advice    Eta2       0.174
#> 3   market    Eta2       0.013
#> 
#> $dim.2$categories
#>        categories avg.coord.in.cat sd.coord.in.cat sd.coord.in.dim    cor
#> 1   irrig.rainfed            0.716           0.255           0.582  0.882
#> 2       advice.no            0.211           0.544           0.582  0.417
#> 3     market.hard            0.060           0.612           0.582  0.116
#> 4     market.easy           -0.076           0.532           0.582 -0.116
#> 5 irrig.sprinkler           -0.219           0.228           0.582 -0.281
#> 6      advice.yes           -0.279           0.510           0.582 -0.417
#> 7      irrig.drip           -0.549           0.235           0.582 -0.617
#> 
#> 
```
