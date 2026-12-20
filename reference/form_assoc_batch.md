# Batch nominal association with a declared multiplicity family

Produce compact pairwise nominal association results with planned-family
adjusted p-values and failure status.

## Usage

``` r
form_assoc_batch(data, variables = NULL, groups = NULL,
  scope = c("all", "within", "between"),
  adjust = c("holm", "BY", "BH", "bonferroni", "none"),
  B = 9999, seed = 123, min_n = 5, max_pairs = 10000,
  max_cells = 100000, redundancy = 0.85)
```

## Arguments

- data:

  Data frame or agri_form_data; independent respondents only.

- variables:

  Categorical columns.

- groups:

  Optional named disjoint blocks partitioning variables.

- scope:

  All, within-block or between-block pairs.

- adjust:

  Multiplicity correction.

- B:

  Monte Carlo replicates.

- seed:

  Local reproducible seed.

- min_n:

  Minimum eligible pairwise count.

- max_pairs:

  Maximum planned comparisons.

- max_cells:

  Maximum cells in any table.

- redundancy:

  Descriptive threshold for bias-corrected Cramer's V.

## Details

Protected cells are omitted pairwise. Ordinal items are treated as
nominal. All planned comparisons count in multiplicity correction even
if a test fails. Holm is the default; BH requires suitable dependence
assumptions. High association is not proof of redundant content. Do not
use for paired observations, repeated measures, multiple-response block
inference or complex surveys.

## Value

List containing pairs, redundancy flags and metadata.

## Examples

``` r
d <- data.frame(a=rep(c("x","y"),10), b=rep(c("u","v"),each=10))
form_assoc_batch(d, B=99)
#> $pairs
#>   var1 var2 block1 block2  n levels1 levels2 cramers_v p_value method status
#> 1    a    b    all    all 20       2       2         0       1  chisq     ok
#>   message p_adjusted high_association
#> 1                  1            FALSE
#> 
#> $redundancy
#>  [1] var1             var2             block1           block2          
#>  [5] n                levels1          levels2          cramers_v       
#>  [9] p_value          method           status           message         
#> [13] p_adjusted       high_association
#> <0 rows> (or 0-length row.names)
#> 
#> $metadata
#> $metadata$scope
#> [1] "all"
#> 
#> $metadata$groups
#> NULL
#> 
#> $metadata$planned
#> [1] 1
#> 
#> $metadata$successful
#> [1] 1
#> 
#> $metadata$adjust
#> [1] "holm"
#> 
#> $metadata$B
#> [1] 99
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$min_n
#> [1] 5
#> 
#> $metadata$max_cells
#> [1] 1e+05
#> 
#> $metadata$redundancy_threshold
#> [1] 0.85
#> 
#> $metadata$caution
#> [1] "Independent respondents; nominal association; missingness is pairwise. High association is not proof of redundant content. BH needs suitable dependence assumptions."
#> 
#> 
```
