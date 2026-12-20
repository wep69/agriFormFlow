# Fit item response theory models

Fit item response theory models.

## Usage

``` r
form_irt(data, items, model=c("2PL", "Rasch", "1PL", "3PL", "GRM", "PCM", "GPCM"),
  levels=list(), reverse=character(), dimensions=1L, method=c("EM", "QMCEM"),
  cycles=1000L, SE=FALSE, seed=123L)
```

## Arguments

- data:

  Data frame or metadata-aware form, independent respondents only.

- items:

  Distinct item names.

- model:

  Rasch, 1PL, 2PL, 3PL, GRM, PCM or GPCM.

- levels:

  Named ordered levels; ordered factors retain declared levels.

- reverse:

  Explicit reverse-scoring keys.

- dimensions:

  Number of exploratory latent dimensions.

- method:

  EM or QMCEM estimation.

- cycles:

  Maximum engine iteration count.

- SE:

  Request engine parameter uncertainty; inspect the retained engine fit.

- seed:

  Local random seed.

## Value

An agri_form_irt object, including engine fit, parameters, category
counts and metadata.

## Details

Complete-case marginal maximum likelihood via mirt. Rasch and PCM use
the engine Rasch parameterization, not conditional maximum likelihood.
Multidimensional axes are exploratory and orientation dependent. No
automatic sample adequacy decision or item removal; sparse categories
and 3PL may yield unstable estimates. Inspect convergence, information
and model fit before interpretation.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 300
theta <- rnorm(n)
items <- as.data.frame(lapply(1:6, function(j) {
  ordered(as.integer(runif(n) <
            plogis(1.2 * theta - seq(-1, 1, length.out = 6)[j])),
          levels = 0:1)
}))
names(items) <- paste0("q", 1:6)
items$region <- factor(sample(c("A", "B"), n, TRUE))

