# Soil-management questionnaire

Synthetic teaching dataset for conservation practices, soil testing,
fertilizer planning, liming, erosion perception, and region.

## Usage

``` r
data(soil_practices)
```

## Format

A data frame with 220 rows.

## Examples

``` r
# Example 1: soil-management questionnaire structure
data(soil_practices)
str(soil_practices)
#> 'data.frame':    220 obs. of  7 variables:
#>  $ region            : Factor w/ 3 levels "Dry interior",..: 1 3 2 2 2 1 3 1 2 1 ...
#>  $ soil_testing      : Factor w/ 2 levels "annual_or_biennial",..: 2 2 1 1 1 1 1 1 1 1 ...
#>  $ fertilizer_plan   : Factor w/ 2 levels "fixed_or_empirical",..: 2 1 2 2 2 2 1 1 2 1 ...
#>  $ liming            : Factor w/ 2 levels "guided","occasional_or_none": 1 1 2 2 1 1 1 1 1 1 ...
#>  $ cover_crop        : Factor w/ 2 levels "no","yes": 2 2 1 2 2 2 2 2 2 1 ...
#>  $ no_till           : Factor w/ 2 levels "no","yes": 2 1 1 2 2 2 2 1 2 2 ...
#>  $ erosion_perception: Ord.factor w/ 3 levels "low"<"moderate"<..: 2 3 1 3 2 2 3 1 3 1 ...
# Example 2: soil testing by region
table(soil_practices$region, soil_practices$soil_testing)
#>               
#>                annual_or_biennial rare_or_never
#>   Dry interior                 53            24
#>   Humid upland                 33            39
#>   Transition                   22            49
# Example 3: MCA of the practice items
mca_fit(soil_practices,
        active = c("soil_testing", "fertilizer_plan", "liming",
                   "cover_crop", "no_till"))
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value    Percent
#> 1         1 0.0130610142 58.0743113
#> 2         2 0.0009385038  4.1729502
#> 3         3 0.0001487222  0.6612763
```
