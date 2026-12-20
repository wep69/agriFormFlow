# Sparse or dense indicator matrix for complete categorical blocks

Construct the complete disjunctive indicator matrix and category map
without fitting MCA.

## Usage

``` r
form_indicator(data, active = NULL, storage = c("auto", "sparse", "dense"),
  max_mb = 512)
```

## Arguments

- data:

  Data frame or agri_form_data object without survey design.

- active:

  Explicit categorical variables or all categorical columns.

- storage:

  Sparse (Matrix), dense, or auto (sparse if available).

- max_mb:

  Estimated allocation budget in MiB, not a peak-memory guarantee.

## Details

Rejects missing values, unused levels, passive categories and protected
cells. No automatic collapsing or imputation. Checkbox variables should
be explicitly selected only when their separate binary representation is
scientifically justified.

## Value

List with matrix, category_map, counts, Q, J, n, nnz, density, storage,
dense_bytes, sparse_bytes and object_bytes.

## Examples

``` r
d <- data.frame(a=factor(c("a","b","a")), b=factor(c("x","x","y")))
form_indicator(d, storage="dense")
#> $matrix
#>   a:a a:b b:x b:y
#> 1   1   0   1   0
#> 2   0   1   1   0
#> 3   1   0   0   1
#> 
#> $category_map
#>   variable level label backend_label   role
#> 1        a     a   a:a           a.a active
#> 2        a     b   a:b           a.b active
#> 3        b     x   b:x           b.x active
#> 4        b     y   b:y           b.y active
#> 
#> $counts
#> [1] 2 1 2 1
#> 
#> $Q
#> [1] 2
#> 
#> $J
#> [1] 4
#> 
#> $n
#> [1] 3
#> 
#> $nnz
#> [1] 6
#> 
#> $density
#> [1] 0.5
#> 
#> $storage
#> [1] "dense"
#> 
#> $dense_bytes
#> [1] 96
#> 
#> $sparse_bytes
#> [1] 92
#> 
#> $object_bytes
#> [1] 1072
#> 
```
