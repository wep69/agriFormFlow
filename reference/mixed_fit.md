# Factor analysis for mixed questionnaire data

Factor analysis for mixed questionnaire data

## Usage

``` r
mixed_fit(
  data,
  variables = NULL,
  nd = 5,
  backend = c("FactoMineR", "PCAmixdata")
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- variables:

  Variables to include.

- nd:

  Number of dimensions.

- backend:

  \`FactoMineR\` or \`PCAmixdata\`.

## Value

An \`agri_mixed\` object preserving the backend result.

## Examples

``` r
set.seed(1)
d <- data.frame(area=rlnorm(40), yield=rnorm(40,4,1),
  region=factor(sample(c("N","S"),40,TRUE)),
  irrig=factor(sample(c("rain","drip"),40,TRUE)))
if(requireNamespace("FactoMineR",quietly=TRUE)) mixed_fit(d,nd=2)
#> Warning: did not converge--results might be invalid!; try increasing maxit or work
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area, yield 
#> Categorical: region, irrig 
if (requireNamespace("FactoMineR", quietly=TRUE))
  mixed_fit(d, variables=c("area","yield","region"), nd=2)
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area, yield 
#> Categorical: region 
if(requireNamespace("PCAmixdata",quietly=TRUE)) mixed_fit(d,backend="PCAmixdata",nd=2)
#> Mixed-data factor analysis
#> Engine: PCAmixdata::PCAmix 
#> Quantitative: area, yield 
#> Categorical: region, irrig 
```
