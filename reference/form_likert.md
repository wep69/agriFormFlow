# Analyze an ordinal or Likert-style questionnaire block

Analyze an ordinal or Likert-style questionnaire block

## Usage

``` r
form_likert(data, items, levels = NULL, conf_level = 0.95)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- items:

  Ordered/ordinal item names.

- levels:

  Optional common ordered levels.

- conf_level:

  Confidence level for category proportions.

## Value

An \`agri_likert\` object with item distributions and ordinal summaries.

## Examples

``` r
lev <- c("low","mid","high")
d <- data.frame(q1=ordered(c("low","mid","high","mid"), levels=lev),
                q2=ordered(c("mid","mid","high","low"), levels=lev))
form_likert(d,c("q1","q2"))
#> Ordinal/Likert block
#> Items: q1, q2 
#>  item n median_category median_score IQR
#>    q1 4             mid            2 0.5
#>    q2 4             mid            2 0.5
form_likert(d,"q1")
#> Ordinal/Likert block
#> Items: q1 
#>  item n median_category median_score IQR
#>    q1 4             mid            2 0.5
form_likert(transform(d,q1=as.character(q1)),c("q1","q2"),levels=c("low","mid","high"))
#> Ordinal/Likert block
#> Items: q1, q2 
#>  item n median_category median_score IQR
#>    q1 4             mid            2 0.5
#>    q2 4             mid            2 0.5
```
