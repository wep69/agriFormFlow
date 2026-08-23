# Pairwise association map for a whole form

Pairwise association map for a whole form

## Usage

``` r
assoc_matrix(data, variables = NULL, p_adjust = "BH", design = NULL)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- variables:

  Variables to include.

- p_adjust:

  Multiplicity correction across pairs.

- design:

  Optional complex survey design. Categorical pairs use weighted tables
  and Rao-Scott p-values.

## Value

An \`agri_assoc_matrix\` object containing effect, p-value, measure, and
sample-size matrices.

## Examples

``` r
d <- data.frame(
  a=factor(c("x","x","y","y","x","y")),
  b=factor(c("m","n","m","n","m","n")), z=c(1,2,3,4,2,5))
assoc_matrix(d)
#> Pairwise association effect matrix
#>       a    b     z
#> a 1.000 0.00 0.868
#> b 0.000 1.00 0.620
#> z 0.868 0.62 1.000
assoc_matrix(d,variables=c("a","b"))
#> Pairwise association effect matrix
#>   a b
#> a 1 0
#> b 0 1
assoc_matrix(d,p_adjust="holm")
#> Pairwise association effect matrix
#>       a    b     z
#> a 1.000 0.00 0.868
#> b 0.000 1.00 0.620
#> z 0.868 0.62 1.000
```
