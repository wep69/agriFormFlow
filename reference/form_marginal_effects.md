# Average discrete probability contrasts between explicit paired scenarios

Average discrete probability contrasts between explicit paired
scenarios.

## Usage

``` r
form_marginal_effects(x,baseline,comparison,weights=NULL,mixed=c("error","conditional",
  "zero_random"))
```

## Arguments

- x:

  Regression fit.

- baseline:

  Same-sized scenario data frames; rows must correspond by position.

- comparison:

  Same-sized scenario data frames; rows must correspond by position.

- weights:

  Optional nonnegative target-population averaging weights. Not variance
  weights.

- mixed:

  Mixed prediction estimand.

## Value

agri_form_marginal with descriptive standardized probability
differences; no standard errors.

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
baseline <- d; baseline$extension <- factor("none", levels(d$extension))
comparison <- d
comparison$extension <- factor("public", levels(d$extension))
# Example 1: average discrete contrast, none vs public extension
form_marginal_effects(fit, baseline, comparison)
#> $summary
#>     category  baseline comparison difference
#> no        no 0.4034565  0.1666161 -0.2368404
#> yes      yes 0.5965435  0.8333839  0.2368404
#> 
#> $metadata
#> $metadata$n
#> [1] 160
#> 
#> $metadata$mixed
#> [1] "error"
#> 
#> $metadata$weighted_average
#> [1] FALSE
#> 
#> $metadata$estimand
#> [1] "paired scenario average probability difference; descriptive"
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_marginal"
# Example 2: identical scenarios give a zero contrast
form_marginal_effects(fit, d, d)
#> $summary
#>     category baseline comparison difference
#> no        no  0.24375    0.24375          0
#> yes      yes  0.75625    0.75625          0
#> 
#> $metadata
#> $metadata$n
#> [1] 160
#> 
#> $metadata$mixed
#> [1] "error"
#> 
#> $metadata$weighted_average
#> [1] FALSE
#> 
#> $metadata$estimand
#> [1] "paired scenario average probability difference; descriptive"
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_marginal"
# Example 3: weighted target population
form_marginal_effects(fit, baseline, comparison,
                      weights = rep(1, nrow(d)))
#> $summary
#>     category  baseline comparison difference
#> no        no 0.4034565  0.1666161 -0.2368404
#> yes      yes 0.5965435  0.8333839  0.2368404
#> 
#> $metadata
#> $metadata$n
#> [1] 160
#> 
#> $metadata$mixed
#> [1] "error"
#> 
#> $metadata$weighted_average
#> [1] TRUE
#> 
#> $metadata$estimand
#> [1] "paired scenario average probability difference; descriptive"
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_marginal"
```
