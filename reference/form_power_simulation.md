# Prospective simulation of precision, rejection, coverage and recovery

Prospective simulation of precision, rejection, coverage and recovery.

## Usage

``` r
form_power_simulation(n_grid, generate, analyse, truth, B = 1000L,
  alpha = .05, seed = 123L, accept_warnings = FALSE,
  min_success = .80, keep_draws = FALSE)
```

## Arguments

- n_grid:

  Positive integer sample sizes.

- generate:

  Function of n returning a simulated dataset; must generate independent
  replicates under the specified scenario.

- analyse:

  Named list of functions of the simulated data, returning a list with
  finite scalar estimate, optional lower and upper, p_value and recovery
  (0 to 1).

- truth:

  Known scalar estimand shared by methods.

- B:

  Replicates per sample size, at least two.

- alpha:

  Significance threshold for rejection summaries.

- seed:

  Required nonnegative seed for reproducible independent streams.

- accept_warnings:

  Whether fits with warnings may enter summaries; default FALSE.

- min_success:

  Descriptive threshold for flagging low success, not filtering
  summaries.

- keep_draws:

  Retain per-replicate results.

## Value

agri_power_simulation with summary, logs and optionally draws.

## Details

Prospective scenario-specific study (ADEMP). Methods receive the same
simulated data per replicate. Rejection is power only under a specified
alternative; at a true null it is type I error. Conditional performance
uses valid estimates; unconditional success-and-reject counts failures
in the denominator and is not a power estimate; unavailable when no
valid tests exist. Recovery is a user-defined bounded score, not
automatically comparable across methods. Callback validity is the
analyst's responsibility. Serial execution.

## See also

