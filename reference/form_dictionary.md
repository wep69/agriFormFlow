# Build or update a data dictionary

Build or update a data dictionary

## Usage

``` r
form_dictionary(data, questions = NULL, blocks = NULL, units = NULL)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- questions:

  Optional named character vector with question texts.

- blocks:

  Optional named character vector assigning thematic blocks.

- units:

  Optional named character vector of units.

## Value

A data frame describing variables.

## Examples

``` r
d <- data.frame(region=c("A","B"), yield=c(2.1,3.0))
form_dictionary(d)
#>        variable question         type n_levels block unit
#> region   region     <NA>       binary        2  <NA> <NA>
#> yield     yield     <NA> quantitative       NA  <NA> <NA>
form_dictionary(d, questions=c(region="Farm region", yield="Yield"))
#>        variable    question         type n_levels block unit
#> region   region Farm region       binary        2  <NA> <NA>
#> yield     yield       Yield quantitative       NA  <NA> <NA>
form_dictionary(d, blocks=c(region="profile", yield="production"), units=c(yield="t/ha"))
#>        variable question         type n_levels      block unit
#> region   region     <NA>       binary        2    profile <NA>
#> yield     yield     <NA> quantitative       NA production t/ha
```
