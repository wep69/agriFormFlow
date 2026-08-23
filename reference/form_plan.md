# Build an auditable analysis plan for form data

Build an auditable analysis plan for form data

## Usage

``` r
form_plan(
  data,
  variables = NULL,
  outcome = NULL,
  design = NULL,
  goal = c("explore", "association", "dimension", "typology"),
  sparse_expected = 5
)
```

## Arguments

- data:

  A data frame or \`agri_form_data\`.

- variables:

  Variables to consider. Default uses all columns.

- outcome:

  Optional focal variable.

- design:

  Optional \`agri_form_design\`, \`survey.design\`, or metadata.

- goal:

  \`explore\`, \`association\`, \`dimension\`, or \`typology\`.

- sparse_expected:

  Threshold for flagging small expected counts.

## Value

An \`agri_form_plan\` object explaining recommended methods and reasons.

## Examples

``` r
d <- data.frame(region=factor(c("A","A","B","B")),
                adoption=factor(c("yes","no","yes","yes")),
                area=c(2,4,5,8))
form_plan(d)
#> agriFormFlow analysis plan
#> Goal: explore 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                           FAMD / PCAmix
#>                                                                                                                      reason
#>    Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>  Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>                                                     The selected form contains both categorical and quantitative variables.
form_plan(d, outcome="adoption", goal="association")
#> agriFormFlow analysis plan
#> Goal: association 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                           FAMD / PCAmix
#>                                                                                                                      reason
#>    Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>  Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>                                                     The selected form contains both categorical and quantitative variables.
form_plan(d, variables=c("region","adoption"), goal="dimension")
#> agriFormFlow analysis plan
#> Goal: dimension 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                                      CA
#>                                                                                                                                       reason
#>                     Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                   Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality.
```
