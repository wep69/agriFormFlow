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

## Details

Only unlabelled missing cells in substantive categorical blocks are
eligible. Blocks containing protected reasons or passive categories,
entirely missing rows, and attached survey designs are rejected. This is
single reconstruction, not multiple imputation or design-aware
inference.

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
#> 1        a     <NA> binary        2  <NA> <NA>
#> 2        b     <NA> binary        2  <NA> <NA>
#> 3        c     <NA> binary        2  <NA> <NA>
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
#> $provenance$imputation$engine_version
#> [1] "1.23"
#> 
#> $provenance$imputation$ncp
#> [1] 1
#> 
#> $provenance$imputation$method
#> [1] "Regularized"
#> 
#> $provenance$imputation$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $provenance$imputation$variables
#> [1] "a" "b" "c"
#> 
#> $provenance$imputation$n_imputed
#> [1] 2
#> 
#> $provenance$imputation$cells
#>   row variable
#> 1   2        a
#> 2   3        b
#> 
#> $provenance$imputation$inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
#> 
#> 
#> $provenance$imputation_history
#> $provenance$imputation_history[[1]]
#> $provenance$imputation_history[[1]]$engine
#> [1] "missMDA::imputeMCA"
#> 
#> $provenance$imputation_history[[1]]$engine_version
#> [1] "1.23"
#> 
#> $provenance$imputation_history[[1]]$ncp
#> [1] 1
#> 
#> $provenance$imputation_history[[1]]$method
#> [1] "Regularized"
#> 
#> $provenance$imputation_history[[1]]$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $provenance$imputation_history[[1]]$variables
#> [1] "a" "b" "c"
#> 
#> $provenance$imputation_history[[1]]$n_imputed
#> [1] 2
#> 
#> $provenance$imputation_history[[1]]$cells
#>   row variable
#> 1   2        a
#> 2   3        b
#> 
#> $provenance$imputation_history[[1]]$inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
#> 
#> 
#> 
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_impute_mca"
#> 
#> $audit_log[[1]]$n_imputed
#> [1] 2
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,variables=c("a","b","c"),
  ncp=1)
#> $data
#>   a b c
#> 1 x m u
#> 2 x n v
#> 3 y m u
#> 4 x m v
#> 
#> $dictionary
#>   variable question   type n_levels block unit
#> 1        a     <NA> binary        2  <NA> <NA>
#> 2        b     <NA> binary        2  <NA> <NA>
#> 3        c     <NA> binary        2  <NA> <NA>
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
#> $provenance$imputation$engine_version
#> [1] "1.23"
#> 
#> $provenance$imputation$ncp
#> [1] 1
#> 
#> $provenance$imputation$method
#> [1] "Regularized"
#> 
#> $provenance$imputation$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $provenance$imputation$variables
#> [1] "a" "b" "c"
#> 
#> $provenance$imputation$n_imputed
#> [1] 2
#> 
#> $provenance$imputation$cells
#>   row variable
#> 1   2        a
#> 2   3        b
#> 
#> $provenance$imputation$inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
#> 
#> 
#> $provenance$imputation_history
#> $provenance$imputation_history[[1]]
#> $provenance$imputation_history[[1]]$engine
#> [1] "missMDA::imputeMCA"
#> 
#> $provenance$imputation_history[[1]]$engine_version
#> [1] "1.23"
#> 
#> $provenance$imputation_history[[1]]$ncp
#> [1] 1
#> 
#> $provenance$imputation_history[[1]]$method
#> [1] "Regularized"
#> 
#> $provenance$imputation_history[[1]]$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $provenance$imputation_history[[1]]$variables
#> [1] "a" "b" "c"
#> 
#> $provenance$imputation_history[[1]]$n_imputed
#> [1] 2
#> 
#> $provenance$imputation_history[[1]]$cells
#>   row variable
#> 1   2        a
#> 2   3        b
#> 
#> $provenance$imputation_history[[1]]$inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
#> 
#> 
#> 
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_impute_mca"
#> 
#> $audit_log[[1]]$n_imputed
#> [1] 2
#> 
#> 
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
#> 1        a     <NA> binary        2  <NA> <NA>
#> 2        b     <NA> binary        2  <NA> <NA>
#> 3        c     <NA> binary        2  <NA> <NA>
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
#> $provenance$imputation$engine_version
#> [1] "1.23"
#> 
#> $provenance$imputation$ncp
#> [1] 1
#> 
#> $provenance$imputation$method
#> [1] "Regularized"
#> 
#> $provenance$imputation$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $provenance$imputation$variables
#> [1] "a" "b" "c"
#> 
#> $provenance$imputation$n_imputed
#> [1] 2
#> 
#> $provenance$imputation$cells
#>   row variable
#> 1   2        a
#> 2   3        b
#> 
#> $provenance$imputation$inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
#> 
#> 
#> $provenance$imputation_history
#> $provenance$imputation_history[[1]]
#> $provenance$imputation_history[[1]]$engine
#> [1] "missMDA::imputeMCA"
#> 
#> $provenance$imputation_history[[1]]$engine_version
#> [1] "1.23"
#> 
#> $provenance$imputation_history[[1]]$ncp
#> [1] 1
#> 
#> $provenance$imputation_history[[1]]$method
#> [1] "Regularized"
#> 
#> $provenance$imputation_history[[1]]$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $provenance$imputation_history[[1]]$variables
#> [1] "a" "b" "c"
#> 
#> $provenance$imputation_history[[1]]$n_imputed
#> [1] 2
#> 
#> $provenance$imputation_history[[1]]$cells
#>   row variable
#> 1   2        a
#> 2   3        b
#> 
#> $provenance$imputation_history[[1]]$inference
#> [1] "single reconstruction; does not propagate imputation uncertainty"
#> 
#> 
#> 
#> 
#> $audit_log
#> $audit_log[[1]]
#> $audit_log[[1]]$time
#> [1] "2026-12-20 15:54:12 UTC"
#> 
#> $audit_log[[1]]$action
#> [1] "form_impute_mca"
#> 
#> $audit_log[[1]]$n_imputed
#> [1] 2
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```
