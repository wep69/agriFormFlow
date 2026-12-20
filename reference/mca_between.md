# Between-class multiple correspondence analysis

Between-class multiple correspondence analysis

## Usage

``` r
mca_between(data, active, group, passive = NULL, row_weights = NULL)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- active:

  Active categorical variables.

- group:

  Grouping variable whose barycentres define the between-class solution.

- passive:

  Optional category labels \`variable:level\` excluded from the active
  geometry.

- row_weights:

  Optional row weights.

## Value

An \`agri_mca_between\` object with group and category coordinates and
between-class inertia ratio.

## Examples

``` r
set.seed(302); d<-data.frame(region=factor(sample(c("N","S","C"),120,TRUE)),
  irrig=factor(sample(c("drip","sprinkler","rainfed"),120,TRUE)),
  soil=factor(sample(c("tested","not"),120,TRUE)),market=factor(sample(c("easy","hard"),
    120,TRUE)))
if(requireNamespace("GDAtools",quietly=TRUE)) mca_between(d,c("irrig","soil","market"),
  "region")
#> Between-class MCA | GDAtools::bcMCA 
#> Group: region | Between-class inertia ratio: 8.07% 
if(requireNamespace("GDAtools",quietly=TRUE))
  mca_between(d, c("irrig","soil","market"), "region",
              row_weights=rep(1,nrow(d)))
#> Between-class MCA | GDAtools::bcMCA 
#> Group: region | Between-class inertia ratio: 8.07% 
if(requireNamespace("GDAtools",quietly=TRUE))
  mca_between(form_data(d), c("irrig","soil","market"), "region")
#> Between-class MCA | GDAtools::bcMCA 
#> Group: region | Between-class inertia ratio: 8.07% 
```
