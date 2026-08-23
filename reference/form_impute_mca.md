# Impute incomplete categorical questionnaire data by regularized MCA

Impute incomplete categorical questionnaire data by regularized MCA

## Usage

``` r
form_impute_mca(data, variables = NULL, ncp = 2, method = "Regularized")
```

## Arguments

- data:

  Data frame or \`agri_form_data\`.

- variables:

  Categorical variables to impute.

- ncp:

  Number of MCA dimensions.

- method:

  Passed to \`missMDA::imputeMCA\`.

## Value

An \`agri_form_data\` object with imputed active columns and provenance.

## Examples

``` r
d <- data.frame(a=factor(c("x",NA,"y","x")),
  b=factor(c("m","n",NA,"m")), c=factor(c("u","v","u","v")))
if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,ncp=1)
#> $data
#>   a b c
#> 1 x m u
#> 2 x n v
#> 3 y m u
#> 4 x m v
#> 
#> $dictionary
#>   variable question   type n_levels block unit
#> a        a     <NA> binary        2  <NA> <NA>
#> b        b     <NA> binary        2  <NA> <NA>
#> c        c     <NA> binary        2  <NA> <NA>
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
#> $provenance$imputation
#> $provenance$imputation$engine
#> [1] "missMDA::imputeMCA"
#> 
#> $provenance$imputation$ncp
#> [1] 1
#> 
#> $provenance$imputation$method
#> [1] "Regularized"
#> 
#> $provenance$imputation$time
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,variables=c("a","b","c"),ncp=1)
#> $data
#>   a b c
#> 1 x m u
#> 2 x n v
#> 3 y m u
#> 4 x m v
#> 
#> $dictionary
#>   variable question   type n_levels block unit
#> a        a     <NA> binary        2  <NA> <NA>
#> b        b     <NA> binary        2  <NA> <NA>
#> c        c     <NA> binary        2  <NA> <NA>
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
#> $provenance$imputation
#> $provenance$imputation$engine
#> [1] "missMDA::imputeMCA"
#> 
#> $provenance$imputation$ncp
#> [1] 1
#> 
#> $provenance$imputation$method
#> [1] "Regularized"
#> 
#> $provenance$imputation$time
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
if (requireNamespace("missMDA", quietly=TRUE))
  form_impute_mca(form_data(d), ncp=1, method="Regularized")
#> $data
#>   a b c
#> 1 x m u
#> 2 x n v
#> 3 y m u
#> 4 x m v
#> 
#> $dictionary
#>   variable question   type n_levels block unit
#> a        a     <NA> binary        2  <NA> <NA>
#> b        b     <NA> binary        2  <NA> <NA>
#> c        c     <NA> binary        2  <NA> <NA>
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
#> $provenance$imputation
#> $provenance$imputation$engine
#> [1] "missMDA::imputeMCA"
#> 
#> $provenance$imputation$ncp
#> [1] 1
#> 
#> $provenance$imputation$method
#> [1] "Regularized"
#> 
#> $provenance$imputation$time
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```
