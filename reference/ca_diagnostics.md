# Diagnostics and interpretation quantities for correspondence analysis

Diagnostics and interpretation quantities for correspondence analysis.

## Usage

``` r
ca_diagnostics(x, axes = seq_len(ncol(x$row$principal)), top_n = 10L,
  min_mass = NULL, min_cos2 = NULL, min_contribution = NULL,
  sparse_mass = 0.01, expected_cutoff = 5)
```

## Arguments

- x:

  An `agri_ca` object fitted with the current geometry contract.

- axes:

  Axes to retain in contribution/cos2 tables. Unavailable axes are
  omitted with a warning; all eigenvalues remain in the eigen table.

- top_n:

  Maximum number of active points per ranking and axis, and cells per
  cell ranking (zero returns empty rankings).

- min_mass,min_cos2,min_contribution:

  Optional minimum fractions in \[0,1\] applied only to point rankings.
  Total and selected rankings use selected-axis cos2; axis rankings use
  axis-specific cos2. Contribution refers to the quantity being ranked.
  Ties follow input order.

- sparse_mass:

  Descriptive low-mass flag threshold, as a fraction.

- expected_cutoff:

  Descriptive low expected frequency flag threshold.

## Value

A list with class `agri_ca_diagnostics`, compatible with
[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md).
The original diagnostic list plus row and column point/axis tables,
filtered rankings, cell Pearson components and metadata.

## Details

Contributions and cos2 are fractions, not percentages. Full point
inertia is mass times squared distance, even if some axes were not
retained. Selected-axis contribution weights axes by their eigenvalues.
Supplementary points have no active mass or contribution; undefined
quantities are NA. Subset cells retain reference expected frequencies
and have separate reference and selected shares. Fractional/weighted
frequencies are descriptive only. Equal-share and sparsity thresholds
are guides, not significance tests. Coordinate signs are arbitrary
across fits; tied axes may rotate.

## Examples

