# Recover a completed dataset without changing protected or unselected cells

Recover a completed dataset without changing protected or unselected
cells.

## Usage

``` r
form_mi_complete(x,action=1L)
```

## Arguments

- x:

  Multiple imputation result.

- action:

  Imputation index.

## Value

Metadata-aware form, with imputation history.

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
  mi <- form_impute_multiple(d, c("area", "advice", "adoption"),
                             m = 3, maxit = 3, seed = 42)
  # Example 1: first completed dataset
  head(form_mi_complete(mi, 1))
  # Example 2: second completed dataset (imputed cells differ)
  head(form_mi_complete(mi, 2))
}
#> $data
#>          area advice adoption
#> 1   14.112875     no      yes
#> 2    8.305905     no       no
#> 3   11.089385     no       no
#> 4   11.898588    yes      yes
#> 5   11.212805     no       no
#> 6    9.681626    yes      yes
#> 7   14.534566     no       no
#> 8    9.716023    yes      yes
#> 9   16.055271    yes      yes
#> 10   9.811858     no      yes
#> 11  13.914609     no       no
#> 12  16.859936    yes      yes
#> 13   5.833418    yes       no
#> 14   9.163634     no      yes
#> 15   9.600036    yes      yes
#> 16  11.907851    yes      yes
#> 17   9.147241    yes       no
#> 18   2.030634    yes      yes
#> 19   2.678599    yes      yes
#> 20  13.960340     no      yes
#> 21   9.080084     no      yes
#> 22   4.656075     no      yes
#> 23   8.700493     no       no
#> 24  13.644024     no       no
#> 25  15.685580    yes      yes
#> 26   9.741678     no       no
#> 27   9.228192    yes      yes
#> 28   4.710511    yes      yes
#> 29  11.380292    yes       no
#> 30   8.080015    yes      yes
#> 31  11.366350     no      yes
#> 32  12.114512     no       no
#> 33   9.348580    yes      yes
#> 34   8.173221    yes      yes
#> 35  11.514865     no      yes
#> 36   4.848974     no      yes
#> 37   7.646623     no      yes
#> 38   7.447277     no      yes
#> 39   2.757377    yes      yes
#> 40  10.108368     no       no
#> 41  10.617996     no       no
#> 42   8.916828     no       no
#> 43  12.274490     no       no
#> 44   7.819886    yes      yes
#> 45  13.602896     no       no
#> 46  11.298454    yes      yes
#> 47   7.565820    yes      yes
#> 48  14.332304    yes       no
#> 49   8.705661     no       no
#> 50  11.966944    yes      yes
#> 51  10.965776     no       no
#> 52   5.588693     no      yes
#> 53   9.228192    yes       no
#> 54  11.928698     no       no
#> 55  10.269282     no      yes
#> 56  10.829652    yes      yes
#> 57  12.037866     no      yes
#> 58   8.487349    yes      yes
#> 59   1.020730     no       no
#> 60  10.854649     no      yes
#> 61   8.898296    yes       no
#> 62  10.555692    yes       no
#> 63  11.745471    yes      yes
#> 64  14.199210     no      yes
#> 65   7.818124     no       no
#> 66  13.907628    yes      yes
#> 67  11.007544    yes      yes
#> 68  13.115518     no      yes
#> 69  12.762186     no      yes
#> 70  12.162634    yes      yes
#> 71   6.870643     no       no
#> 72   9.729441     no      yes
#> 73  11.870554     no       no
#> 74   7.139430    yes      yes
#> 75   8.371514     no      yes
#> 76  11.742989    yes      yes
#> 77  12.304536     no       no
#> 78  11.391303    yes      yes
#> 79   7.342671     no       no
#> 80   6.700657     no       no
#> 81  14.538121    yes       no
#> 82  10.773764    yes      yes
#> 83  10.265321    yes      yes
#> 84   9.637310     no      yes
#> 85  14.332304    yes      yes
#> 86  11.835991    yes      yes
#> 87   9.348580    yes       no
#> 88   9.451730     no      yes
#> 89  12.800039    yes      yes
#> 90  12.465319     no       no
#> 91  14.176349    yes      yes
#> 92   8.571478     no      yes
#> 93  11.951046     no       no
#> 94  14.173331    yes      yes
#> 95   6.667633     no      yes
#> 96   7.417622     no       no
#> 97   6.667633     no      yes
#> 98   6.990374    yes      yes
#> 99  10.239948     no       no
#> 100 11.959613    yes      yes
#> 101 13.602896    yes      yes
#> 102 13.134253     no       no
#> 103  6.990374    yes       no
#> 104 14.538121    yes      yes
#> 105  7.999680     no      yes
#> 106 10.316541     no      yes
#> 107  8.733232    yes       no
#> 108  9.632949     no       no
#> 109 10.564579     no      yes
#> 110 10.357483    yes       no
#> 111  9.924722    yes      yes
#> 112 10.324218     no       no
#> 113  8.543694     no      yes
#> 114  8.487349    yes       no
#> 115  5.016703    yes       no
#> 116  8.852999    yes      yes
#> 117 14.332304    yes      yes
#> 118 18.105673    yes      yes
#> 119  5.913651     no      yes
#> 120 10.411769     no      yes
#> 121  5.519125     no       no
#> 122  5.588693     no      yes
#> 123 10.374107     no       no
#> 124  7.010083     no      yes
#> 125  9.994532     no       no
#> 126  8.715223    yes      yes
#> 127  8.158985    yes       no
#> 128  3.925966     no      yes
#> 129  6.325756     no       no
#> 130  8.487349    yes      yes
#> 131 11.702862    yes      yes
#> 132  8.521368     no       no
#> 133 10.000189    yes      yes
#> 134 10.555692    yes      yes
#> 135 14.319567     no       no
#> 136  6.708659    yes       no
#> 137  9.648041     no      yes
#> 138 13.604495    yes      yes
#> 139  9.716023     no       no
#> 140  9.842592     no      yes
#> 141  9.741678    yes      yes
#> 142 14.176349     no       no
#> 143  8.665948    yes      yes
#> 144  9.911665     no       no
#> 145  8.758393    yes      yes
#> 146 13.340158     no       no
#> 147  8.557021     no      yes
#> 148  8.700493    yes      yes
#> 149 12.090588     no       no
#> 150  6.830895    yes      yes
#> 151  9.877905     no      yes
#> 152  5.345366    yes      yes
#> 153 13.501509    yes      yes
#> 154  9.179063    yes      yes
#> 155  8.596464     no       no
#> 156  6.285243     no       no
#> 157  9.976714     no      yes
#> 158  7.599153     no       no
#> 159  8.399523    yes       no
#> 160 13.863026    yes      yes
#> 
#> $dictionary
#>   variable question         type n_levels block unit
#> 1     area     <NA> quantitative       NA  <NA> <NA>
#> 2   advice     <NA>       binary        2  <NA> <NA>
#> 3 adoption     <NA>       binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> list()
#> 
```
