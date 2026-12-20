# Multiple, adjusted, joint, and specific correspondence analysis

Multiple, adjusted, joint, and specific correspondence analysis

## Usage

``` r
mca_fit(
  data,
  active = NULL,
  supplementary = NULL,
  method = c("adjusted", "indicator", "Burt", "JCA", "specific"),
  nd = 2,
  passive = NULL,
  row_weights = NULL
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- active:

  Active categorical variables.

- supplementary:

  Optional supplementary variables for \`ca::mjca\`.

- method:

  \`adjusted\`, \`indicator\`, \`Burt\`, \`JCA\`, or \`specific\`.

- nd:

  Number of dimensions.

- passive:

  Category labels to exclude/passivate. Labels use \`variable:level\`.

- row_weights:

  Optional strictly positive finite row weights for specific MCA.

## Value

An \`agri_mca\` object preserving the backend fit.

## Details

Missing values, unused levels and unvalidated combinations are rejected
explicitly. Weighted geometry is descriptive, not design-based
inference. JCA reports a global fit fraction; ordinary per-axis
contributions and cos2 are unavailable in the standardized output. See
`category_map` and `geometry`.

## References

Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC
Press.

## Examples

``` r
set.seed(70)
d<-data.frame(soil=factor(sample(c("tested","not","DK"),120,TRUE,c(.45,.45,.10))),
              irrig=factor(sample(c("drip","sprinkler","rainfed"),120,TRUE)),
              advice=factor(sample(c("yes","no"),120,TRUE)))
if(requireNamespace("ca",quietly=TRUE)) mca_fit(d,method="adjusted",nd=2)
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension       Value  Percent
#> 1         1 0.004739207 59.08926
#> 2         2 0.001702310 21.22470
if(requireNamespace("ca",quietly=TRUE)) mca_fit(d,method="indicator",nd=1)
#> Multiple correspondence analysis
#> Method: indicator | Engine: ca::mjca 
#>   Dimension     Value  Percent
#> 1         1 0.3792279 22.75368
#> 2         2 0.3608394 21.65036
#> 3         3 0.3252046 19.51228
#> 4         4 0.3126924 18.76155
#> 5         5 0.2887023 17.32214
if(requireNamespace("GDAtools",quietly=TRUE)) mca_fit(d,method="specific",
  passive="soil:DK",nd=2)
#> Multiple correspondence analysis
#> Method: specific | Engine: GDAtools::speMCA 
#>   Dimension        Value      Percent
#> 1         1 3.648725e-01 2.658990e+01
#> 2         2 3.411841e-01 2.486362e+01
#> 3         3 3.251384e-01 2.369430e+01
#> 4         4 3.027840e-01 2.206523e+01
#> 5         5 3.824320e-02 2.786954e+00
#> 6         6 7.338228e-33 5.347697e-31
#> 7         7 3.378791e-33 2.462277e-31
#> Passive categories: soil:DK 
```
