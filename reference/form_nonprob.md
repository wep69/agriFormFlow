# Integrate a voluntary sample with a probability reference survey

Integrate a voluntary sample with a probability reference survey.

## Usage

``` r
form_nonprob(data,reference,outcome,covariates,method=c("dr","ipw","mi"),
  family=c("gaussian","binomial"),conf_level=.95,caps=NULL,seed=123L)
```

## Arguments

- data:

  Voluntary form or data frame; independent respondents.

- reference:

  Genuine survey.design2 or agri_form_design containing it.

- outcome:

  Numeric outcome in voluntary data only (0/1 for binomial).

- covariates:

  Shared auxiliary columns with harmonized definitions and coding.

- method:

  IPW, mass imputation or doubly robust estimation.

- family:

  Outcome regression family, gaussian or binomial.

- conf_level:

  Confidence level for engine intervals.

- caps:

  Optional weight quantile caps; descriptive weighted means only, not DR
  sensitivity intervals.

- seed:

  Nonnegative seed.

## Value

agri_nonprob with population estimate and engine uncertainty,
overlap/balance diagnostics and original fit.

## Details

Requires a real probability reference covering the same target
population, ignorable participation given shared covariates, positivity
and compatible measurement. Doubly robust refers to one of the two
nuisance models being correctly specified under identification
assumptions, not immunity to unmeasured selection. Uses nonprobsvy \>=
0.3.0 with default analytical variance; no manual pseudo-design standard
errors or fallback. Marginal overlap is necessary but insufficient. No
missingness deletion or automatic trimming.

## See also

Worked usage in
[`vignette("v05-complex-surveys")`](https://wep69.github.io/agriFormFlow/articles/v05-complex-surveys.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
if (requireNamespace("nonprobsvy", quietly = TRUE) &&
    requireNamespace("survey", quietly = TRUE)) {
  set.seed(42)
  # Population with known truth; voluntary sample selected on x
  pop <- data.frame(x = rnorm(3000))
  pop$yield <- 2 + pop$x + rnorm(3000)
  vol <- pop[runif(3000) < plogis(-1.8 + 0.3 * pop$x), ]
  ref_data <- pop[sample.int(3000, 500), ]
  ref_data$weight <- 3000 / 500
  ref <- survey::svydesign(ids = ~1, weights = ~weight, data = ref_data)
  # Example 1: doubly robust integration
  form_nonprob(vol, ref, "yield", "x", method = "dr",
               family = "gaussian", seed = 42)
  # Example 2: inverse-probability weighting
  form_nonprob(vol, ref, "yield", "x", method = "ipw",
               family = "gaussian", seed = 42)
  # Example 3: mass imputation
  form_nonprob(vol, ref, "yield", "x", method = "mi",
               family = "gaussian", seed = 42)
}
#> Warning: Reference values outside voluntary marginal ranges; inspect overlap before interpretation.
#> Warning: Reference values outside voluntary marginal ranges; inspect overlap before interpretation.
#> Warning: Reference values outside voluntary marginal ranges; inspect overlap before interpretation.
#> $estimates
#>       method estimate        se    lower    upper
#> 1 unweighted 2.330274        NA       NA       NA
#> 2         mi 2.043831 0.0663977 1.913694 2.173968
#> 
#> $balance
#>   variable category    kind      target       raw adjusted   raw_smd
#> 1        x     <NA> numeric -0.01091157 0.2826426       NA 0.2953468
#>   adjusted_smd target_outside_range
#> 1           NA                0.008
#> 
#> $weight_summary
#> NULL
#> 
#> $propensity_summary
#> NULL
#> 
#> $sensitivity
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $fit
#> A nonprob object
#>  - estimator type: mass imputation
#>  - method: glm (gaussian)
#>  - auxiliary variables source: survey
#>  - vars selection: false
#>  - variance estimator: analytic
#>  - population size fixed: false
#>  - naive (uncorrected) estimator: 2.3303
#>  - selected estimator: 2.0438 (se=0.0664, ci=(1.9137, 2.1740))
#> 
#> $metadata
#> $metadata$method
#> [1] "mi"
#> 
#> $metadata$outcome
#> [1] "yield"
#> 
#> $metadata$covariates
#> [1] "x"
#> 
#> $metadata$n_voluntary
#> [1] 439
#> 
#> $metadata$n_reference
#> [1] 500
#> 
#> $metadata$family
#> [1] "gaussian"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$engine
#> [1] "0.3.0"
#> 
#> $metadata$scope
#> [1] "engine analytical inference conditional on identification assumptions"
#> 
#> 
#> attr(,"class")
#> [1] "agri_nonprob"
```
