# Bootstrap MCA category-coordinate stability

Bootstrap MCA category-coordinate stability

## Usage

``` r
mca_stability(
  x,
  active = NULL,
  method = "adjusted",
  B = 199,
  conf_level = 0.95,
  seed = 123,
  backend = c("native", "GDAtools", "cabootcrs"),
  nd = NULL,
  type = c("total", "partial"),
  alignment = c("sign", "procrustes"),
  min_success = 0.8
)
```

## Arguments

- x:

  An \`agri_mca\` object or raw data.

- active:

  Active variables for raw data.

- method:

  MCA variant.

- B:

  Bootstrap replicates.

- conf_level:

  Percentile interval level.

- seed:

  Random seed.

- backend:

  `native`, `GDAtools`, or `cabootcrs`. External engines retain their
  own contracts.

- nd:

  Number of axes; NULL uses fitted dimensions or two for raw data.

- type:

  Total refit or partial projection on fixed axes.

- alignment:

  Sign or Procrustes for native total bootstrap; GDAtools defaults to
  total3.

- min_success:

  Minimum successful fraction for native summaries.

## Value

An \`agri_mca_stability\` object with aligned coordinate draws or
trusted backend output.

## Details

Independent respondent rows only. Weighted and complex-design fits are
blocked. Native partial bootstrap is limited to indicator MCA and checks
the centroid identity. GDAtools returns raw draws for two axes of
specific MCA. cabootcrs requires Burt or adjusted MCA without
supplementary or passive categories. Failures and absent categories are
recorded in native draws. Percentile intervals condition on successful
draws; first-plane ellipses are not coverage-calibrated. Procrustes
coordinates are aligned maps rather than replicate eigenaxes. A fixed
seed preserves caller RNG state.

## Examples

``` r
set.seed(73)
d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
              b=factor(sample(c("m","n"),120,TRUE)),
              c=factor(sample(c("u","v","w"),120,TRUE)),
              q=factor(sample(c("p","q"),120,TRUE)))
if(requireNamespace("ca",quietly=TRUE)) mca_stability(d,method="indicator",B=19)
#> MCA bootstrap stability
#> Backend: native | B: 19 
#> Successful: 19 
if (requireNamespace("ca", quietly=TRUE)) {
  z <- mca_fit(d, method="indicator")
  mca_stability(z, B=9, conf_level=.90)
}
#> MCA bootstrap stability
#> Backend: native | B: 9 
#> Successful: 9 
if (requireNamespace("cabootcrs", quietly=TRUE)) {
  mca_stability(d, method="Burt", B=1000, backend="cabootcrs")
}
#> MCA bootstrap stability
#> Backend: cabootcrs | B: 1000 
```
