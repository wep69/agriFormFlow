# Parse multiple-response or checkbox questions

Parse multiple-response or checkbox questions

## Usage

``` r
form_multiselect(data, variable = NULL, columns = NULL, sep = ";")
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- variable:

  Character name of a delimited multiple-response column.

- columns:

  Optional character vector of pre-existing binary checkbox columns.

- sep:

  Separator used in \`variable\`.

## Value

An \`agri_multiselect\` object containing binary matrix, respondent
frequencies, selection frequencies, co-occurrence, and Jaccard
similarity.

## Details

NA and protected cells remain unknown, not unchecked. An explicit empty
string represents no selections. Checkbox columns must contain 0/1 or
logical values. Co-occurrence and Jaccard use pairwise observed rows;
`pair_n` and `n_observed` give the corresponding denominators.

## Examples

``` r
d <- data.frame(src=c("extension;coop","coop","web;extension"))
form_multiselect(d, variable="src")
#> Multiple-response item
#> Respondents: 3 | Selections: 5 
#>      coop extension       web 
#>         2         2         1 
form_multiselect(d, variable="src", sep=";")
#> Multiple-response item
#> Respondents: 3 | Selections: 5 
#>      coop extension       web 
#>         2         2         1 
b <- data.frame(ext=c(1,0,1), coop=c(1,1,0)); form_multiselect(b, columns=c("ext","coop"))
#> Multiple-response item
#> Respondents: 3 | Selections: 4 
#>  ext coop 
#>    2    2 
```
