# Evaluate probabilities on explicitly supplied assessment data

Evaluate probabilities on explicitly supplied assessment data.

## Usage

``` r
form_regression_validate(x,newdata,assessment=c("apparent","external"),bins=10L,
  mixed=c("error","conditional","zero_random"))
```

## Arguments

- x:

  Regression fit.

- newdata:

  Assessment data containing observed response.

- assessment:

  Declare apparent or external assessment; external independence is
  analyst responsibility. Defaults to apparent.

- bins:

  Number of equal-width one-versus-rest calibration bins.

- mixed:

  Mixed prediction estimand.

## Value

agri_form_reg_validation with multiclass Brier score, log loss, accuracy
and calibration table. Unweighted descriptive evaluation.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 160
d <- data.frame(
  extension = factor(sample(c("none", "public", "private"), n, TRUE)),
  area = rnorm(n, 10, 3))
eta <- -0.5 + 0.8 * (d$extension == "public") +
  1.2 * (d$extension == "private") + 0.08 * d$area
d$adoption <- factor(ifelse(runif(n) < plogis(eta), "yes", "no"),
                     levels = c("no", "yes"))
d$practice <- ordered(sample(c("low", "mid", "high"), n, TRUE,
                             prob = c(0.3, 0.4, 0.3)),
                      levels = c("low", "mid", "high"))
d$plan <- factor(sample(c("fixed", "soil_based", "mixed"), n, TRUE))

fit <- form_regression(d, adoption ~ extension + area, family = "binary")
# Example 1: apparent (in-sample) assessment, declared as such
val <- form_regression_validate(fit, d, assessment = "apparent")
val
#> $metrics
#>     n     brier log_loss accuracy
#> 1 160 0.3401202 0.517685  0.75625
#> 
#> $calibration
#>   category bin   n predicted  observed
#> 1       no   2 103 0.1553398 0.1553398
#> 2       no   4   8 0.3981659 0.5000000
#> 3       no   5  49 0.4043811 0.3877551
#> 4      yes   6  49 0.5956189 0.6122449
#> 5      yes   7   8 0.6018341 0.5000000
#> 6      yes   9 103 0.8446602 0.8446602
#> 
#> $metadata
#> $metadata$assessment
#> [1] "apparent"
#> 
#> $metadata$mixed
#> [1] "error"
#> 
#> $metadata$bins
#> [1] 10
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_reg_validation"
# Example 2: external assessment on new simulated farms
set.seed(7)
new <- d[sample(nrow(d), 80), ]
new$adoption <- factor(sample(c("no", "yes"), 80, TRUE),
                       levels = c("no", "yes"))
form_regression_validate(fit, new, assessment = "external", bins = 5)
#> $metrics
#>    n     brier  log_loss accuracy
#> 1 80 0.5544246 0.7784145     0.55
#> 
#> $calibration
#>   category bin  n predicted  observed
#> 1       no   1 53 0.1529250 0.3584906
#> 2       no   2  5 0.3986054 0.6000000
#> 3       no   3 22 0.4043677 0.6363636
#> 4      yes   3 22 0.5956323 0.3636364
#> 5      yes   4  5 0.6013946 0.4000000
#> 6      yes   5 53 0.8470750 0.6415094
#> 
#> $metadata
#> $metadata$assessment
#> [1] "external"
#> 
#> $metadata$mixed
#> [1] "error"
#> 
#> $metadata$bins
#> [1] 5
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_reg_validation"
# Example 3: calibration table of the apparent assessment
val$calibration
#>   category bin   n predicted  observed
#> 1       no   2 103 0.1553398 0.1553398
#> 2       no   4   8 0.3981659 0.5000000
#> 3       no   5  49 0.4043811 0.3877551
#> 4      yes   6  49 0.5956189 0.6122449
#> 5      yes   7   8 0.6018341 0.5000000
#> 6      yes   9 103 0.8446602 0.8446602
```
