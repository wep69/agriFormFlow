# Create a metadata-aware agricultural form object

Create a metadata-aware agricultural form object

## Usage

``` r
form_data(data, dictionary = NULL, design = NULL, provenance = NULL)
```

## Arguments

- data:

  A data frame.

- dictionary:

  Optional data dictionary.

- design:

  Optional survey-design metadata or survey design object.

- provenance:

  Optional source/provenance information.

## Value

An object of class \`agri_form_data\`.

## Examples

``` r
d <- data.frame(region=c("A","B"), adoption=c("yes","no"))
form_data(d)
#> $data
#>   region adoption
#> 1      A      yes
#> 2      B       no
#> 
#> $dictionary
#>          variable question   type n_levels block unit
#> region     region     <NA> binary        2  <NA> <NA>
#> adoption adoption     <NA> binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_data(transform(d, adoption=factor(adoption)))
#> $data
#>   region adoption
#> 1      A      yes
#> 2      B       no
#> 
#> $dictionary
#>          variable question   type n_levels block unit
#> region     region     <NA> binary        2  <NA> <NA>
#> adoption adoption     <NA> binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_data(d, provenance=list(source="teaching example"))
#> $data
#>   region adoption
#> 1      A      yes
#> 2      B       no
#> 
#> $dictionary
#>          variable question   type n_levels block unit
#> region     region     <NA> binary        2  <NA> <NA>
#> adoption adoption     <NA> binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> $provenance$source
#> [1] "teaching example"
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```
