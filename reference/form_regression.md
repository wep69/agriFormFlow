# Fit categorical questionnaire regression models

Fit categorical questionnaire regression models.

## Usage

``` r
form_regression(data,formula,family=c("binary","multinomial","ordinal"),engine=c("ML",
  "bias_reduced","survey"),nominal=NULL,cluster=NULL,missing=c("error","complete"),
  separation_check=FALSE,conf_level=.95)
```

## Arguments

- data:

  Data frame, metadata-aware form, or materialized survey design.

- formula:

  Explicit two-sided formula with single response and named predictors.

- family:

  Binary, multinomial or ordinal; response must have explicit factor
  levels.

- engine:

  ML, bias_reduced (binary only), or survey (requires survey design).

- nominal:

  Optional one-sided nominal formula for partial proportional odds
  (ordinal ML only).

- cluster:

  Optional single random-intercept grouping column (binary or ordinal ML
  only).

- missing:

  Error or explicitly request complete cases (not for survey designs).

- separation_check:

  Explicitly request exact separation detection for independent binary
  ML.

- conf_level:

  Level for Wald coefficient intervals (non-survey and survey binary
  where residual degrees of freedom are available).

## Value

agri_form_regression with engine object, coefficient table, audit and
model metadata.

## Details

No automatic model changes. Factor order defines reference/event or
ordinal order. Survey designs must already have protected absences
masked, and use complete variables. Mixed models support one random
intercept. Wald intervals can be unreliable in sparse samples; review
engine warnings. No causal interpretation.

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

