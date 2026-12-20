# Weighted agricultural-extension survey

Synthetic teaching dataset containing strata, PSU identifiers and
sampling weights for design-aware examples. It is not a probability
sample from a real population.

## Usage

``` r
data(weighted_extension)
```

## Format

A data frame with 360 rows.

## Examples

``` r
# Example 1: complex-survey teaching data with weights
data(weighted_extension)
str(weighted_extension)
#> 'data.frame':    360 obs. of  8 variables:
#>  $ stratum          : Factor w/ 3 levels "commercial","medium",..: 3 2 1 3 3 3 3 2 3 2 ...
#>  $ psu              : Factor w/ 54 levels "commercial.1",..: 3 53 28 30 48 30 42 5 39 2 ...
#>  $ weight           : num  1.63 1.09 0.6 1.67 1.65 ...
#>  $ region           : Factor w/ 3 levels "Central","East",..: 1 2 1 1 3 3 2 1 3 2 ...
#>  $ extension_contact: Factor w/ 2 levels "no","yes": 2 2 2 2 2 2 2 2 1 2 ...
#>  $ soil_test        : Factor w/ 2 levels "no","yes": 1 2 1 1 2 2 1 2 2 2 ...
#>  $ adoption         : Factor w/ 2 levels "no","yes": 2 2 1 2 2 2 2 1 1 2 ...
#>  $ area_ha          : num  8.5 23.2 61.2 3.7 3.7 4.1 7.8 21.5 6.7 8.1 ...
# Example 2: unweighted adoption counts (descriptive only)
table(weighted_extension$extension_contact, weighted_extension$adoption)
#>      
#>        no yes
#>   no   93  50
#>   yes  82 135
# Example 3: weight distribution
summary(weighted_extension$weight)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>  0.5410  0.9818  1.3985  1.3011  1.6230  2.0060 
```
