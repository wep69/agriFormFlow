# Fit binary prediction models

Fit with a training-only encoding. Missing predictors and unseen
categories are rejected. Balancing can distort probability calibration.

## Usage

``` r
form_ml_fit(data, outcome, predictors, event,
  engine = c("glm", "bias_reduced", "glmnet", "ctree", "ranger", "xgboost"),
  params = list(), balance = c("none", "inverse"), seed = 123L)
```

## Arguments

- data:

  Data frame or form without survey design.

- outcome:

  Binary factor column.

- predictors:

  Explicit numeric or factor predictor columns.

- event:

  Explicit event category.

- engine:

  Prediction engine.

- params:

  Named tuning parameters. glmnet: alpha and lambda; ctree: mincriterion
  and minsplit; ranger: num.trees, mtry and min.node.size; xgboost:
  nrounds, max_depth and eta.

- balance:

  None or inverse training class frequency (glmnet, ranger, xgboost).

- seed:

  Random seed.

## Value

An agri_ml_fit with engine, audit and feature mapping.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 160
d <- data.frame(x = rnorm(n), z = rnorm(n),
                f = factor(sample(c("a", "b"), n, TRUE)))
d$y <- factor(ifelse(runif(n) < plogis(0.9 * d$x - 0.6 * d$z),
                     "yes", "no"), levels = c("no", "yes"))
train <- d[1:120, ]; test <- d[121:160, ]

# Example 1: logistic regression engine (no optional package needed)
fit <- form_ml_fit(train, "y", c("x", "z"), "yes", engine = "glm")
fit
#> $fit
#> 
#> Call:  stats::glm(formula = .y ~ ., family = stats::binomial(), data = z)
#> 
#> Coefficients:
#> (Intercept)           x1           x2  
#>      0.1739       1.1337      -0.3175  
#> 
#> Degrees of Freedom: 119 Total (i.e. Null);  117 Residual
#> Null Deviance:       165.5 
#> Residual Deviance: 135.3     AIC: 141.3
#> 
#> $schema
#> $schema[[1]]
#> $schema[[1]]$kind
#> [1] "numeric"
#> 
#> 
#> $schema[[2]]
#> $schema[[2]]$kind
#> [1] "numeric"
#> 
#> 
#> 
#> $keep
#>   x1   x2 
#> TRUE TRUE 
#> 
#> $features
#>   feature variable
#> 1      x1        x
#> 2      x2        z
#> 
#> $audit
#>     n events features warning
#> 1 120     65        2    <NA>
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$params
#> list()
#> 
#> $metadata$balance
#> [1] "none"
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$outcome
#> [1] "y"
#> 
#> $metadata$event
#> [1] "yes"
#> 
#> $metadata$predictors
#> [1] "x" "z"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ml_fit"
# Example 2: categorical predictor
form_ml_fit(train, "y", c("x", "f"), "yes", engine = "glm")
#> $fit
#> 
#> Call:  stats::glm(formula = .y ~ ., family = stats::binomial(), data = z)
#> 
#> Coefficients:
#> (Intercept)           x1           x2  
#>      0.3202       1.1414      -0.3098  
#> 
#> Degrees of Freedom: 119 Total (i.e. Null);  117 Residual
#> Null Deviance:       165.5 
#> Residual Deviance: 136.8     AIC: 142.8
#> 
#> $schema
#> $schema[[1]]
#> $schema[[1]]$kind
#> [1] "numeric"
#> 
#> 
#> $schema[[2]]
#> $schema[[2]]$kind
#> [1] "factor"
#> 
#> $schema[[2]]$levels
#> [1] "a" "b"
#> 
#> 
#> 
#> $keep
#>   x1   x2 
#> TRUE TRUE 
#> 
#> $features
#>   feature variable
#> 1      x1        x
#> 2      x2        f
#> 
#> $audit
#>     n events features warning
#> 1 120     65        2    <NA>
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$params
#> list()
#> 
#> $metadata$balance
#> [1] "none"
#> 
#> $metadata$seed
#> [1] 123
#> 
#> $metadata$outcome
#> [1] "y"
#> 
#> $metadata$event
#> [1] "yes"
#> 
#> $metadata$predictors
#> [1] "x" "f"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ml_fit"
# Example 3: random forest engine when ranger is available
if (requireNamespace("ranger", quietly = TRUE)) {
  form_ml_fit(train, "y", c("x", "z"), "yes", engine = "ranger",
              seed = 42)
}
#> $fit
#> Ranger result
#> 
#> Call:
#>  ranger::ranger(x = as.data.frame(X), y = factor(y, levels = 0:1),      probability = TRUE, num.trees = p$num.trees, mtry = p$mtry,      min.node.size = p$min.node.size, case.weights = w, num.threads = 1L,      seed = if (is.null(seed)) NULL else if (seed == 0L) 1L else seed) 
#> 
#> Type:                             Probability estimation 
#> Number of trees:                  500 
#> Sample size:                      120 
#> Number of independent variables:  2 
#> Mtry:                             1 
#> Target node size:                 5 
#> Variable importance mode:         none 
#> Splitrule:                        gini 
#> OOB prediction error (Brier s.):  0.2010237 
#> 
#> $schema
#> $schema[[1]]
#> $schema[[1]]$kind
#> [1] "numeric"
#> 
#> 
#> $schema[[2]]
#> $schema[[2]]$kind
#> [1] "numeric"
#> 
#> 
#> 
#> $keep
#>   x1   x2 
#> TRUE TRUE 
#> 
#> $features
#>   feature variable
#> 1      x1        x
#> 2      x2        z
#> 
#> $audit
#>     n events features warning
#> 1 120     65        2    <NA>
#> 
#> $metadata
#> $metadata$engine
#> [1] "ranger"
#> 
#> $metadata$params
#> $metadata$params$num.trees
#> [1] 500
#> 
#> $metadata$params$mtry
#> NULL
#> 
#> $metadata$params$min.node.size
#> [1] 5
#> 
#> 
#> $metadata$balance
#> [1] "none"
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$outcome
#> [1] "y"
#> 
#> $metadata$event
#> [1] "yes"
#> 
#> $metadata$predictors
#> [1] "x" "z"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ml_fit"
```
