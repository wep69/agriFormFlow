# Screen sample information for a declared analysis block

Screen sample information for a declared analysis block.

## Usage

``` r
form_sample_adequacy(data, variables,
  method = c("CA", "MCA", "EFA", "CFA", "IRT", "LCA", "regression", "reliability"),
  parameters = NULL, weights = NULL, group = NULL, sparse_n = 5L)
```

## Arguments

- data:

  Form or data frame.

- variables:

  Explicit analysis columns.

- method:

  Intended method, for tailored diagnostic guidance only.

- parameters:

  Optional analyst-specified number of free parameters.

- weights:

  Optional numeric vector aligned to rows, or column name. No design
  inference.

- group:

  Optional grouping column for complete-case group counts.

- sparse_n:

  Descriptive minimum observed count; not an adequacy rule.

## Value

Aggregate sample, category, group and pairwise complete-count tables and
method guidance.

## Details

Protected values are masked in a copy. Declared but unobserved factor
levels are retained in counts. Nonfinite numeric values count as
unavailable. No observations or categories are removed from the input. A
supplied design is flagged, not used for inferential calculations.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md)
,
[`vignette("v14-validation")`](https://wep69.github.io/agriFormFlow/articles/v14-validation.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
data(farmer_adoption)
# Example 1: screen an MCA block
form_sample_adequacy(farmer_adoption,
                     c("region", "extension", "adoption", "soil_test"),
                     method = "MCA")
#> $summary
#>     n n_complete n_incomplete p free_parameters complete_per_parameter kish_ess
#> 1 240        240            0 4              NA                     NA       NA
#>   n_sparse_categories n_absent_categories n_group_unavailable design_present
#> 1                   0                   0                  NA          FALSE
#> 
#> $variables
#>    variable n_observed n_protected n_other_unavailable
#> 1    region        240           0                   0
#> 2 extension        240           0                   0
#> 3  adoption        240           0                   0
#> 4 soil_test        240           0                   0
#> 
#> $categories
#>     variable     category   n n_complete  rare
#> 1     region Coastal zone  71         71 FALSE
#> 2     region     Highland  94         94 FALSE
#> 3     region     Interior  75         75 FALSE
#> 4  extension  cooperative  54         54 FALSE
#> 5  extension         none  49         49 FALSE
#> 6  extension      private  50         50 FALSE
#> 7  extension       public  87         87 FALSE
#> 8   adoption           no 110        110 FALSE
#> 9   adoption          yes 130        130 FALSE
#> 10 soil_test           no  72         72 FALSE
#> 11 soil_test          yes 168        168 FALSE
#> 
#> $pairs
#>    variable1 variable2 n_complete
#> 1     region    region        240
#> 2     region extension        240
#> 3  extension extension        240
#> 4     region  adoption        240
#> 5  extension  adoption        240
#> 6   adoption  adoption        240
#> 7     region soil_test        240
#> 8  extension soil_test        240
#> 9   adoption soil_test        240
#> 10 soil_test soil_test        240
#> 
#> $groups
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $metadata
#> $metadata$method
#> [1] "MCA"
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$group
#> NULL
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive; complete block, no adequacy cutoff"
#> 
#> 
#> attr(,"class")
#> [1] "agri_sample_adequacy"
# Example 2: screen a regression block with declared parameters
form_sample_adequacy(farmer_adoption, c("adoption", "region"),
                     method = "regression", parameters = 4)
#> $summary
#>     n n_complete n_incomplete p free_parameters complete_per_parameter kish_ess
#> 1 240        240            0 2               4                     60       NA
#>   n_sparse_categories n_absent_categories n_group_unavailable design_present
#> 1                   0                   0                  NA          FALSE
#> 
#> $variables
#>   variable n_observed n_protected n_other_unavailable
#> 1 adoption        240           0                   0
#> 2   region        240           0                   0
#> 
#> $categories
#>   variable     category   n n_complete  rare
#> 1 adoption           no 110        110 FALSE
#> 2 adoption          yes 130        130 FALSE
#> 3   region Coastal zone  71         71 FALSE
#> 4   region     Highland  94         94 FALSE
#> 5   region     Interior  75         75 FALSE
#> 
#> $pairs
#>   variable1 variable2 n_complete
#> 1  adoption  adoption        240
#> 2  adoption    region        240
#> 3    region    region        240
#> 
#> $groups
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $metadata
#> $metadata$method
#> [1] "regression"
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$group
#> NULL
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive; complete block, no adequacy cutoff"
#> 
#> 
#> attr(,"class")
#> [1] "agri_sample_adequacy"
# Example 3: sparse-category screen
form_sample_adequacy(farmer_adoption, c("adoption", "irrigation"),
                     method = "CA", sparse_n = 10)
#> $summary
#>     n n_complete n_incomplete p free_parameters complete_per_parameter kish_ess
#> 1 240        240            0 2              NA                     NA       NA
#>   n_sparse_categories n_absent_categories n_group_unavailable design_present
#> 1                   0                   0                  NA          FALSE
#> 
#> $variables
#>     variable n_observed n_protected n_other_unavailable
#> 1   adoption        240           0                   0
#> 2 irrigation        240           0                   0
#> 
#> $categories
#>     variable  category   n n_complete  rare
#> 1   adoption        no 110        110 FALSE
#> 2   adoption       yes 130        130 FALSE
#> 3 irrigation      drip  41         41 FALSE
#> 4 irrigation   rainfed 131        131 FALSE
#> 5 irrigation sprinkler  68         68 FALSE
#> 
#> $pairs
#>    variable1  variable2 n_complete
#> 1   adoption   adoption        240
#> 2   adoption irrigation        240
#> 3 irrigation irrigation        240
#> 
#> $groups
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $metadata
#> $metadata$method
#> [1] "CA"
#> 
#> $metadata$sparse_n
#> [1] 10
#> 
#> $metadata$group
#> NULL
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$scope
#> [1] "descriptive; complete block, no adequacy cutoff"
#> 
#> 
#> attr(,"class")
#> [1] "agri_sample_adequacy"
```
