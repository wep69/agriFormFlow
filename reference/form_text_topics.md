# Fit exploratory latent topics with LDA or STM

Fit exploratory latent topics with LDA or STM.

## Usage

``` r
form_text_topics(x,k=2L,engine=c("lda","stm"),group=NULL,min_group=5L,top_n=10L,seed=123L)
```

## Arguments

- x:

  A form_text result with unweighted counts.

- k:

  Number of topics (chosen explicitly).

- engine:

  LDA (topicmodels VEM) or STM.

- group:

  Optional categorical covariate aligned to original rows, with
  protected values masked; STM uses it in prevalence, LDA only for
  descriptive summaries.

- min_group:

  Minimum retained documents per group.

- top_n:

  Number of terms per topic.

- seed:

  Nonnegative integer random seed.

## Value

An agri_text_topics result with top terms, topic prevalence, optional
group summaries and private engine fit.

## Details

No automatic topic selection, causal claim or inferential group
comparison. Inspect engine convergence and sensitivity to initialization
and vocabulary. Group means are descriptive, not estimateEffect
inference. Topic labels are not generated automatically.

## See also

Worked usage in
[`vignette("v11-missing-multiselect-likert")`](https://wep69.github.io/agriFormFlow/articles/v11-missing-multiselect-likert.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
set.seed(42)
topics <- list(
  c("soil", "fertility", "lime", "organic", "matter"),
  c("water", "irrigation", "drought", "rain", "well"),
  c("credit", "market", "price", "cooperative", "transport"))
d <- data.frame(
  region = factor(rep(c("dry", "humid"), each = 30)),
  response = vapply(1:60, function(i) {
    tp <- topics[[sample(3, 1)]]
    paste(sample(tp, 6, TRUE), collapse = " ")
  }, character(1)))

if (requireNamespace("quanteda", quietly = TRUE) &&
    requireNamespace("topicmodels", quietly = TRUE)) {
  x <- form_text(d, "response", language = "en",
                 min_docfreq = 2, min_termfreq = 2)
  # Example 1: exploratory LDA topics
  form_text_topics(x, k = 3, engine = "lda", seed = 42)
}
#> $terms
#>    topic        term probability
#> 1      1      matter  0.18152028
#> 2      1     organic  0.16662859
#> 3      1       water  0.13741565
#> 4      1        lime  0.08509176
#> 5      1  irrigation  0.07830877
#> 6      1     drought  0.06868421
#> 7      1   fertility  0.06679701
#> 8      1        rain  0.05890185
#> 9      1        well  0.04189473
#> 10     1   transport  0.04189321
#> 11     2   fertility  0.16266029
#> 12     2  irrigation  0.12159569
#> 13     2        soil  0.11015805
#> 14     2      market  0.10567282
#> 15     2   transport  0.09902330
#> 16     2       water  0.08414819
#> 17     2        rain  0.08413747
#> 18     2       price  0.05856241
#> 19     2      credit  0.05366359
#> 20     2        well  0.04544152
#> 21     3 cooperative  0.13775319
#> 22     3        lime  0.10603692
#> 23     3      credit  0.08397617
#> 24     3        rain  0.08206292
#> 25     3      matter  0.08096583
#> 26     3       price  0.07876000
#> 27     3      market  0.07102270
#> 28     3     drought  0.06952672
#> 29     3        soil  0.06586194
#> 30     3        well  0.06274504
#> 
#> $prevalence
#>   topic mean_proportion
#> 1     1       0.3334022
#> 2     2       0.3333230
#> 3     3       0.3332748
#> 
#> $groups
#> NULL
#> 
#> $theta
#>               1         2         3
#> doc1  0.3353068 0.3375578 0.3271353
#> doc2  0.3344215 0.3345493 0.3310292
#> doc3  0.3372246 0.3291147 0.3336607
#> doc4  0.3238978 0.3353162 0.3407860
#> doc5  0.3341579 0.3339942 0.3318479
#> doc6  0.3308555 0.3356836 0.3334608
#> doc7  0.3346271 0.3341964 0.3311764
#> doc8  0.3252185 0.3428359 0.3319456
#> doc9  0.3439243 0.3291624 0.3269133
#> doc10 0.3455395 0.3218394 0.3326211
#> doc11 0.3331908 0.3359956 0.3308136
#> doc12 0.3416442 0.3303605 0.3279953
#> doc13 0.3356641 0.3314337 0.3329021
#> doc14 0.3348004 0.3334421 0.3317575
#> doc15 0.3329694 0.3387955 0.3282352
#> doc16 0.3316641 0.3329938 0.3353421
#> doc17 0.3363283 0.3329577 0.3307140
#> doc18 0.3305742 0.3368239 0.3326019
#> doc19 0.3366197 0.3353977 0.3279826
#> doc20 0.3232637 0.3384354 0.3383010
#> doc21 0.3382858 0.3329991 0.3287151
#> doc22 0.3230186 0.3370563 0.3399251
#> doc23 0.3223912 0.3361054 0.3415034
#> doc24 0.3206551 0.3270406 0.3523044
#> doc25 0.3427343 0.3284171 0.3288487
#> doc26 0.3404534 0.3296128 0.3299338
#> doc27 0.3363243 0.3333625 0.3303132
#> doc28 0.3461122 0.3258079 0.3280799
#> doc29 0.3351611 0.3325763 0.3322626
#> doc30 0.3324126 0.3333272 0.3342603
#> doc31 0.3230059 0.3382818 0.3387123
#> doc32 0.3310360 0.3370329 0.3319312
#> doc33 0.3230186 0.3370563 0.3399251
#> doc34 0.3355197 0.3345035 0.3299768
#> doc35 0.3441400 0.3261717 0.3296883
#> doc36 0.3372246 0.3291147 0.3336607
#> doc37 0.3374867 0.3341301 0.3283832
#> doc38 0.3363283 0.3329577 0.3307140
#> doc39 0.3234173 0.3314435 0.3451392
#> doc40 0.3227716 0.3356773 0.3415512
#> doc41 0.3480815 0.3254422 0.3264763
#> doc42 0.3339673 0.3326629 0.3333699
#> doc43 0.3216607 0.3348213 0.3435181
#> doc44 0.3355239 0.3303355 0.3341406
#> doc45 0.3363283 0.3329577 0.3307140
#> doc46 0.3321330 0.3399503 0.3279167
#> doc47 0.3419631 0.3295278 0.3285091
#> doc48 0.3216607 0.3348213 0.3435181
#> doc49 0.3380340 0.3317183 0.3302477
#> doc50 0.3375599 0.3315216 0.3309185
#> doc51 0.3252958 0.3431449 0.3315592
#> doc52 0.3342778 0.3351165 0.3306057
#> doc53 0.3355197 0.3345035 0.3299768
#> doc54 0.3404534 0.3296128 0.3299338
#> doc55 0.3374282 0.3304269 0.3321449
#> doc56 0.3243515 0.3405077 0.3351408
#> doc57 0.3248274 0.3432779 0.3318947
#> doc58 0.3209143 0.3283981 0.3506877
#> doc59 0.3406381 0.3266191 0.3327428
#> doc60 0.3401256 0.3304533 0.3294211
#> 
#> $rows
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50
#> [51] 51 52 53 54 55 56 57 58 59 60
#> 
#> $fit
#> A LDA_VEM topic model with 3 topics.
#> 
#> $metadata
#> $metadata$engine
#> [1] "lda"
#> 
#> $metadata$k
#> [1] 3
#> 
#> $metadata$seed
#> [1] 42
#> 
#> $metadata$n_documents
#> [1] 60
#> 
#> $metadata$group_prevalence
#> [1] FALSE
#> 
#> $metadata$engine_converged
#> [1] NA
#> 
#> $metadata$scope
#> [1] "exploratory; convergence and stability require review"
#> 
#> 
#> attr(,"class")
#> [1] "agri_text_topics"
```
