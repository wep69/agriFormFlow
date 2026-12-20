# Bootstrap edge accuracy and case-deletion centrality stability

Bootstrap edge accuracy and case-deletion centrality stability.

## Usage

``` r
form_network_boot(x,B=500L,conf_level=.95,drop=c(.1,.3,.5),min_success=.8,seed=123L)
```

## Arguments

- x:

  A form_network result.

- B:

  Number of independent replicates per scheme.

- conf_level:

  Percentile interval level.

- drop:

  Fractions of cases deleted without replacement; empty disables case
  deletion.

- min_success:

  Minimum fraction of successful fits for summaries.

- seed:

  Optional local seed.

## Value

An agri_network_boot with edge intervals, selection frequencies,
case-deletion correlations and replicate logs.

## Details

Refits the identical estimator. Percentile intervals of
selected/shrunken edges are descriptive, not calibrated post-selection
inference. Case-deletion correlation quantiles are not a formal CS
coefficient. Undefined correlations and failed draws remain explicit.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
                c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
                f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))

net <- form_network(d, names(d), model = "pcor")
# Example 1: bootstrap edge accuracy (small B here; use B >= 500
# for reporting)
form_network_boot(net, B = 20, seed = 42)
#> $edges
#>    from to      weight selected selection_frequency      upper       lower
#> 1     a  b  0.43452051     TRUE                   1 0.55019214  0.35707628
#> 2     a  c  0.26780227     TRUE                   1 0.38478832  0.14804081
#> 3     b  c  0.40476683     TRUE                   1 0.44355769  0.33002568
#> 4     a  e  0.07024374     TRUE                   1 0.20156255 -0.01446992
#> 5     b  e  0.06328746     TRUE                   1 0.14178537 -0.08873946
#> 6     c  e  0.06203214     TRUE                   1 0.17505743 -0.05157602
#> 7     a  f  0.11185403     TRUE                   1 0.19063875 -0.01770497
#> 8     b  f  0.07001366     TRUE                   1 0.24675351 -0.01046239
#> 9     c  f -0.04980066     TRUE                   1 0.05994248 -0.17217054
#> 10    e  f  0.41863613     TRUE                   1 0.52922225  0.33529439
#> 11    a  g  0.02521502     TRUE                   1 0.12364878 -0.10490268
#> 12    b  g -0.06062735     TRUE                   1 0.08615805 -0.13956038
#> 13    c  g  0.06129975     TRUE                   1 0.15286807 -0.05023086
#> 14    e  g  0.36838712     TRUE                   1 0.43731061  0.26956085
#> 15    f  g  0.34210153     TRUE                   1 0.41922919  0.25292468
#>    n_success
#> 1         20
#> 2         20
#> 3         20
#> 4         20
#> 5         20
#> 6         20
#> 7         20
#> 8         20
#> 9         20
#> 10        20
#> 11        20
#> 12        20
#> 13        20
#> 14        20
#> 15        20
#> 
#> $centrality
#>   drop             metric n_success n_defined       lower    median     upper
#> 1  0.1           strength        20        20  0.78225559 0.9198102 0.9753258
#> 2  0.1 expected_influence        20        20  0.88222764 0.9776154 0.9974710
#> 3  0.3           strength        20        20  0.34894605 0.7046225 0.9869695
#> 4  0.3 expected_influence        20        20  0.70096295 0.8771151 0.9896282
#> 5  0.5           strength        20        20 -0.04180727 0.6481240 0.9502849
#> 6  0.5 expected_influence        20        20  0.36569574 0.8491023 0.9850566
#> 
#> $replicate_log
#>    drop replicate success error warning
#> 1   0.0         1    TRUE  <NA>    <NA>
#> 2   0.0         2    TRUE  <NA>    <NA>
#> 3   0.0         3    TRUE  <NA>    <NA>
#> 4   0.0         4    TRUE  <NA>    <NA>
#> 5   0.0         5    TRUE  <NA>    <NA>
#> 6   0.0         6    TRUE  <NA>    <NA>
#> 7   0.0         7    TRUE  <NA>    <NA>
#> 8   0.0         8    TRUE  <NA>    <NA>
#> 9   0.0         9    TRUE  <NA>    <NA>
#> 10  0.0        10    TRUE  <NA>    <NA>
#> 11  0.0        11    TRUE  <NA>    <NA>
#> 12  0.0        12    TRUE  <NA>    <NA>
#> 13  0.0        13    TRUE  <NA>    <NA>
#> 14  0.0        14    TRUE  <NA>    <NA>
#> 15  0.0        15    TRUE  <NA>    <NA>
#> 16  0.0        16    TRUE  <NA>    <NA>
#> 17  0.0        17    TRUE  <NA>    <NA>
#> 18  0.0        18    TRUE  <NA>    <NA>
#> 19  0.0        19    TRUE  <NA>    <NA>
#> 20  0.0        20    TRUE  <NA>    <NA>
#> 21  0.1         1    TRUE  <NA>    <NA>
#> 22  0.1         2    TRUE  <NA>    <NA>
#> 23  0.1         3    TRUE  <NA>    <NA>
#> 24  0.1         4    TRUE  <NA>    <NA>
#> 25  0.1         5    TRUE  <NA>    <NA>
#> 26  0.1         6    TRUE  <NA>    <NA>
#> 27  0.1         7    TRUE  <NA>    <NA>
#> 28  0.1         8    TRUE  <NA>    <NA>
#> 29  0.1         9    TRUE  <NA>    <NA>
#> 30  0.1        10    TRUE  <NA>    <NA>
#> 31  0.1        11    TRUE  <NA>    <NA>
#> 32  0.1        12    TRUE  <NA>    <NA>
#> 33  0.1        13    TRUE  <NA>    <NA>
#> 34  0.1        14    TRUE  <NA>    <NA>
#> 35  0.1        15    TRUE  <NA>    <NA>
#> 36  0.1        16    TRUE  <NA>    <NA>
#> 37  0.1        17    TRUE  <NA>    <NA>
#> 38  0.1        18    TRUE  <NA>    <NA>
#> 39  0.1        19    TRUE  <NA>    <NA>
#> 40  0.1        20    TRUE  <NA>    <NA>
#> 41  0.3         1    TRUE  <NA>    <NA>
#> 42  0.3         2    TRUE  <NA>    <NA>
#> 43  0.3         3    TRUE  <NA>    <NA>
#> 44  0.3         4    TRUE  <NA>    <NA>
#> 45  0.3         5    TRUE  <NA>    <NA>
#> 46  0.3         6    TRUE  <NA>    <NA>
#> 47  0.3         7    TRUE  <NA>    <NA>
#> 48  0.3         8    TRUE  <NA>    <NA>
#> 49  0.3         9    TRUE  <NA>    <NA>
#> 50  0.3        10    TRUE  <NA>    <NA>
#> 51  0.3        11    TRUE  <NA>    <NA>
#> 52  0.3        12    TRUE  <NA>    <NA>
#> 53  0.3        13    TRUE  <NA>    <NA>
#> 54  0.3        14    TRUE  <NA>    <NA>
#> 55  0.3        15    TRUE  <NA>    <NA>
#> 56  0.3        16    TRUE  <NA>    <NA>
#> 57  0.3        17    TRUE  <NA>    <NA>
#> 58  0.3        18    TRUE  <NA>    <NA>
#> 59  0.3        19    TRUE  <NA>    <NA>
#> 60  0.3        20    TRUE  <NA>    <NA>
#> 61  0.5         1    TRUE  <NA>    <NA>
#> 62  0.5         2    TRUE  <NA>    <NA>
#> 63  0.5         3    TRUE  <NA>    <NA>
#> 64  0.5         4    TRUE  <NA>    <NA>
#> 65  0.5         5    TRUE  <NA>    <NA>
#> 66  0.5         6    TRUE  <NA>    <NA>
#> 67  0.5         7    TRUE  <NA>    <NA>
#> 68  0.5         8    TRUE  <NA>    <NA>
#> 69  0.5         9    TRUE  <NA>    <NA>
#> 70  0.5        10    TRUE  <NA>    <NA>
#> 71  0.5        11    TRUE  <NA>    <NA>
#> 72  0.5        12    TRUE  <NA>    <NA>
#> 73  0.5        13    TRUE  <NA>    <NA>
#> 74  0.5        14    TRUE  <NA>    <NA>
#> 75  0.5        15    TRUE  <NA>    <NA>
#> 76  0.5        16    TRUE  <NA>    <NA>
#> 77  0.5        17    TRUE  <NA>    <NA>
#> 78  0.5        18    TRUE  <NA>    <NA>
#> 79  0.5        19    TRUE  <NA>    <NA>
#> 80  0.5        20    TRUE  <NA>    <NA>
#> 
#> $metadata
#> $metadata$model
#> [1] "pcor"
#> 
#> $metadata$correlation
#> [1] "pearson"
#> 
#> $metadata$gamma
#> [1] 0.5
#> 
#> $metadata$npd
#> [1] "error"
#> 
#> $metadata$correct
#> [1] 0.5
#> 
#> $metadata$rule
#> [1] "AND"
#> 
#> $metadata$n_total
#> [1] 240
#> 
#> $metadata$n_complete
#> [1] 240
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$n_le_p
#> [1] FALSE
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$redundancy
#> [1] 0.85
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$repaired
#> [1] FALSE
#> 
#> $metadata$repair_max
#> [1] 0
#> 
#> $metadata$B
#> [1] 20
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$bootstrap_seed
#> [1] 42
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> 
#> attr(,"class")
#> [1] "agri_network_boot"
```
