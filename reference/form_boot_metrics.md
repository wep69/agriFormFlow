# Bootstrap uncertainty of correspondence-analysis metrics

Estimate uncertainty of contribution, squared cosine, descriptive
eta-squared, v-test and inertia metrics using total refits of
correspondence models.

## Usage

``` r
form_boot_metrics(x, B = 999, nd = NULL, conf_level = 0.95,
  seed = 123, workers = 1L, resampling = NULL, strata = NULL,
  psu = NULL, min_success = 0.8, top_n = 10L, sparse_prop = 0.01,
  sparse_n = 5L, gap_tol = 0.05, min_alignment = 0.5,
  keep_draws = FALSE)
```

## Arguments

- x:

  Current ordinary count CA or unweighted non-JCA MCA fit.

- B:

  Number of total refits, at least two.

- nd:

  Number of retained axes, or NULL for all retained axes.

- conf_level:

  Percentile interval level.

- seed:

  Nonnegative integer, or NULL to consume a random seed from the caller.

- workers:

  Number of PSOCK workers. Parallel use requires the installed package.

- resampling:

  CA count-table scheme, or NULL for multinomial. Not used for MCA.

- strata, psu:

  Optional vectors in fitted MCA row order identifying independent
  strata and primary sampling units. Not allowed for CA or attached
  survey designs.

- min_success:

  Minimum fraction of all requested draws required per summary.

- top_n:

  Descriptive ranking cutoff using average ranks for ties.

- sparse_prop, sparse_n:

  Reference rarity thresholds, proportion and count.

- gap_tol:

  Relative adjacent eigenvalue gap at or below which signed axes are
  ambiguous.

- min_alignment:

  Minimum absolute weighted axis cosine for signed v-tests.

- keep_draws:

  Retain the metric-by-replicate matrix.

## Value

An `agri_boot_metrics` object with point estimates, percentile
summaries, ranking frequencies, axis diagnostics, category omission
risks, replicate logs and optional draws.

## Details

Only total refits estimate uncertainty in eigenvalues and contributions.
Axis statistics refer to ordered eigenaxes, not Procrustes-rotated
coordinates. Signed v-tests are withheld for ambiguous axes. Percentiles
and ranking frequencies condition on valid draws and are not calibrated
confidence or posterior probabilities. Stratum/cluster resampling is an
unweighted with-replacement approximation, not a survey-weight variance
estimator. Attached designs and weights are rejected. Excluding rare
categories from rankings does not refit the geometry. Individual MCA
identities cannot be tracked in a row bootstrap. Each replicate receives
its own L'Ecuyer-CMRG stream; an explicit seed preserves the caller's
RNG state.

## Examples

``` r
fit <- ca_fit(matrix(c(30, 10, 12, 28), 2), backend = "native")
b <- form_boot_metrics(fit, B = 19, nd = 1, seed = 7)
b$summary
#>       cloud point dimension        metric    estimate sparse threshold   role
#> 1       row  Row1         1  contribution   0.4750000  FALSE       0.5 active
#> 2       row  Row2         1  contribution   0.5250000  FALSE       0.5 active
#> 3       row  Row1         1          cos2   1.0000000  FALSE        NA active
#> 4       row  Row2         1          cos2   1.0000000  FALSE        NA active
#> 5       row  Row1         0 cos2_selected   1.0000000  FALSE        NA active
#> 6       row  Row2         0 cos2_selected   1.0000000  FALSE        NA active
#> 7       col  Col1         1  contribution   0.5000000  FALSE       0.5 active
#> 8       col  Col2         1  contribution   0.5000000  FALSE       0.5 active
#> 9       col  Col1         1          cos2   1.0000000  FALSE        NA active
#> 10      col  Col2         1          cos2   1.0000000  FALSE        NA active
#> 11      col  Col1         0 cos2_selected   1.0000000  FALSE        NA active
#> 12      col  Col2         0 cos2_selected   1.0000000  FALSE        NA active
#> 13 spectrum   all         1    eigenvalue   0.2030075  FALSE        NA active
#> 14 spectrum   all         1       percent 100.0000000  FALSE        NA active
#> 15 spectrum   all         0 total_inertia   0.2030075  FALSE        NA active
#>    n_valid valid_fraction prob_above_reference       upper       lower
#> 1       19              1            0.1052632   0.5331250   0.4375000
#> 2       19              1            0.6842105   0.5625000   0.4668750
#> 3       19              1                   NA   1.0000000   1.0000000
#> 4       19              1                   NA   1.0000000   1.0000000
#> 5       19              1                   NA   1.0000000   1.0000000
#> 6       19              1                   NA   1.0000000   1.0000000
#> 7       19              1            0.5789474   0.6068750   0.3681250
#> 8       19              1            0.4210526   0.6318750   0.3931250
#> 9       19              1                   NA   1.0000000   1.0000000
#> 10      19              1                   NA   1.0000000   1.0000000
#> 11      19              1                   NA   1.0000000   1.0000000
#> 12      19              1                   NA   1.0000000   1.0000000
#> 13      19              1                   NA   0.3598407   0.1001612
#> 14      19              1                   NA 100.0000000 100.0000000
#> 15      19              1                   NA   0.3598407   0.1001612
#>              se        mean prob_top_n rank_upper rank_lower rank_median
#> 1  2.858122e-02   0.4789474          1          2          1           2
#> 2  2.858122e-02   0.5210526          1          2          1           1
#> 3  5.259745e-16   1.0000000         NA         NA         NA          NA
#> 4  4.760888e-16   1.0000000         NA         NA         NA          NA
#> 5  5.259745e-16   1.0000000         NA         NA         NA          NA
#> 6  4.760888e-16   1.0000000         NA         NA         NA          NA
#> 7  7.227000e-02   0.5217105          1          2          1           1
#> 8  7.227000e-02   0.4782895          1          2          1           2
#> 9  3.289293e-16   1.0000000         NA         NA         NA          NA
#> 10 3.539970e-16   1.0000000         NA         NA         NA          NA
#> 11 3.289293e-16   1.0000000         NA         NA         NA          NA
#> 12 3.539970e-16   1.0000000         NA         NA         NA          NA
#> 13 8.234748e-02   0.2253372         NA         NA         NA          NA
#> 14 3.349531e-15 100.0000000         NA         NA         NA          NA
#> 15 8.234748e-02   0.2253372         NA         NA         NA          NA
#>    rank_point prob_top_n_without_sparse rank_without_sparse
#> 1           2                         1                   2
#> 2           1                         1                   1
#> 3          NA                        NA                  NA
#> 4          NA                        NA                  NA
#> 5          NA                        NA                  NA
#> 6          NA                        NA                  NA
#> 7           1                         1                   1
#> 8           2                         1                   2
#> 9          NA                        NA                  NA
#> 10         NA                        NA                  NA
#> 11         NA                        NA                  NA
#> 12         NA                        NA                  NA
#> 13         NA                        NA                  NA
#> 14         NA                        NA                  NA
#> 15         NA                        NA                  NA
#>    n_rank_without_sparse_valid n_rank_valid
#> 1                           19           19
#> 2                           19           19
#> 3                           NA           NA
#> 4                           NA           NA
#> 5                           NA           NA
#> 6                           NA           NA
#> 7                           19           19
#> 8                           19           19
#> 9                           NA           NA
#> 10                          NA           NA
#> 11                          NA           NA
#> 12                          NA           NA
#> 13                          NA           NA
#> 14                          NA           NA
#> 15                          NA           NA
```
