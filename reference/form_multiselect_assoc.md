# Association tests for multiple-response questions

Perform inference for "select all that apply" items while retaining the
within-respondent dependence that invalidates ordinary independent-cell
tests.

## Usage

``` r
form_multiselect_assoc(
  data,
  responses,
  group = NULL,
  responses2 = NULL,
  type = c("rs2", "boot", "all"),
  B = 1999,
  add_constant = 0.5
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- responses:

  Binary columns belonging to the first multiple-response set.

- group:

  Optional single categorical grouping variable. When supplied, tests
  one single-response variable against the multiple-response set.

- responses2:

  Optional binary columns belonging to a second multiple-response set.

- type:

  MRCV adjustment: \`rs2\`, \`boot\`, or \`all\`.

- B:

  Bootstrap/simulation replicates used by \`MRCV::MI.test\`.

- add_constant:

  Constant used by the MRCV backend where required.

## Value

An \`agri_multiselect_assoc\` object.

## Details

Explicit 0/1 or logical checkbox coding is required. Protected semantic
cells are masked before complete-case selection.

## Examples

``` r
set.seed(102)
d <- data.frame(region=factor(sample(c("North","South","Central"),80,TRUE)),
  mulch=rbinom(80,1,.5),cover=rbinom(80,1,.4),compost=rbinom(80,1,.35))
if(requireNamespace("MRCV",quietly=TRUE))
  form_multiselect_assoc(d,c("mulch","cover","compost"),group="region",B=19)
#> Multiple-response association | single_vs_multiple 
#> Rao-Scott adjusted chi-square = 5.536, df = 5.72, p = 0.443
d2 <- transform(d,credit=rbinom(80,1,.4),labor=rbinom(80,1,.5))
if(requireNamespace("MRCV",quietly=TRUE))
  form_multiselect_assoc(d2,c("mulch","cover","compost"),responses2=c("credit","labor"),
    B=19)
#> Multiple-response association | multiple_vs_multiple 
#> Rao-Scott adjusted chi-square = 4.869, df = 5.61, p = 0.512
if(requireNamespace("MRCV",quietly=TRUE))
  form_multiselect_assoc(d,c("mulch","cover","compost"),group="region",type="all",B=19)
#> Multiple-response association | single_vs_multiple 
#> Rao-Scott adjusted chi-square = 5.536, df = 5.72, p = 0.443
```
