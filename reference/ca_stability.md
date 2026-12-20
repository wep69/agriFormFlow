# Bootstrap stability of CA coordinates

Bootstrap stability of CA coordinates

## Usage

``` r
ca_stability(
  x,
  B = 999,
  conf_level = 0.95,
  seed = 123,
  backend = c("native", "cabootcrs"),
  nd = NULL,
  type = c("total", "partial"),
  alignment = c("sign", "procrustes"),
  resampling = NULL,
  min_success = 0.8
)
```

## Arguments

- x:

  An \`agri_ca\` object or a two-way table.

- B:

  Bootstrap replicates (at least two).

- conf_level:

  Percentile interval level.

- seed:

  Nonnegative integer seed; NULL uses the current random stream.

- backend:

  \`native\` or \`cabootcrs\`. The latter returns the trusted backend
  object.

- nd:

  Number of dimensions; defaults to the fitted request or two for a
  table.

- type:

  Total refits CA; partial projects resampled profiles on fixed
  reference axes.

- alignment:

  Sign reflects ordered axes; Procrustes rotates or reflects the
  retained map jointly.

- resampling:

  NULL uses whole-table multinomial (native) or Poisson (cabootcrs).
  Options: multinomial, poisson, rowsfixed, columnsfixed.

- min_success:

  Minimum successful fraction required to publish native summaries.

## Value

An \`agri_ca_stability\` object.

## Details

Only ordinary CA of independent integer counts is supported. Partial
bootstrap omits axis estimation uncertainty. Procrustes coordinates are
aligned map coordinates, not replicate eigenaxes. Native ellipses
approximate bootstrap dispersion and are not calibrated population
confidence regions. A fixed seed preserves the caller RNG state.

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
