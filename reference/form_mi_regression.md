# Pool independent categorical ML regression estimates across imputations

Pool independent categorical ML regression estimates across imputations.

## Usage

``` r
form_mi_regression(x,formula,family=c("binary","multinomial","ordinal"),conf_level=.95,
  accept_events=FALSE)
```

## Arguments

- x:

  Multiple imputation result.

- formula:

  Explicit two-sided formula using selected imputation columns.

- family:

  Binary, multinomial or ordinal.

- conf_level:

  Confidence level.

- accept_events:

  Explicit acknowledgement of engine imputation events or warnings.

## Value

Pooled coefficient table and optional complete-case comparator, with
fits retained.

## Details

Uses Rubin pooling and Barnard-Rubin degrees of freedom via
mice::pool.scalar. No pooling of predictions, likelihood criteria or
p-values. All fits must converge, have identical coefficient identities
and finite positive variances. No mixed or survey inference.
Complete-case comparison is descriptive.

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
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 5, maxit = 3, seed = 42)
  # Example 1: pooled binary regression across imputations
  form_mi_regression(mi, adoption ~ area + advice, family = "binary",
                     accept_events = TRUE)
}
#> $pooled
#>          term category  role    estimate         se      lower     upper
#> 1 (Intercept)     <NA> logit -0.35760096 0.63309767 -1.6123367 0.8971348
#> 2        area     <NA> logit  0.02371712 0.06128157 -0.0978237 0.1452579
#> 3   adviceyes     <NA> logit  1.28785141 0.34999808  0.5963227 1.9793801
#>         df      p_value      within      between total_variance        fmi
#> 1 109.3358 0.5733374568 0.364488449 0.0302701718    0.400812655 0.10681667
#> 2 102.7676 0.6995426189 0.003375764 0.0003163897    0.003755431 0.11809595
#> 3 150.9221 0.0003244707 0.120480648 0.0016816733    0.122498656 0.02925325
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
#>    -0.44343      0.03587      1.29157  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 198.4     AIC: 204.4
#> 
#> $coefficients
#>          term category    estimate         se      p_value     upper      lower
#> 1 (Intercept)     <NA> -0.44343148 0.61353544 0.4698347495 0.7590759 -1.6459389
#> 2        area     <NA>  0.03587356 0.05875228 0.5414710389 0.1510259 -0.0792788
#> 3   adviceyes     <NA>  1.29156828 0.35131137 0.0002365296 1.9801259  0.6030107
#>    role
#> 1 logit
#> 2 logit
#> 3 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 204.4262 213.6517 -99.21311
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
#> 23        no  8.705661     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no  8.916828     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 11.898588    yes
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
#> 45        no 14.534566     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 11.212805     no
#> 53        no  3.925966    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes  8.700493    yes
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
#> 85       yes 14.176349    yes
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
#> 97       yes 11.212805     no
#> 98       yes 10.265321    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253     no
#> 103       no  6.990374    yes
#> 104      yes 10.265321    yes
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
#> 117      yes 11.835991    yes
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
#> 130      yes 13.863026    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  7.565820    yes
#> 135       no 14.319567     no
#> 136       no  6.708659     no
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no 11.951046     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no  6.700657     no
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
#> 154      yes  9.179063     no
#> 155       no  8.596464     no
#> 156       no  6.285243    yes
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x55a2613d91c8>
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
#>    -0.38659      0.02725      1.23035  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 199.5     AIC: 205.5
#> 
#> $coefficients
#>          term category    estimate         se      p_value     upper
#> 1 (Intercept)     <NA> -0.38659060 0.60119450 0.5201997805 0.7917290
#> 2        area     <NA>  0.02725256 0.05840021 0.6407490273 0.1417149
#> 3   adviceyes     <NA>  1.23034600 0.34322776 0.0003375509 1.9030600
#>         lower  role
#> 1 -1.56491017 logit
#> 2 -0.08720975 logit
#> 3  0.55763195 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 205.5273 214.7528 -99.76364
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
#> 23        no  8.665948     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no  8.715223     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes  8.557021    yes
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
#> 45        no 11.391303    yes
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 10.108368     no
#> 53        no  4.710511    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes  7.447277    yes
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
#> 85       yes  9.163634    yes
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
#> 97       yes  6.708659     no
#> 98       yes  9.976714    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253    yes
#> 103       no  6.990374    yes
#> 104      yes  7.447277    yes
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
#> 117      yes 10.316541    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693     no
#> 123       no 10.374107    yes
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223    yes
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes 13.115518    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  9.080084    yes
#> 135       no 14.319567     no
#> 136       no  6.708659     no
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no  2.757377     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no  9.228192     no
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
#> <environment: 0x55a2613d91c8>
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
#>  -0.1177423   -0.0006036    1.2736209  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 199.1     AIC: 205.1
#> 
#> $coefficients
#>          term category      estimate         se      p_value     upper
#> 1 (Intercept)     <NA> -0.1177422583 0.61308514 0.8477039895 1.0838825
#> 2        area     <NA> -0.0006036141 0.05872342 0.9917987429 0.1144922
#> 3   adviceyes     <NA>  1.2736208689 0.34491880 0.0002220396 1.9496493
#>        lower  role
#> 1 -1.3193671 logit
#> 2 -0.1156994 logit
#> 3  0.5975924 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 205.1436 214.3692 -99.57182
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
#> 23        no  6.870643     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no 13.340158     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes  7.417622    yes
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
#> 45        no  7.342671    yes
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 10.265321     no
#> 53        no 11.870554    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes  6.285243    yes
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
#> 85       yes  9.994532    yes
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
#> 97       yes  8.173221     no
#> 98       yes  8.916828    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253     no
#> 103       no  6.990374    yes
#> 104      yes 10.239948    yes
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
#> 117      yes  8.705661    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693    yes
#> 123       no 10.374107    yes
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223    yes
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes  7.417622    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  5.519125    yes
#> 135       no 14.319567     no
#> 136       no  6.708659    yes
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no  6.700657     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 13.134253     no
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
#> 154      yes  9.179063     no
#> 155       no  8.596464     no
#> 156       no  6.285243     no
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x55a2613d91c8>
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
#> $fits[[4]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>    -0.57427      0.04347      1.30076  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 197.6     AIC: 203.6
#> 
#> $coefficients
#>          term category    estimate         se      p_value     upper
#> 1 (Intercept)     <NA> -0.57426934 0.61329267 0.3490823161 0.6277622
#> 2        area     <NA>  0.04346776 0.05842773 0.4569020158 0.1579840
#> 3   adviceyes     <NA>  1.30076357 0.34628190 0.0001723945 1.9794636
#>         lower  role
#> 1 -1.77630089 logit
#> 2 -0.07104848 logit
#> 3  0.62206351 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 203.6059 212.8314 -98.80294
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
#> 23        no  7.417622     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no  8.305905     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 11.391303    yes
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
#> 45        no  9.348580     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes 13.340158     no
#> 53        no  5.016703    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes 13.501509    yes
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
#> 85       yes  7.819886    yes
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
#> 97       yes  7.818124     no
#> 98       yes 11.966944    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253    yes
#> 103       no  6.990374    yes
#> 104      yes 11.007544    yes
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
#> 117      yes 18.105673    yes
#> 118      yes 18.105673    yes
#> 119      yes  5.913651     no
#> 120      yes 10.411769     no
#> 121       no  5.519125     no
#> 122      yes  5.588693    yes
#> 123       no 10.374107    yes
#> 124      yes  7.010083     no
#> 125       no  9.994532     no
#> 126      yes  8.715223    yes
#> 127       no  8.158985    yes
#> 128      yes  3.925966     no
#> 129       no  6.325756     no
#> 130      yes 10.265321    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes 12.800039    yes
#> 135       no 14.319567     no
#> 136       no  6.708659    yes
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no 13.340158     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no 10.108368     no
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
#> 154      yes  9.179063     no
#> 155       no  8.596464     no
#> 156       no  6.285243     no
#> 157      yes  9.976714     no
#> 158       no  7.599153     no
#> 159       no  8.399523    yes
#> 160      yes 13.863026    yes
#> 
#> $formula
#> adoption ~ area + advice
#> <environment: 0x55a2613d91c8>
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
#> $fits[[5]]
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#> (Intercept)         area    adviceyes  
#>     -0.2660       0.0126       1.3430  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  157 Residual
#> Null Deviance:       213.6 
#> Residual Deviance: 197.5     AIC: 203.5
#> 
#> $coefficients
#>          term category    estimate         se      p_value     upper
#> 1 (Intercept)     <NA> -0.26597113 0.57669783 0.6446574918 0.8643358
#> 2        area     <NA>  0.01259532 0.05616195 0.8225488677 0.1226707
#> 3   adviceyes     <NA>  1.34295834 0.34971150 0.0001229395 2.0283803
#>         lower  role
#> 1 -1.39627810 logit
#> 2 -0.09748008 logit
#> 3  0.65753640 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 203.4582 212.6838 -98.72912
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
#> 23        no  7.417622     no
#> 24        no 13.644024     no
#> 25       yes 15.685580    yes
#> 26        no  7.342671     no
#> 27       yes  9.228192    yes
#> 28       yes  4.710511    yes
#> 29        no 11.380292    yes
#> 30       yes  8.080015    yes
#> 31       yes 11.366350     no
#> 32        no 12.114512     no
#> 33       yes 11.514865    yes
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
#> 45        no  8.665948     no
#> 46       yes 11.298454    yes
#> 47       yes  7.565820    yes
#> 48        no 14.332304    yes
#> 49        no  8.705661     no
#> 50       yes 11.966944    yes
#> 51        no 10.965776     no
#> 52       yes  9.632949     no
#> 53        no  9.600036    yes
#> 54        no 11.928698     no
#> 55       yes 10.269282     no
#> 56       yes 10.829652    yes
#> 57       yes 12.037866     no
#> 58       yes 18.105673    yes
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
#> 85       yes  7.139430    yes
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
#> 97       yes  1.020730     no
#> 98       yes  8.080015    yes
#> 99        no 10.239948     no
#> 100      yes 11.959613    yes
#> 101      yes 13.602896    yes
#> 102       no 13.134253    yes
#> 103       no  6.990374    yes
#> 104      yes 15.685580    yes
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
#> 117      yes  2.678599    yes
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
#> 130      yes  9.681626    yes
#> 131      yes 11.702862    yes
#> 132       no  8.521368     no
#> 133      yes 10.000189    yes
#> 134      yes  7.565820    yes
#> 135       no 14.319567     no
#> 136       no  6.708659    yes
#> 137      yes  9.648041     no
#> 138      yes 13.604495    yes
#> 139       no  8.521368     no
#> 140      yes  9.842592     no
#> 141      yes  9.741678    yes
#> 142       no  6.285243     no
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
#> <environment: 0x55a2613d91c8>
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
#> [1] 5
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
#> [1] "MAR working model"
#> 
#> $metadata$delta
#> NULL
#> 
#> 
#> attr(,"class")
#> [1] "agri_mi_regression"
```
