# Farmer technology-adoption questionnaire

Synthetic teaching dataset representing categorical farm
characteristics, technology adoption, extension access, irrigation, soil
testing, ordinal farm size, and quantitative farm area/yield. It is not
field evidence.

## Usage

``` r
data(farmer_adoption)
```

## Format

A data frame with 240 rows.

## Examples

``` r
# Example 1: structure of the synthetic teaching data
data(farmer_adoption)
str(farmer_adoption)
#> 'data.frame':    240 obs. of  8 variables:
#>  $ region    : Factor w/ 3 levels "Coastal zone",..: 1 3 2 1 2 3 1 2 2 2 ...
#>  $ farm_size : Ord.factor w/ 3 levels "small"<"medium"<..: 1 2 2 2 1 2 2 1 1 1 ...
#>  $ extension : Factor w/ 4 levels "cooperative",..: 2 2 1 2 3 3 4 4 1 2 ...
#>  $ adoption  : Factor w/ 2 levels "no","yes": 2 1 2 2 2 1 2 2 2 1 ...
#>  $ soil_test : Factor w/ 2 levels "no","yes": 2 1 2 1 1 1 2 2 1 2 ...
#>  $ irrigation: Factor w/ 3 levels "drip","rainfed",..: 2 2 3 3 2 3 3 3 3 1 ...
#>  $ area_ha   : num  27.2 20.9 2.7 13.5 18.3 4.8 6.8 5.4 8.6 8 ...
#>  $ yield_t_ha: num  4.2 3.8 4.75 5.21 4.95 4.15 5.19 4.12 2.99 4.18 ...
# Example 2: adoption by extension access
table(farmer_adoption$extension, farmer_adoption$adoption)
#>              
#>               no yes
#>   cooperative 24  30
#>   none        26  23
#>   private     23  27
#>   public      37  50
# Example 3: association test on the same table
assoc_test(farmer_adoption, "extension", "adoption")
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 1.4563, df = 3, p-value = 0.6924
#> 
```
