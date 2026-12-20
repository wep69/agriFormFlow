# Internal-consistency diagnostics for a planned questionnaire scale

Internal-consistency diagnostics for a planned questionnaire scale

## Usage

``` r
form_scale(data, items, backend = c("psych"))
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- items:

  Item names intended a priori to measure one construct.

- backend:

  Currently \`psych\`.

## Value

An \`agri_form_scale\` object. This function does not decide whether the
items form a scientifically valid construct.

## Examples

``` r
set.seed(2); d<-data.frame(q1=sample(1:5,40,TRUE),q2=sample(1:5,40,TRUE),q3=sample(1:5,
  40,TRUE))
if(requireNamespace("psych",quietly=TRUE)) form_scale(d,c("q1","q2","q3"))
#> Scale reliability diagnostics (psych::alpha)
#> Raw alpha: 0.169 | Standardized alpha: 0.165
#> Reliability does not by itself establish unidimensionality or construct validity.
if(requireNamespace("psych",quietly=TRUE)) form_scale(form_data(d),c("q1","q2","q3"))
#> Scale reliability diagnostics (psych::alpha)
#> Raw alpha: 0.169 | Standardized alpha: 0.165
#> Reliability does not by itself establish unidimensionality or construct validity.
if(requireNamespace("psych",quietly=TRUE)) form_scale(d,c("q1","q2","q3"),backend="psych")
#> Scale reliability diagnostics (psych::alpha)
#> Raw alpha: 0.169 | Standardized alpha: 0.165
#> Reliability does not by itself establish unidimensionality or construct validity.
```
