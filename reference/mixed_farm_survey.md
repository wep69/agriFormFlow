# Mixed qualitative and quantitative farm survey

Synthetic teaching dataset designed for FAMD/PCAmix examples.

## Usage

``` r
data(mixed_farm_survey)
```

## Format

A data frame with 200 rows.

## Examples

``` r
# Example 1: mixed qualitative and quantitative variables
data(mixed_farm_survey)
str(mixed_farm_survey)
#> 'data.frame':    200 obs. of  9 variables:
#>  $ production_system : Factor w/ 3 levels "irrigated horticulture",..: 2 1 2 3 2 2 3 3 3 3 ...
#>  $ region            : Factor w/ 3 levels "Central","North",..: 3 2 3 3 3 3 1 2 2 2 ...
#>  $ area_ha           : num  22.5 30.1 12.6 38.1 9 4.7 29.9 7 8.4 51 ...
#>  $ labor_units       : num  3 4 4 4 1 3 3 5 3 4 ...
#>  $ irrigation        : Factor w/ 3 levels "drip","none",..: 2 1 2 3 2 2 3 3 2 2 ...
#>  $ market            : Factor w/ 3 levels "cooperative",..: 2 1 2 2 1 2 1 2 2 3 ...
#>  $ credit            : Factor w/ 3 levels "none","private",..: 1 1 2 1 1 2 1 1 3 3 ...
#>  $ yield_index       : num  95.2 109.9 115 69.3 96.9 ...
#>  $ gross_margin_index: num  114.1 114.6 139.6 102 96.7 ...
# Example 2: production system by market access
table(mixed_farm_survey$production_system, mixed_farm_survey$market)
#>                         
#>                          cooperative local wholesale
#>   irrigated horticulture          14    20        18
#>   mixed farming                   17    40        21
#>   rainfed grains                  27    21        22
# Example 3: quantitative summary by production system
aggregate(area_ha ~ production_system, data = mixed_farm_survey, mean)
#>        production_system  area_ha
#> 1 irrigated horticulture 21.47115
#> 2          mixed farming 23.92692
#> 3         rainfed grains 31.47000
```
