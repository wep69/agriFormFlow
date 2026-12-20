# Questionnaire with semantic nonresponse

Synthetic teaching dataset containing explicit \`DK\`, \`NAP\`, and
\`REF\` codes.

## Usage

``` r
data(missing_questionnaire)
```

## Format

A data frame with 180 rows.

## Examples

``` r
# Example 1: semantic nonresponse codes are kept as text
data(missing_questionnaire)
head(missing_questionnaire)
#>   region soil_advice irrigation_need credit_access climate_concern
#> 1      B         yes            high            no            high
#> 2      B         yes             low           yes            high
#> 3      B         yes             low           yes            high
#> 4      C         REF        moderate           yes            high
#> 5      C         yes        moderate           yes             low
#> 6      B         yes        moderate            no        moderate
# Example 2: frequency of each response code
table(missing_questionnaire$soil_advice, useNA = "ifany")
#> 
#>  DK NAP REF  no yes 
#>  16  12   6  53  93 
# Example 3: missingness diagnostics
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
```