Worked usage in
[`vignette("v14-validation")`](https://wep69.github.io/agriFormFlow/articles/v14-validation.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
generate <- function(n) data.frame(y = rnorm(n, mean = 0.5))
analyse <- list(t_test = function(d) {
  tt <- t.test(d$y)
  list(estimate = unname(tt$estimate), p_value = tt$p.value,
       lower = tt$conf.int[1], upper = tt$conf.int[2])
})
# Example 1: precision and rejection rate over a sample-size grid
sim <- form_power_simulation(c(10, 30), generate, analyse, truth = 0.5,
                             B = 50, seed = 42)
sim
#> $summary
#>    n method  B n_success success_rate success_mcse success_lower success_upper
#> 1 10 t_test 50        50            1            0     0.9288783             1
#> 2 30 t_test 50        50            1            0     0.9288783             1
#>   low_success         bias  bias_mcse empirical_sd      rmse n_test
#> 1       FALSE  0.009858016 0.04993997    0.3531289 0.3497188     50
#> 2       FALSE -0.041437804 0.02283489    0.1614670 0.1651280     50
#>   rejection_rate rejection_mcse rejection_lower rejection_upper
#> 1           0.28     0.06349803       0.1623106       0.4249054
#> 2           0.72     0.06349803       0.5750946       0.8376894
#>   success_and_reject n_interval coverage coverage_mcse coverage_lower
#> 1               0.28         50     0.94    0.03358571      0.8345181
#> 2               0.72         50     0.98    0.01979899      0.8935305
#>   coverage_upper mean_width n_recovery mean_recovery recovery_mcse
#> 1      0.9874514  1.3745785          0            NA            NA
#> 2      0.9994938  0.7557473          0            NA            NA
#> 
#> $log
#>      n replicate method success generator_warning warning error
#> 1   10         1 t_test    TRUE              <NA>    <NA>  <NA>
#> 2   10         2 t_test    TRUE              <NA>    <NA>  <NA>
#> 3   10         3 t_test    TRUE              <NA>    <NA>  <NA>
#> 4   10         4 t_test    TRUE              <NA>    <NA>  <NA>
#> 5   10         5 t_test    TRUE              <NA>    <NA>  <NA>
#> 6   10         6 t_test    TRUE              <NA>    <NA>  <NA>
#> 7   10         7 t_test    TRUE              <NA>    <NA>  <NA>
#> 8   10         8 t_test    TRUE              <NA>    <NA>  <NA>
#> 9   10         9 t_test    TRUE              <NA>    <NA>  <NA>
#> 10  10        10 t_test    TRUE              <NA>    <NA>  <NA>
#> 11  10        11 t_test    TRUE              <NA>    <NA>  <NA>
#> 12  10        12 t_test    TRUE              <NA>    <NA>  <NA>
#> 13  10        13 t_test    TRUE              <NA>    <NA>  <NA>
#> 14  10        14 t_test    TRUE              <NA>    <NA>  <NA>
#> 15  10        15 t_test    TRUE              <NA>    <NA>  <NA>
#> 16  10        16 t_test    TRUE              <NA>    <NA>  <NA>
#> 17  10        17 t_test    TRUE              <NA>    <NA>  <NA>
#> 18  10        18 t_test    TRUE              <NA>    <NA>  <NA>
#> 19  10        19 t_test    TRUE              <NA>    <NA>  <NA>
#> 20  10        20 t_test    TRUE              <NA>    <NA>  <NA>
#> 21  10        21 t_test    TRUE              <NA>    <NA>  <NA>
#> 22  10        22 t_test    TRUE              <NA>    <NA>  <NA>
#> 23  10        23 t_test    TRUE              <NA>    <NA>  <NA>
#> 24  10        24 t_test    TRUE              <NA>    <NA>  <NA>
#> 25  10        25 t_test    TRUE              <NA>    <NA>  <NA>
#> 26  10        26 t_test    TRUE              <NA>    <NA>  <NA>
#> 27  10        27 t_test    TRUE              <NA>    <NA>  <NA>
#> 28  10        28 t_test    TRUE              <NA>    <NA>  <NA>
#> 29  10        29 t_test    TRUE              <NA>    <NA>  <NA>
#> 30  10        30 t_test    TRUE              <NA>    <NA>  <NA>
#> 31  10        31 t_test    TRUE              <NA>    <NA>  <NA>
#> 32  10        32 t_test    TRUE              <NA>    <NA>  <NA>
#> 33  10        33 t_test    TRUE              <NA>    <NA>  <NA>
#> 34  10        34 t_test    TRUE              <NA>    <NA>  <NA>
#> 35  10        35 t_test    TRUE              <NA>    <NA>  <NA>
#> 36  10        36 t_test    TRUE              <NA>    <NA>  <NA>
#> 37  10        37 t_test    TRUE              <NA>    <NA>  <NA>
#> 38  10        38 t_test    TRUE              <NA>    <NA>  <NA>
#> 39  10        39 t_test    TRUE              <NA>    <NA>  <NA>
#> 40  10        40 t_test    TRUE              <NA>    <NA>  <NA>
#> 41  10        41 t_test    TRUE              <NA>    <NA>  <NA>
#> 42  10        42 t_test    TRUE              <NA>    <NA>  <NA>
#> 43  10        43 t_test    TRUE              <NA>    <NA>  <NA>
#> 44  10        44 t_test    TRUE              <NA>    <NA>  <NA>
#> 45  10        45 t_test    TRUE              <NA>    <NA>  <NA>
#> 46  10        46 t_test    TRUE              <NA>    <NA>  <NA>
#> 47  10        47 t_test    TRUE              <NA>    <NA>  <NA>
#> 48  10        48 t_test    TRUE              <NA>    <NA>  <NA>
#> 49  10        49 t_test    TRUE              <NA>    <NA>  <NA>
#> 50  10        50 t_test    TRUE              <NA>    <NA>  <NA>
#> 51  30         1 t_test    TRUE              <NA>    <NA>  <NA>
#> 52  30         2 t_test    TRUE              <NA>    <NA>  <NA>
#> 53  30         3 t_test    TRUE              <NA>    <NA>  <NA>
#> 54  30         4 t_test    TRUE              <NA>    <NA>  <NA>
#> 55  30         5 t_test    TRUE              <NA>    <NA>  <NA>
#> 56  30         6 t_test    TRUE              <NA>    <NA>  <NA>
#> 57  30         7 t_test    TRUE              <NA>    <NA>  <NA>
#> 58  30         8 t_test    TRUE              <NA>    <NA>  <NA>
#> 59  30         9 t_test    TRUE              <NA>    <NA>  <NA>
#> 60  30        10 t_test    TRUE              <NA>    <NA>  <NA>
#> 61  30        11 t_test    TRUE              <NA>    <NA>  <NA>
#> 62  30        12 t_test    TRUE              <NA>    <NA>  <NA>
#> 63  30        13 t_test    TRUE              <NA>    <NA>  <NA>
#> 64  30        14 t_test    TRUE              <NA>    <NA>  <NA>
#> 65  30        15 t_test    TRUE              <NA>    <NA>  <NA>
#> 66  30        16 t_test    TRUE              <NA>    <NA>  <NA>
#> 67  30        17 t_test    TRUE              <NA>    <NA>  <NA>
#> 68  30        18 t_test    TRUE              <NA>    <NA>  <NA>
#> 69  30        19 t_test    TRUE              <NA>    <NA>  <NA>
#> 70  30        20 t_test    TRUE              <NA>    <NA>  <NA>
#> 71  30        21 t_test    TRUE              <NA>    <NA>  <NA>
#> 72  30        22 t_test    TRUE              <NA>    <NA>  <NA>
#> 73  30        23 t_test    TRUE              <NA>    <NA>  <NA>
#> 74  30        24 t_test    TRUE              <NA>    <NA>  <NA>
#> 75  30        25 t_test    TRUE              <NA>    <NA>  <NA>
#> 76  30        26 t_test    TRUE              <NA>    <NA>  <NA>
#> 77  30        27 t_test    TRUE              <NA>    <NA>  <NA>
#> 78  30        28 t_test    TRUE              <NA>    <NA>  <NA>
#> 79  30        29 t_test    TRUE              <NA>    <NA>  <NA>
#> 80  30        30 t_test    TRUE              <NA>    <NA>  <NA>
#> 81  30        31 t_test    TRUE              <NA>    <NA>  <NA>
#> 82  30        32 t_test    TRUE              <NA>    <NA>  <NA>
#> 83  30        33 t_test    TRUE              <NA>    <NA>  <NA>
#> 84  30        34 t_test    TRUE              <NA>    <NA>  <NA>
#> 85  30        35 t_test    TRUE              <NA>    <NA>  <NA>
#> 86  30        36 t_test    TRUE              <NA>    <NA>  <NA>
#> 87  30        37 t_test    TRUE              <NA>    <NA>  <NA>
#> 88  30        38 t_test    TRUE              <NA>    <NA>  <NA>
#> 89  30        39 t_test    TRUE              <NA>    <NA>  <NA>
#> 90  30        40 t_test    TRUE              <NA>    <NA>  <NA>
#> 91  30        41 t_test    TRUE              <NA>    <NA>  <NA>
#> 92  30        42 t_test    TRUE              <NA>    <NA>  <NA>
#> 93  30        43 t_test    TRUE              <NA>    <NA>  <NA>
#> 94  30        44 t_test    TRUE              <NA>    <NA>  <NA>
#> 95  30        45 t_test    TRUE              <NA>    <NA>  <NA>
#> 96  30        46 t_test    TRUE              <NA>    <NA>  <NA>
#> 97  30        47 t_test    TRUE              <NA>    <NA>  <NA>
#> 98  30        48 t_test    TRUE              <NA>    <NA>  <NA>
#> 99  30        49 t_test    TRUE              <NA>    <NA>  <NA>
#> 100 30        50 t_test    TRUE              <NA>    <NA>  <NA>
#> 
#> $draws
#> NULL
#> 
#> $metadata
#> $metadata$truth
#> [1] 0.5
#> 
#> $metadata$B
#> [1] 50
#> 
#> $metadata$alpha
#> [1] 0.05
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$accept_warnings
#> [1] FALSE
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$scope
#> [1] "prospective scenario; conditional performance"
#> 
#> 
#> attr(,"class")
#> [1] "agri_power_simulation"
# Example 2: keep the replicate draws
form_power_simulation(20, generate, analyse, truth = 0.5, B = 20,
                      seed = 42, keep_draws = TRUE)
#> $summary
#>    n method  B n_success success_rate success_mcse success_lower success_upper
#> 1 20 t_test 20        20            1            0     0.8315665             1
#>   low_success      bias  bias_mcse empirical_sd      rmse n_test rejection_rate
#> 1       FALSE 0.0360262 0.05915567    0.2645522 0.2603582     20            0.5
#>   rejection_mcse rejection_lower rejection_upper success_and_reject n_interval
#> 1      0.1118034       0.2719578       0.7280422                0.5         20
#>   coverage coverage_mcse coverage_lower coverage_upper mean_width n_recovery
#> 1     0.85     0.0798436      0.6210732      0.9679291  0.9454233          0
#>   mean_recovery recovery_mcse
#> 1            NA            NA
#> 
#> $log
#>     n replicate method success generator_warning warning error
#> 1  20         1 t_test    TRUE              <NA>    <NA>  <NA>
#> 2  20         2 t_test    TRUE              <NA>    <NA>  <NA>
#> 3  20         3 t_test    TRUE              <NA>    <NA>  <NA>
#> 4  20         4 t_test    TRUE              <NA>    <NA>  <NA>
#> 5  20         5 t_test    TRUE              <NA>    <NA>  <NA>
#> 6  20         6 t_test    TRUE              <NA>    <NA>  <NA>
#> 7  20         7 t_test    TRUE              <NA>    <NA>  <NA>
#> 8  20         8 t_test    TRUE              <NA>    <NA>  <NA>
#> 9  20         9 t_test    TRUE              <NA>    <NA>  <NA>
#> 10 20        10 t_test    TRUE              <NA>    <NA>  <NA>
#> 11 20        11 t_test    TRUE              <NA>    <NA>  <NA>
#> 12 20        12 t_test    TRUE              <NA>    <NA>  <NA>
#> 13 20        13 t_test    TRUE              <NA>    <NA>  <NA>
#> 14 20        14 t_test    TRUE              <NA>    <NA>  <NA>
#> 15 20        15 t_test    TRUE              <NA>    <NA>  <NA>
#> 16 20        16 t_test    TRUE              <NA>    <NA>  <NA>
#> 17 20        17 t_test    TRUE              <NA>    <NA>  <NA>
#> 18 20        18 t_test    TRUE              <NA>    <NA>  <NA>
#> 19 20        19 t_test    TRUE              <NA>    <NA>  <NA>
#> 20 20        20 t_test    TRUE              <NA>    <NA>  <NA>
#> 
#> $draws
#>     n replicate method success   estimate       lower     upper      p_value
#> 1  20         1 t_test    TRUE 0.31774730 -0.23599291 0.8714875 0.2445025120
#> 2  20         2 t_test    TRUE 0.37200352 -0.08758605 0.8315931 0.1065669763
#> 3  20         3 t_test    TRUE 0.90777039  0.45600517 1.3595356 0.0004790557
#> 4  20         4 t_test    TRUE 0.53071992  0.11718080 0.9442590 0.0146207214
#> 5  20         5 t_test    TRUE 0.72488046  0.33267835 1.1170826 0.0010348778
#> 6  20         6 t_test    TRUE 0.35112860 -0.07400468 0.7762619 0.1000821998
#> 7  20         7 t_test    TRUE 0.09386797 -0.44777558 0.6355115 0.7208136754
#> 8  20         8 t_test    TRUE 0.80602533  0.31853587 1.2935148 0.0026189476
#> 9  20         9 t_test    TRUE 0.62735025  0.24940932 1.0052912 0.0025394646
#> 10 20        10 t_test    TRUE 0.14597125 -0.20013307 0.4920756 0.3884073326
#> 11 20        11 t_test    TRUE 0.39380147 -0.04808101 0.8356840 0.0776612447
#> 12 20        12 t_test    TRUE 1.08725101  0.50910211 1.6653999 0.0008866375
#> 13 20        13 t_test    TRUE 0.57137730  0.06683690 1.0759177 0.0285100364
#> 14 20        14 t_test    TRUE 0.92784086  0.51669276 1.3389890 0.0001479237
#> 15 20        15 t_test    TRUE 0.55823653 -0.04093343 1.1574065 0.0660840969
#> 16 20        16 t_test    TRUE 0.59296798  0.12464616 1.0612898 0.0157977365
#> 17 20        17 t_test    TRUE 0.51627717 -0.02450155 1.0570559 0.0602129008
#> 18 20        18 t_test    TRUE 0.31668418 -0.05820950 0.6915779 0.0931089007
#> 19 20        19 t_test    TRUE 0.25428438 -0.43664229 0.9452111 0.4505922998
#> 20 20        20 t_test    TRUE 0.62433820  0.22906409 1.0196123 0.0037152455
#>    recovery generator_warning warning error
#> 1        NA              <NA>    <NA>  <NA>
#> 2        NA              <NA>    <NA>  <NA>
#> 3        NA              <NA>    <NA>  <NA>
#> 4        NA              <NA>    <NA>  <NA>
#> 5        NA              <NA>    <NA>  <NA>
#> 6        NA              <NA>    <NA>  <NA>
#> 7        NA              <NA>    <NA>  <NA>
#> 8        NA              <NA>    <NA>  <NA>
#> 9        NA              <NA>    <NA>  <NA>
#> 10       NA              <NA>    <NA>  <NA>
#> 11       NA              <NA>    <NA>  <NA>
#> 12       NA              <NA>    <NA>  <NA>
#> 13       NA              <NA>    <NA>  <NA>
#> 14       NA              <NA>    <NA>  <NA>
#> 15       NA              <NA>    <NA>  <NA>
#> 16       NA              <NA>    <NA>  <NA>
#> 17       NA              <NA>    <NA>  <NA>
#> 18       NA              <NA>    <NA>  <NA>
#> 19       NA              <NA>    <NA>  <NA>
#> 20       NA              <NA>    <NA>  <NA>
#> 
#> $metadata
#> $metadata$truth
#> [1] 0.5
#> 
#> $metadata$B
#> [1] 20
#> 
#> $metadata$alpha
#> [1] 0.05
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$accept_warnings
#> [1] FALSE
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$scope
#> [1] "prospective scenario; conditional performance"
#> 
#> 
#> attr(,"class")
#> [1] "agri_power_simulation"
# Example 3: null scenario (type-I behaviour)
form_power_simulation(20, function(n) data.frame(y = rnorm(n)), analyse,
                      truth = 0, B = 50, seed = 42)
#> $summary
#>    n method  B n_success success_rate success_mcse success_lower success_upper
#> 1 20 t_test 50        50            1            0     0.9288783             1
#>   low_success        bias  bias_mcse empirical_sd      rmse n_test
#> 1       FALSE -0.01494679 0.03921408    0.2772854 0.2749052     50
#>   rejection_rate rejection_mcse rejection_lower rejection_upper
#> 1           0.16     0.05184593      0.07170077       0.2911263
#>   success_and_reject n_interval coverage coverage_mcse coverage_lower
#> 1               0.16         50     0.84    0.05184593      0.7088737
#>   coverage_upper mean_width n_recovery mean_recovery recovery_mcse
#> 1      0.9282992  0.9468194          0            NA            NA
#> 
#> $log
#>     n replicate method success generator_warning warning error
#> 1  20         1 t_test    TRUE              <NA>    <NA>  <NA>
#> 2  20         2 t_test    TRUE              <NA>    <NA>  <NA>
#> 3  20         3 t_test    TRUE              <NA>    <NA>  <NA>
#> 4  20         4 t_test    TRUE              <NA>    <NA>  <NA>
#> 5  20         5 t_test    TRUE              <NA>    <NA>  <NA>
#> 6  20         6 t_test    TRUE              <NA>    <NA>  <NA>
#> 7  20         7 t_test    TRUE              <NA>    <NA>  <NA>
#> 8  20         8 t_test    TRUE              <NA>    <NA>  <NA>
#> 9  20         9 t_test    TRUE              <NA>    <NA>  <NA>
#> 10 20        10 t_test    TRUE              <NA>    <NA>  <NA>
#> 11 20        11 t_test    TRUE              <NA>    <NA>  <NA>
#> 12 20        12 t_test    TRUE              <NA>    <NA>  <NA>
#> 13 20        13 t_test    TRUE              <NA>    <NA>  <NA>
#> 14 20        14 t_test    TRUE              <NA>    <NA>  <NA>
#> 15 20        15 t_test    TRUE              <NA>    <NA>  <NA>
#> 16 20        16 t_test    TRUE              <NA>    <NA>  <NA>
#> 17 20        17 t_test    TRUE              <NA>    <NA>  <NA>
#> 18 20        18 t_test    TRUE              <NA>    <NA>  <NA>
#> 19 20        19 t_test    TRUE              <NA>    <NA>  <NA>
#> 20 20        20 t_test    TRUE              <NA>    <NA>  <NA>
#> 21 20        21 t_test    TRUE              <NA>    <NA>  <NA>
#> 22 20        22 t_test    TRUE              <NA>    <NA>  <NA>
#> 23 20        23 t_test    TRUE              <NA>    <NA>  <NA>
#> 24 20        24 t_test    TRUE              <NA>    <NA>  <NA>
#> 25 20        25 t_test    TRUE              <NA>    <NA>  <NA>
#> 26 20        26 t_test    TRUE              <NA>    <NA>  <NA>
#> 27 20        27 t_test    TRUE              <NA>    <NA>  <NA>
#> 28 20        28 t_test    TRUE              <NA>    <NA>  <NA>
#> 29 20        29 t_test    TRUE              <NA>    <NA>  <NA>
#> 30 20        30 t_test    TRUE              <NA>    <NA>  <NA>
#> 31 20        31 t_test    TRUE              <NA>    <NA>  <NA>
#> 32 20        32 t_test    TRUE              <NA>    <NA>  <NA>
#> 33 20        33 t_test    TRUE              <NA>    <NA>  <NA>
#> 34 20        34 t_test    TRUE              <NA>    <NA>  <NA>
#> 35 20        35 t_test    TRUE              <NA>    <NA>  <NA>
#> 36 20        36 t_test    TRUE              <NA>    <NA>  <NA>
#> 37 20        37 t_test    TRUE              <NA>    <NA>  <NA>
#> 38 20        38 t_test    TRUE              <NA>    <NA>  <NA>
#> 39 20        39 t_test    TRUE              <NA>    <NA>  <NA>
#> 40 20        40 t_test    TRUE              <NA>    <NA>  <NA>
#> 41 20        41 t_test    TRUE              <NA>    <NA>  <NA>
#> 42 20        42 t_test    TRUE              <NA>    <NA>  <NA>
#> 43 20        43 t_test    TRUE              <NA>    <NA>  <NA>
#> 44 20        44 t_test    TRUE              <NA>    <NA>  <NA>
#> 45 20        45 t_test    TRUE              <NA>    <NA>  <NA>
#> 46 20        46 t_test    TRUE              <NA>    <NA>  <NA>
#> 47 20        47 t_test    TRUE              <NA>    <NA>  <NA>
#> 48 20        48 t_test    TRUE              <NA>    <NA>  <NA>
#> 49 20        49 t_test    TRUE              <NA>    <NA>  <NA>
#> 50 20        50 t_test    TRUE              <NA>    <NA>  <NA>
#> 
#> $draws
#> NULL
#> 
#> $metadata
#> $metadata$truth
#> [1] 0
#> 
#> $metadata$B
#> [1] 50
#> 
#> $metadata$alpha
#> [1] 0.05
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$accept_warnings
#> [1] FALSE
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$scope
#> [1] "prospective scenario; conditional performance"
#> 
#> 
#> attr(,"class")
#> [1] "agri_power_simulation"
```
