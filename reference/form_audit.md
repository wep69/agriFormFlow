# Audit form-data quality before analysis

Audit form-data quality before analysis

## Usage

``` r
form_audit(data, rare_threshold = 0.05, high_cardinality = 20)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- rare_threshold:

  Proportion below which a category is flagged as rare.

- high_cardinality:

  Number of levels above which a categorical variable is flagged.

## Value

An \`agri_form_audit\` object.

## Examples

``` r
d <- data.frame(region=c("A","A","B",NA), use=c("yes","yes","no","yes"))
form_audit(d)
#> agriFormFlow data audit
#>  Rows: 4 | Variables: 2 | Duplicate rows: 1
#>  variable   type n_nonmissing missing_n missing_pct unique_n protected_n
#>    region binary            3         1          25        2           0
#>       use binary            4         0           0        2           0
#>  unlabelled_na_n
#>                1
#>                0
form_audit(d, rare_threshold=.30)
#> agriFormFlow data audit
#>  Rows: 4 | Variables: 2 | Duplicate rows: 1
#>  variable   type n_nonmissing missing_n missing_pct unique_n protected_n
#>    region binary            3         1          25        2           0
#>       use binary            4         0           0        2           0
#>  unlabelled_na_n
#>                1
#>                0
#> 
#> Rare categories:
#>  variable category proportion
#>       use       no       0.25
form_audit(form_data(d), high_cardinality=2)
#> agriFormFlow data audit
#>  Rows: 4 | Variables: 2 | Duplicate rows: 1
#>  variable   type n_nonmissing missing_n missing_pct unique_n protected_n
#>    region binary            3         1          25        2           0
#>       use binary            4         0           0        2           0
#>  unlabelled_na_n
#>                1
#>                0
```
