# Object-case best-worst scaling

Object-case best-worst scaling.

## Usage

``` r
form_bws(data, id, task, item, best, worst, fit = TRUE, max_pairs = 1000000L)
```

## Arguments

- data:

  Long data with one row per displayed item.

- id, task, item:

  Respondent, task and displayed item columns.

- best, worst:

  Separate logical or 0/1 markers.

- fit:

  Fit paired MaxDiff in addition to counts.

- max_pairs:

  Maximum expanded ordered pairs.

## Value

Exposure-adjusted counts and optional paired MaxDiff model. Not
sequential best-worst or profile-case BWS.

## See also

Worked usage in
[`vignette("v12-agronomic-case-studies")`](https://wep69.github.io/agriFormFlow/articles/v12-agronomic-case-studies.md).
Follow the prerequisites and inspect the diagnostics; some chunks
require optional packages or prior chunks.

## Examples

``` r
d <- data.frame(id=rep(1:2,each=3), task=1,
  item=rep(c("a","b","c"),2), best=c(1,0,0,0,1,0),
  worst=c(0,0,1,0,0,1))
form_bws(d,"id","task","item","best","worst",fit=FALSE)$scores
#>   item exposure best worst score
#> 1    a        2    1     0   0.5
#> 2    b        2    1     0   0.5
#> 3    c        2    0     2  -1.0
```
