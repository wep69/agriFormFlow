# Reproducible Interpretation, Reports, Connectors, and the Interactive Application

## 1. One analytical grammar, several interfaces

A reproducible statistical workflow should not produce different
conclusions depending on whether the analyst uses a script, a report
function, or an interactive application. `agriFormFlow` therefore treats
textual interpretation, report generation, plotting, external-data
connectors, and the Shiny application as interfaces to the same
analytical objects.

The script remains the authoritative reproducibility layer. Reports and
the application reduce repetitive work and support teaching, review, and
stakeholder communication, but they do not introduce a second hidden
statistical implementation.

This vignette focuses on the transition from validated analytical
objects to scientific communication.

## 2. Learning objectives

After this vignette, the reader should be able to:

1.  distinguish analytical computation from presentation;
2.  use
    [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
    to obtain deterministic object-aware summaries;
3.  use
    [`report_text()`](https://wep69.github.io/agriFormFlow/reference/report_text.md)
    for concise article-style or plain-language reporting;
4.  generate Markdown, HTML, Word, and PDF reports with
    [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md);
5.  append specialized analysis objects through `extras`;
6.  create plots without changing the numerical analytical object;
7.  use online connectors without embedding credentials in reproducible
    files;
8.  understand the roles of KoboToolbox, ODK, LimeSurvey, REDCap,
    Qualtrics, and Google Sheets connectors;
9.  use the Shiny interface as an exploratory front end while keeping
    final analyses scriptable;
10. create a reproducible reporting directory for a scientific project.

## 3. Build one analysis object to reuse everywhere

``` r

data(farmer_adoption)

vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

analysis <- form_analysis(
  farmer_adoption,
  outcome = "adoption",
  mca_variables = vars,
  mca_method = "indicator",
  effect_B = 49,
  seed = 1301
)
analysis
#> agriFormFlow integrated analysis
#> Variables: region, farm_size, extension, adoption, soil_test, irrigation, area_ha, yield_t_ha 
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
#> Focal association analyses: 5 
#> Multiple correspondence analysis
#> Method: indicator | Engine: ca::mjca 
#>    Dimension     Value   Percent
#> 1          1 0.2597119 14.166103
#> 2          2 0.2255931 12.305077
#> 3          3 0.1993328 10.872701
#> 4          4 0.1708074  9.316765
#> 5          5 0.1657238  9.039482
#> 6          6 0.1625630  8.867072
#> 7          7 0.1530939  8.350576
#> 8          8 0.1495761  8.158696
#> 9          9 0.1254116  6.840632
#> 10        10 0.1179575  6.434048
#> 11        11 0.1035622  5.648847
```

The object stores the decisions and component analyses used by the
standard workflow. Presentation functions operate on this object rather
than silently refitting a different analysis whenever possible.

## 4. Deterministic interpretation with `interpret()`

``` r

cat(paste(interpret(analysis), collapse = "\n"))
#> Integrated agriFormFlow analysis.
#> The analysis goal is 'explore'.
#> quality: form_audit. Rationale: Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#> association: Pearson/exact/permutation selected by table diagnostics. Rationale: Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#> dimension: FAMD / PCAmix. Rationale: The selected form contains both categorical and quantitative variables.
#> A pairwise effect-size map was computed.
#> MCA engine: ca::mjca.
#> MCA method: indicator.
#> Dimension 1: 14.2% of method-specific inertia.
#> Dimension 1, largest active category contributors: soil_test:no (CTR 20.9%; cos² 0.465); extension:none (CTR 19.2%; cos² 0.376); farm_size:large (CTR 16.7%; cos² 0.311); soil_test:yes (CTR 9.0%; cos² 0.465); adoption:no (CTR 7.4%; cos² 0.212).
#> Possible descriptive axis contrast (not a confirmed construct): soil_test:no, extension:none, adoption:no versus farm_size:large, soil_test:yes.
#> Dimension 1, largest variable contributions: soil_test (CTR 29.8%); extension (CTR 27.4%); farm_size (CTR 21.1%); adoption (CTR 13.6%); irrigation (CTR 6.4%).
#> Dimension 1, largest absolute descriptive v-tests: soil_test:no (10.542); soil_test:yes (-10.542); extension:none (9.485); farm_size:large (-8.623); adoption:no (7.116).
#> Dimension 1, largest individual contribution share: 2.3% (cos-squared 0.746); descriptive only.
#> Dimension 1, strongest descriptive eta-squared associations: soil_test (η² 0.465; active); extension (η² 0.427; active); farm_size (η² 0.329; active); adoption (η² 0.212; active); irrigation (η² 0.099; active).
#> Dimension 2: 12.3% of method-specific inertia.
#> Dimension 2, largest active category contributors: extension:private (CTR 29.6%; cos² 0.506); irrigation:drip (CTR 15.2%; cos² 0.248); region:Coastal zone (CTR 11.0%; cos² 0.212); farm_size:medium (CTR 8.6%; cos² 0.165); irrigation:sprinkler (CTR 8.4%; cos² 0.159).
#> Dimension 2: some listed contributors have cos-squared below 0.20; interpret positions cautiously.
#> Possible descriptive axis contrast (not a confirmed construct): extension:private, irrigation:drip versus region:Coastal zone.
#> Dimension 2, largest variable contributions: extension (CTR 38.7%); irrigation (CTR 23.6%); region (CTR 19.2%); farm_size (CTR 14.9%); soil_test (CTR 3.4%).
#> Dimension 2, largest absolute descriptive v-tests: extension:private (10.994); irrigation:drip (7.706); region:Coastal zone (-7.114); farm_size:small (6.522); farm_size:medium (-6.288).
#> Dimension 2, largest individual contribution share: 3.0% (cos-squared 0.756); descriptive only.
#> Dimension 2, strongest descriptive eta-squared associations: extension (η² 0.524; active); irrigation (η² 0.320; active); region (η² 0.261; active); farm_size (η² 0.202; active); soil_test (η² 0.046; active).
#> Raw indicator inertia may understate cross-variable structure; adjusted inertia uses different denominators.
#> V-tests describe standardized group means; axes were estimated from the data, so these are not confirmatory p-values.
#> 6 respondents were flagged by selected-axis distance; this is descriptive and removes no observations.
#> Rankings reflect the stored filters. Use contribution and cos-squared jointly. Inspect rare categories and possible arch effects; axis names are tentative hypotheses, not confirmed constructs.
#> Exploratory structure is not causal evidence; population generalization depends on sampling design.
```

“Deterministic” means that the text is derived from stored numerical
diagnostics and does not use an external generative system. The same
object produces the same summary.

This is useful for:

- teaching students how to read result objects;
- creating reproducible report scaffolds;
- ensuring that a changed numerical result is reflected in regenerated
  text;
- avoiding unsupported narrative claims.

## 5. Interpretation remains subordinate to the scientific design

[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
can describe the stored statistical output, but it cannot know whether
an observational association is causal, whether an external population
margin is trustworthy, or whether a questionnaire item has content
validity.

Therefore, treat deterministic text as a first reporting layer, then add
study-specific context and limitations.

## 6. Article-style text for specific results

Create a focal association:

``` r

tab <- assoc_table(
  farmer_adoption,
  "extension",
  "adoption"
)

test <- assoc_test(tab)
effect <- assoc_effect(tab, B = 199, seed = 1302)
```

Article-style text:

``` r

cat(report_text(test, style = "article"), "\n")
#> Method: chisq. Expected counts are adequate for the Pearson chi-square approximation. p = 0.692. The data do not provide strong evidence against the null association model at the 0.05 level. Statistical association alone should not be interpreted as causation.
cat(report_text(effect, style = "article"), "\n")
#> Bias-corrected Cramer's V is 0.000 with a 95% interval from 0.000 to 0.187. Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
```

Plain style:

``` r

cat(report_text(test, style = "plain"), "\n")
#> Method: chisq. Expected counts are adequate for the Pearson chi-square approximation. p = 0.692. The data do not provide strong evidence against the null association model at the 0.05 level. Statistical association alone should not be interpreted as causation.
```

The output is deliberately concise. A manuscript result should add the
table context, effect interval, important residuals, and study-design
limitations.

## 7. Why numerical objects remain authoritative

A report sentence is a representation of a result, not the result
itself. If a table and a prose sentence appear inconsistent, inspect the
underlying object first.

A good project preserves:

- analysis object;
- numerical tables;
- figures;
- generated report;
- package version/session information.

This makes it possible to reproduce or revise the narrative without
recomputing from undocumented intermediate spreadsheets.

## 8. Generate a Markdown report

``` r

form_report(
  analysis,
  output_file = "agriFormFlow_analysis.md",
  format = "md",
  title = "Agricultural questionnaire analysis",
  plots = TRUE
)
```

Markdown is useful as an inspectable intermediate format. It can be
version controlled and reviewed without proprietary software.

## 9. HTML report

``` r

form_report(
  analysis,
  output_file = "agriFormFlow_analysis.html",
  format = "html",
  title = "Agricultural questionnaire analysis",
  plots = TRUE
)
```

HTML is convenient for interactive review and preserves a self-contained
visual workflow when the rendering environment supports it.

## 10. Word report

``` r

form_report(
  analysis,
  output_file = "agriFormFlow_analysis.docx",
  format = "docx",
  title = "Agricultural questionnaire analysis",
  plots = TRUE
)
```

Word output is useful when collaborators require editable narrative and
tables. Statistical estimates should remain generated from R; manual
edits in the Word file should not become the only record of analytical
decisions.

## 11. PDF report

``` r

form_report(
  analysis,
  output_file = "agriFormFlow_analysis.pdf",
  format = "pdf",
  title = "Agricultural questionnaire analysis",
  plots = TRUE
)
```

PDF generation requires a compatible LaTeX environment. If PDF rendering
fails locally while Markdown/HTML succeeds, diagnose the document
toolchain separately from the statistical analysis.

## 12. `keep_md` as an audit aid

When a rendered format is generated, retaining the intermediate Markdown
can make debugging and version review easier.

``` r

form_report(
  analysis,
  output_file = "analysis.docx",
  format = "docx",
  keep_md = TRUE
)
```

The intermediate file provides a human-readable record of what the
reporting engine attempted to render.

## 13. Append advanced analyses through `extras`

The default report workflow should not force every advanced procedure
into every project. Specialized results can be added explicitly.

Create examples:

``` r

m <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 3
)

stab <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 29,
  seed = 1303
)

typ <- form_typology(
  m,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 1303
)
```

Then include them:

``` r

form_report(
  analysis,
  output_file = "advanced_analysis.html",
  format = "html",
  extras = list(
    mca_stability = stab,
    farmer_typology = typ
  )
)
```

The report remains modular: only analyses that were actually requested
become additional sections.

## 14. Add a complex-survey result as an extra

``` r

data(weighted_extension)

des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

survey_test <- assoc_test(
  des,
  "extension_contact",
  "adoption"
)

form_report(
  farmer_adoption,
  output_file = "mixed_workflow.html",
  format = "html",
  outcome = "adoption",
  variables = vars,
  extras = list(
    survey_example = survey_test
  )
)
```

This illustrates that reporting can combine standard and advanced
objects without pretending they arise from one identical sample.

## 15. Figures are views of analytical objects

For a contingency table:

``` r

autoplot_form(tab, type = "residual")
```

![](v13-reporting-interface_files/figure-html/table-plot-1.png)

For MCA:

``` r

autoplot_form(m)
```

![](v13-reporting-interface_files/figure-html/mca-plot-1.png)

Plotting should not mutate or refit the result. This separation allows
the same numerical object to support several publication layouts while
preserving the inference.

## 16. A plot does not replace its diagnostic table

For a manuscript, pair an MCA map with:

- retained dimensions/inertia;
- contribution information;
- cos2/representation quality;
- stability when the argument depends on category position.

Pair a residual heatmap with the actual adjusted residual table and the
global/effect-size analysis.

Figures communicate; they should not hide the numerical model.

## 17. Import connectors are acquisition interfaces

[`form_import_connector()`](https://wep69.github.io/agriFormFlow/reference/form_import_connector.md)
connects external form systems to the same internal analysis workflow.

Available source labels include:

``` r

formals(form_import_connector)$source
#> c("sheets", "qualtrics", "redcap", "odk", "kobo", "limesurvey")
```

The connectors do not change the statistical method. A Kobo export and a
local CSV containing the same audited variables should be analyzed under
the same statistical rules.

## 18. Google Sheets

``` r

form_import_connector(
  "sheets",
  ss = "https://docs.google.com/spreadsheets/d/...",
  sheet = 1
)
```

Use the authentication procedures from `googlesheets4`. Do not place
access tokens in a vignette or shared script.

## 19. Qualtrics

``` r

form_import_connector(
  "qualtrics",
  surveyID = "SV_xxxxx"
)
```

The Qualtrics connector delegates acquisition to `qualtRics`. The
resulting data should still be checked against the survey codebook,
especially for labels and multi-select exports.

## 20. REDCap

``` r

form_import_connector(
  "redcap",
  redcap_uri = "https://example.org/redcap/api/",
  token = Sys.getenv("REDCAP_TOKEN")
)
```

Using [`Sys.getenv()`](https://rdrr.io/r/base/Sys.getenv.html) keeps the
credential outside the analysis source. Protected respondent data should
also follow the project’s governance requirements.

## 21. ODK Central

``` r

form_import_connector(
  "odk",
  svc = "https://central.example.org/v1/projects/1/forms/form.svc"
)
```

ODK-style forms can contain repeats and skip logic that do not map
perfectly to one flat table. Archive the original form definition when
possible and document how repeated groups were flattened.

## 22. KoboToolbox

``` r

form_import_connector(
  "kobo",
  asset_uid = "aBCDef123",
  token = Sys.getenv("KOBO_TOKEN")
)
```

KoboToolbox is especially relevant for agricultural field data because
mobile/offline collection is common. The connector uses the source
backend for API acquisition; `agriFormFlow` does not reimplement
authentication.

## 23. LimeSurvey

``` r

form_import_connector(
  "limesurvey",
  url = "https://survey.example.org/index.php/admin/remotecontrol",
  username = Sys.getenv("LIMESURVEY_USER"),
  password = Sys.getenv("LIMESURVEY_PASSWORD")
)
```

Again, acquisition is only the first stage. Labels, missing codes,
matrix questions, and multi-response structures still require audit.

## 24. Connector safety checklist

For any online form source:

- never hard-code API tokens in the vignette;
- use environment variables or the backend’s credential store;
- archive a raw export when governance allows;
- record the collection/export date;
- preserve the questionnaire/form definition;
- document any transformations caused by API flattening;
- de-identify respondent information before sharing analytical
  artifacts.

## 25. Interactive application

The package exposes the same workflow through a Shiny application.

Create the application object without launching a browser:

``` r

app <- run_form_app(
  farmer_adoption,
  launch = FALSE
)
class(app)
#> [1] "shiny.appobj"
```

This is useful in validation because the Shiny object can be constructed
non-interactively.

## 26. Launch interactively

``` r

run_form_app(farmer_adoption)
```

The application can support teaching and exploratory analysis by
allowing users to select variables and inspect outputs without writing
every command initially.

## 27. Why final research should remain scriptable

A graphical interface makes exploration easier but can make analytical
history less visible. For a thesis or manuscript, translate final
choices into a script that records:

- variables;
- method;
- resampling counts;
- seeds;
- design definitions;
- recodes;
- supplementary/passive roles;
- report settings.

The app is a front end to the same grammar, not a replacement for
reproducible code.

## 28. Reporting advanced `interpret()` methods

Version 0.2.0 adds interpretation methods for new result classes such as
stratified association, ordinal association, multiple-response
inference, weight diagnostics, dimension description, ordered MCA, and
between-class MCA.

A typical pattern is:

``` r

set.seed(1310)
ord <- data.frame(
  concern = ordered(
    sample(c("low", "moderate", "high"), 90, TRUE),
    levels = c("low", "moderate", "high")
  ),
  adoption = ordered(
    sample(c("none", "partial", "full"), 90, TRUE),
    levels = c("none", "partial", "full")
  )
)

ord_result <- assoc_ordinal(ord, "concern", "adoption")
cat(paste(interpret(ord_result), collapse = "\n"))
#> Goodman-Kruskal gamma = -0.100 (-0.385 to 0.186).
#> Kendall tau-b = -0.064 (-0.249 to 0.120).
#> The linear-by-linear ordered association test has p = 0.435.
```

This keeps the reporting layer synchronized with the expanded analysis
API.

## 29. A reproducible reporting directory

A practical project structure might be:

``` text
project/
  raw/
    questionnaire_export_2026.csv
  metadata/
    questionnaire.pdf
    codebook.csv
  R/
    01_prepare.R
    02_audit.R
    03_analysis.R
    04_report.R
  derived/
    prepared_data.rds
    analysis_object.rds
  reports/
    analysis.html
    analysis.docx
  figures/
  session/
    sessionInfo.txt
```

The important property is separation: raw evidence, preparation code,
analytical objects, and final reports have different roles.

## 30. Save analytical objects before rendering

``` r

saveRDS(
  analysis,
  file = "derived/analysis_object.rds"
)

writeLines(
  capture.output(sessionInfo()),
  "session/sessionInfo.txt"
)
```

If document rendering fails later, the validated numerical object
remains available.

## 31. Complete reporting script

``` r

library(agriFormFlow)

data(farmer_adoption)
vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

# 1. Build analysis.
analysis <- form_analysis(
  farmer_adoption,
  outcome = "adoption",
  mca_variables = vars,
  mca_method = "adjusted",
  effect_B = 999,
  seed = 260822
)

# 2. Build specialized extras.
m <- mca_fit(
  farmer_adoption,
  active = vars,
  method = "indicator",
  nd = 3
)

stability <- mca_stability(
  farmer_adoption,
  active = vars,
  method = "indicator",
  B = 999,
  seed = 260822
)

# 3. Freeze the analytical object.
saveRDS(analysis, "derived/analysis_object.rds")

# 4. Generate human-readable outputs from the same object.
form_report(
  analysis,
  output_file = "reports/analysis.html",
  format = "html",
  title = "Agricultural questionnaire analysis",
  plots = TRUE,
  keep_md = TRUE,
  extras = list(mca_stability = stability)
)

form_report(
  analysis,
  output_file = "reports/analysis.docx",
  format = "docx",
  title = "Agricultural questionnaire analysis",
  plots = TRUE,
  extras = list(mca_stability = stability)
)

# 5. Preserve environment metadata.
writeLines(capture.output(sessionInfo()), "session/sessionInfo.txt")
```

### Bilingual interpretation and reporting (04A)

English remains the default. Set `language = "pt-BR"` for Brazilian
Portuguese narrative. The language setting never changes the fitted
geometry, contributions, uncertainty estimates or original variable
names. The technical column identifiers and backend messages remain
unchanged for reproducibility. A contribution measures the formation of
an axis; cos-squared measures the quality with which a point is
represented. Neither is a significance test. Descriptive v-tests and
eta-squared do not supply confirmatory evidence for axes selected on the
same data.

``` r

# Interpret a fit or its stored, filtered diagnostics.
d <- mca_diagnostics(m, axes = 1:2, top_n = 5)
report_text(d, language = "pt-BR", collapse = FALSE)
report_text(d, language = "en")

# The full ordinary spectrum is a separate diagnostic.
report_text(mca_inertia(m), language = "pt-BR")
# When curvature is scientifically relevant and the cloud is eligible:
report_text(form_arch(m, cloud = "categories"), language = "pt-BR")

form_report(analysis, "analysis_pt.md", language = "pt-BR",
  plots = FALSE, top_n = 5, adjusted_inertia = TRUE)
form_report(analysis, "tables_only.md", interpretation = FALSE,
  plots = FALSE, adjusted_inertia = FALSE)
```

Em português: as denominações de eixos são hipóteses de leitura; a
curvatura não confirma unidimensionalidade. Categorias raras não são
eliminadas automaticamente. Os valores-teste descritivos não estão
disponíveis para pesos desiguais. O relatório preserva as cautelas
metodológicas mesmo com `interpretation = FALSE`. A opção
`adjusted_inertia = FALSE` evita a SVD diagnóstica adicional. Os
rankings de indivíduos não são incluídos automaticamente no relatório
para reduzir exposição de identificadores. Isso não substitui uma
revisão de privacidade das demais tabelas.

## 32. Common mistakes

### 32.1 Editing numerical results manually in Word

Regenerate the report from R so numerical changes remain reproducible.

### 32.2 Treating deterministic interpretation as study-specific reasoning

The function can summarize an object, but only the researcher knows the
sampling frame, instrument validity, and causal design.

### 32.3 Hard-coding API credentials

Use environment variables or backend authentication stores.

### 32.4 Assuming a connector preserves every questionnaire semantic automatically

Audit labels, repeats, matrix items, and skip logic after import.

### 32.5 Using the Shiny app as the sole record of a final analysis

Recreate final selections in a script.

### 32.6 Reporting a figure without its numerical diagnostics

Plots communicate but should not replace the analytical object.

### 32.7 Rendering before saving the analytical result

Freeze validated objects so document-toolchain failures do not require
re-analysis.

## 33. Reporting checklist

Before releasing a report, verify:

the analysis object is saved;

report text matches numerical output;

figure captions identify what is displayed;

resampling seeds and counts are recorded;

advanced analyses are explicitly listed as extras rather than hidden;

connector credentials are absent from files;

raw-data provenance is documented;

respondent identifiers are protected;

final GUI choices have script equivalents;

package/session versions are archived;

Markdown intermediate is retained when useful for audit;

causal language matches the study design.

## 34. Reproducibility exercise: regenerate, do not patch

Suppose a reviewer asks that Cramer’s V confidence intervals use 4,999
rather than 999 bootstrap replicates. The reproducible response is to
modify the analysis script, regenerate the object, and rerender the
report. Manually replacing the interval in a Word document leaves
figures, prose, and archived objects inconsistent.

This is why the package treats the analytical object as the
authoritative source and the report as a rendered view.

## 35. Manuscript-output separation

For publication, maintain separate concepts for:

- **analytical truth:** R objects and numerical tables;
- **communication:** figures and prose;
- **journal formatting:** fonts, caption placement, Word styles, or PDF
  layout.

Changing journal formatting should never require recalculating the
statistical result. Conversely, changing an analytical option should
trigger regeneration of all dependent communication artifacts.

## 36. Connector provenance template

For data imported from an online system, record at least:

``` text
source_system: KoboToolbox
asset_or_form_id: <non-secret identifier>
export_date: 2026-08-22
api_backend: robotoolbox
raw_snapshot: archived according to governance policy
credentials: stored outside project source
flattening_notes: repeated groups described here
```

Do not record the secret token. The goal is to make acquisition
reproducible without exposing credentials.

## 37. Report review checklist before sharing

A collaborator-facing report should be reviewed for:

- consistent sample denominators across sections;
- clear distinction between raw and weighted estimates;
- effect sizes accompanying p-values;
- legends that define residual/contribution graphics;
- map interpretations supported by contribution/cos2 diagnostics;
- disclosure of synthetic versus empirical data;
- absence of API tokens or personally identifying information;
- package and session metadata archived separately.

## 38. Interface equivalence principle

If the Shiny application and scripted workflow are given the same data
and options, their underlying numerical result should be equivalent. Any
interface-specific transformation must be explicit. This principle can
be incorporated into regression testing by constructing the application
object without launching it and testing the shared helper functions
directly.

## 39. Report provenance as part of scientific provenance

A final report should be traceable not only to a data file but to a
specific analysis object and package version. A lightweight approach is
to include the report-generation date, package version, source-object
checksum or file name, and random seed policy in an appendix.

This is especially valuable when collaborators circulate edited Word
files. The edited document can then be distinguished from the
computational source that generated the tables and figures.

## 40. Accessibility and audience

Stakeholder reports and scientific manuscripts may need different
language, but they should share the same numerical objects. A
stakeholder version can explain “farms with similar questionnaire
profiles were grouped” while a methods appendix documents MCA dimensions
and Ward clustering. Simplifying language should not change the
statistical claim.

Similarly, color, interactivity, or dashboard layout should not become
the only carrier of meaning. Figures should use readable labels and
captions so that the result remains interpretable when printed or viewed
without interactive hover information.

## 41. Rebuilding after data revision

If one coding correction changes the prepared data, rerun audit,
analysis, and reports from the earliest affected step. Do not surgically
update only the table that appears to change. Downstream MCA
coordinates, bootstrap intervals, typologies, and report text can all
depend on the revised record.

## 42. Tables should expose denominators and analysis populations

A reporting interface should make it possible to tell how many
observations contributed to each result. This is especially important
when semantic missingness, survey domains, or multiselect questions
create different denominators across sections. A table that reports
percentages without the relevant denominator can be numerically correct
yet scientifically ambiguous.

## 43. Separate exploratory and confirmatory language

Automated text should not turn an exploratory MCA, typology, or residual
scan into confirmatory evidence. Keep verbs aligned with the method:
“suggested”, “characterized”, and “was associated with” are appropriate
descriptive formulations; “caused”, “improved”, or “predicted” require
designs and models that support those claims.

## 44. Reporting is part of the analytical contract

A report should make the path from data to claim inspectable. This means
naming the method, identifying the analysis population, exposing
uncertainty, and preserving enough metadata to regenerate the result.
Attractive formatting is valuable, but it is secondary to traceability.

For long projects, regenerate the complete report after any change to
preparation or analysis code. A partially hand-edited report can contain
internally inconsistent sample sizes, intervals, and figures even when
each individual number appears plausible.

## 45. Final interface reminder

Interactive exploration, Markdown, Word, HTML, and PDF should all remain
views of the same underlying analytical result. When two interfaces
appear to disagree, investigate the data, options, and object versions
before editing either output manually. Consistency is a reproducibility
property, not merely a formatting preference.

A reproducible interface should make those boundaries visible to both
analysts and readers, including denominators, method names, seeds, and
object versions.

## 46. Final perspective

Reproducible communication is the last analytical stage, not an
afterthought. The strongest workflow separates computation from
presentation while ensuring that every table, figure, and sentence can
be traced to a stored object.

The recommended sequence is:

**validated analysis object -\> deterministic numerical interpretation
-\> plots/tables -\> report rendering -\> optional interactive
exploration -\> archived session/provenance information.**

Connectors solve data acquisition, not data meaning. The Shiny
application solves interaction, not reproducibility. Report functions
solve presentation, not scientific judgment.

The final vignette turns inward and shows how the package itself is
validated: numerical identities, backend cross-checks, reproducible
resampling, survey-design checks, advanced MCA safeguards, full tests,
vignette rendering, and package-level build/check procedures.

## Publication tables and methodological notes

[`form_table()`](https://wep69.github.io/agriFormFlow/reference/form_table.md)
separates full-precision numerical data (`raw`) from a display-only copy
(`display`). Table identifiers and column identifiers are stable in
English and Brazilian Portuguese. Select specific tables and columns
before publication, and retain the complete analytical object for
reproducibility. Stored diagnostic filters are not reapplied. Individual
MCA diagnostics are private by default; explicit opt-in is needed.

``` r

f_pub <- ca_fit(matrix(c(30,10,12,28),2),backend="native")
t_pub <- form_table(f_pub,tables="eigen",language="pt-BR",digits=4)
t_pub$display$eigen
#>   dimension eigenvalue  percent cumulative
#> 1         1     0,2030 100,0000   100,0000
t_pub$raw$eigen
#>   dimension eigenvalue percent cumulative
#> 1         1  0.2030075     100        100
```

``` r

form_export_table(t_pub,"eigen.html")
form_export_table(t_pub,"eigen.tex")
# Optional dependencies
form_export_table(t_pub,"eigen.docx") # officer
form_export_table(t_pub,"eigen.xlsx") # openxlsx
# To include a preformatted table bundle in a report:
# form_report(analysis, "report.md", extras=list(publication=t_pub))
```

**Português brasileiro.** As tabelas preservam os valores numéricos
originais, enquanto a cópia de apresentação respeita o idioma, o número
de casas decimais e o separador escolhido. Valores pequenos são exibidos
em notação científica. A planilha utiliza células numéricas para valores
finitos e o separador decimal definido no Excel; valores não finitos são
registrados como ausentes. O objeto original permanece intacto. Os
arquivos Word contêm tabelas editáveis; as tabelas LaTeX são fragmentos
UTF-8. Para tabelas largas, selecione as colunas pertinentes ou ajuste a
orientação da página. As notas distinguem inércia, contribuição e
qualidade de representação, registram filtros e parâmetros disponíveis e
não substituem a avaliação dos pressupostos. A tradução não altera
identificadores técnicos nem mensagens dos motores.

### Interactive correspondence analysis / Análise de correspondência interativa

The interactive map uses the fitted coordinates, with tooltips for
coordinates, contribution and quality of representation. Point filters
change only the view, not the solution or its denominators. / Os filtros
alteram apenas a visualização, sem reajustar a análise ou modificar os
denominadores.

``` r

f <- ca_fit(matrix(c(30, 10, 12, 28), 2), backend = "native")
w <- form_plot_interactive(f, axes = 1, language = "pt-BR")
form_export_html(w, "map.html") # Requires Pandoc; embeds plotted values
p <- form_plot_interactive(f, axes = 1, interactive = FALSE)
form_export_figure(p, "map.png", dpi = 600)
b <- form_boot_metrics(f, B = 199, nd = 1, seed = 123)
form_plot_interactive(b, "uncertainty", axes = 1)
form_plot_interactive(b, "ranking", axes = 1)
```

For MCA, select `type = "3d"`, `axes = 1:3` and `cloud = "categories"`
only for ordinary unweighted indicator MCA satisfying the descriptive
third-axis criterion. Set `interactive = FALSE` for paired-axis panels.
The bootstrap regions represent conditional dispersion, not calibrated
confidence coverage.

No pacote,
[`run_form_app()`](https://wep69.github.io/agriFormFlow/reference/run_form_app.md)
disponibiliza a aba Interactive / Bootstrap. Selecione a análise e o
número de eixos na aba CA / MCA; escolha o tipo de gráfico, os eixos, os
filtros e o idioma na nova aba. Execute o bootstrap pelo botão
correspondente. Mudanças na análise ou nas configurações de reamostragem
invalidam os resultados anteriores. A exportação HTML autocontida requer
Pandoc local. Os arquivos HTML incorporam os valores exibidos; não
compartilhe coordenadas de respondentes sem verificar a autorização. A
interface não é uma ferramenta de anonimização.

The HTML widget supports hover, zoom, and legend toggles offline after
export; changing thresholds, axes or bootstrap modes is handled in
Shiny, which runs locally with installed dependencies. Offline operation
and rendering must be verified on the target machine.
