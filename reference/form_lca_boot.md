# Bootstrap a fixed latent class solution

Bootstrap a fixed latent class solution.

## Usage

``` r
form_lca_boot(x,B=199L,nrep=10L,conf_level=0.95,min_success=0.80,seed=123L)
```

## Arguments

- x:

  An intercept-only agri_form_lca fit with 2 to 7 classes.

- B:

  Number of respondent bootstrap replicates, at least two.

- nrep:

  Starts per replicate.

- conf_level:

  Percentile interval level.

- min_success:

  Minimum successful fraction for intervals.

- seed:

  Local seed.

## Value

An agri_form_lca_boot object with aligned profile and share intervals,
reference-sample ARI, and replicate log.

## Details

Nonparametric independent respondent resampling. Categories disappearing
in a draw trigger failure. Exact minimum-distance class assignment
aligns profiles; ambiguous matches are reported. ARI is evaluated on
original respondents, not independent validation. Intervals condition on
successful refits and fixed k; no calibrated coverage claim.

## See also

Worked usage in
[`vignette("v10-farmer-typologies")`](https://wep69.github.io/agriFormFlow/articles/v10-farmer-typologies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
n <- 240
class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
d <- as.data.frame(lapply(1:5, function(j) {
  factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
                  probs[[2]][j] * (class == 2), "yes", "no"),
         levels = c("no", "yes"))
}))
names(d) <- paste0("q", 1:5)
d$area <- rnorm(n, 10, 3)

if (requireNamespace("poLCA", quietly = TRUE)) {
  fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
  # Example 1: bootstrap the fixed two-class solution (small B here;
  # use B >= 199 for reporting)
  form_lca_boot(fit, B = 10, nrep = 3, seed = 42)
}
#> $profiles
#>    item category class  estimate      lower     upper successful
#> 1    q1       no     1 0.7754708 0.73599831 0.8299481         10
#> 2    q1       no     2 0.1649241 0.09837473 0.2205902         10
#> 3    q1      yes     1 0.2245292 0.17005193 0.2640017         10
#> 4    q1      yes     2 0.8350759 0.77940980 0.9016253         10
#> 5    q2       no     1 0.7219712 0.64102869 0.7879718         10
#> 6    q2       no     2 0.2411975 0.14609020 0.2871149         10
#> 7    q2      yes     1 0.2780288 0.21202824 0.3589713         10
#> 8    q2      yes     2 0.7588025 0.71288508 0.8539098         10
#> 9    q3       no     1 0.7161110 0.66191541 0.8105613         10
#> 10   q3       no     2 0.2391484 0.15103879 0.3488576         10
#> 11   q3      yes     1 0.2838890 0.18943875 0.3380846         10
#> 12   q3      yes     2 0.7608516 0.65114235 0.8489612         10
#> 13   q4       no     1 0.6932103 0.62728082 0.7598649         10
#> 14   q4       no     2 0.3052907 0.22136007 0.4409954         10
#> 15   q4      yes     1 0.3067897 0.24013506 0.3727192         10
#> 16   q4      yes     2 0.6947093 0.55900461 0.7786399         10
#> 17   q5       no     1 0.6916388 0.63134493 0.7412007         10
#> 18   q5       no     2 0.3166325 0.26909372 0.3695880         10
#> 19   q5      yes     1 0.3083612 0.25879931 0.3686551         10
#> 20   q5      yes     2 0.6833675 0.63041197 0.7309063         10
#> 
#> $shares
#>        class  estimate     lower     upper successful
#> class1     1 0.5556374 0.4979556 0.6004272         10
#> class2     2 0.4443626 0.3995728 0.5020444         10
#> 
#> $replicate_log
#>    replicate success error warning       ari  match_cost match_gap
#> 1          1    TRUE  <NA>    <NA> 0.7646416 0.009359399 0.9195958
#> 2          2    TRUE  <NA>    <NA> 1.0000000 0.008364456 0.9593815
#> 3          3    TRUE  <NA>    <NA> 0.9341684 0.006607971 0.9168334
#> 4          4    TRUE  <NA>    <NA> 0.8243319 0.006592326 0.8545713
#> 5          5    TRUE  <NA>    <NA> 0.8705652 0.005536538 0.8988362
#> 6          6    TRUE  <NA>    <NA> 0.8550203 0.017346250 0.8944688
#> 7          7    TRUE  <NA>    <NA> 0.8705652 0.008207638 0.9737281
#> 8          8    TRUE  <NA>    <NA> 0.9341684 0.003203507 0.8959882
#> 9          9    TRUE  <NA>    <NA> 0.6792894 0.022941527 0.8330981
#> 10        10    TRUE  <NA>    <NA> 0.9020929 0.006456884 0.8882585
#>    best_repeated failed_starts start_warnings
#> 1              3             0               
#> 2              3             0               
#> 3              3             0               
#> 4              3             0               
#> 5              3             0               
#> 6              3             0               
#> 7              3             0               
#> 8              3             0               
#> 9              3             0               
#> 10             3             0               
#> 
#> $metadata
#> $metadata$k
#> [1] 2
#> 
#> $metadata$B
#> [1] 10
#> 
#> $metadata$successful
#> [1] 10
#> 
#> $metadata$conf_level
#> [1] 0.95
#> 
#> $metadata$min_success
#> [1] 0.8
#> 
#> $metadata$nrep
#> [1] 3
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$ambiguous_matches
#> [1] 0
#> 
#> 
#> attr(,"class")
#> [1] "agri_form_lca_boot"
```
