# Run an integrated analysis of agricultural form data

Run an integrated analysis of agricultural form data

## Usage

``` r
form_analysis(
  data,
  variables = NULL,
  outcome = NULL,
  design = NULL,
  mca_variables = NULL,
  mca_method = "adjusted",
  effect_B = 199,
  seed = 123
)
```

## Arguments

- data:

  A data frame, \`agri_form_data\`, or \`agri_form_design\`.

- variables:

  Variables to include.

- outcome:

  Optional focal outcome for pairwise association analyses.

- design:

  Optional complex survey design.

- mca_variables:

  Optional active categorical variables for MCA.

- mca_method:

  MCA variant.

- effect_B:

  Bootstrap replicates for association effect-size intervals.

- seed:

  Random seed.

## Value

An \`agri_form_analysis\` object containing audit, plan, summaries,
association map, focal tests, and a compatible dimensional analysis.

## Examples

``` r
set.seed(12)
d <- data.frame(region=factor(sample(c("N","S","C"),60,TRUE)),
  adopt=factor(sample(c("yes","no"),60,TRUE)),
  soil=factor(sample(c("tested","not"),60,TRUE)), area=rlnorm(60))
form_analysis(d,outcome="adopt",effect_B=19)
#> Warning: Requested 5 dimensions; retained 2 positive dimensions.
#> agriFormFlow integrated analysis
#> Variables: region, adopt, soil, area 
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
#> Focal association analyses: 2 
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value    Percent
#> 1         1 1.576552e-02 84.9332273
#> 2         2 7.743984e-05  0.4171899
form_analysis(d,variables=c("region","adopt","soil"),mca_method="indicator",effect_B=9)
#> Warning: Requested 5 dimensions; retained 4 positive dimensions.
#> agriFormFlow integrated analysis
#> Variables: region, adopt, soil 
#> agriFormFlow analysis plan
#> Goal: explore 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                               MCA (adjusted by default)
#>                                                                                                                                                   reason
#>                                 Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                               Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.
#> Multiple correspondence analysis
#> Method: indicator | Engine: ca::mjca 
#>   Dimension     Value  Percent
#> 1         1 0.4170406 31.27804
#> 2         2 0.3392000 25.44000
#> 3         3 0.3142542 23.56906
#> 4         4 0.2628386 19.71290
form_analysis(form_data(d),outcome="adopt",mca_variables=c("region","adopt","soil"),
  effect_B=0)
#> Warning: Requested 5 dimensions; retained 2 positive dimensions.
#> agriFormFlow integrated analysis
#> Variables: region, adopt, soil, area 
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
#> Focal association analyses: 2 
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value    Percent
#> 1         1 1.576552e-02 84.9332273
#> 2         2 7.743984e-05  0.4171899
```
