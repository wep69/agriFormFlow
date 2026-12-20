# Multiple factor analysis for thematic questionnaire blocks

Multiple factor analysis for thematic questionnaire blocks. Groups must
be named, disjoint and complete; missing, passive and survey-design data
are rejected.

## Usage

``` r
mfa_fit(data, groups, types = NULL, nd = 5, allow_mixed = FALSE)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- groups:

  Named list of variable names, one element per thematic block.

- types:

  Optional MFA group types. If omitted, each group is inferred as \`s\`
  for quantitative, \`n\` for nominal, or \`m\` for mixed.

- nd:

  Number of dimensions.

- allow_mixed:

  Explicitly enable mixed groups (type m) in FactoMineR.

## Value

An \`agri_mfa\` object.

## Examples

``` r
set.seed(2)
d <- data.frame(area=rnorm(50), yield=rnorm(50),
  soil=factor(sample(c("low","high"),50,TRUE)),
  irrig=factor(sample(c("rain","drip"),50,TRUE)))
g<-list(production=c("area","yield"),management=c("soil","irrig"))
if(requireNamespace("FactoMineR",quietly=TRUE)) mfa_fit(d,g,nd=2)
#> Warning: did not converge--results might be invalid!; try increasing maxit or work
#> Multiple factor analysis
#> Groups: production, management 
#>        eigenvalue percentage of variance cumulative percentage of variance
#> comp 1   1.215634               32.25767                          32.25767
#> comp 2   1.060442               28.13955                          60.39723
if(requireNamespace("FactoMineR",quietly=TRUE)) mfa_fit(form_data(d),g,nd=2)
#> Warning: did not converge--results might be invalid!; try increasing maxit or work
#> Multiple factor analysis
#> Groups: production, management 
#>        eigenvalue percentage of variance cumulative percentage of variance
#> comp 1   1.215634               32.25767                          32.25767
#> comp 2   1.063548               28.22198                          60.47965
if(requireNamespace("FactoMineR",quietly=TRUE)) mfa_fit(d,g,types=c("s","n"),nd=2)
#> Warning: did not converge--results might be invalid!; try increasing maxit or work
#> Multiple factor analysis
#> Groups: production, management 
#>        eigenvalue percentage of variance cumulative percentage of variance
#> comp 1   1.215634               32.25767                          32.25767
#> comp 2   1.063292               28.21517                          60.47285
```