# Example 1: binary logistic regression
fit <- form_regression(d, adoption ~ extension + area, family = "binary")
fit
#> $backend_fit
#> 
#> Call:  stats::glm(formula = formula, family = stats::binomial(), data = z, 
#>     na.action = stats::na.fail)
#> 
#> Coefficients:
#>      (Intercept)  extensionprivate   extensionpublic              area  
#>         0.349670          1.464254          1.218751          0.004239  
#> 
#> Degrees of Freedom: 159 Total (i.e. Null);  156 Residual
#> Null Deviance:       177.7 
#> Residual Deviance: 165.7     AIC: 173.7
#> 
#> $coefficients
#>               term category    estimate        se     p_value     upper
#> 1      (Intercept)     <NA> 0.349669506 0.7118877 0.623294645 1.7449437
#> 2 extensionprivate     <NA> 1.464253989 0.5518039 0.007964371 2.5457698
#> 3  extensionpublic     <NA> 1.218751048 0.4266107 0.004279055 2.0548927
#> 4             area     <NA> 0.004239268 0.0678091 0.950150575 0.1371427
#>        lower  role
#> 1 -1.0456047 logit
#> 2  0.3827381 logit
#> 3  0.3826093 logit
#> 4 -0.1286641 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 173.6592 185.9599 -82.82961
#> 
#> $counts
#>   category   n
#> 1       no  39
#> 2      yes 121
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              4      TRUE       NA    FALSE
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     adoption extension      area
#> 1        yes      none  9.632949
#> 2        yes      none 10.564579
#> 3        yes      none 10.357483
#> 4        yes      none  9.924722
#> 5        yes    public 10.324218
#> 6        yes    public  8.543694
#> 7        yes    public  8.487349
#> 8         no      none  5.016703
#> 9        yes   private  8.852999
#> 10       yes   private  8.462049
#> 11       yes      none 18.105673
#> 12        no      none  5.913651
#> 13       yes    public 10.411769
#> 14       yes    public  5.519125
#> 15       yes    public  5.588693
#> 16       yes   private 10.374107
#> 17        no   private  7.010083
#> 18       yes      none  9.994532
#> 19        no      none  8.715223
#> 20       yes   private  8.158985
#> 21       yes      none  3.925966
#> 22       yes   private  6.325756
#> 23        no      none 10.538549
#> 24       yes      none 11.702862
#> 25        no    public  8.521368
#> 26       yes   private 10.000189
#> 27       yes    public 13.368669
#> 28       yes      none 14.319567
#> 29       yes    public  6.708659
#> 30       yes    public  9.648041
#> 31       yes   private 13.604495
#> 32       yes   private  8.590811
#> 33       yes    public  9.842592
#> 34       yes    public  9.741678
#> 35       yes    public  7.336963
#> 36        no    public  8.665948
#> 37        no      none  9.911665
#> 38       yes      none  8.758393
#> 39        no    public 13.340158
#> 40       yes    public  8.557021
#> 41       yes   private  8.700493
#> 42       yes   private 12.090588
#> 43       yes      none  6.830895
#> 44       yes      none  9.877905
#> 45       yes    public  5.345366
#> 46       yes    public 13.501509
#> 47       yes    public  9.179063
#> 48        no    public  8.596464
#> 49       yes    public  6.285243
#> 50       yes   private  9.976714
#> 51       yes    public  7.599153
#> 52       yes      none  8.399523
#> 53        no    public 13.863026
#> 54        no   private  9.473422
#> 55       yes    public  6.784653
#> 56       yes    public 10.489621
#> 57       yes    public  8.911785
#> 58        no      none 11.770041
#> 59       yes      none 14.297266
#> 60        no      none  7.021922
#> 61       yes   private 11.363951
#> 62       yes      none 10.254694
#> 63       yes    public 12.686697
#> 64       yes      none  9.310666
#> 65       yes      none 12.509857
#> 66       yes      none  4.764832
#> 67       yes   private 15.068377
#> 68       yes   private 12.594334
#> 69        no      none  9.547672
#> 70       yes      none  5.652979
#> 71       yes    public 11.929026
#> 72       yes      none 11.449582
#> 73        no    public  9.980933
#> 74       yes    public 10.454368
#> 75       yes    public  8.247673
#> 76       yes      none 11.106420
#> 77       yes    public 10.883963
#> 78       yes      none  9.162222
#> 79       yes    public  5.991290
#> 80       yes   private 12.102246
#> 81        no      none 11.662590
#> 82        no      none  7.491080
#> 83       yes   private  5.216236
#> 84       yes    public 10.614876
#> 85       yes    public  8.964736
#> 86       yes   private 10.757835
#> 87       yes      none  6.117993
#> 88        no      none  7.122489
#> 89       yes    public 13.257325
#> 90       yes   private 11.211325
#> 91       yes    public 11.759463
#> 92        no      none 15.445685
#> 93       yes      none 10.386464
#> 94       yes      none  3.997212
#> 95        no      none 11.001332
#> 96       yes      none 13.513975
#> 97       yes    public 16.178618
#> 98       yes   private  5.869415
#> 99       yes      none  6.547433
#> 100      yes    public  7.882536
#> 101       no      none  6.837833
#> 102      yes   private  8.062769
#> 103      yes    public  9.443866
#> 104       no      none  6.396334
#> 105       no      none 16.110917
#> 106      yes    public 10.323324
#> 107      yes      none  9.747676
#> 108      yes      none 11.486859
#> 109      yes   private 10.112246
#> 110       no    public  9.603736
#> 111      yes   private 14.430362
#> 112      yes    public  9.348909
#> 113      yes    public  6.149193
#> 114      yes      none 11.157004
#> 115       no   private  8.945461
#> 116       no      none  8.434612
#> 117      yes      none  6.795606
#> 118       no      none 11.285098
#> 119       no   private  9.477945
#> 120      yes   private 11.547003
#> 121      yes      none  9.296904
#> 122      yes    public  8.024490
#> 123      yes    public 13.750710
#> 124      yes   private  9.184709
#> 125      yes    public 12.843856
#> 126      yes   private  6.395253
#> 127      yes   private  8.601652
#> 128       no    public  9.191946
#> 129      yes      none  8.827104
#> 130       no      none 14.046121
#> 131      yes    public  9.931706
#> 132       no      none 10.732678
#> 133      yes    public  7.172885
#> 134      yes   private  7.812348
#> 135       no    public 12.994207
#> 136      yes    public 13.775445
#> 137      yes    public 13.746591
#> 138       no    public  5.858089
#> 139      yes    public 16.149882
#> 140      yes   private 13.050618
#> 141      yes    public  9.919848
#> 142      yes   private 12.110823
#> 143      yes    public  7.085844
#> 144      yes    public  6.711531
#> 145      yes   private 10.147151
#> 146      yes    public  6.404512
#> 147      yes    public 10.570057
#> 148       no      none 13.893118
#> 149       no      none  6.898379
#> 150       no    public  7.784678
#> 151      yes    public 10.139692
#> 152       no      none  6.947212
#> 153      yes   private  8.850148
#> 154      yes      none 12.618266
#> 155      yes    public 12.908635
#> 156      yes    public 11.151540
#> 157      yes    public  4.445333
#> 158      yes    public  9.838010
#> 159       no   private 13.194320
#> 160      yes   private 12.439585
#> 
#> $formula
#> adoption ~ extension + area
#> <environment: 0x5581c2813df0>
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
# Example 2: ordinal (proportional odds) regression
form_regression(d, practice ~ extension + area, family = "ordinal")
#> $backend_fit
#> formula: practice ~ extension + area
#> data:    z
#> 
#>  link  threshold nobs logLik  AIC    niter max.grad cond.H 
#>  logit flexible  160  -169.32 348.64 4(0)  1.18e-08 3.4e+03
#> 
#> Coefficients:
#> extensionprivate  extensionpublic             area 
#>         -0.05333          0.39499         -0.11120 
#> 
#> Threshold coefficients:
#>   low|mid  mid|high 
#> -1.910765 -0.006665 
#> 
#> $coefficients
#>               term category     estimate        se     p_value        upper
#> 1          low|mid     <NA> -1.910764687 0.6022681 0.001510729 -0.730340864
#> 2         mid|high     <NA> -0.006664854 0.5806724 0.990842225  1.131432110
#> 3 extensionprivate     <NA> -0.053332782 0.3947039 0.892516201  0.720272549
#> 4  extensionpublic     <NA>  0.394991162 0.3366166 0.240629227  1.054747622
#> 5             area     <NA> -0.111199874 0.0542100 0.040239706 -0.004950231
#>        lower                 role
#> 1 -3.0911885 threshold_or_nominal
#> 2 -1.1447618 threshold_or_nominal
#> 3 -0.8269381             location
#> 4 -0.2647653             location
#> 5 -0.2174495             location
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 348.6382 364.0141 -169.3191
#> 
#> $counts
#>   category  n
#> 1      low 45
#> 2      mid 69
#> 3     high 46
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              4      TRUE       NA       NA
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>     practice extension      area
#> 1        mid      none  9.632949
#> 2        low      none 10.564579
#> 3       high      none 10.357483
#> 4        low      none  9.924722
#> 5        low    public 10.324218
#> 6       high    public  8.543694
#> 7        low    public  8.487349
#> 8       high      none  5.016703
#> 9        mid   private  8.852999
#> 10       low   private  8.462049
#> 11       low      none 18.105673
#> 12       low      none  5.913651
#> 13       mid    public 10.411769
#> 14       mid    public  5.519125
#> 15       mid    public  5.588693
#> 16      high   private 10.374107
#> 17       low   private  7.010083
#> 18       low      none  9.994532
#> 19       mid      none  8.715223
#> 20       low   private  8.158985
#> 21       low      none  3.925966
#> 22       low   private  6.325756
#> 23       mid      none 10.538549
#> 24       mid      none 11.702862
#> 25       mid    public  8.521368
#> 26      high   private 10.000189
#> 27       mid    public 13.368669
#> 28      high      none 14.319567
#> 29       mid    public  6.708659
#> 30       mid    public  9.648041
#> 31       mid   private 13.604495
#> 32       low   private  8.590811
#> 33       mid    public  9.842592
#> 34      high    public  9.741678
#> 35      high    public  7.336963
#> 36      high    public  8.665948
#> 37      high      none  9.911665
#> 38       low      none  8.758393
#> 39       low    public 13.340158
#> 40       low    public  8.557021
#> 41       mid   private  8.700493
#> 42      high   private 12.090588
#> 43       mid      none  6.830895
#> 44      high      none  9.877905
#> 45      high    public  5.345366
#> 46       low    public 13.501509
#> 47       low    public  9.179063
#> 48      high    public  8.596464
#> 49      high    public  6.285243
#> 50       low   private  9.976714
#> 51       low    public  7.599153
#> 52      high      none  8.399523
#> 53       mid    public 13.863026
#> 54       low   private  9.473422
#> 55       low    public  6.784653
#> 56       mid    public 10.489621
#> 57       mid    public  8.911785
#> 58       mid      none 11.770041
#> 59       mid      none 14.297266
#> 60       mid      none  7.021922
#> 61       mid   private 11.363951
#> 62       mid      none 10.254694
#> 63      high    public 12.686697
#> 64       mid      none  9.310666
#> 65       low      none 12.509857
#> 66       low      none  4.764832
#> 67       low   private 15.068377
#> 68       low   private 12.594334
#> 69       mid      none  9.547672
#> 70       mid      none  5.652979
#> 71      high    public 11.929026
#> 72      high      none 11.449582
#> 73       low    public  9.980933
#> 74      high    public 10.454368
#> 75      high    public  8.247673
#> 76      high      none 11.106420
#> 77      high    public 10.883963
#> 78       mid      none  9.162222
#> 79       mid    public  5.991290
#> 80       mid   private 12.102246
#> 81       low      none 11.662590
#> 82       mid      none  7.491080
#> 83       low   private  5.216236
#> 84       low    public 10.614876
#> 85       low    public  8.964736
#> 86       low   private 10.757835
#> 87      high      none  6.117993
#> 88      high      none  7.122489
#> 89       mid    public 13.257325
#> 90       mid   private 11.211325
#> 91      high    public 11.759463
#> 92       mid      none 15.445685
#> 93       mid      none 10.386464
#> 94      high      none  3.997212
#> 95       mid      none 11.001332
#> 96       mid      none 13.513975
#> 97       low    public 16.178618
#> 98       mid   private  5.869415
#> 99      high      none  6.547433
#> 100      mid    public  7.882536
#> 101     high      none  6.837833
#> 102      mid   private  8.062769
#> 103      mid    public  9.443866
#> 104      mid      none  6.396334
#> 105      low      none 16.110917
#> 106      mid    public 10.323324
#> 107      low      none  9.747676
#> 108      low      none 11.486859
#> 109      mid   private 10.112246
#> 110     high    public  9.603736
#> 111     high   private 14.430362
#> 112      mid    public  9.348909
#> 113     high    public  6.149193
#> 114      mid      none 11.157004
#> 115      mid   private  8.945461
#> 116     high      none  8.434612
#> 117      mid      none  6.795606
#> 118      low      none 11.285098
#> 119     high   private  9.477945
#> 120     high   private 11.547003
#> 121      low      none  9.296904
#> 122     high    public  8.024490
#> 123      low    public 13.750710
#> 124      mid   private  9.184709
#> 125      mid    public 12.843856
#> 126     high   private  6.395253
#> 127      mid   private  8.601652
#> 128     high    public  9.191946
#> 129      mid      none  8.827104
#> 130      mid      none 14.046121
#> 131      mid    public  9.931706
#> 132      low      none 10.732678
#> 133      mid    public  7.172885
#> 134      mid   private  7.812348
#> 135      mid    public 12.994207
#> 136      mid    public 13.775445
#> 137      mid    public 13.746591
#> 138     high    public  5.858089
#> 139      mid    public 16.149882
#> 140      mid   private 13.050618
#> 141     high    public  9.919848
#> 142     high   private 12.110823
#> 143      mid    public  7.085844
#> 144     high    public  6.711531
#> 145      low   private 10.147151
#> 146      mid    public  6.404512
#> 147      low    public 10.570057
#> 148      low      none 13.893118
#> 149      mid      none  6.898379
#> 150     high    public  7.784678
#> 151     high    public 10.139692
#> 152      mid      none  6.947212
#> 153      mid   private  8.850148
#> 154      mid      none 12.618266
#> 155      low    public 12.908635
#> 156      mid    public 11.151540
#> 157     high    public  4.445333
#> 158      low    public  9.838010
#> 159      mid   private 13.194320
#> 160     high   private 12.439585
#> 
#> $formula
#> practice ~ extension + area
#> <environment: 0x5581c2813df0>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "clm"
#> 
#> $metadata$family
#> [1] "ordinal"
#> 
#> $metadata$response
#> [1] "practice"
#> 
#> $metadata$levels
#> [1] "low"  "mid"  "high"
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
# Example 3: multinomial regression
if (requireNamespace("nnet", quietly = TRUE)) {
  form_regression(d, plan ~ extension + area, family = "multinomial")
}
#> $backend_fit
#> Call:
#> nnet::multinom(formula = formula, data = z, Hess = TRUE, model = TRUE, 
#>     trace = FALSE, maxit = 1000)
#> 
#> Coefficients:
#>            (Intercept) extensionprivate extensionpublic        area
#> mixed       -0.1667857        0.3943303       0.3933416 -0.01435141
#> soil_based  -1.2182350        0.5280201       0.3578669  0.09227726
#> 
#> Residual Deviance: 347.2235 
#> AIC: 363.2235 
#> 
#> $coefficients
#>               term   category    estimate         se   p_value     upper
#> 1      (Intercept)      mixed -0.16678570 0.74798491 0.8235510 1.2992378
#> 2      (Intercept) soil_based -1.21823501 0.77467721 0.1158182 0.3001044
#> 3 extensionprivate      mixed  0.39433031 0.52656834 0.4539366 1.4263853
#> 4 extensionprivate soil_based  0.52802005 0.51716248 0.3072570 1.5416399
#> 5  extensionpublic      mixed  0.39334159 0.43983302 0.3711627 1.2553985
#> 6  extensionpublic soil_based  0.35786693 0.44481966 0.4210959 1.2296974
#> 7             area      mixed -0.01435141 0.07167443 0.8413003 0.1261279
#> 8             area soil_based  0.09227726 0.07069867 0.1918183 0.2308441
#>        lower  role
#> 1 -1.6328092 logit
#> 2 -2.7365744 logit
#> 3 -0.6377247 logit
#> 4 -0.4855998 logit
#> 5 -0.4687153 logit
#> 6 -0.5139636 logit
#> 7 -0.1548307 logit
#> 8 -0.0462896 logit
#> 
#> $fit_statistics
#>        AIC      BIC    logLik
#> 1 363.2235 387.8249 -173.6117
#> 
#> $counts
#>     category  n
#> 1      fixed 55
#> 2      mixed 52
#> 3 soil_based 53
#> 
#> $audit
#>   n_total n_complete design_columns converged singular boundary
#> 1     160        160              4      TRUE       NA       NA
#>   separation_detected warning
#> 1                  NA        
#> 
#> $data
#>           plan extension      area
#> 1   soil_based      none  9.632949
#> 2        mixed      none 10.564579
#> 3        fixed      none 10.357483
#> 4        fixed      none  9.924722
#> 5        mixed    public 10.324218
#> 6        fixed    public  8.543694
#> 7        fixed    public  8.487349
#> 8        fixed      none  5.016703
#> 9   soil_based   private  8.852999
#> 10       mixed   private  8.462049
#> 11       fixed      none 18.105673
#> 12  soil_based      none  5.913651
#> 13       fixed    public 10.411769
#> 14       fixed    public  5.519125
#> 15       mixed    public  5.588693
#> 16  soil_based   private 10.374107
#> 17       fixed   private  7.010083
#> 18  soil_based      none  9.994532
#> 19       mixed      none  8.715223
#> 20       fixed   private  8.158985
#> 21       mixed      none  3.925966
#> 22  soil_based   private  6.325756
#> 23  soil_based      none 10.538549
#> 24       mixed      none 11.702862
#> 25       fixed    public  8.521368
#> 26       fixed   private 10.000189
#> 27  soil_based    public 13.368669
#> 28       mixed      none 14.319567
#> 29  soil_based    public  6.708659
#> 30       fixed    public  9.648041
#> 31       mixed   private 13.604495
#> 32       mixed   private  8.590811
#> 33       fixed    public  9.842592
#> 34  soil_based    public  9.741678
#> 35       mixed    public  7.336963
#> 36       fixed    public  8.665948
#> 37       fixed      none  9.911665
#> 38  soil_based      none  8.758393
#> 39       fixed    public 13.340158
#> 40       mixed    public  8.557021
#> 41  soil_based   private  8.700493
#> 42       mixed   private 12.090588
#> 43       fixed      none  6.830895
#> 44  soil_based      none  9.877905
#> 45  soil_based    public  5.345366
#> 46  soil_based    public 13.501509
#> 47  soil_based    public  9.179063
#> 48       fixed    public  8.596464
#> 49       mixed    public  6.285243
#> 50  soil_based   private  9.976714
#> 51       mixed    public  7.599153
#> 52       mixed      none  8.399523
#> 53       fixed    public 13.863026
#> 54  soil_based   private  9.473422
#> 55  soil_based    public  6.784653
#> 56       mixed    public 10.489621
#> 57       fixed    public  8.911785
#> 58  soil_based      none 11.770041
#> 59       mixed      none 14.297266
#> 60       fixed      none  7.021922
#> 61       fixed   private 11.363951
#> 62       mixed      none 10.254694
#> 63  soil_based    public 12.686697
#> 64  soil_based      none  9.310666
#> 65       fixed      none 12.509857
#> 66       mixed      none  4.764832
#> 67  soil_based   private 15.068377
#> 68  soil_based   private 12.594334
#> 69       fixed      none  9.547672
#> 70       mixed      none  5.652979
#> 71       mixed    public 11.929026
#> 72       fixed      none 11.449582
#> 73  soil_based    public  9.980933
#> 74       mixed    public 10.454368
#> 75       mixed    public  8.247673
#> 76       fixed      none 11.106420
#> 77       mixed    public 10.883963
#> 78       fixed      none  9.162222
#> 79       fixed    public  5.991290
#> 80       mixed   private 12.102246
#> 81  soil_based      none 11.662590
#> 82       fixed      none  7.491080
#> 83       mixed   private  5.216236
#> 84  soil_based    public 10.614876
#> 85  soil_based    public  8.964736
#> 86  soil_based   private 10.757835
#> 87       fixed      none  6.117993
#> 88       fixed      none  7.122489
#> 89  soil_based    public 13.257325
#> 90       fixed   private 11.211325
#> 91       mixed    public 11.759463
#> 92  soil_based      none 15.445685
#> 93       mixed      none 10.386464
#> 94       mixed      none  3.997212
#> 95  soil_based      none 11.001332
#> 96  soil_based      none 13.513975
#> 97       mixed    public 16.178618
#> 98       mixed   private  5.869415
#> 99       fixed      none  6.547433
#> 100 soil_based    public  7.882536
#> 101      fixed      none  6.837833
#> 102      fixed   private  8.062769
#> 103      mixed    public  9.443866
#> 104 soil_based      none  6.396334
#> 105      fixed      none 16.110917
#> 106      mixed    public 10.323324
#> 107      mixed      none  9.747676
#> 108      fixed      none 11.486859
#> 109      mixed   private 10.112246
#> 110      fixed    public  9.603736
#> 111      mixed   private 14.430362
#> 112      fixed    public  9.348909
#> 113      mixed    public  6.149193
#> 114      mixed      none 11.157004
#> 115 soil_based   private  8.945461
#> 116      fixed      none  8.434612
#> 117 soil_based      none  6.795606
#> 118      fixed      none 11.285098
#> 119 soil_based   private  9.477945
#> 120 soil_based   private 11.547003
#> 121 soil_based      none  9.296904
#> 122 soil_based    public  8.024490
#> 123 soil_based    public 13.750710
#> 124      mixed   private  9.184709
#> 125 soil_based    public 12.843856
#> 126      fixed   private  6.395253
#> 127 soil_based   private  8.601652
#> 128      mixed    public  9.191946
#> 129      fixed      none  8.827104
#> 130      mixed      none 14.046121
#> 131 soil_based    public  9.931706
#> 132      mixed      none 10.732678
#> 133 soil_based    public  7.172885
#> 134      fixed   private  7.812348
#> 135 soil_based    public 12.994207
#> 136      fixed    public 13.775445
#> 137      fixed    public 13.746591
#> 138      fixed    public  5.858089
#> 139 soil_based    public 16.149882
#> 140      fixed   private 13.050618
#> 141 soil_based    public  9.919848
#> 142 soil_based   private 12.110823
#> 143      mixed    public  7.085844
#> 144 soil_based    public  6.711531
#> 145      fixed   private 10.147151
#> 146      mixed    public  6.404512
#> 147      fixed    public 10.570057
#> 148 soil_based      none 13.893118
#> 149      mixed      none  6.898379
#> 150      mixed    public  7.784678
#> 151      mixed    public 10.139692
#> 152      fixed      none  6.947212
#> 153      fixed   private  8.850148
#> 154 soil_based      none 12.618266
#> 155      fixed    public 12.908635
#> 156      mixed    public 11.151540
#> 157      mixed    public  4.445333
#> 158      fixed    public  9.838010
#> 159      mixed   private 13.194320
#> 160      mixed   private 12.439585
#> 
#> $formula
#> plan ~ extension + area
#> <environment: 0x5581c2813df0>
#> 
#> $nominal
#> NULL
#> 
#> $metadata
#> $metadata$engine
#> [1] "nnet"
#> 
#> $metadata$family
#> [1] "multinomial"
#> 
#> $metadata$response
#> [1] "plan"
#> 
#> $metadata$levels
#> [1] "fixed"      "mixed"      "soil_based"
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
```
