# Ordered multiple correspondence analysis

Fit ordered MCA using \`MCAvariants\`. The current stable adapter
deliberately requires all active variables to be ordered factors; mixed
ordered/nominal solutions are not silently substituted because backend
support is version-sensitive.

## Usage

``` r
mca_ordered(data, active = NULL, nd = 2)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- active:

  Ordered-factor variables. Defaults to all ordered factors.

- nd:

  Number of dimensions retained.

## Value

An \`agri_mca_ordered\` object preserving the \`MCAvariants\` backend
fit.

## Details

The output preserves the backend-specific adjusted inertia table,
category map, requested and retained dimension counts, and engine
version. Ordinary indicator corrections are not applied to this
geometry.

## Examples

``` r
set.seed(301); lev<-c("never","sometimes","often")
d<-data.frame(irrig=ordered(sample(lev,90,TRUE),lev),
  monitoring=ordered(sample(lev,90,TRUE),lev),training=ordered(sample(lev,90,TRUE),lev))
if(requireNamespace("MCAvariants",quietly=TRUE)) mca_ordered(d,nd=2)
#> Ordered MCA | MCAvariants::MCAvariants(catype='omca') 
#> Active: irrig, monitoring, training 
#>  dimension adjusted_inertia percent cumulative
#>          1            0.026    72.1       72.1
#>          2            0.009    25.4       97.5
#>          3            0.001     2.5      100.0
if(requireNamespace("MCAvariants",quietly=TRUE))
  mca_ordered(d, active=c("irrig","monitoring","training"), nd=1)
#> Ordered MCA | MCAvariants::MCAvariants(catype='omca') 
#> Active: irrig, monitoring, training 
#>  dimension adjusted_inertia percent cumulative
#>          1            0.026    72.1       72.1
#>          2            0.009    25.4       97.5
#>          3            0.001     2.5      100.0
if(requireNamespace("MCAvariants",quietly=TRUE)) mca_ordered(form_data(d),nd=2)
#> Ordered MCA | MCAvariants::MCAvariants(catype='omca') 
#> Active: irrig, monitoring, training 
#>  dimension adjusted_inertia percent cumulative
#>          1            0.026    72.1       72.1
#>          2            0.009    25.4       97.5
#>          3            0.001     2.5      100.0
```
