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

  Nonnegative integer seed; NULL uses the current random stream.

- nd:

  Number of dimensions tested; defaults to the fitted request for a
  fitted object.

## Value

An \`agri_ca_permutation\` object with axis-wise and total-inertia
p-values.

## Details

Only ordinary CA of finite nonnegative integer count tables is
supported. Subset, supplementary, fractional and survey-weighted tables
require different resampling contracts. Axis tests compare ordered
eigenvalues under global independence, not sequential nulls. If any
replicate fails, p-values are withheld. Holm-adjusted axis p-values are
provided separately from the total test. A fixed seed preserves the
caller RNG state.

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
