# Longitudinal marginal and mixed regression

Longitudinal marginal and mixed regression.

## Usage

``` r
form_longitudinal_fit(data, id, time, waves, formula,
  family = c("binary", "gaussian", "poisson", "ordinal"),
  engine = c("gee", "mixed"),
  corstr = c("exchangeable", "independence", "ar1"),
  missing = c("error", "complete"), conf_level = .95)
```

## Arguments

- data:

  Long data frame or metadata-aware form.

- id, time:

  Names of respondent and wave columns.

- waves:

  All scheduled wave labels in chronological order, including unobserved
  waves.

- formula:

  Explicit response and predictors, excluding respondent ID.

- family:

  Binary, gaussian, poisson or ordinal (mixed only).

- engine:

  Marginal GEE or conditional random-intercept model.

- corstr:

  GEE working correlation; AR1 assumes equally spaced scheduled waves.
  Ignored for mixed except AR1, which is rejected.

- missing:

  Error or explicit complete-record analysis.

- conf_level:

  Level of asymptotic Wald intervals.

## Value

Original engine fit, coefficients and audit. Independent respondents;
repeated observations within respondents. Small numbers of clusters may
invalidate asymptotic intervals. No complex survey designs.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 80
d <- data.frame(id = rep(1:n, each = 4), wave = rep(1:4, n),
                extension = factor(rep(sample(c("none", "public"), n,
                                              TRUE), each = 4),
                                   levels = c("none", "public")))
eta <- -0.8 + 0.3 * d$wave + 0.7 * (d$extension == "public") +
  rep(rnorm(n, sd = 0.5), each = 4)
d$adoption <- factor(ifelse(runif(nrow(d)) < plogis(eta), "yes", "no"),
                     levels = c("no", "yes"))
d$score <- 10 + 0.5 * d$wave + rep(rnorm(n), each = 4) +
  rnorm(nrow(d))

if (requireNamespace("geepack", quietly = TRUE)) {
  # Example 1: GEE for binary adoption over waves
  fit <- form_longitudinal_fit(d, "id", "wave", 1:4,
                               adoption ~ wave + extension,
                               family = "binary", engine = "gee")
  fit
  # Example 2: Gaussian GEE with AR(1) working correlation
  form_longitudinal_fit(d, "id", "wave", 1:4, score ~ wave,
                        family = "gaussian", engine = "gee",
                        corstr = "ar1")
  # Example 3: mixed model when lme4 is available
  if (requireNamespace("lme4", quietly = TRUE)) {
    form_longitudinal_fit(d, "id", "wave", 1:4, score ~ wave,
                          family = "gaussian", engine = "mixed")
  }
}
#> $backend_fit
#> Linear mixed model fit by REML ['lmerMod']
#> Formula: score ~ wave + (1 | .aff_long_id)
#>    Data: d
#> REML criterion at convergence: 1034.244
#> Random effects:
#>  Groups       Name        Std.Dev.
#>  .aff_long_id (Intercept) 0.893   
#>  Residual                 1.013   
#> Number of obs: 320, groups:  .aff_long_id, 80
#> Fixed Effects:
#> (Intercept)         wave  
#>      9.8662       0.5242  
#> 
#> $coefficients
#>          term  estimate        se     lower      upper     role
#> 1 (Intercept) 9.8662218 0.1709482 9.5311695 10.2012741 location
#> 2        wave 0.5241577 0.0506689 0.4248484  0.6234669 location
#> 
#> $audit
#>   records_total records_used respondents_total respondents_used converged
#> 1           320          320                80               80      TRUE
#>   singular warning
#> 1    FALSE    <NA>
#> 
#> $metadata
#> $metadata$engine
#> [1] "mixed"
#> 
#> $metadata$family
#> [1] "gaussian"
#> 
#> $metadata$corstr
#> [1] NA
#> 
#> $metadata$estimand
#> [1] "subject-specific random intercept"
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> 
#> attr(,"class")
#> [1] "agri_long_fit"
```
