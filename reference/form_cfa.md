# Confirmatory factor analysis for explicitly ordered indicators

Confirmatory factor analysis for explicitly ordered indicators

## Usage

``` r
form_cfa(data,constructs,levels=list(),reverse=character(),
  estimator=c("WLSMV","DWLS"),validity=TRUE)
```

## Arguments

- data:

  Data frame or metadata-aware form, independent respondents only.

- constructs:

  Named list of nonoverlapping constructs, each with at least three
  indicators and syntactic names.

- levels:

  Named list of explicitly ordered response levels; ordered factors
  retain their levels.

- reverse:

  Explicit reverse-scored item names.

- estimator:

  WLSMV or DWLS. Different test statistics and standard errors.

- validity:

  Request AVE and HTMT2 via semTools when the fit is admissible.

## Value

An agri_form_cfa result with lavaan fit, fit indices, standardized
parameters, and optional validity diagnostics.

## Details

Single-group first-order correlated factors, simple structure, complete
cases and theta parameterization. WLSMV estimates using DWLS and adjusts
standard errors and test statistics. Conventional, scaled and robust
indices are separately labeled. AVE and HTMT2 do not establish validity.
No automatic cutoff decisions or modification indices. No survey
weights, cross-loadings, or mixed continuous/ordinal model.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md)
,
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
latent1 <- rnorm(n)
latent2 <- 0.5 * latent1 + sqrt(0.75) * rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  base <- if (j <= 3) latent1 else latent2
  ordered(cut(base + rnorm(n, sd = 0.7), breaks = 5))
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("lavaan", quietly = TRUE)) {
  constructs <- list(Access = paste0("q", 1:3),
                     Usefulness = paste0("q", 4:6))
  # Example 1: ordinal CFA without validity indices
  fit <- form_cfa(items, constructs, validity = FALSE)
  fit
  # Example 2: DWLS estimator
  form_cfa(items, constructs, estimator = "DWLS", validity = FALSE)
  # Example 3: validity indices via semTools when available
  if (requireNamespace("semTools", quietly = TRUE)) {
    form_cfa(items, constructs, validity = TRUE)
  }
}
#> $fit
#> lavaan 0.7-4 ended normally after 50 iterations
#> 
#>   Estimator                                       DWLS
#>   Optimization method                           NLMINB
#>   Number of model parameters                        31
#> 
#>   Number of observations                           240
#> 
#> Model Test User Model:
#>                                               Standard      Scaled
#>   Test Statistic                                 6.301      11.799
#>   Degrees of freedom                                 8           8
#>   P-value (Unknown)                                 NA       0.160
#>   Scaling correction factor                                  0.596
#>   Shift parameter                                            1.226
#>     simple second-order correction                                
#> 
#> $syntax
#> [1] "Access =~ q1 + q2 + q3\nUsefulness =~ q4 + q5 + q6"
#> 
#> $coefficients
#>         Access=~q1         Access=~q2         Access=~q3     Usefulness=~q4 
#>          1.2898039          1.3720260          1.5488373          1.6200688 
#>     Usefulness=~q5     Usefulness=~q6              q1|t1              q1|t2 
#>          1.4226920          1.3190715         -2.6844858         -0.7785551 
#>              q1|t3              q1|t4              q2|t1              q2|t2 
#>          1.2787121          3.9070976         -3.1135808         -1.4037756 
#>              q2|t3              q2|t4              q3|t1              q3|t2 
#>          0.8099090          2.5485122         -2.9603416         -0.9889547 
#>              q3|t3              q3|t4              q4|t1              q4|t2 
#>          0.9228755          3.2824854         -3.2968204         -1.5463342 
#>              q4|t3              q4|t4              q5|t1              q5|t2 
#>          0.5028947          2.5331824         -2.9330869         -1.3873185 
#>              q5|t3              q5|t4              q6|t1              q6|t2 
#>          0.5732497          2.4049992         -3.0356408         -1.4179110 
#>              q6|t3              q6|t4 Access~~Usefulness 
#>          0.4372363          2.0826082          0.4491879 
#> 
#> $fit_indices
#>                   metric    estimate
#> 1                  chisq  6.30126447
#> 2                     df  8.00000000
#> 3                 pvalue          NA
#> 4                    cfi  1.00000000
#> 5                    tli  1.00202187
#> 6                  rmsea  0.00000000
#> 7         rmsea.ci.lower  0.00000000
#> 8         rmsea.ci.upper  0.06448675
#> 9                   srmr  0.03488788
#> 10          chisq.scaled 11.79919458
#> 11             df.scaled  8.00000000
#> 12         pvalue.scaled  0.16039071
#> 13            cfi.scaled  0.99645816
#> 14            tli.scaled  0.99335905
#> 15          rmsea.scaled  0.04457607
#> 16 rmsea.ci.lower.scaled  0.00000000
#> 17 rmsea.ci.upper.scaled  0.09474539
#> 18            cfi.robust  0.98960172
#> 19            tli.robust  0.98050323
#> 20          rmsea.robust  0.06155033
#> 21 rmsea.ci.lower.robust  0.00000000
#> 22 rmsea.ci.upper.robust  0.12804004
#> 
#> $parameters
#>           lhs  op        rhs est.std    se       z pvalue ci.lower ci.upper
#> 1      Access  =~         q1   0.790 0.041  19.447  0.000    0.711    0.870
#> 2      Access  =~         q2   0.808 0.041  19.603  0.000    0.727    0.889
#> 3      Access  =~         q3   0.840 0.042  20.000  0.000    0.758    0.922
#> 4  Usefulness  =~         q4   0.851 0.039  21.803  0.000    0.774    0.927
#> 5  Usefulness  =~         q5   0.818 0.040  20.494  0.000    0.740    0.896
#> 6  Usefulness  =~         q6   0.797 0.042  18.790  0.000    0.714    0.880
#> 7          q1   |         t1  -1.645 0.137 -11.983  0.000   -1.914   -1.376
#> 8          q1   |         t2  -0.477 0.085  -5.621  0.000   -0.643   -0.311
#> 9          q1   |         t3   0.783 0.091   8.593  0.000    0.605    0.962
#> 10         q1   |         t4   2.394 0.260   9.211  0.000    1.885    2.903
#> 11         q2   |         t1  -1.834 0.157 -11.676  0.000   -2.142   -1.526
#> 12         q2   |         t2  -0.827 0.092  -8.951  0.000   -1.008   -0.646
#> 13         q2   |         t3   0.477 0.085   5.621  0.000    0.311    0.643
#> 14         q2   |         t4   1.501 0.125  11.980  0.000    1.255    1.747
#> 15         q3   |         t1  -1.606 0.134 -12.004  0.000   -1.868   -1.344
#> 16         q3   |         t2  -0.536 0.086  -6.251  0.000   -0.705   -0.368
#> 17         q3   |         t3   0.501 0.085   5.874  0.000    0.334    0.668
#> 18         q3   |         t4   1.780 0.151  11.796  0.000    1.485    2.076
#> 19         q4   |         t1  -1.732 0.146 -11.884  0.000   -2.017   -1.446
#> 20         q4   |         t2  -0.812 0.092  -8.832  0.000   -0.992   -0.632
#> 21         q4   |         t3   0.264 0.082   3.204  0.001    0.103    0.426
#> 22         q4   |         t4   1.331 0.114  11.686  0.000    1.107    1.554
#> 23         q5   |         t1  -1.687 0.141 -11.945  0.000   -1.963   -1.410
#> 24         q5   |         t2  -0.798 0.092  -8.713  0.000   -0.977   -0.618
#> 25         q5   |         t3   0.330 0.083   3.970  0.000    0.167    0.492
#> 26         q5   |         t4   1.383 0.117  11.811  0.000    1.153    1.613
#> 27         q6   |         t1  -1.834 0.157 -11.676  0.000   -2.142   -1.526
#> 28         q6   |         t2  -0.857 0.093  -9.186  0.000   -1.039   -0.674
#> 29         q6   |         t3   0.264 0.082   3.204  0.001    0.103    0.426
#> 30         q6   |         t4   1.258 0.110  11.463  0.000    1.043    1.473
#> 31         q1  ~~         q1   0.375 0.064   5.845  0.000    0.250    0.501
#> 32         q2  ~~         q2   0.347 0.067   5.207  0.000    0.216    0.478
#> 33         q3  ~~         q3   0.294 0.071   4.169  0.000    0.156    0.433
#> 34         q4  ~~         q4   0.276 0.066   4.153  0.000    0.146    0.406
#> 35         q5  ~~         q5   0.331 0.065   5.063  0.000    0.203    0.459
#> 36         q6  ~~         q6   0.365 0.068   5.400  0.000    0.232    0.497
#> 37     Access  ~~     Access   1.000 0.000      NA     NA    1.000    1.000
#> 38 Usefulness  ~~ Usefulness   1.000 0.000      NA     NA    1.000    1.000
#> 39     Access  ~~ Usefulness   0.449 0.064   6.978  0.000    0.323    0.575
#> 40         q1 ~*~         q1   1.000 0.000      NA     NA    1.000    1.000
#> 41         q2 ~*~         q2   1.000 0.000      NA     NA    1.000    1.000
#> 42         q3 ~*~         q3   1.000 0.000      NA     NA    1.000    1.000
#> 43         q4 ~*~         q4   1.000 0.000      NA     NA    1.000    1.000
#> 44         q5 ~*~         q5   1.000 0.000      NA     NA    1.000    1.000
#> 45         q6 ~*~         q6   1.000 0.000      NA     NA    1.000    1.000
#> 46         q1  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 47         q2  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 48         q3  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 49         q4  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 50         q5  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 51         q6  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 52     Access  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 53 Usefulness  ~1              0.000 0.000      NA     NA    0.000    0.000
#> 
#> $loadings
#>          lhs op rhs est.std    se      z pvalue ci.lower ci.upper
#> 1     Access =~  q1   0.790 0.041 19.447      0    0.711    0.870
#> 2     Access =~  q2   0.808 0.041 19.603      0    0.727    0.889
#> 3     Access =~  q3   0.840 0.042 20.000      0    0.758    0.922
#> 4 Usefulness =~  q4   0.851 0.039 21.803      0    0.774    0.927
#> 5 Usefulness =~  q5   0.818 0.040 20.494      0    0.740    0.896
#> 6 Usefulness =~  q6   0.797 0.042 18.790      0    0.714    0.880
#> 
#> $ave
#>    construct  estimate
#> 1     Access 0.6646151
#> 2 Usefulness 0.6804644
#> 
#> $htmt
#>   construct1 construct2  estimate
#> 1     Access     Access 1.0000000
#> 2 Usefulness     Access 0.4347672
#> 3     Access Usefulness 0.4347672
#> 4 Usefulness Usefulness 1.0000000
#> 
#> $factor_correlations
#>   construct1 construct2  estimate
#> 1     Access     Access 1.0000000
#> 2 Usefulness     Access 0.4491879
#> 3     Access Usefulness 0.4491879
#> 4 Usefulness Usefulness 1.0000000
#> 
#> $residuals
#>    item1 item2      estimate
#> 1     q1    q1  1.110223e-16
#> 2     q2    q1 -2.287625e-03
#> 3     q3    q1 -2.410438e-02
#> 4     q4    q1  4.047881e-02
#> 5     q5    q1  7.097618e-02
#> 6     q6    q1  1.649225e-02
#> 7     q1    q2 -2.287625e-03
#> 8     q2    q2  2.220446e-16
#> 9     q3    q2  2.328556e-02
#> 10    q4    q2  6.710277e-04
#> 11    q5    q2 -3.309967e-02
#> 12    q6    q2 -1.207380e-01
#> 13    q1    q3 -2.410438e-02
#> 14    q2    q3  2.328556e-02
#> 15    q3    q3  2.220446e-16
#> 16    q4    q3  2.187091e-02
#> 17    q5    q3 -2.626504e-02
#> 18    q6    q3 -7.873458e-03
#> 19    q1    q4  4.047881e-02
#> 20    q2    q4  6.710277e-04
#> 21    q3    q4  2.187091e-02
#> 22    q4    q4  0.000000e+00
#> 23    q5    q4 -1.931155e-02
#> 24    q6    q4  4.762561e-03
#> 25    q1    q5  7.097618e-02
#> 26    q2    q5 -3.309967e-02
#> 27    q3    q5 -2.626504e-02
#> 28    q4    q5 -1.931155e-02
#> 29    q5    q5  0.000000e+00
#> 30    q6    q5  1.357678e-02
#> 31    q1    q6  1.649225e-02
#> 32    q2    q6 -1.207380e-01
#> 33    q3    q6 -7.873458e-03
#> 34    q4    q6  4.762561e-03
#> 35    q5    q6  1.357678e-02
#> 36    q6    q6  1.110223e-16
#> 
#> $category_counts
#>    item score   n
#> 1    q1     1  12
#> 2    q1     2  64
#> 3    q1     3 112
#> 4    q1     4  50
#> 5    q1     5   2
#> 6    q2     1   8
#> 7    q2     2  41
#> 8    q2     3 115
#> 9    q2     4  60
#> 10   q2     5  16
#> 11   q3     1  13
#> 12   q3     2  58
#> 13   q3     3  95
#> 14   q3     4  65
#> 15   q3     5   9
#> 16   q4     1  10
#> 17   q4     2  40
#> 18   q4     3  95
#> 19   q4     4  73
#> 20   q4     5  22
#> 21   q5     1  11
#> 22   q5     2  40
#> 23   q5     3 100
#> 24   q5     4  69
#> 25   q5     5  20
#> 26   q6     1   8
#> 27   q6     2  39
#> 28   q6     3  98
#> 29   q6     4  70
#> 30   q6     5  25
#> 
#> $validity_log
#>   metric error warning
#> 1    AVE  <NA>    <NA>
#> 2  HTMT2  <NA>    <NA>
#> 
#> $metadata
#> $metadata$n_total
#> [1] 240
#> 
#> $metadata$n_complete
#> [1] 240
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$constructs
#> $metadata$constructs$Access
#> [1] "q1" "q2" "q3"
#> 
#> $metadata$constructs$Usefulness
#> [1] "q4" "q5" "q6"
#> 
#> 
#> $metadata$estimator
#> [1] "WLSMV"
#> 
#> $metadata$parameterization
#> [1] "theta"
#> 
#> $metadata$converged
#> [1] TRUE
#> 
#> $metadata$admissible
#> [1] TRUE
#> 
#> $metadata$warning
#> [1] NA
#> 
#> $metadata$residual_error
#> [1] NA
#> 
#> $metadata$residual_warning
#> [1] NA
#> 
#> $metadata$validity_requested
#> [1] TRUE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_cfa"
```