``` r
z <- ca_fit(matrix(c(20,10,8,22),2),backend="native")
ca_diagnostics(z)
#> $eigen
#>   dimension eigenvalue percent cumulative
#> 1         1  0.1607143     100        100
#> 
#> $total_inertia
#> [1] 0.1607143
#> 
#> $chisq_over_n
#> [1] 0.1607143
#> 
#> $inertia_difference
#> [1] -2.775558e-17
#> 
#> $row_contrib
#>           Dim1
#> Row1 0.5333333
#> Row2 0.4666667
#> 
#> $row_cos2
#>      Dim1
#> Row1    1
#> Row2    1
#> 
#> $col_contrib
#>      Dim1
#> Col1  0.5
#> Col2  0.5
#> 
#> $col_cos2
#>      Dim1
#> Col1    1
#> Col2    1
#> 
#> $row_points
#>      point status      mass distance2    inertia inertia_share inertia_retained
#> Row1  Row1 active 0.4666667 0.1836735 0.08571429     0.5333333       0.08571429
#> Row2  Row2 active 0.5333333 0.1406250 0.07500000     0.4666667       0.07500000
#>      inertia_selected contribution_selected cos2_retained cos2_selected
#> Row1       0.08571429             0.5333333             1             1
#> Row2       0.07500000             0.4666667             1             1
#>      mean_contribution above_mean_inertia low_mass
#> Row1               0.5               TRUE    FALSE
#> Row2               0.5              FALSE    FALSE
#> 
#> $col_points
#>      point status mass distance2    inertia inertia_share inertia_retained
#> Col1  Col1 active  0.5 0.1607143 0.08035714           0.5       0.08035714
#> Col2  Col2 active  0.5 0.1607143 0.08035714           0.5       0.08035714
#>      inertia_selected contribution_selected cos2_retained cos2_selected
#> Col1       0.08035714                   0.5             1             1
#> Col2       0.08035714                   0.5             1             1
#>      mean_contribution above_mean_inertia low_mass
#> Col1               0.5               TRUE    FALSE
#> Col2               0.5               TRUE    FALSE
#> 
#> $row_axes
#>   point axis status      mass coordinate contribution cos2 mean_contribution
#> 1  Row1    1 active 0.4666667 -0.4285714    0.5333333    1               0.5
#> 2  Row2    1 active 0.5333333  0.3750000    0.4666667    1               0.5
#>   low_mass above_mean     side
#> 1    FALSE       TRUE negative
#> 2    FALSE      FALSE positive
#> 
#> $col_axes
#>   point axis status mass coordinate contribution cos2 mean_contribution
#> 1  Col1    1 active  0.5 -0.4008919          0.5    1               0.5
#> 2  Col2    1 active  0.5  0.4008919          0.5    1               0.5
#>   low_mass above_mean     side
#> 1    FALSE      FALSE negative
#> 2    FALSE      FALSE positive
#> 
#> $row_top_axes
#>   point axis status      mass coordinate contribution cos2 mean_contribution
#> 1  Row1    1 active 0.4666667 -0.4285714    0.5333333    1               0.5
#> 2  Row2    1 active 0.5333333  0.3750000    0.4666667    1               0.5
#>   low_mass above_mean     side rank
#> 1    FALSE       TRUE negative    1
#> 2    FALSE      FALSE positive    2
#> 
#> $col_top_axes
#>   point axis status mass coordinate contribution cos2 mean_contribution
#> 1  Col1    1 active  0.5 -0.4008919          0.5    1               0.5
#> 2  Col2    1 active  0.5  0.4008919          0.5    1               0.5
#>   low_mass above_mean     side rank
#> 1    FALSE      FALSE negative    1
#> 2    FALSE      FALSE positive    2
#> 
#> $row_top_total
#>      point status      mass distance2    inertia inertia_share inertia_retained
#> Row1  Row1 active 0.4666667 0.1836735 0.08571429     0.5333333       0.08571429
#> Row2  Row2 active 0.5333333 0.1406250 0.07500000     0.4666667       0.07500000
#>      inertia_selected contribution_selected cos2_retained cos2_selected
#> Row1       0.08571429             0.5333333             1             1
#> Row2       0.07500000             0.4666667             1             1
#>      mean_contribution above_mean_inertia low_mass rank
#> Row1               0.5               TRUE    FALSE    1
#> Row2               0.5              FALSE    FALSE    2
#> 
#> $col_top_total
#>      point status mass distance2    inertia inertia_share inertia_retained
#> Col1  Col1 active  0.5 0.1607143 0.08035714           0.5       0.08035714
#> Col2  Col2 active  0.5 0.1607143 0.08035714           0.5       0.08035714
#>      inertia_selected contribution_selected cos2_retained cos2_selected
#> Col1       0.08035714                   0.5             1             1
#> Col2       0.08035714                   0.5             1             1
#>      mean_contribution above_mean_inertia low_mass rank
#> Col1               0.5               TRUE    FALSE    1
#> Col2               0.5               TRUE    FALSE    2
#> 
#> $row_top_selected
#>      point status      mass distance2    inertia inertia_share inertia_retained
#> Row1  Row1 active 0.4666667 0.1836735 0.08571429     0.5333333       0.08571429
#> Row2  Row2 active 0.5333333 0.1406250 0.07500000     0.4666667       0.07500000
#>      inertia_selected contribution_selected cos2_retained cos2_selected
#> Row1       0.08571429             0.5333333             1             1
#> Row2       0.07500000             0.4666667             1             1
#>      mean_contribution above_mean_inertia low_mass rank
#> Row1               0.5               TRUE    FALSE    1
#> Row2               0.5              FALSE    FALSE    2
#> 
#> $col_top_selected
#>      point status mass distance2    inertia inertia_share inertia_retained
#> Col1  Col1 active  0.5 0.1607143 0.08035714           0.5       0.08035714
#> Col2  Col2 active  0.5 0.1607143 0.08035714           0.5       0.08035714
#>      inertia_selected contribution_selected cos2_retained cos2_selected
#> Col1       0.08035714                   0.5             1             1
#> Col2       0.08035714                   0.5             1             1
#>      mean_contribution above_mean_inertia low_mass rank
#> Col1               0.5               TRUE    FALSE    1
#> Col2               0.5               TRUE    FALSE    2
#> 
#> $cells
#>    row column observed expected pearson_residual chisq_component    inertia
#> 1 Row1   Col1       20       14         1.603567        2.571429 0.04285714
#> 2 Row2   Col1       10       16        -1.500000        2.250000 0.03750000
#> 3 Row1   Col2        8       14        -1.603567        2.571429 0.04285714
#> 4 Row2   Col2       22       16         1.500000        2.250000 0.03750000
#>   reference_share selected selected_share low_expected
#> 1       0.2666667     TRUE      0.2666667        FALSE
#> 2       0.2333333     TRUE      0.2333333        FALSE
#> 3       0.2666667     TRUE      0.2666667        FALSE
#> 4       0.2333333     TRUE      0.2333333        FALSE
#> 
#> $cell_top_reference
#>    row column observed expected pearson_residual chisq_component    inertia
#> 3 Row1   Col2        8       14        -1.603567        2.571429 0.04285714
#> 1 Row1   Col1       20       14         1.603567        2.571429 0.04285714
#> 2 Row2   Col1       10       16        -1.500000        2.250000 0.03750000
#> 4 Row2   Col2       22       16         1.500000        2.250000 0.03750000
#>   reference_share selected selected_share low_expected rank
#> 3       0.2666667     TRUE      0.2666667        FALSE    1
#> 1       0.2666667     TRUE      0.2666667        FALSE    2
#> 2       0.2333333     TRUE      0.2333333        FALSE    3
#> 4       0.2333333     TRUE      0.2333333        FALSE    4
#> 
#> $cell_top_selected
#>    row column observed expected pearson_residual chisq_component    inertia
#> 3 Row1   Col2        8       14        -1.603567        2.571429 0.04285714
#> 1 Row1   Col1       20       14         1.603567        2.571429 0.04285714
#> 2 Row2   Col1       10       16        -1.500000        2.250000 0.03750000
#> 4 Row2   Col2       22       16         1.500000        2.250000 0.03750000
#>   reference_share selected selected_share low_expected rank
#> 3       0.2666667     TRUE      0.2666667        FALSE    1
#> 1       0.2666667     TRUE      0.2666667        FALSE    2
#> 2       0.2333333     TRUE      0.2333333        FALSE    3
#> 4       0.2333333     TRUE      0.2333333        FALSE    4
#> 
#> $metadata
#> $metadata$method
#> [1] "CA"
#> 
#> $metadata$engine
#> [1] "native"
#> 
#> $metadata$n_reference
#> [1] 60
#> 
#> $metadata$survey_table
#> [1] FALSE
#> 
#> $metadata$axes
#> [1] 1
#> 
#> $metadata$retained_axes
#> [1] 1
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_mass
#> NULL
#> 
#> $metadata$min_cos2
#> NULL
#> 
#> $metadata$min_contribution
#> NULL
#> 
#> $metadata$sparse_mass
#> [1] 0.01
#> 
#> $metadata$expected_cutoff
#> [1] 5
#> 
#> $metadata$frequency_type
#> [1] "integer"
#> 
#> $metadata$is_subset
#> [1] FALSE
#> 
#> $metadata$reference_inertia
#> [1] 0.1607143
#> 
#> $metadata$selected_residual_inertia
#> [1] 0.1607143
#> 
#> $metadata$numerical_inertia_difference
#> [1] 2.775558e-17
#> 
#> $metadata$excluded
#> $metadata$excluded$rows
#> character(0)
#> 
#> $metadata$excluded$cols
#> character(0)
#> 
#> 
#> $metadata$scale
#> [1] "fraction"
#> 
#> $metadata$thresholds
#> [1] "descriptive only"
#> 
#> $metadata$inference
#> [1] "not performed"
#> 
#> $metadata$orientation
#> [1] "sign arbitrary; tied axes may rotate"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ca_diagnostics" "list"               
ca_diagnostics(z,axes=1,top_n=2)$row_top_axes
#>   point axis status      mass coordinate contribution cos2 mean_contribution
#> 1  Row1    1 active 0.4666667 -0.4285714    0.5333333    1               0.5
#> 2  Row2    1 active 0.5333333  0.3750000    0.4666667    1               0.5
#>   low_mass above_mean     side rank
#> 1    FALSE       TRUE negative    1
#> 2    FALSE      FALSE positive    2
```
