# Full ordinary MCA spectrum and adjusted inertia

Compare full ordinary indicator and Burt inertia with Benzecri and
Greenacre adjustments.

## Usage

``` r
mca_inertia(x, target = 80, storage = c("auto", "dense", "sparse"), max_mb = 512)
```

## Arguments

- x:

  An ordinary indicator, Burt or adjusted `agri_mca` fit without passive
  categories or weights.

- target:

  Descriptive cumulative percentage target, strictly above zero and at
  most 100.

- storage:

  Indicator spectrum storage: auto, dense or sparse.

- max_mb:

  Estimated working allocation budget in MiB, not a peak-memory
  guarantee.

## Value

A list with class `agri_mca_inertia`, compatible with
[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md).
A list with full spectrum table, denominators and descriptive dimension
criteria.

## Details

Uses the active indicator geometry independently of the number of
retained axes. Corrections are not applied to JCA, specific MCA or
ordered MCA. Greenacre percentages need not sum to 100. Undefined
percentages are NA. Criteria are descriptive, not tests. Coordinates are
not changed.

## References

Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC
Press.

## See also

Worked usage in
[`vignette("v08-advanced-mca")`](https://wep69.github.io/agriFormFlow/articles/v08-advanced-mca.md)
,
[`vignette("v09-mixed-data")`](https://wep69.github.io/agriFormFlow/articles/v09-mixed-data.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
data(soil_practices)
fit <- mca_fit(soil_practices,
               active = c("soil_testing", "fertilizer_plan", "liming",
                          "cover_crop", "no_till"),
               method = "indicator")
# Example 1: full spectrum and adjusted inertia
mca_inertia(fit)
#> $spectrum
#>   dimension retained indicator       Burt     adjusted above_average
#> 1         1     TRUE 0.2914278 0.08493018 0.0130610142          TRUE
#> 2         2     TRUE 0.2245080 0.05040385 0.0009385038          TRUE
#> 3         3    FALSE 0.2097561 0.04399764 0.0001487222          TRUE
#> 4         4    FALSE 0.1599359 0.02557949 0.0000000000         FALSE
#> 5         5    FALSE 0.1143721 0.01308098 0.0000000000         FALSE
#>   indicator_percent Burt_percent Benzecri_percent Greenacre_percent
#> 1          29.14278    38.960204        92.315468        58.0743113
#> 2          22.45080    23.121864         6.633361         4.1729502
#> 3          20.97561    20.183130         1.051171         0.6612763
#> 4          15.99359    11.734136         0.000000         0.0000000
#> 5          11.43721     6.000666         0.000000         0.0000000
#>   indicator_cumulative Burt_cumulative Benzecri_cumulative Greenacre_cumulative
#> 1             29.14278        38.96020            92.31547             58.07431
#> 2             51.59358        62.08207            98.94883             62.24726
#> 3             72.56920        82.26520           100.00000             62.90854
#> 4             88.56279        93.99933           100.00000             62.90854
#> 5            100.00000       100.00000           100.00000             62.90854
#> 
#> $denominators
#>  indicator       Burt   Benzecri  Greenacre 
#> 1.00000000 0.21799214 0.01414824 0.02249017 
#> 
#> $criteria
#>          criterion dimensions
#> 1    positive_rank          5
#> 2   above_1_over_Q          3
#> 3 indicator_target          4
#> 4      Burt_target          3
#> 5  Benzecri_target          1
#> 6 Greenacre_target         NA
#> 
#> $Q
#> [1] 5
#> 
#> $J
#> [1] 10
#> 
#> $target
#> [1] 80
#> 
#> $threshold
#> [1] 0.2
#> 
#> $fitted_method
#> [1] "indicator"
#> 
#> $storage
#> [1] "dense"
#> 
#> $estimated_work_bytes
#> [1] 112000
#> 
#> $source
#> [1] "full active indicator spectrum"
#> 
#> $caution
#> [1] "Descriptive criteria only; compare permutation, stability and substantive meaning. Corrections do not alter the fitted coordinates."
#> 
#> attr(,"class")
#> [1] "agri_mca_inertia" "list"            
# Example 2: descriptive cumulative target
mca_inertia(fit, target = 60)
#> $spectrum
#>   dimension retained indicator       Burt     adjusted above_average
#> 1         1     TRUE 0.2914278 0.08493018 0.0130610142          TRUE
#> 2         2     TRUE 0.2245080 0.05040385 0.0009385038          TRUE
#> 3         3    FALSE 0.2097561 0.04399764 0.0001487222          TRUE
#> 4         4    FALSE 0.1599359 0.02557949 0.0000000000         FALSE
#> 5         5    FALSE 0.1143721 0.01308098 0.0000000000         FALSE
#>   indicator_percent Burt_percent Benzecri_percent Greenacre_percent
#> 1          29.14278    38.960204        92.315468        58.0743113
#> 2          22.45080    23.121864         6.633361         4.1729502
#> 3          20.97561    20.183130         1.051171         0.6612763
#> 4          15.99359    11.734136         0.000000         0.0000000
#> 5          11.43721     6.000666         0.000000         0.0000000
#>   indicator_cumulative Burt_cumulative Benzecri_cumulative Greenacre_cumulative
#> 1             29.14278        38.96020            92.31547             58.07431
#> 2             51.59358        62.08207            98.94883             62.24726
#> 3             72.56920        82.26520           100.00000             62.90854
#> 4             88.56279        93.99933           100.00000             62.90854
#> 5            100.00000       100.00000           100.00000             62.90854
#> 
#> $denominators
#>  indicator       Burt   Benzecri  Greenacre 
#> 1.00000000 0.21799214 0.01414824 0.02249017 
#> 
#> $criteria
#>          criterion dimensions
#> 1    positive_rank          5
#> 2   above_1_over_Q          3
#> 3 indicator_target          3
#> 4      Burt_target          2
#> 5  Benzecri_target          1
#> 6 Greenacre_target          2
#> 
#> $Q
#> [1] 5
#> 
#> $J
#> [1] 10
#> 
#> $target
#> [1] 60
#> 
#> $threshold
#> [1] 0.2
#> 
#> $fitted_method
#> [1] "indicator"
#> 
#> $storage
#> [1] "dense"
#> 
#> $estimated_work_bytes
#> [1] 112000
#> 
#> $source
#> [1] "full active indicator spectrum"
#> 
#> $caution
#> [1] "Descriptive criteria only; compare permutation, stability and substantive meaning. Corrections do not alter the fitted coordinates."
#> 
#> attr(,"class")
#> [1] "agri_mca_inertia" "list"            
# Example 3: sparse storage route
mca_inertia(fit, storage = "sparse")
#> $spectrum
#>   dimension retained indicator       Burt     adjusted above_average
#> 1         1     TRUE 0.2914278 0.08493018 0.0130610142          TRUE
#> 2         2     TRUE 0.2245080 0.05040385 0.0009385038          TRUE
#> 3         3    FALSE 0.2097561 0.04399764 0.0001487222          TRUE
#> 4         4    FALSE 0.1599359 0.02557949 0.0000000000         FALSE
#> 5         5    FALSE 0.1143721 0.01308098 0.0000000000         FALSE
#>   indicator_percent Burt_percent Benzecri_percent Greenacre_percent
#> 1          29.14278    38.960204        92.315468        58.0743113
#> 2          22.45080    23.121864         6.633361         4.1729502
#> 3          20.97561    20.183130         1.051171         0.6612763
#> 4          15.99359    11.734136         0.000000         0.0000000
#> 5          11.43721     6.000666         0.000000         0.0000000
#>   indicator_cumulative Burt_cumulative Benzecri_cumulative Greenacre_cumulative
#> 1             29.14278        38.96020            92.31547             58.07431
#> 2             51.59358        62.08207            98.94883             62.24726
#> 3             72.56920        82.26520           100.00000             62.90854
#> 4             88.56279        93.99933           100.00000             62.90854
#> 5            100.00000       100.00000           100.00000             62.90854
#> 
#> $denominators
#>  indicator       Burt   Benzecri  Greenacre 
#> 1.00000000 0.21799214 0.01414824 0.02249017 
#> 
#> $criteria
#>          criterion dimensions
#> 1    positive_rank          5
#> 2   above_1_over_Q          3
#> 3 indicator_target          4
#> 4      Burt_target          3
#> 5  Benzecri_target          1
#> 6 Greenacre_target         NA
#> 
#> $Q
#> [1] 5
#> 
#> $J
#> [1] 10
#> 
#> $target
#> [1] 80
#> 
#> $threshold
#> [1] 0.2
#> 
#> $fitted_method
#> [1] "indicator"
#> 
#> $storage
#> [1] "sparse"
#> 
#> $estimated_work_bytes
#> [1] 63732
#> 
#> $source
#> [1] "full active indicator spectrum"
#> 
#> $caution
#> [1] "Descriptive criteria only; compare permutation, stability and substantive meaning. Corrections do not alter the fitted coordinates."
#> 
#> attr(,"class")
#> [1] "agri_mca_inertia" "list"            
```
