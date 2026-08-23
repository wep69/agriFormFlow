# Permutation inference for CA inertia

Permutation inference for CA inertia

## Usage

``` r
ca_permute(x, B = 999, seed = 123, nd = 2)
```

## Arguments

- x:

  An \`agri_ca\` object or a two-way table.

- B:

  Number of fixed-margin random tables.

- seed:

  Random seed.

- nd:

  Number of dimensions tested.

## Value

An \`agri_ca_permutation\` object with axis-wise and total-inertia
p-values.

## Examples

``` r
tab<-matrix(c(30,10,12,28),2)
ca_permute(tab,B=99)
#> CA permutation test
#> Total inertia p = 0.01 
#>   axis    p
#> 1    1 0.01
ca_permute(ca_fit(tab,backend="native"),B=49,seed=4)
#> CA permutation test
#> Total inertia p = 0.02 
#>   axis    p
#> 1    1 0.02
ca_permute(tab,B=19,nd=1)
#> CA permutation test
#> Total inertia p = 0.05 
#>   axis    p
#> 1    1 0.05
```
