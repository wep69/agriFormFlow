# Compare questionnaire schemas across versions or waves

Compare questionnaire schemas across versions or waves

## Usage

``` r
form_schema_diff(old, new)
```

## Arguments

- old, new:

  Data frames or \`agri_form_data\` objects.

## Value

An \`agri_schema_diff\` object describing variables, types, factor
levels, and available dictionary metadata that changed.

## Examples

``` r
a<-data.frame(irrig=factor(c("drip","rainfed")),yield=1:2)
b<-data.frame(irrig=factor(c("drip","sprinkler")),yield=1:2,new_item=c("yes","no"))
form_schema_diff(a,b)
#> Questionnaire schema difference
#> Added variables: new_item 
#> Removed variables: none 
#> Type changes: 0 | Level changes: 2 | Metadata changes: 0 
form_schema_diff(form_data(a),form_data(b))
#> Questionnaire schema difference
#> Added variables: new_item 
#> Removed variables: none 
#> Type changes: 0 | Level changes: 2 | Metadata changes: 0 
b$yield<-as.character(b$yield); form_schema_diff(a,b)
#> Questionnaire schema difference
#> Added variables: new_item 
#> Removed variables: none 
#> Type changes: 1 | Level changes: 2 | Metadata changes: 0 
```
