# Describe observed and protected missingness

Describe observed and protected missingness.

## Usage

``` r
form_missing_diagnostics(data,variables=NULL)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- variables:

  Selected columns; NULL means all.

## Value

Aggregate counts, reason counts and patterns; no mechanism test.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
data(missing_questionnaire)
# Example 1: all variables
form_missing_diagnostics(missing_questionnaire)
#> $summary
#>          variable   n observed unclassified protected unclassified_prop
#> 1          region 180      180            0         0                 0
#> 2     soil_advice 180      180            0         0                 0
#> 3 irrigation_need 180      180            0         0                 0
#> 4   credit_access 180      180            0         0                 0
#> 5 climate_concern 180      180            0         0                 0
#> 
#> $reasons
#> [1] variable Freq    
#> <0 rows> (or 0-length row.names)
#> 
#> $patterns
#>   pattern   n
#> 1   OOOOO 180
#> 
#> $variables
#> [1] "region"          "soil_advice"     "irrigation_need" "credit_access"  
#> [5] "climate_concern"
#> 
#> $metadata
#> $metadata$pattern_order
#> [1] "region"          "soil_advice"     "irrigation_need" "credit_access"  
#> [5] "climate_concern"
#> 
#> $metadata$legend
#> [1] "O observed; M unclassified NA; P protected"
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_diagnostics"
# Example 2: a declared subset
form_missing_diagnostics(missing_questionnaire,
                         c("soil_advice", "credit_access"))
#> $summary
#>        variable   n observed unclassified protected unclassified_prop
#> 1   soil_advice 180      180            0         0                 0
#> 2 credit_access 180      180            0         0                 0
#> 
#> $reasons
#> [1] variable Freq    
#> <0 rows> (or 0-length row.names)
#> 
#> $patterns
#>   pattern   n
#> 1      OO 180
#> 
#> $variables
#> [1] "soil_advice"   "credit_access"
#> 
#> $metadata
#> $metadata$pattern_order
#> [1] "soil_advice"   "credit_access"
#> 
#> $metadata$legend
#> [1] "O observed; M unclassified NA; P protected"
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_diagnostics"
# Example 3: simulated data with plain NA
set.seed(42)
d <- data.frame(a = rnorm(50), b = sample(c("x", "y"), 50, TRUE))
d$a[c(2, 7)] <- NA
form_missing_diagnostics(d)
#> $summary
#>   variable  n observed unclassified protected unclassified_prop
#> 1        a 50       48            2         0              0.04
#> 2        b 50       50            0         0              0.00
#> 
#> $reasons
#> [1] variable Freq    
#> <0 rows> (or 0-length row.names)
#> 
#> $patterns
#>   pattern  n
#> 1      OO 48
#> 2      MO  2
#> 
#> $variables
#> [1] "a" "b"
#> 
#> $metadata
#> $metadata$pattern_order
#> [1] "a" "b"
#> 
#> $metadata$legend
#> [1] "O observed; M unclassified NA; P protected"
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_diagnostics"
```
