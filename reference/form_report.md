# Generate an automated reproducible form-analysis report

Generate an automated reproducible form-analysis report

## Usage

``` r
form_report(
  x,
  output_file = NULL,
  format = c("md", "html", "docx", "pdf"),
  title = "agriFormFlow questionnaire analysis",
  outcome = NULL,
  variables = NULL,
  mca_method = "adjusted",
  effect_B = 199,
  plots = TRUE,
  keep_md = TRUE,
  extras = list(),
  language = c("en", "pt-BR"),
  interpretation = TRUE,
  top_n = 5L,
  adjusted_inertia = TRUE
)
```

## Arguments

- x:

  Raw form data or an \`agri_form_analysis\` object.

- output_file:

  Output file. Extension is added when omitted.

- format:

  \`md\`, \`html\`, \`docx\`, or \`pdf\`.

- title:

  Report title.

- outcome:

  Optional outcome when \`x\` is raw data.

- variables:

  Optional variables when \`x\` is raw data.

- mca_method:

  MCA method when \`x\` is raw data.

- effect_B:

  Bootstrap replicates when \`x\` is raw data.

- plots:

  Include compatible plots when \`ggplot2\` is installed.

- keep_md:

  Retain the intermediate Markdown source for rendered reports.

- extras:

  Optional named list of advanced agriFormFlow result objects to append
  to the report.

- language:

  Narrative language, English or Brazilian Portuguese. Technical column
  identifiers, original labels and backend messages are preserved.

- interpretation:

  Include deterministic narrative in addition to numerical tables.
  Methodological cautions remain when false.

- top_n:

  Maximum number of entries per axis in rankings computed for fitted
  objects. Precomputed diagnostic objects retain their stored filters
  and rankings.

- adjusted_inertia:

  Include full ordinary MCA spectrum when eligible (requires an
  additional SVD).

## Value

Invisibly returns the normalized report path.

## Examples

``` r
set.seed(21)
d <- data.frame(region=factor(sample(c("N","S","C"),50,TRUE)),
  adopt=factor(sample(c("yes","no"),50,TRUE)),
  soil=factor(sample(c("tested","not"),50,TRUE)), area=rlnorm(50))
f1<-tempfile(fileext=".md"); form_report(d,f1,format="md",outcome="adopt",effect_B=9,
  plots=FALSE)
#> Warning: Requested 5 dimensions; retained 2 positive dimensions.
a <- form_analysis(d, outcome="adopt", mca_method="indicator", effect_B=0)
#> Warning: Requested 5 dimensions; retained 4 positive dimensions.
f2 <- tempfile(fileext=".md")
form_report(a, f2, format="md", plots=FALSE)
f3 <- tempfile(fileext=".md")
form_report(d, f3, format="md",
  variables=c("region","adopt","soil"),
  mca_method="indicator", effect_B=0)
#> Warning: Requested 5 dimensions; retained 4 positive dimensions.
```
