# Print integrated form analysis

Print integrated form analysis

## Usage

``` r
# S3 method for class 'agri_form_analysis'
print(x, ...)
```

## Arguments

- x:

  An \`agri_form_analysis\` object.

- ...:

  Ignored.

## Examples

``` r
# Example 1: printing an integrated analysis (S3 method)
data(farmer_adoption)
fit <- form_analysis(farmer_adoption, outcome = "adoption",
                     mca_variables = c("region", "farm_size",
                                       "extension", "adoption",
                                       "soil_test", "irrigation"),
                     mca_method = "indicator", effect_B = 0)
print(fit)
#> agriFormFlow integrated analysis
#> Variables: region, farm_size, extension, adoption, soil_test, irrigation, area_ha, yield_t_ha 
#> agriFormFlow analysis plan
#> Goal: explore 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                           FAMD / PCAmix
#>                                                                                                                      reason
#>    Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>  Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>                                                     The selected form contains both categorical and quantitative variables.
#> Focal association analyses: 5 
#> Multiple correspondence analysis
#> Method: indicator | Engine: ca::mjca 
#>    Dimension     Value   Percent
#> 1          1 0.2597119 14.166103
#> 2          2 0.2255931 12.305077
#> 3          3 0.1993328 10.872701
#> 4          4 0.1708074  9.316765
#> 5          5 0.1657238  9.039482
#> 6          6 0.1625630  8.867072
#> 7          7 0.1530939  8.350576
#> 8          8 0.1495761  8.158696
#> 9          9 0.1254116  6.840632
#> 10        10 0.1179575  6.434048
#> 11        11 0.1035622  5.648847
```
