# Permutation test for MCA association structure

Permutation test for MCA association structure

## Usage

``` r
mca_permute(x, active = NULL, method = "adjusted", B = 199, seed = 123, nd = 2)
```

## Arguments

- x:

  An \`agri_mca\` object or raw data.

- active:

  Active variables for raw data.

- method:

  MCA variant.

- B:

  Permutations.

- seed:

  Random seed.

- nd:

  Number of tested dimensions; omitted uses fitted retained dimensions.

## Value

An \`agri_mca_permutation\` object.

## Details

Permutes active variables independently under exchangeable independent
respondent rows, preserving margins. Ordered eigenvalue tests concern
global independence, not sequential nulls. Holm adjustment is supplied
separately. Any failed replicate withholds p-values. JCA, weighted and
complex-design fits are blocked.

## Examples

``` r
set.seed(72)
d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
              b=factor(sample(c("m","n"),120,TRUE)),
              c=factor(sample(c("u","v","w"),120,TRUE)),
              q=factor(sample(c("p","q"),120,TRUE)))
if(requireNamespace("ca",quietly=TRUE)) mca_permute(d,method="indicator",B=19)
#> MCA permutation test
#>   axis    p
#> 1    1 0.80
#> 2    2 0.45
if (requireNamespace("ca", quietly=TRUE)) {
  z <- mca_fit(d, method="indicator")
  mca_permute(z, B=19, seed=9)
}
#> MCA permutation test
#>   axis   p
#> 1    1 0.9
#> 2    2 0.3
if(requireNamespace("ca",quietly=TRUE)) mca_permute(d,method="indicator",B=9,nd=1)
#> MCA permutation test
#>   axis   p
#> 1    1 0.7
```
