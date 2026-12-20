# Evaluate matched continuous delta sensitivity scenarios

Evaluate matched continuous delta sensitivity scenarios.

## Usage

``` r
form_missing_sensitivity(data,variables,formula,deltas,family=c("binary","multinomial",
  "ordinal"),m=20L,maxit=20L,seed=123L,accept_events=FALSE)
```

## Arguments

- data:

  Data frame or metadata-aware form.

- variables:

  Imputation block.

- formula:

  Regression formula.

- deltas:

  Named list of named numeric vectors, with identical target variables;
  include a zero scenario.

- family:

  Regression family.

- m,maxit,seed:

  Imputation controls.

- accept_events:

  Explicit acknowledgement of engine events.

## Value

Scenario estimates and failure log; no automatic preferred scenario.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 160
d <- data.frame(area = rnorm(n, 10, 3),
                advice = factor(sample(c("no", "yes"), n, TRUE),
                                levels = c("no", "yes")))
d$adoption <- factor(ifelse(runif(n) < plogis(-1 + 0.1 * d$area +
                                0.8 * (d$advice == "yes")),
                            "yes", "no"), levels = c("no", "yes"))
d$area[sample(n, 16)] <- NA
d$advice[sample(n, 12)] <- NA

if (requireNamespace("mice", quietly = TRUE)) {
  # Example 1: delta sensitivity around the MAR scenario (small m
  # here; use m >= 20 for reporting)
  form_missing_sensitivity(
    d, c("area", "advice", "adoption"), adoption ~ area + advice,
    deltas = list(zero = c(area = 0), high = c(area = 1)),
    family = "binary", m = 3, maxit = 3, seed = 42,
    accept_events = TRUE)
}
#> $summary
#>        scenario        term category  role    estimate         se      lower
#> zero.1     zero (Intercept)     <NA> logit -0.30452678 0.67857641 -1.6721269
#> zero.2     zero        area     <NA> logit  0.01466998 0.06638619 -0.1203842
#> zero.3     zero   adviceyes     <NA> logit  1.39886665 0.35818299  0.6906094
#> high.1     high (Intercept)     <NA> logit -0.29771894 0.67864807 -1.6646770
#> high.2     high        area     <NA> logit  0.01385113 0.06580007 -0.1198854
#> high.3     high   adviceyes     <NA> logit  1.39861908 0.35819277  0.6903564
#>            upper        df      p_value      within      between total_variance
#> zero.1 1.0630733  43.97817 0.6557990011 0.380869179 0.0596975776    0.460465949
#> zero.2 0.1497241  33.06176 0.8264675621 0.003480994 0.0006945993    0.004407126
#> zero.3 2.1071239 137.54506 0.0001468176 0.123885350 0.0033072772    0.128295053
#> high.1 1.0692391  44.89212 0.6629872893 0.382127697 0.0588266283    0.460563201
#> high.2 0.1475876  33.89886 0.8345351735 0.003434582 0.0006712998    0.004329649
#> high.3 2.1068818 137.84906 0.0001471190 0.123942176 0.0032699105    0.128302057
#>               fmi
#> zero.1 0.20807511
#> zero.2 0.25395002
#> zero.3 0.04811277
#> high.1 0.20495202
#> high.2 0.24972657
#> high.3 0.04769845
#> 
#> $log
#>      scenario success error warning
#> zero     zero    TRUE  <NA>    <NA>
#> high     high    TRUE  <NA>    <NA>
#> 
#> $metadata
#> $metadata$deltas
#> $metadata$deltas$zero
#> area 
#>    0 
#> 
#> $metadata$deltas$high
#> area 
#>    1 
#> 
#> 
#> $metadata$m
#> [1] 3
#> 
#> $metadata$maxit
#> [1] 3
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> 
#> $results
#> $results$zero
#> $pooled
#>          term category  role    estimate         se      lower     upper
#> 1 (Intercept)     <NA> logit -0.30452678 0.67857641 -1.6721269 1.0630733
#> 2        area     <NA> logit  0.01466998 0.06638619 -0.1203842 0.1497241
#> 3   adviceyes     <NA> logit  1.39886665 0.35818299  0.6906094 2.1071239
#>          df      p_value      within      between total_variance        fmi
#> 1  43.97817 0.6557990011 0.380869179 0.0596975776    0.460465949 0.20807511
#> 2  33.06176 0.8264675621 0.003480994 0.0006945993    0.004407126 0.25395002
#> 3 137.54506 0.0001468176 0.123885350 0.0033072772    0.128295053 0.04811277
#> 
#> $complete_case
#>          term category    estimate         se     p_value     upper      lower
#> 1 (Intercept)     <NA> -0.26775953 0.66300478 0.686317428 1.0317060 -1.5672250
#> 2        area     <NA>  0.01848493 0.06314132 0.769709462 0.1422396 -0.1052698
#> 3   adviceyes     <NA>  1.26333096 0.38174406 0.000935074 2.0115356  0.5151263
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $complete_case_warning
#> [1] NA
#> 
#> $complete_case_error
#> [1] NA
#> 
#> $fits
#> $fits[[1]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.07887     -0.01230      1.43803  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 195.4     AIC: 201.4
#> 
#> $coefficients
#>          term category    estimate         se      p_value     upper      lower
#> 1 (Intercept)     <NA> -0.07886768 0.62449630 8.995023e-01 1.1451226 -1.3028579
#> 2        area     <NA> -0.01230059 0.05886655 8.344817e-01 0.1030757 -0.1276769
#> 3   adviceyes     <NA>  1.43803118 0.34964067 3.907483e-05 2.1233143  0.7527481
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 201.3648 210.5903 -97.68238
#> 
#> $counts
#>   category  n
#> 1       no 62
#> 2      yes 98
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption      area advice
#> 1        yes 14.112875     no
#> 2         no  8.305905     no
#> 3         no 11.089385     no
#> 4        yes 11.898588    yes
#> 5         no 11.212805     no
#> 6        yes  9.681626    yes
#> 7         no 14.534566     no
#> 8        yes  9.716023    yes
#> 9        yes 16.055271    yes
#> 10       yes  9.811858    yes
#> 11        no 13.914609     no
#> 12       yes 16.859936    yes
#> 13        no  5.833418    yes
#> 14       yes  9.163634     no
#> 15       yes  9.600036    yes
#> 16       yes 11.907851    yes
#> 17        no  9.147241    yes
#> 18       yes  2.030634    yes
#> 19       yes  2.678599    yes
#> 20       yes 13.960340     no
#> 21       yes  9.080084     no
#> 22       yes  4.656075     no
#> 23        no 15.998588     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no 13.063109     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes  9.818361    yes
#> 34       yes  8.173221    yes
#> 35       yes 11.514865    yes
#> 36       yes  4.848974     no
#> 37       yes  7.646623     no
#> 38       yes  7.447277     no
#> 39       yes  2.757377    yes
#> 40        no 10.108368     no
#> 41        no 10.617996     no
#> 42        no  8.916828     no
#> 43        no 12.274490     no
#> 44       yes  7.819886    yes
#> 45        no 12.172978     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes  6.395666     no
#> 53        no  7.797475    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes 10.033653    yes
#> 59        no  1.020730     no
#> 60       yes 10.854649     no
#> 61        no  8.898296    yes
#> 62        no 10.555692    yes
#> 63       yes 11.745471    yes
#> 64       yes 14.199210     no
#> 65        no  7.818124     no
#> 66       yes 13.907628    yes
#> 67       yes 11.007544    yes
#> 68       yes 13.115518     no
#> 69       yes 12.762186     no
#> 70       yes 12.162634    yes
#> 71        no  6.870643     no
#> 72       yes  9.729441     no
#> 73        no 11.870554     no
#> 74       yes  7.139430    yes
#> 75       yes  8.371514     no
#> 76       yes 11.742989    yes
#> 77        no 12.304536     no
#> 78       yes 11.391303    yes
#> 79        no  7.342671     no
#> 80        no  6.700657     no
#> 81        no 14.538121    yes
#> 82       yes 10.773764    yes
#> 83       yes 10.265321    yes
#> 84       yes  9.637310     no
#> 85       yes  6.488798    yes
#> 86       yes 11.835991    yes
#> 87        no  9.348580    yes
#> 88       yes  9.451730     no
#> 89       yes 12.800039    yes
#> 90        no 12.465319     no
#> 91       yes 14.176349    yes
#> 92       yes  8.571478     no
#> 93        no 11.951046     no
#> 94       yes 14.173331    yes
#> 95       yes  6.667633    yes
#> 96        no  7.417622     no
#> 97       yes  9.695752     no
#> 98       yes 13.581659    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253     no
#> 103       no  6.990374    yes
#> 104      yes  6.956565    yes
#> 105      yes  7.999680     no
#> 106      yes 10.316541     no
#> 107       no  8.733232    yes
#> 108       no  9.632949     no
#> 109      yes 10.564579     no
#> 110       no 10.357483    yes
#> 111      yes  9.924722    yes
#> 112       no 10.324218     no
#> 113      yes  8.543694     no
#> 114       no  8.487349    yes
#> 115       no  5.016703    yes
#> 116      yes  8.852999    yes
#> 117      yes  7.796027    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693     no
#> 123       no 10.374107     no
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223    yes
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes 10.026587    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  7.002817    yes
#> 135       no 14.319567     no
#> 136       no  6.708659    yes
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no  9.084617     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 12.653605     no
#> 143      yes  8.665948    yes
#> 144       no  9.911665     no
#> 145      yes  8.758393    yes
#> 146       no 13.340158     no
#> 147      yes  8.557021     no
#> 148      yes  8.700493    yes
#> 149       no 12.090588     no
#> 150      yes  6.830895    yes
#> 151      yes  9.877905     no
#> 152      yes  5.345366    yes
#> 153      yes 13.501509    yes
#> 154      yes  9.179063    yes
#> 155       no  8.596464     no
#> 156       no  6.285243    yes
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x564efc37d280>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[2]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.27071      0.01595      1.33284  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 197.7     AIC: 203.7
#> 
#> $coefficients
#>          term category    estimate         se    p_value     upper       lower
#> 1 (Intercept)     <NA> -0.27070689 0.59392320 0.64853780 0.8933612 -1.43477497
#> 2        area     <NA>  0.01594703 0.05761515 0.78194488 0.1288707 -0.09697659
#> 3   adviceyes     <NA>  1.33284215 0.35359810 0.00016366 2.0258817  0.63980261
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 203.7467 212.9722 -98.87335
#> 
#> $counts
#>   category  n
#> 1       no 62
#> 2      yes 98
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption      area advice
#> 1        yes 14.112875     no
#> 2         no  8.305905     no
#> 3         no 11.089385     no
#> 4        yes 11.898588    yes
#> 5         no 11.212805     no
#> 6        yes  9.681626    yes
#> 7         no 14.534566     no
#> 8        yes  9.716023    yes
#> 9        yes 16.055271    yes
#> 10       yes  9.811858     no
#> 11        no 13.914609     no
#> 12       yes 16.859936    yes
#> 13        no  5.833418    yes
#> 14       yes  9.163634     no
#> 15       yes  9.600036    yes
#> 16       yes 11.907851    yes
#> 17        no  9.147241    yes
#> 18       yes  2.030634    yes
#> 19       yes  2.678599    yes
#> 20       yes 13.960340     no
#> 21       yes  9.080084     no
#> 22       yes  4.656075     no
#> 23        no  8.543870     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no 13.514351     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 11.664349    yes
#> 34       yes  8.173221    yes
#> 35       yes 11.514865     no
#> 36       yes  4.848974     no
#> 37       yes  7.646623     no
#> 38       yes  7.447277     no
#> 39       yes  2.757377    yes
#> 40        no 10.108368     no
#> 41        no 10.617996     no
#> 42        no  8.916828     no
#> 43        no 12.274490     no
#> 44       yes  7.819886    yes
#> 45        no  6.466357     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 13.931362     no
#> 53        no 13.593935    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes 12.694489    yes
#> 59        no  1.020730     no
#> 60       yes 10.854649     no
#> 61        no  8.898296    yes
#> 62        no 10.555692    yes
#> 63       yes 11.745471    yes
#> 64       yes 14.199210     no
#> 65        no  7.818124     no
#> 66       yes 13.907628    yes
#> 67       yes 11.007544    yes
#> 68       yes 13.115518     no
#> 69       yes 12.762186     no
#> 70       yes 12.162634    yes
#> 71        no  6.870643     no
#> 72       yes  9.729441     no
#> 73        no 11.870554     no
#> 74       yes  7.139430    yes
#> 75       yes  8.371514     no
#> 76       yes 11.742989    yes
#> 77        no 12.304536     no
#> 78       yes 11.391303    yes
#> 79        no  7.342671     no
#> 80        no  6.700657     no
#> 81        no 14.538121    yes
#> 82       yes 10.773764    yes
#> 83       yes 10.265321    yes
#> 84       yes  9.637310     no
#> 85       yes  5.451646    yes
#> 86       yes 11.835991    yes
#> 87        no  9.348580    yes
#> 88       yes  9.451730     no
#> 89       yes 12.800039    yes
#> 90        no 12.465319     no
#> 91       yes 14.176349    yes
#> 92       yes  8.571478     no
#> 93        no 11.951046     no
#> 94       yes 14.173331    yes
#> 95       yes  6.667633     no
#> 96        no  7.417622     no
#> 97       yes  8.249168     no
#> 98       yes 12.145283    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253    yes
#> 103       no  6.990374    yes
#> 104      yes 10.421614    yes
#> 105      yes  7.999680     no
#> 106      yes 10.316541     no
#> 107       no  8.733232    yes
#> 108       no  9.632949     no
#> 109      yes 10.564579     no
#> 110       no 10.357483    yes
#> 111      yes  9.924722    yes
#> 112       no 10.324218     no
#> 113      yes  8.543694     no
#> 114       no  8.487349    yes
#> 115       no  5.016703    yes
#> 116      yes  8.852999    yes
#> 117      yes 11.307898    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693     no
#> 123       no 10.374107     no
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223     no
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes 17.458150    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  7.910630    yes
#> 135       no 14.319567     no
#> 136       no  6.708659     no
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no  3.543905     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 10.496044     no
#> 143      yes  8.665948    yes
#> 144       no  9.911665     no
#> 145      yes  8.758393    yes
#> 146       no 13.340158     no
#> 147      yes  8.557021     no
#> 148      yes  8.700493    yes
#> 149       no 12.090588     no
#> 150      yes  6.830895    yes
#> 151      yes  9.877905     no
#> 152      yes  5.345366    yes
#> 153      yes 13.501509    yes
#> 154      yes  9.179063    yes
#> 155       no  8.596464     no
#> 156       no  6.285243     no
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x564efc37d280>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[3]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.56401      0.04036      1.42573  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 195.3     AIC: 201.3
#> 
#> $coefficients
#>          term category    estimate        se      p_value     upper      lower
#> 1 (Intercept)     <NA> -0.56400576 0.6323505 3.724361e-01 0.6753784 -1.8033900
#> 2        area     <NA>  0.04036349 0.0604831 5.045476e-01 0.1589082 -0.0781812
#> 3   adviceyes     <NA>  1.42572663 0.3526696 5.284606e-05 2.1169463  0.7345069
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $fit_statistics
#>        AIC     BIC    logLik
#> 1 201.3195 210.545 -97.65975
#> 
#> $counts
#>   category  n
#> 1       no 62
#> 2      yes 98
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption      area advice
#> 1        yes 14.112875     no
#> 2         no  8.305905     no
#> 3         no 11.089385     no
#> 4        yes 11.898588    yes
#> 5         no 11.212805     no
#> 6        yes  9.681626    yes
#> 7         no 14.534566     no
#> 8        yes  9.716023    yes
#> 9        yes 16.055271    yes
#> 10       yes  9.811858     no
#> 11        no 13.914609     no
#> 12       yes 16.859936    yes
#> 13        no  5.833418    yes
#> 14       yes  9.163634     no
#> 15       yes  9.600036    yes
#> 16       yes 11.907851    yes
#> 17        no  9.147241    yes
#> 18       yes  2.030634    yes
#> 19       yes  2.678599    yes
#> 20       yes 13.960340     no
#> 21       yes  9.080084     no
#> 22       yes  4.656075     no
#> 23        no  6.133919     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no  9.593665     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 10.262625    yes
#> 34       yes  8.173221    yes
#> 35       yes 11.514865    yes
#> 36       yes  4.848974     no
#> 37       yes  7.646623     no
#> 38       yes  7.447277     no
#> 39       yes  2.757377    yes
#> 40        no 10.108368     no
#> 41        no 10.617996     no
#> 42        no  8.916828     no
#> 43        no 12.274490     no
#> 44       yes  7.819886    yes
#> 45        no  8.128584     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 14.600512     no
#> 53        no  6.853705    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes  8.531834    yes
#> 59        no  1.020730     no
#> 60       yes 10.854649     no
#> 61        no  8.898296    yes
#> 62        no 10.555692    yes
#> 63       yes 11.745471    yes
#> 64       yes 14.199210     no
#> 65        no  7.818124     no
#> 66       yes 13.907628    yes
#> 67       yes 11.007544    yes
#> 68       yes 13.115518     no
#> 69       yes 12.762186     no
#> 70       yes 12.162634    yes
#> 71        no  6.870643     no
#> 72       yes  9.729441     no
#> 73        no 11.870554     no
#> 74       yes  7.139430    yes
#> 75       yes  8.371514     no
#> 76       yes 11.742989    yes
#> 77        no 12.304536     no
#> 78       yes 11.391303    yes
#> 79        no  7.342671     no
#> 80        no  6.700657     no
#> 81        no 14.538121    yes
#> 82       yes 10.773764    yes
#> 83       yes 10.265321    yes
#> 84       yes  9.637310     no
#> 85       yes 10.781960    yes
#> 86       yes 11.835991    yes
#> 87        no  9.348580    yes
#> 88       yes  9.451730     no
#> 89       yes 12.800039    yes
#> 90        no 12.465319     no
#> 91       yes 14.176349    yes
#> 92       yes  8.571478     no
#> 93        no 11.951046     no
#> 94       yes 14.173331    yes
#> 95       yes  6.667633     no
#> 96        no  7.417622     no
#> 97       yes 11.955145     no
#> 98       yes 11.782316    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253     no
#> 103       no  6.990374    yes
#> 104      yes  9.438033    yes
#> 105      yes  7.999680     no
#> 106      yes 10.316541     no
#> 107       no  8.733232    yes
#> 108       no  9.632949     no
#> 109      yes 10.564579     no
#> 110       no 10.357483    yes
#> 111      yes  9.924722    yes
#> 112       no 10.324218     no
#> 113      yes  8.543694     no
#> 114       no  8.487349    yes
#> 115       no  5.016703    yes
#> 116      yes  8.852999    yes
#> 117      yes  9.842829    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693    yes
#> 123       no 10.374107     no
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223     no
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes  7.706677    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  7.722361    yes
#> 135       no 14.319567     no
#> 136       no  6.708659     no
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no 11.268902     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no  9.557392     no
#> 143      yes  8.665948    yes
#> 144       no  9.911665     no
#> 145      yes  8.758393    yes
#> 146       no 13.340158     no
#> 147      yes  8.557021     no
#> 148      yes  8.700493    yes
#> 149       no 12.090588     no
#> 150      yes  6.830895    yes
#> 151      yes  9.877905     no
#> 152      yes  5.345366    yes
#> 153      yes 13.501509    yes
#> 154      yes  9.179063    yes
#> 155       no  8.596464     no
#> 156       no  6.285243    yes
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x564efc37d280>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> 
#> $metadata
#> $metadata$m
#> [1] 3
#> 
#> $metadata$n
#> [1] 160
#> 
#> $metadata$k
#> [1] 3
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$assumption
#> [1] "MNAR NARFCS sensitivity scenario"
#> 
#> $metadata$delta
#> area 
#>    0 
#> 
#> 
#> attr(,"class")
#> [1] "agri_mi_regression"
#> 
#> $results$high
#> $pooled
#>          term category  role    estimate         se      lower     upper
#> 1 (Intercept)     <NA> logit -0.29771894 0.67864807 -1.6646770 1.0692391
#> 2        area     <NA> logit  0.01385113 0.06580007 -0.1198854 0.1475876
#> 3   adviceyes     <NA> logit  1.39861908 0.35819277  0.6903564 2.1068818
#>          df     p_value      within      between total_variance        fmi
#> 1  44.89212 0.662987289 0.382127697 0.0588266283    0.460563201 0.20495202
#> 2  33.89886 0.834535174 0.003434582 0.0006712998    0.004329649 0.24972657
#> 3 137.84906 0.000147119 0.123942176 0.0032699105    0.128302057 0.04769845
#> 
#> $complete_case
#>          term category    estimate         se     p_value     upper      lower
#> 1 (Intercept)     <NA> -0.26775953 0.66300478 0.686317428 1.0317060 -1.5672250
#> 2        area     <NA>  0.01848493 0.06314132 0.769709462 0.1422396 -0.1052698
#> 3   adviceyes     <NA>  1.26333096 0.38174406 0.000935074 2.0115356  0.5151263
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $complete_case_warning
#> [1] NA
#> 
#> $complete_case_error
#> [1] NA
#> 
#> $fits
#> $fits[[1]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.07533     -0.01255      1.43836  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 195.4     AIC: 201.4
#> 
#> $coefficients
#>          term category    estimate         se      p_value    upper      lower
#> 1 (Intercept)     <NA> -0.07532976 0.62533838 9.041169e-01 1.150311 -1.3009705
#> 2        area     <NA> -0.01254738 0.05844462 8.300102e-01 0.102002 -0.1270967
#> 3   adviceyes     <NA>  1.43836291 0.34966777 3.896831e-05 2.123699  0.7530267
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 201.3623 210.5878 -97.68116
#> 
#> $counts
#>   category  n
#> 1       no 62
#> 2      yes 98
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption      area advice
#> 1        yes 14.112875     no
#> 2         no  8.305905     no
#> 3         no 11.089385     no
#> 4        yes 11.898588    yes
#> 5         no 11.212805     no
#> 6        yes  9.681626    yes
#> 7         no 14.534566     no
#> 8        yes  9.716023    yes
#> 9        yes 16.055271    yes
#> 10       yes  9.811858    yes
#> 11        no 13.914609     no
#> 12       yes 16.859936    yes
#> 13        no  5.833418    yes
#> 14       yes  9.163634     no
#> 15       yes  9.600036    yes
#> 16       yes 11.907851    yes
#> 17        no  9.147241    yes
#> 18       yes  2.030634    yes
#> 19       yes  2.678599    yes
#> 20       yes 13.960340     no
#> 21       yes  9.080084     no
#> 22       yes  4.656075     no
#> 23        no 16.998588     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no 14.063109     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 10.818361    yes
#> 34       yes  8.173221    yes
#> 35       yes 11.514865    yes
#> 36       yes  4.848974     no
#> 37       yes  7.646623     no
#> 38       yes  7.447277     no
#> 39       yes  2.757377    yes
#> 40        no 10.108368     no
#> 41        no 10.617996     no
#> 42        no  8.916828     no
#> 43        no 12.274490     no
#> 44       yes  7.819886    yes
#> 45        no 13.172978     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes  7.395666     no
#> 53        no  8.797475    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes 11.033653    yes
#> 59        no  1.020730     no
#> 60       yes 10.854649     no
#> 61        no  8.898296    yes
#> 62        no 10.555692    yes
#> 63       yes 11.745471    yes
#> 64       yes 14.199210     no
#> 65        no  7.818124     no
#> 66       yes 13.907628    yes
#> 67       yes 11.007544    yes
#> 68       yes 13.115518     no
#> 69       yes 12.762186     no
#> 70       yes 12.162634    yes
#> 71        no  6.870643     no
#> 72       yes  9.729441     no
#> 73        no 11.870554     no
#> 74       yes  7.139430    yes
#> 75       yes  8.371514     no
#> 76       yes 11.742989    yes
#> 77        no 12.304536     no
#> 78       yes 11.391303    yes
#> 79        no  7.342671     no
#> 80        no  6.700657     no
#> 81        no 14.538121    yes
#> 82       yes 10.773764    yes
#> 83       yes 10.265321    yes
#> 84       yes  9.637310     no
#> 85       yes  7.488798    yes
#> 86       yes 11.835991    yes
#> 87        no  9.348580    yes
#> 88       yes  9.451730     no
#> 89       yes 12.800039    yes
#> 90        no 12.465319     no
#> 91       yes 14.176349    yes
#> 92       yes  8.571478     no
#> 93        no 11.951046     no
#> 94       yes 14.173331    yes
#> 95       yes  6.667633    yes
#> 96        no  7.417622     no
#> 97       yes 10.695752     no
#> 98       yes 14.581659    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253     no
#> 103       no  6.990374    yes
#> 104      yes  7.956565    yes
#> 105      yes  7.999680     no
#> 106      yes 10.316541     no
#> 107       no  8.733232    yes
#> 108       no  9.632949     no
#> 109      yes 10.564579     no
#> 110       no 10.357483    yes
#> 111      yes  9.924722    yes
#> 112       no 10.324218     no
#> 113      yes  8.543694     no
#> 114       no  8.487349    yes
#> 115       no  5.016703    yes
#> 116      yes  8.852999    yes
#> 117      yes  8.796027    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693     no
#> 123       no 10.374107     no
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223    yes
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes 11.026587    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  8.002817    yes
#> 135       no 14.319567     no
#> 136       no  6.708659    yes
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no 10.084617     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 13.653605     no
#> 143      yes  8.665948    yes
#> 144       no  9.911665     no
#> 145      yes  8.758393    yes
#> 146       no 13.340158     no
#> 147      yes  8.557021     no
#> 148      yes  8.700493    yes
#> 149       no 12.090588     no
#> 150      yes  6.830895    yes
#> 151      yes  9.877905     no
#> 152      yes  5.345366    yes
#> 153      yes 13.501509    yes
#> 154      yes  9.179063    yes
#> 155       no  8.596464     no
#> 156       no  6.285243    yes
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x564efc37d280>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[2]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.26149      0.01486      1.33308  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 197.8     AIC: 203.8
#> 
#> $coefficients
#>          term category    estimate         se     p_value     upper       lower
#> 1 (Intercept)     <NA> -0.26148925 0.59409181 0.659828788 0.9029093 -1.42588779
#> 2        area     <NA>  0.01485863 0.05714722 0.794859022 0.1268651 -0.09714786
#> 3   adviceyes     <NA>  1.33308283 0.35383303 0.000164859 2.0265828  0.63958284
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 203.7557 212.9812 -98.87785
#> 
#> $counts
#>   category  n
#> 1       no 62
#> 2      yes 98
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption      area advice
#> 1        yes 14.112875     no
#> 2         no  8.305905     no
#> 3         no 11.089385     no
#> 4        yes 11.898588    yes
#> 5         no 11.212805     no
#> 6        yes  9.681626    yes
#> 7         no 14.534566     no
#> 8        yes  9.716023    yes
#> 9        yes 16.055271    yes
#> 10       yes  9.811858     no
#> 11        no 13.914609     no
#> 12       yes 16.859936    yes
#> 13        no  5.833418    yes
#> 14       yes  9.163634     no
#> 15       yes  9.600036    yes
#> 16       yes 11.907851    yes
#> 17        no  9.147241    yes
#> 18       yes  2.030634    yes
#> 19       yes  2.678599    yes
#> 20       yes 13.960340     no
#> 21       yes  9.080084     no
#> 22       yes  4.656075     no
#> 23        no  9.543870     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no 14.514351     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 12.664349    yes
#> 34       yes  8.173221    yes
#> 35       yes 11.514865     no
#> 36       yes  4.848974     no
#> 37       yes  7.646623     no
#> 38       yes  7.447277     no
#> 39       yes  2.757377    yes
#> 40        no 10.108368     no
#> 41        no 10.617996     no
#> 42        no  8.916828     no
#> 43        no 12.274490     no
#> 44       yes  7.819886    yes
#> 45        no  7.466357     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 14.931362     no
#> 53        no 14.593935    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes 13.694489    yes
#> 59        no  1.020730     no
#> 60       yes 10.854649     no
#> 61        no  8.898296    yes
#> 62        no 10.555692    yes
#> 63       yes 11.745471    yes
#> 64       yes 14.199210     no
#> 65        no  7.818124     no
#> 66       yes 13.907628    yes
#> 67       yes 11.007544    yes
#> 68       yes 13.115518     no
#> 69       yes 12.762186     no
#> 70       yes 12.162634    yes
#> 71        no  6.870643     no
#> 72       yes  9.729441     no
#> 73        no 11.870554     no
#> 74       yes  7.139430    yes
#> 75       yes  8.371514     no
#> 76       yes 11.742989    yes
#> 77        no 12.304536     no
#> 78       yes 11.391303    yes
#> 79        no  7.342671     no
#> 80        no  6.700657     no
#> 81        no 14.538121    yes
#> 82       yes 10.773764    yes
#> 83       yes 10.265321    yes
#> 84       yes  9.637310     no
#> 85       yes  6.451646    yes
#> 86       yes 11.835991    yes
#> 87        no  9.348580    yes
#> 88       yes  9.451730     no
#> 89       yes 12.800039    yes
#> 90        no 12.465319     no
#> 91       yes 14.176349    yes
#> 92       yes  8.571478     no
#> 93        no 11.951046     no
#> 94       yes 14.173331    yes
#> 95       yes  6.667633     no
#> 96        no  7.417622     no
#> 97       yes  9.249168     no
#> 98       yes 13.145283    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253    yes
#> 103       no  6.990374    yes
#> 104      yes 11.421614    yes
#> 105      yes  7.999680     no
#> 106      yes 10.316541     no
#> 107       no  8.733232    yes
#> 108       no  9.632949     no
#> 109      yes 10.564579     no
#> 110       no 10.357483    yes
#> 111      yes  9.924722    yes
#> 112       no 10.324218     no
#> 113      yes  8.543694     no
#> 114       no  8.487349    yes
#> 115       no  5.016703    yes
#> 116      yes  8.852999    yes
#> 117      yes 12.307898    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693     no
#> 123       no 10.374107     no
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223     no
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes 18.458150    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  8.910630    yes
#> 135       no 14.319567     no
#> 136       no  6.708659     no
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no  4.543905     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 11.496044     no
#> 143      yes  8.665948    yes
#> 144       no  9.911665     no
#> 145      yes  8.758393    yes
#> 146       no 13.340158     no
#> 147      yes  8.557021     no
#> 148      yes  8.700493    yes
#> 149       no 12.090588     no
#> 150      yes  6.830895    yes
#> 151      yes  9.877905     no
#> 152      yes  5.345366    yes
#> 153      yes 13.501509    yes
#> 154      yes  9.179063    yes
#> 155       no  8.596464     no
#> 156       no  6.285243     no
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x564efc37d280>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> $fits[[3]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.55634      0.03924      1.42441  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 195.3     AIC: 201.3
#> 
#> $coefficients
#>          term category    estimate         se      p_value     upper
#> 1 (Intercept)     <NA> -0.55633781 0.63434212 3.804697e-01 0.6869499
#> 2        area     <NA>  0.03924213 0.06018446 5.143812e-01 0.1572015
#> 3   adviceyes     <NA>  1.42441151 0.35264879 5.363866e-05 2.1155904
#>         lower  role
#> 1 -1.79962552 logit
#> 2 -0.07871724 logit
#> 3  0.73323259 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 201.3402 210.5658 -97.67012
#> 
#> $counts
#>   category  n
#> 1       no 62
#> 2      yes 98
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              3      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption      area advice
#> 1        yes 14.112875     no
#> 2         no  8.305905     no
#> 3         no 11.089385     no
#> 4        yes 11.898588    yes
#> 5         no 11.212805     no
#> 6        yes  9.681626    yes
#> 7         no 14.534566     no
#> 8        yes  9.716023    yes
#> 9        yes 16.055271    yes
#> 10       yes  9.811858     no
#> 11        no 13.914609     no
#> 12       yes 16.859936    yes
#> 13        no  5.833418    yes
#> 14       yes  9.163634     no
#> 15       yes  9.600036    yes
#> 16       yes 11.907851    yes
#> 17        no  9.147241    yes
#> 18       yes  2.030634    yes
#> 19       yes  2.678599    yes
#> 20       yes 13.960340     no
#> 21       yes  9.080084     no
#> 22       yes  4.656075     no
#> 23        no  7.133919     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no 10.593665     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 11.262625    yes
#> 34       yes  8.173221    yes
#> 35       yes 11.514865    yes
#> 36       yes  4.848974     no
#> 37       yes  7.646623     no
#> 38       yes  7.447277     no
#> 39       yes  2.757377    yes
#> 40        no 10.108368     no
#> 41        no 10.617996     no
#> 42        no  8.916828     no
#> 43        no 12.274490     no
#> 44       yes  7.819886    yes
#> 45        no  9.128584     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 15.600512     no
#> 53        no  7.853705    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes  9.531834    yes
#> 59        no  1.020730     no
#> 60       yes 10.854649     no
#> 61        no  8.898296    yes
#> 62        no 10.555692    yes
#> 63       yes 11.745471    yes
#> 64       yes 14.199210     no
#> 65        no  7.818124     no
#> 66       yes 13.907628    yes
#> 67       yes 11.007544    yes
#> 68       yes 13.115518     no
#> 69       yes 12.762186     no
#> 70       yes 12.162634    yes
#> 71        no  6.870643     no
#> 72       yes  9.729441     no
#> 73        no 11.870554     no
#> 74       yes  7.139430    yes
#> 75       yes  8.371514     no
#> 76       yes 11.742989    yes
#> 77        no 12.304536     no
#> 78       yes 11.391303    yes
#> 79        no  7.342671     no
#> 80        no  6.700657     no
#> 81        no 14.538121    yes
#> 82       yes 10.773764    yes
#> 83       yes 10.265321    yes
#> 84       yes  9.637310     no
#> 85       yes 11.781960    yes
#> 86       yes 11.835991    yes
#> 87        no  9.348580    yes
#> 88       yes  9.451730     no
#> 89       yes 12.800039    yes
#> 90        no 12.465319     no
#> 91       yes 14.176349    yes
#> 92       yes  8.571478     no
#> 93        no 11.951046     no
#> 94       yes 14.173331    yes
#> 95       yes  6.667633     no
#> 96        no  7.417622     no
#> 97       yes 12.955145     no
#> 98       yes 12.782316    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253     no
#> 103       no  6.990374    yes
#> 104      yes 10.438033    yes
#> 105      yes  7.999680     no
#> 106      yes 10.316541     no
#> 107       no  8.733232    yes
#> 108       no  9.632949     no
#> 109      yes 10.564579     no
#> 110       no 10.357483    yes
#> 111      yes  9.924722    yes
#> 112       no 10.324218     no
#> 113      yes  8.543694     no
#> 114       no  8.487349    yes
#> 115       no  5.016703    yes
#> 116      yes  8.852999    yes
#> 117      yes 10.842829    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693    yes
#> 123       no 10.374107     no
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223     no
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes  8.706677    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  8.722361    yes
#> 135       no 14.319567     no
#> 136       no  6.708659     no
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no 12.268902     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 10.557392     no
#> 143      yes  8.665948    yes
#> 144       no  9.911665     no
#> 145      yes  8.758393    yes
#> 146       no 13.340158     no
#> 147      yes  8.557021     no
#> 148      yes  8.700493    yes
#> 149       no 12.090588     no
#> 150      yes  6.830895    yes
#> 151      yes  9.877905     no
#> 152      yes  5.345366    yes
#> 153      yes 13.501509    yes
#> 154      yes  9.179063    yes
#> 155       no  8.596464     no
#> 156       no  6.285243    yes
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x564efc37d280>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "glm"
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$response
#> [1] "adoption"
#> 
#> $metadata$levels
#> [1] "no"  "yes"
#> 
#> $metadata$cluster
#> NULL
#> 
#> $metadata$missing
#> [1] "error"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$weighted
#> [1] FALSE
#> 
#> $metadata$partial_odds
#> [1] FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_regression"
#> 
#> 
#> $metadata
#> $metadata$m
#> [1] 3
#> 
#> $metadata$n
#> [1] 160
#> 
#> $metadata$k
#> [1] 3
#> 
#> $metadata$family
#> [1] "binary"
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$assumption
#> [1] "MNAR NARFCS sensitivity scenario"
#> 
#> $metadata$delta
#> area 
#>    1 
#> 
#> 
#> attr(,"class")
#> [1] "agri_mi_regression"
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_sensitivity"
```
