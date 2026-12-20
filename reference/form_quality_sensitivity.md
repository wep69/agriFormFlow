# Compare full and explicitly reviewed subsets

Run a user-supplied analysis on the full data and a reviewed subset
without altering input.

## Usage

``` r
form_quality_sensitivity(data, exclude, analysis, reason)
```

## Arguments

- data:

  Data frame or metadata-aware form without attached survey design.

- exclude:

  Explicit aligned logical vector, TRUE for reviewed exclusions in the
  sensitivity analysis only.

- analysis:

  Function receiving the same input type and returning an analysis
  result.

- reason:

  Nonempty explanation for reviewed exclusions.

## Details

Metadata and missingness are retained for form objects. Survey designs
are rejected. Stochastic callbacks should control their own seeds. No
automatic filtering based on flags.

## Value

List containing full and sensitivity results, counts, excluded row
positions and reason.

## Examples

``` r
d <- data.frame(y=1:4)
form_quality_sensitivity(d,c(FALSE,FALSE,FALSE,TRUE),
 function(d) mean(d$y),"Illustrative reviewed exclusion")
#> $full
#> [1] 2.5
#> 
#> $sensitivity
#> [1] 2
#> 
#> $n_full
#> [1] 4
#> 
#> $n_sensitivity
#> [1] 3
#> 
#> $excluded
#> [1] 4
#> 
#> $reason
#> [1] "Illustrative reviewed exclusion"
#> 
```
