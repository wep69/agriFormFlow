# Rasch or partial credit model convenience interface

Rasch or partial credit model convenience interface.

## Usage

``` r
form_rasch(data, items, polytomous=FALSE, ...)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- items:

  Distinct item names.

- polytomous:

  Use partial credit instead of binary Rasch.

- ...:

  Arguments forwarded to form_irt, excluding model and dimensions.

## Value

An agri_form_irt object.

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
  # Example 1: Rasch model for dichotomous items
  fit <- form_rasch(items, paste0("q", 1:6))
  fit
  # Example 2: item parameters
  fit$parameters
}
#>    group item class name parnum      value lbound ubound   est const nconst
#> 1    all   q1  dich   a1      1  1.0000000   -Inf    Inf FALSE  none   none
#> 2    all   q1  dich    d      2  1.0115718   -Inf    Inf  TRUE  none   none
#> 3    all   q1  dich    g      3  0.0000000      0      1 FALSE  none   none
#> 4    all   q1  dich    u      4  1.0000000      0      1 FALSE  none   none
#> 5    all   q2  dich   a1      5  1.0000000   -Inf    Inf FALSE  none   none
#> 6    all   q2  dich    d      6  0.6109595   -Inf    Inf  TRUE  none   none
#> 7    all   q2  dich    g      7  0.0000000      0      1 FALSE  none   none
#> 8    all   q2  dich    u      8  1.0000000      0      1 FALSE  none   none
#> 9    all   q3  dich   a1      9  1.0000000   -Inf    Inf FALSE  none   none
#> 10   all   q3  dich    d     10  0.1690887   -Inf    Inf  TRUE  none   none
#> 11   all   q3  dich    g     11  0.0000000      0      1 FALSE  none   none
#> 12   all   q3  dich    u     12  1.0000000      0      1 FALSE  none   none
#> 13   all   q4  dich   a1     13  1.0000000   -Inf    Inf FALSE  none   none
#> 14   all   q4  dich    d     14 -0.1303495   -Inf    Inf  TRUE  none   none
#> 15   all   q4  dich    g     15  0.0000000      0      1 FALSE  none   none
#> 16   all   q4  dich    u     16  1.0000000      0      1 FALSE  none   none
#> 17   all   q5  dich   a1     17  1.0000000   -Inf    Inf FALSE  none   none
#> 18   all   q5  dich    d     18 -0.6591501   -Inf    Inf  TRUE  none   none
#> 19   all   q5  dich    g     19  0.0000000      0      1 FALSE  none   none
#> 20   all   q5  dich    u     20  1.0000000      0      1 FALSE  none   none
#> 21   all   q6  dich   a1     21  1.0000000   -Inf    Inf FALSE  none   none
#> 22   all   q6  dich    d     22 -1.0663366   -Inf    Inf  TRUE  none   none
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
```
