# Bootstrap stability of CA coordinates

Bootstrap stability of CA coordinates

## Usage

``` r
ca_stability(
  x,
  B = 999,
  conf_level = 0.95,
  seed = 123,
  backend = c("native", "cabootcrs")
)
```

## Arguments

- x:

  An \`agri_ca\` object or a two-way table.

- B:

  Bootstrap replicates.

- conf_level:

  Percentile interval level.

- seed:

  Random seed.

- backend:

  \`native\` or \`cabootcrs\`. The latter returns the trusted backend
  object.

## Value

An \`agri_ca_stability\` object.

## Examples

``` r
tab<-matrix(c(30,10,12,28),2,dimnames=list(c("A","B"),c("yes","no")))
ca_stability(tab,B=49)
#> CA bootstrap stability
#> Backend: native | B: 49 
#> Successful: 49 
ca_stability(tab,B=19,conf_level=.90)
#> CA bootstrap stability
#> Backend: native | B: 19 
#> Successful: 19 
if(requireNamespace("cabootcrs",quietly=TRUE)) {
  tab3 <- matrix(c(18,7,5,8,20,6,4,9,23),3,byrow=TRUE)
  ca_stability(tab3,B=1000,backend="cabootcrs")
}
#> CA bootstrap stability
#> Backend: cabootcrs | B: 1000 
```
