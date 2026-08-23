# Build a contingency table with diagnostic cell statistics

Build a contingency table with diagnostic cell statistics

## Usage

``` r
assoc_table(data, x, y, design = NULL, na_action = c("omit", "explicit"))
```

## Arguments

- data:

  A data frame, \`agri_form_data\`, or \`agri_form_design\`.

- x, y:

  Variable names.

- design:

  Optional complex survey design.

- na_action:

  \`omit\` or \`explicit\`.

## Value

An \`agri_assoc_table\` object.

## Examples

``` r
d <- data.frame(test=c("yes","yes","no","no"), plan=c("yes","no","no","yes"))
assoc_table(d,"test","plan")
#> Contingency table: test x plan (n = 4.0)
#>      uy
#> ux    no yes
#>   no   1   1
#>   yes  1   1
#> Expected counts: min 1.00; 100.0% below 5
assoc_table(d,"test","plan",na_action="explicit")
#> Contingency table: test x plan (n = 4.0)
#>      uy
#> ux    no yes
#>   no   1   1
#>   yes  1   1
#> Expected counts: min 1.00; 100.0% below 5
assoc_table(form_data(d),"test","plan")
#> Contingency table: test x plan (n = 4.0)
#>      uy
#> ux    no yes
#>   no   1   1
#>   yes  1   1
#> Expected counts: min 1.00; 100.0% below 5
```
