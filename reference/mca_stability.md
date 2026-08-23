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
  backend = c("native", "GDAtools", "cabootcrs")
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

  \`native\`, \`GDAtools\`, or \`cabootcrs\`.

## Value

An \`agri_mca_stability\` object with aligned coordinate draws or
trusted backend output.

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
if (interactive() && requireNamespace("cabootcrs", quietly=TRUE)) {
  mca_stability(d, B=1000, backend="cabootcrs")
}
```