if (requireNamespace("mirt", quietly = TRUE)) {
  # Example 1: two-parameter logistic model
  fit <- form_irt(items, paste0("q", 1:6), model = "2PL")
  fit
  # Example 2: Rasch (1PL) model for comparison
  form_irt(items, paste0("q", 1:6), model = "Rasch")
  # Example 3: with standard errors
  form_irt(items, paste0("q", 1:6), model = "2PL", SE = TRUE)
}
#> $fit
#> 
#> Call:
#> mirt::mirt(data = z, model = dimensions, itemtype = type, SE = SE, 
#>     method = method, verbose = FALSE, technical = list(NCYCLES = cycles))
#> 
#> Full-information item factor analysis with 1 factor(s).
#> Converged within 1e-04 tolerance after 23 EM iterations.
#> mirt version: 1.49 
#> M-step optimizer: BFGS 
#> EM acceleration: Ramsay 
#> Number of rectangular quadrature: 61
#> Latent density type: Gaussian 
#> 
#> Information matrix estimated with method: Oakes
#> Second-order test: model is a possible local maximum
#> Condition number of information matrix =  15.81738
#> 
#> Log-likelihood = -1120.662
#> Estimated parameters: 12 
#> AIC = 2265.325
#> BIC = 2309.77; SABIC = 2271.713
#> G2 (51) = 64.45, p = 0.0977
#> RMSEA = 0.03, CFI = NaN, TLI = NaN
#> 
#> $parameters
#>    group item class name parnum      value lbound ubound   est const nconst
#> 1    all   q1  dich   a1      1  1.1176062   -Inf    Inf  TRUE  none   none
#> 2    all   q1  dich    d      2  1.0171900   -Inf    Inf  TRUE  none   none
#> 3    all   q1  dich    g      3  0.0000000      0      1 FALSE  none   none
#> 4    all   q1  dich    u      4  1.0000000      0      1 FALSE  none   none
#> 5    all   q2  dich   a1      5  0.7737819   -Inf    Inf  TRUE  none   none
#> 6    all   q2  dich    d      6  0.5543097   -Inf    Inf  TRUE  none   none
#> 7    all   q2  dich    g      7  0.0000000      0      1 FALSE  none   none
#> 8    all   q2  dich    u      8  1.0000000      0      1 FALSE  none   none
#> 9    all   q3  dich   a1      9  0.9126336   -Inf    Inf  TRUE  none   none
#> 10   all   q3  dich    d     10  0.1585569   -Inf    Inf  TRUE  none   none
#> 11   all   q3  dich    g     11  0.0000000      0      1 FALSE  none   none
#> 12   all   q3  dich    u     12  1.0000000      0      1 FALSE  none   none
#> 13   all   q4  dich   a1     13  1.8014014   -Inf    Inf  TRUE  none   none
#> 14   all   q4  dich    d     14 -0.1599741   -Inf    Inf  TRUE  none   none
#> 15   all   q4  dich    g     15  0.0000000      0      1 FALSE  none   none
#> 16   all   q4  dich    u     16  1.0000000      0      1 FALSE  none   none
#> 17   all   q5  dich   a1     17  1.1026945   -Inf    Inf  TRUE  none   none
#> 18   all   q5  dich    d     18 -0.6606790   -Inf    Inf  TRUE  none   none
#> 19   all   q5  dich    g     19  0.0000000      0      1 FALSE  none   none
#> 20   all   q5  dich    u     20  1.0000000      0      1 FALSE  none   none
#> 21   all   q6  dich   a1     21  1.1603044   -Inf    Inf  TRUE  none   none
#> 22   all   q6  dich    d     22 -1.0871204   -Inf    Inf  TRUE  none   none
#> 23   all   q6  dich    g     23  0.0000000      0      1 FALSE  none   none
#> 24   all   q6  dich    u     24  1.0000000      0      1 FALSE  none   none
#>    prior.type prior_1 prior_2
#> 1        none     NaN     NaN
#> 2        none     NaN     NaN
#> 3        none     NaN     NaN
#> 4        none     NaN     NaN
#> 5        none     NaN     NaN
#> 6        none     NaN     NaN
#> 7        none     NaN     NaN
#> 8        none     NaN     NaN
#> 9        none     NaN     NaN
#> 10       none     NaN     NaN
#> 11       none     NaN     NaN
#> 12       none     NaN     NaN
#> 13       none     NaN     NaN
#> 14       none     NaN     NaN
#> 15       none     NaN     NaN
#> 16       none     NaN     NaN
#> 17       none     NaN     NaN
#> 18       none     NaN     NaN
#> 19       none     NaN     NaN
#> 20       none     NaN     NaN
#> 21       none     NaN     NaN
#> 22       none     NaN     NaN
#> 23       none     NaN     NaN
#> 24       none     NaN     NaN
#> 
#> $latent_parameters
#>    group  item     class   name parnum value lbound ubound   est const nconst
#> 25   all GROUP GroupPars MEAN_1     25     0   -Inf    Inf FALSE  none   none
#> 26   all GROUP GroupPars COV_11     26     1  1e-04    Inf FALSE  none   none
#>    prior.type prior_1 prior_2
#> 25       none     NaN     NaN
#> 26       none     NaN     NaN
#> 
#> $categories
#>    item score label   n proportion
#> 1    q1     0     0  92  0.3066667
#> 2    q1     1     1 208  0.6933333
#> 3    q2     0     0 114  0.3800000
#> 4    q2     1     1 186  0.6200000
#> 5    q3     0     0 140  0.4666667
#> 6    q3     1     1 160  0.5333333
#> 7    q4     0     0 158  0.5266667
#> 8    q4     1     1 142  0.4733333
#> 9    q5     0     0 189  0.6300000
#> 10   q5     1     1 111  0.3700000
#> 11   q6     0     0 211  0.7033333
#> 12   q6     1     1  89  0.2966667
#> 
#> $diagnostic_log
#>   diagnostic success error warning
#> 1        fit    TRUE  <NA>    <NA>
#> 
#> $metadata
#> $metadata$model
#> [1] "2PL"
#> 
#> $metadata$itemtype
#> [1] "2PL"
#> 
#> $metadata$dimensions
#> [1] 1
#> 
#> $metadata$method
#> [1] "EM"
#> 
#> $metadata$n_total
#> [1] 300
#> 
#> $metadata$n_complete
#> [1] 300
#> 
#> $metadata$n_items
#> [1] 6
#> 
#> $metadata$items
#> [1] "q1" "q2" "q3" "q4" "q5" "q6"
#> 
#> $metadata$cycles
#> [1] 1000
#> 
#> $metadata$SE
#> [1] TRUE
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$converged
#> [1] TRUE
#> 
#> $metadata$admissible
#> [1] TRUE
#> 
#> $metadata$sparse_categories
#> [1] 0
#> 
#> $metadata$engine_version
#> [1] "1.49"
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_irt"
```
