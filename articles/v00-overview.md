# agriFormFlow, From Agricultural Questionnaire to Reproducible Categorical Analysis

## 1. Why this tutorial exists

Agricultural questionnaires are often deceptively simple. A spreadsheet
may contain one row per farmer and one column per question, but the
statistical meaning of those columns can differ substantially. A
variable called `adoption` may be nominal, a five-point
management-frequency item may be ordinal, a checkbox question may create
several dependent binary indicators, a blank cell may mean either true
nonresponse or a legitimate skip, and an apparently ordinary survey may
have weights, strata, and clusters that alter both point estimates and
uncertainty.

`agriFormFlow` is designed for this setting. It provides a guided
workflow for questionnaires, farm surveys, extension studies, adoption
assessments, structured field forms, and related categorical or mixed
survey data in agricultural sciences. The package is deliberately not a
general-purpose modeling framework. Its purpose is narrower: preserve
questionnaire semantics, diagnose data structure, describe categorical
evidence, perform defensible association analysis, use correspondence
geometry when several categories must be studied jointly, respect
complex sampling when it exists, and convert the result into auditable
scientific output.

That philosophy parallels the broader categorical-data principle that
the sampling design and the scale of the variables determine what
inferential procedures are defensible ([Agresti
2018](#ref-agresti2018)). For geometric methods, interpretation must
follow the geometry actually fitted rather than a visual story imposed
after the map is drawn ([Greenacre 2017](#ref-greenacre2017); [Le Roux
and Rouanet 2010](#ref-lerouxRouanet2010)). For complex surveys,
treating observations as if they arose from simple random sampling can
invalidate standard errors and tests ([Lumley 2004](#ref-lumley2004);
[Rao and Scott 1981](#ref-raoScott1981)).

The central rule of this tutorial is therefore:

> **Preserve the meaning of the questionnaire first. Describe the data
> second. Choose the inferential or geometric method third. Interpret
> only after checking the assumptions and the design.**

The bundled datasets are synthetic teaching data. They are useful for
demonstrating software behavior and analysis logic, but they are not
empirical evidence about a real agricultural population.

## 2. Learning objectives

After completing this vignette, the reader should be able to:

1.  distinguish questionnaire semantics from spreadsheet storage type;
2.  build an explicit data dictionary and retain provenance information;
3.  recognize semantic missing values, multiple-response items, Likert
    blocks, survey weights, and mixed qualitative/quantitative
    structures;
4.  use
    [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
    to organize an analysis without treating automation as a substitute
    for scientific judgment;
5.  perform a transparent two-way categorical analysis using tables,
    tests, residuals, effect sizes, and uncertainty;
6.  understand when ordinary chi-squared inference is inappropriate
    because of sparse counts, pairing, stratification, ordinality,
    multiple responses, or complex sampling;
7.  fit and diagnose CA and MCA while separating contribution from
    representation quality;
8.  recognize when ordered MCA, between-class MCA, FAMD/PCAmix, MFA, or
    exploratory typologies are natural extensions;
9.  create reproducible textual and graphical outputs; and
10. identify which focused vignette should be read next for a specific
    research question.

## 3. The package in one map

The 55 exported functions are organized around a small number of
scientific decisions rather than 55 unrelated commands.

| Stage | Scientific question | Representative functions |
|----|----|----|
| Data semantics | What does each field mean? | [`form_data()`](https://wep69.github.io/agriFormFlow/reference/form_data.md), [`form_dictionary()`](https://wep69.github.io/agriFormFlow/reference/form_dictionary.md), [`form_import()`](https://wep69.github.io/agriFormFlow/reference/form_import.md), [`form_prepare()`](https://wep69.github.io/agriFormFlow/reference/form_prepare.md), [`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md) |
| Audit and planning | Is the form analysis-ready? | [`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md), [`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md), [`form_schema_diff()`](https://wep69.github.io/agriFormFlow/reference/form_schema_diff.md), [`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md) |
| Descriptive summaries | What was observed before testing? | [`form_summary()`](https://wep69.github.io/agriFormFlow/reference/form_summary.md), [`form_multiselect()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect.md), [`form_likert()`](https://wep69.github.io/agriFormFlow/reference/form_likert.md) |
| Two-way categorical inference | Are two variables associated, and how? | [`assoc_table()`](https://wep69.github.io/agriFormFlow/reference/assoc_table.md), [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md), [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md), [`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md) |
| Special categorical structures | Is the table ordinal, paired, stratified, or multiple-response? | [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md), [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md), [`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md), [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md) |
| Multiway structure | Is dependence more complex than a two-way table? | [`assoc_loglinear()`](https://wep69.github.io/agriFormFlow/reference/assoc_loglinear.md), [`assoc_matrix()`](https://wep69.github.io/agriFormFlow/reference/assoc_matrix.md), [`drill_down()`](https://wep69.github.io/agriFormFlow/reference/drill_down.md) |
| Complex survey design | Do weights, strata, PSUs, calibration, or domains matter? | [`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md), [`form_survey_summary()`](https://wep69.github.io/agriFormFlow/reference/form_survey_summary.md), [`form_survey_calibrate()`](https://wep69.github.io/agriFormFlow/reference/form_survey_calibrate.md), [`form_weight_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/form_weight_diagnostics.md), [`form_domain()`](https://wep69.github.io/agriFormFlow/reference/form_domain.md), [`form_replicate_design()`](https://wep69.github.io/agriFormFlow/reference/form_replicate_design.md) |
| Correspondence analysis | How are rows and columns geometrically related? | [`ca_fit()`](https://wep69.github.io/agriFormFlow/reference/ca_fit.md), [`ca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/ca_diagnostics.md), [`ca_permute()`](https://wep69.github.io/agriFormFlow/reference/ca_permute.md), [`ca_stability()`](https://wep69.github.io/agriFormFlow/reference/ca_stability.md), [`subset_ca()`](https://wep69.github.io/agriFormFlow/reference/subset_ca.md) |
| Multiple correspondence analysis | How do several categorical variables structure respondents? | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md), [`mca_diagnostics()`](https://wep69.github.io/agriFormFlow/reference/mca_diagnostics.md), [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md), [`mca_permute()`](https://wep69.github.io/agriFormFlow/reference/mca_permute.md), [`mca_stability()`](https://wep69.github.io/agriFormFlow/reference/mca_stability.md) |
| Advanced MCA | Does order or a predefined group structure matter? | [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md), [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md) |
| Mixed data | Are qualitative and quantitative variables analyzed jointly? | [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md), [`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md) |
| Typologies | Is exploratory grouping scientifically useful? | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) |
| Communication | How do I make the analysis auditable? | [`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md), [`report_text()`](https://wep69.github.io/agriFormFlow/reference/report_text.md), [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md), [`autoplot_form()`](https://wep69.github.io/agriFormFlow/reference/autoplot_form.md), [`run_form_app()`](https://wep69.github.io/agriFormFlow/reference/run_form_app.md) |
| Integrated workflow | Can the main steps be orchestrated reproducibly? | [`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md) |

This map is intentionally sequential. A user should not begin with MCA
simply because the map is attractive, or with clustering simply because
stakeholder segmentation is desirable. Dimensional methods and
typologies become interpretable only after coding, nonresponse, rare
categories, and the substantive question have been considered.

## 4. Teaching datasets

The package provides several frozen synthetic datasets that represent
recurring agricultural-survey structures.

``` r

data(farmer_adoption)
data(soil_practices)
data(mixed_farm_survey)
data(weighted_extension)
data(missing_questionnaire)

list(
  farmer_adoption = dim(farmer_adoption),
  soil_practices = dim(soil_practices),
  mixed_farm_survey = dim(mixed_farm_survey),
  weighted_extension = dim(weighted_extension),
  missing_questionnaire = dim(missing_questionnaire)
)
#> $farmer_adoption
#> [1] 240   8
#> 
#> $soil_practices
#> [1] 220   7
#> 
#> $mixed_farm_survey
#> [1] 200   9
#> 
#> $weighted_extension
#> [1] 360   8
#> 
#> $missing_questionnaire
#> [1] 180   5
```

| Dataset | Teaching problem | Typical methods |
|----|----|----|
| `farmer_adoption` | Technology adoption, region, farm size, extension, soil testing and irrigation | association, MCA, typology, integrated workflow |
| `soil_practices` | Management practices and fertilizer planning | contingency tables, effects, residuals |
| `mixed_farm_survey` | Qualitative and quantitative farm descriptors | FAMD/PCAmix, MFA |
| `weighted_extension` | Unequal weights, strata and PSUs | survey-aware summaries, Rao-Scott inference, calibration, domains |
| `missing_questionnaire` | Semantic missingness and incomplete categorical blocks | missing-value handling, passive categories, MCA imputation |

A useful teaching habit is to inspect both
[`str()`](https://rdrr.io/r/utils/str.html) and a package summary before
fitting anything.

``` r

str(farmer_adoption)
#> 'data.frame':    240 obs. of  8 variables:
#>  $ region    : Factor w/ 3 levels "Coastal zone",..: 1 3 2 1 2 3 1 2 2 2 ...
#>  $ farm_size : Ord.factor w/ 3 levels "small"<"medium"<..: 1 2 2 2 1 2 2 1 1 1 ...
#>  $ extension : Factor w/ 4 levels "cooperative",..: 2 2 1 2 3 3 4 4 1 2 ...
#>  $ adoption  : Factor w/ 2 levels "no","yes": 2 1 2 2 2 1 2 2 2 1 ...
#>  $ soil_test : Factor w/ 2 levels "no","yes": 2 1 2 1 1 1 2 2 1 2 ...
#>  $ irrigation: Factor w/ 3 levels "drip","rainfed",..: 2 2 3 3 2 3 3 3 3 1 ...
#>  $ area_ha   : num  27.2 20.9 2.7 13.5 18.3 4.8 6.8 5.4 8.6 8 ...
#>  $ yield_t_ha: num  4.2 3.8 4.75 5.21 4.95 4.15 5.19 4.12 2.99 4.18 ...
form_summary(
  farmer_adoption,
  variables = c("region", "farm_size", "extension", "adoption", "area_ha")
)
#> Categorical summary
#>   variable     category   n proportion  conf_low conf_high
#>     region Coastal zone  71  0.2958333 0.2380897 0.3535769
#>     region     Highland  94  0.3916667 0.3299117 0.4534216
#>     region     Interior  75  0.3125000 0.2538587 0.3711413
#>  farm_size        small 129  0.5375000 0.4744206 0.6005794
#>  farm_size       medium  72  0.3000000 0.2420235 0.3579765
#>  farm_size        large  39  0.1625000 0.1158274 0.2091726
#>  extension  cooperative  54  0.2250000 0.1721695 0.2778305
#>  extension         none  49  0.2041667 0.1531695 0.2551638
#>  extension      private  50  0.2083333 0.1569535 0.2597132
#>  extension       public  87  0.3625000 0.3016814 0.4233186
#>   adoption           no 110  0.4583333 0.3952958 0.5213709
#>   adoption          yes 130  0.5416667 0.4786291 0.6047042
#> 
#> Quantitative summary
#>  variable   n    mean      sd median    q1     q3 min  max
#>   area_ha 240 16.2725 14.2952  12.05 7.175 19.825 1.2 93.2
```

The first output describes storage classes. The second describes the
observed distributions in the form expected by `agriFormFlow`. Neither,
by itself, proves that the coding is scientifically correct. A numeric
column containing codes `1`, `2`, and `3` might actually be nominal; a
character column containing `Never`, `Sometimes`, and `Always` may be
ordinal. The questionnaire or dictionary remains the authoritative
source.

## 5. Start with capabilities and a reproducible data object

Optional engines are deliberately kept optional so that the package can
remain lightweight while integrating established implementations.

``` r

form_capabilities()
#>                           feature       backend available
#> 1               CA/MCA/JCA/subset            ca      TRUE
#> 2                        FAMD/MFA    FactoMineR      TRUE
#> 3      specific/between-class MCA      GDAtools      TRUE
#> 4                     ordered MCA   MCAvariants      TRUE
#> 5     multiple-response inference          MRCV      TRUE
#> 6  stratified/ordinal association     DescTools      TRUE
#> 7            categorical graphics           vcd      TRUE
#> 8                 complex surveys        survey      TRUE
#> 9                  MCA imputation       missMDA      TRUE
#> 10              permutation tests          coin      TRUE
#> 11                   effect sizes    effectsize      TRUE
#> 12                   CA bootstrap     cabootcrs      TRUE
#> 13 mixed categorical/quantitative    PCAmixdata      TRUE
#> 14              scale reliability         psych      TRUE
#> 15                  Google Sheets googlesheets4      TRUE
#> 16                      Qualtrics     qualtRics      TRUE
#> 17                         REDCap       REDCapR      TRUE
#> 18                    ODK Central         ruODK      TRUE
#> 19                    KoboToolbox   robotoolbox     FALSE
#> 20                     LimeSurvey      limonaid      TRUE
#> 21                interactive app         shiny      TRUE
#> 22             interactive tables            DT      TRUE
#> 23                categorical PCA          Gifi      TRUE
#> 24           interactive graphics        plotly      TRUE
#> 25             HTML widget export   htmlwidgets      TRUE
#> 26      sparse indicator spectrum        Matrix      TRUE
#> 27       nonprobability inference    nonprobsvy      TRUE
```

The output helps diagnose whether optional backends such as `survey`,
`ca`, `FactoMineR`, `GDAtools`, `MRCV`, `MCAvariants`, or `missMDA` are
available on the current computer.

A metadata-aware object can be constructed explicitly:

``` r

questions <- c(
  region = "Production region",
  farm_size = "Farm-size category",
  extension = "Received technical assistance",
  adoption = "Technology-adoption category",
  soil_test = "Uses soil testing",
  irrigation = "Irrigation system"
)

fd <- form_data(
  farmer_adoption,
  dictionary = form_dictionary(farmer_adoption, questions = questions),
  provenance = list(
    source = "agriFormFlow synthetic teaching data",
    purpose = "overview vignette"
  )
)
fd
#> $data
#>           region farm_size   extension adoption soil_test irrigation area_ha
#> 1   Coastal zone     small        none      yes       yes    rainfed    27.2
#> 2       Interior    medium        none       no        no    rainfed    20.9
#> 3       Highland    medium cooperative      yes       yes  sprinkler     2.7
#> 4   Coastal zone    medium        none      yes        no  sprinkler    13.5
#> 5       Highland     small     private      yes        no    rainfed    18.3
#> 6       Interior    medium     private       no        no  sprinkler     4.8
#> 7   Coastal zone    medium      public      yes       yes  sprinkler     6.8
#> 8       Highland     small      public      yes       yes  sprinkler     5.4
#> 9       Highland     small cooperative      yes        no  sprinkler     8.6
#> 10      Highland     small        none       no       yes       drip     8.0
#> 11      Interior    medium     private      yes       yes    rainfed     5.1
#> 12      Interior     small      public      yes       yes       drip    15.1
#> 13      Highland     small        none       no        no    rainfed     9.1
#> 14  Coastal zone     small        none       no       yes    rainfed    51.8
#> 15      Highland     small     private       no       yes    rainfed    27.5
#> 16      Interior     small     private       no       yes  sprinkler    10.1
#> 17  Coastal zone     large cooperative      yes       yes  sprinkler     8.6
#> 18      Highland     small        none       no        no    rainfed    10.5
#> 19  Coastal zone    medium        none       no       yes       drip    27.7
#> 20      Highland     large      public      yes       yes  sprinkler    16.6
#> 21      Highland    medium      public      yes       yes  sprinkler     4.1
#> 22      Interior     small     private       no       yes    rainfed     9.0
#> 23      Highland     small      public       no       yes    rainfed     7.0
#> 24      Interior     small     private       no        no    rainfed    14.6
#> 25      Highland    medium      public      yes        no    rainfed     5.9
#> 26      Interior    medium      public       no        no  sprinkler     8.2
#> 27      Highland     large     private      yes       yes       drip     4.7
#> 28      Highland    medium        none       no        no    rainfed     7.8
#> 29      Interior     small        none      yes        no    rainfed    17.9
#> 30      Interior     small      public      yes       yes  sprinkler     8.5
#> 31      Interior     large cooperative       no       yes  sprinkler    15.3
#> 32      Highland     small cooperative       no       yes    rainfed    17.9
#> 33      Highland     small      public      yes       yes  sprinkler    28.7
#> 34      Interior     small        none      yes        no    rainfed    10.7
#> 35      Highland     small     private      yes       yes       drip    15.7
#> 36      Highland     small      public      yes       yes  sprinkler    19.5
#> 37  Coastal zone     large      public       no       yes  sprinkler     9.6
#> 38      Highland     small     private       no       yes    rainfed     4.9
#> 39  Coastal zone     small      public      yes       yes  sprinkler    37.6
#> 40  Coastal zone    medium cooperative      yes       yes    rainfed    24.1
#> 41      Interior    medium      public      yes       yes  sprinkler     6.7
#> 42  Coastal zone     small      public      yes       yes    rainfed     8.4
#> 43      Interior     small        none       no       yes  sprinkler    43.6
#> 44      Interior    medium     private       no       yes  sprinkler     3.7
#> 45      Interior     small     private       no       yes       drip    20.0
#> 46      Highland     small     private       no       yes       drip     5.8
#> 47      Interior     small     private      yes       yes    rainfed    16.4
#> 48  Coastal zone     small        none       no        no    rainfed    15.5
#> 49  Coastal zone    medium      public      yes       yes    rainfed    25.8
#> 50  Coastal zone     small      public      yes       yes       drip     9.6
#> 51      Interior     small      public       no       yes    rainfed    10.7
#> 52  Coastal zone     large      public       no       yes    rainfed    19.8
#> 53      Highland     small     private       no       yes    rainfed    14.7
#> 54      Highland     small        none      yes        no    rainfed    15.2
#> 55  Coastal zone     small     private       no        no    rainfed     5.9
#> 56      Highland     small        none       no       yes    rainfed     4.7
#> 57  Coastal zone    medium      public       no       yes    rainfed    15.9
#> 58      Highland    medium        none      yes        no    rainfed    52.2
#> 59      Highland     small        none      yes       yes  sprinkler     4.7
#> 60      Highland     small     private      yes       yes  sprinkler    53.0
#> 61      Interior     small     private       no       yes       drip    18.3
#> 62      Interior     small      public       no        no       drip    10.8
#> 63      Highland     large     private      yes       yes       drip    23.7
#> 64      Interior     small      public      yes       yes    rainfed    27.1
#> 65      Highland     small     private      yes        no    rainfed    12.5
#> 66  Coastal zone     small      public      yes       yes  sprinkler     8.0
#> 67      Highland    medium     private       no       yes    rainfed     9.3
#> 68      Highland     large cooperative      yes       yes  sprinkler    14.9
#> 69  Coastal zone     small cooperative      yes       yes    rainfed    83.6
#> 70  Coastal zone     small      public       no       yes    rainfed    21.3
#> 71      Interior     small cooperative      yes       yes    rainfed    36.6
#> 72      Interior     small        none       no        no    rainfed     6.3
#> 73      Highland     large cooperative       no        no    rainfed     5.2
#> 74      Interior     small      public      yes        no    rainfed    30.9
#> 75      Interior     small      public       no       yes    rainfed    16.2
#> 76  Coastal zone    medium      public       no       yes    rainfed    18.3
#> 77  Coastal zone     small cooperative       no        no    rainfed    21.0
#> 78  Coastal zone     small     private       no        no  sprinkler    34.2
#> 79  Coastal zone     large cooperative       no       yes    rainfed    46.1
#> 80      Interior     small      public       no       yes  sprinkler    20.3
#> 81      Highland    medium      public      yes       yes    rainfed    13.2
#> 82  Coastal zone     small      public      yes       yes    rainfed     7.2
#> 83      Interior     small      public       no       yes       drip     2.1
#> 84      Interior     small cooperative       no       yes  sprinkler     3.7
#> 85      Interior     small        none       no        no    rainfed     6.6
#> 86  Coastal zone    medium cooperative       no       yes       drip     5.7
#> 87      Highland     small      public      yes       yes    rainfed     5.2
#> 88  Coastal zone     small      public      yes       yes    rainfed     6.7
#> 89      Interior    medium      public      yes       yes    rainfed    13.5
#> 90      Highland    medium        none      yes        no       drip     8.4
#> 91      Highland     small      public      yes       yes  sprinkler    60.4
#> 92      Interior    medium        none       no        no       drip    28.8
#> 93      Interior     small cooperative       no        no  sprinkler    17.8
#> 94      Interior    medium cooperative       no       yes    rainfed    16.7
#> 95  Coastal zone    medium cooperative       no       yes    rainfed    10.8
#> 96      Highland     small      public       no       yes    rainfed    12.4
#> 97      Highland    medium      public      yes       yes  sprinkler     3.6
#> 98      Interior     small     private      yes       yes       drip    11.2
#> 99      Highland     large      public      yes       yes       drip    16.0
#> 100     Highland     large cooperative       no       yes  sprinkler    45.1
#> 101     Interior     small        none      yes        no    rainfed     7.1
#> 102 Coastal zone     small      public      yes       yes    rainfed    21.6
#> 103     Interior     small      public      yes       yes    rainfed    44.4
#> 104     Highland     small        none      yes        no       drip     5.3
#> 105     Interior     large        none      yes       yes    rainfed    22.4
#> 106     Highland     large      public      yes       yes    rainfed    17.9
#> 107     Highland    medium     private      yes        no    rainfed     6.9
#> 108 Coastal zone    medium cooperative      yes       yes  sprinkler    10.4
#> 109     Interior    medium cooperative       no       yes  sprinkler     8.7
#> 110     Highland     small cooperative       no       yes       drip    13.7
#> 111 Coastal zone     large     private      yes       yes    rainfed    28.1
#> 112     Interior    medium      public      yes       yes       drip    23.4
#> 113     Interior     small      public       no        no       drip     3.9
#> 114     Highland    medium cooperative       no        no  sprinkler     3.7
#> 115     Interior    medium cooperative       no       yes       drip    10.0
#> 116     Highland    medium cooperative       no        no  sprinkler    12.7
#> 117     Highland     small     private      yes        no       drip    74.9
#> 118 Coastal zone     small        none      yes       yes    rainfed    15.8
#> 119     Highland     small      public      yes       yes    rainfed    11.9
#> 120     Interior     small        none       no       yes    rainfed     9.6
#> 121     Interior    medium      public      yes       yes    rainfed    10.8
#> 122     Highland     small      public       no       yes    rainfed    19.7
#> 123     Highland     small cooperative      yes       yes  sprinkler    27.2
#> 124 Coastal zone    medium      public       no        no    rainfed    19.5
#> 125     Highland     small cooperative      yes       yes  sprinkler    93.2
#> 126 Coastal zone     small        none      yes        no  sprinkler     4.8
#> 127 Coastal zone    medium cooperative       no        no       drip    78.6
#> 128     Highland    medium      public       no       yes    rainfed    35.4
#> 129     Interior     small cooperative      yes       yes    rainfed     9.6
#> 130     Interior     small      public      yes       yes    rainfed    10.8
#> 131 Coastal zone     small      public      yes       yes    rainfed    15.3
#> 132     Interior    medium        none      yes        no  sprinkler     4.3
#> 133     Interior     small      public       no       yes    rainfed    20.5
#> 134     Highland    medium cooperative      yes        no       drip     6.1
#> 135 Coastal zone     small        none       no        no    rainfed    10.6
#> 136 Coastal zone     large      public      yes       yes  sprinkler    11.2
#> 137     Highland     small      public       no       yes    rainfed    25.3
#> 138     Interior     small cooperative      yes       yes       drip    21.0
#> 139     Interior    medium     private      yes       yes       drip     1.4
#> 140 Coastal zone    medium      public       no       yes  sprinkler    10.3
#> 141     Highland     small        none      yes        no  sprinkler    27.4
#> 142 Coastal zone     small      public       no       yes       drip    15.5
#> 143 Coastal zone     large      public      yes        no  sprinkler    14.2
#> 144     Interior     large cooperative      yes       yes    rainfed    11.4
#> 145     Highland     small     private      yes       yes    rainfed     6.7
#> 146     Highland    medium     private       no        no    rainfed     2.1
#> 147 Coastal zone     small cooperative      yes       yes    rainfed     8.1
#> 148     Interior     small     private       no       yes    rainfed     9.2
#> 149 Coastal zone     large     private      yes       yes    rainfed     8.4
#> 150     Interior     small     private      yes       yes    rainfed    11.3
#> 151     Interior     small      public       no       yes  sprinkler    16.4
#> 152     Highland     large      public      yes       yes    rainfed    15.8
#> 153 Coastal zone     small     private       no        no       drip     8.0
#> 154     Interior     large     private      yes       yes  sprinkler    12.8
#> 155     Interior     small     private      yes       yes       drip     4.2
#> 156     Highland    medium     private      yes       yes  sprinkler    11.8
#> 157 Coastal zone     small      public      yes        no  sprinkler    17.4
#> 158     Highland     large      public      yes       yes       drip     7.4
#> 159 Coastal zone    medium        none       no        no    rainfed     6.6
#> 160     Highland    medium cooperative      yes       yes    rainfed    10.8
#> 161     Interior     large     private      yes       yes       drip     5.4
#> 162 Coastal zone    medium        none      yes       yes       drip    21.7
#> 163     Highland    medium      public      yes       yes    rainfed    18.6
#> 164 Coastal zone     large cooperative      yes       yes    rainfed    11.2
#> 165     Highland     small     private       no       yes       drip    15.2
#> 166 Coastal zone    medium cooperative      yes        no       drip    18.2
#> 167     Highland     large        none       no       yes  sprinkler    12.1
#> 168     Interior     small      public       no       yes  sprinkler     7.2
#> 169     Interior    medium cooperative      yes       yes    rainfed    21.4
#> 170     Highland     small      public       no        no    rainfed     6.9
#> 171     Interior     small     private      yes       yes       drip     4.8
#> 172     Interior    medium      public      yes       yes    rainfed    30.5
#> 173 Coastal zone     large        none       no       yes    rainfed     4.7
#> 174     Highland     large cooperative       no       yes  sprinkler    69.5
#> 175     Highland    medium cooperative      yes       yes    rainfed     6.8
#> 176     Highland    medium        none      yes       yes  sprinkler    16.6
#> 177 Coastal zone    medium      public      yes       yes    rainfed     1.2
#> 178 Coastal zone     small cooperative       no       yes  sprinkler    11.1
#> 179 Coastal zone     small cooperative      yes       yes  sprinkler    15.7
#> 180 Coastal zone    medium        none       no        no  sprinkler    26.2
#> 181     Highland     small      public       no       yes    rainfed     4.0
#> 182     Highland    medium cooperative      yes       yes    rainfed    10.8
#> 183 Coastal zone     small     private      yes       yes       drip    25.5
#> 184     Interior     large        none       no       yes  sprinkler    16.9
#> 185     Highland     small cooperative      yes       yes    rainfed     2.4
#> 186 Coastal zone     large cooperative      yes       yes       drip     9.8
#> 187 Coastal zone    medium      public       no        no    rainfed     9.1
#> 188     Highland     large cooperative      yes        no       drip    17.2
#> 189     Interior     small      public      yes       yes    rainfed    13.3
#> 190     Interior    medium        none      yes       yes  sprinkler     7.7
#> 191     Interior     large      public       no       yes    rainfed     1.7
#> 192 Coastal zone     large cooperative      yes        no    rainfed    13.2
#> 193 Coastal zone     large cooperative      yes       yes    rainfed    36.7
#> 194     Highland     small cooperative       no       yes    rainfed     5.7
#> 195     Highland    medium      public       no       yes  sprinkler     4.2
#> 196     Interior     small     private      yes        no    rainfed     9.0
#> 197 Coastal zone    medium        none      yes        no    rainfed     9.3
#> 198 Coastal zone     small      public      yes       yes    rainfed     5.9
#> 199 Coastal zone     small        none      yes        no    rainfed    21.5
#> 200     Highland     small     private       no       yes  sprinkler    15.0
#> 201     Highland     small        none      yes       yes    rainfed     3.1
#> 202     Highland     small      public       no        no    rainfed    24.8
#> 203     Highland     small     private       no        no    rainfed    27.5
#> 204 Coastal zone     small        none       no        no    rainfed    27.7
#> 205 Coastal zone     small      public       no       yes  sprinkler     6.9
#> 206 Coastal zone     small      public       no       yes    rainfed     6.9
#> 207     Interior     small cooperative       no       yes    rainfed    18.5
#> 208     Interior     small cooperative      yes       yes    rainfed     6.1
#> 209     Highland    medium      public       no        no  sprinkler     9.7
#> 210     Highland     small      public      yes       yes  sprinkler    17.4
#> 211     Highland    medium      public       no       yes    rainfed    12.0
#> 212     Highland     large cooperative       no        no  sprinkler    13.5
#> 213     Interior     small     private       no        no    rainfed     6.8
#> 214     Interior    medium        none      yes       yes    rainfed     9.4
#> 215     Highland     small     private      yes        no    rainfed    27.0
#> 216     Highland     small      public      yes       yes    rainfed     3.9
#> 217     Highland    medium      public       no        no    rainfed    15.7
#> 218 Coastal zone     small        none       no       yes    rainfed    19.9
#> 219     Highland    medium     private      yes       yes    rainfed     5.7
#> 220     Interior     small cooperative      yes       yes    rainfed    17.6
#> 221     Highland     small        none      yes       yes    rainfed     9.2
#> 222     Highland     small        none       no        no  sprinkler    10.2
#> 223     Highland     small        none       no        no  sprinkler     8.7
#> 224     Interior     small        none       no        no    rainfed    23.8
#> 225     Highland     large cooperative      yes       yes    rainfed     5.8
#> 226 Coastal zone    medium      public      yes        no  sprinkler    68.0
#> 227     Interior     large      public      yes       yes  sprinkler     7.4
#> 228 Coastal zone    medium cooperative       no       yes  sprinkler    13.9
#> 229     Highland     large     private      yes       yes       drip    11.1
#> 230     Interior    medium      public      yes       yes    rainfed    29.1
#> 231     Interior     small        none       no        no    rainfed    33.2
#> 232     Highland    medium cooperative       no        no    rainfed    26.5
#> 233 Coastal zone     small      public       no       yes       drip     9.7
#> 234     Highland     large     private       no       yes    rainfed    28.6
#> 235     Highland    medium     private       no       yes    rainfed    15.8
#> 236 Coastal zone    medium      public      yes       yes    rainfed    24.8
#> 237 Coastal zone     small      public       no        no    rainfed    13.5
#> 238 Coastal zone    medium     private      yes       yes    rainfed     5.5
#> 239     Interior     small      public       no        no    rainfed     5.4
#> 240     Highland     large      public      yes       yes  sprinkler    15.7
#>     yield_t_ha
#> 1         4.20
#> 2         3.80
#> 3         4.75
#> 4         5.21
#> 5         4.95
#> 6         4.15
#> 7         5.19
#> 8         4.12
#> 9         2.99
#> 10        4.18
#> 11        4.89
#> 12        4.27
#> 13        2.39
#> 14        4.41
#> 15        1.71
#> 16        4.22
#> 17        3.18
#> 18        2.60
#> 19        3.54
#> 20        3.68
#> 21        3.19
#> 22        4.91
#> 23        3.76
#> 24        4.18
#> 25        3.49
#> 26        3.20
#> 27        3.86
#> 28        3.43
#> 29        3.32
#> 30        4.98
#> 31        4.30
#> 32        3.17
#> 33        3.67
#> 34        3.00
#> 35        3.79
#> 36        5.11
#> 37        3.55
#> 38        3.18
#> 39        4.67
#> 40        3.72
#> 41        3.68
#> 42        4.21
#> 43        4.04
#> 44        4.30
#> 45        3.80
#> 46        2.86
#> 47        3.75
#> 48        2.16
#> 49        4.12
#> 50        4.08
#> 51        3.10
#> 52        2.28
#> 53        4.01
#> 54        4.25
#> 55        3.07
#> 56        3.92
#> 57        5.33
#> 58        4.36
#> 59        5.03
#> 60        3.66
#> 61        3.70
#> 62        3.43
#> 63        4.94
#> 64        3.89
#> 65        2.77
#> 66        5.03
#> 67        3.30
#> 68        4.13
#> 69        4.84
#> 70        4.00
#> 71        3.55
#> 72        4.01
#> 73        3.59
#> 74        5.08
#> 75        3.63
#> 76        3.80
#> 77        4.10
#> 78        3.43
#> 79        2.89
#> 80        3.76
#> 81        4.55
#> 82        5.19
#> 83        4.29
#> 84        3.30
#> 85        2.61
#> 86        3.68
#> 87        5.21
#> 88        4.15
#> 89        5.51
#> 90        4.56
#> 91        3.75
#> 92        3.91
#> 93        3.47
#> 94        4.10
#> 95        4.30
#> 96        3.29
#> 97        3.86
#> 98        5.68
#> 99        4.81
#> 100       3.46
#> 101       3.60
#> 102       5.12
#> 103       2.88
#> 104       5.18
#> 105       3.70
#> 106       5.38
#> 107       2.78
#> 108       5.45
#> 109       2.82
#> 110       4.25
#> 111       4.24
#> 112       3.82
#> 113       3.02
#> 114       2.91
#> 115       3.49
#> 116       3.49
#> 117       3.93
#> 118       3.92
#> 119       4.39
#> 120       2.61
#> 121       5.15
#> 122       4.03
#> 123       4.54
#> 124       4.33
#> 125       3.63
#> 126       3.51
#> 127       4.12
#> 128       2.88
#> 129       3.35
#> 130       4.08
#> 131       4.68
#> 132       3.05
#> 133       4.27
#> 134       3.79
#> 135       3.42
#> 136       3.83
#> 137       2.77
#> 138       3.95
#> 139       4.90
#> 140       2.89
#> 141       3.35
#> 142       3.02
#> 143       4.16
#> 144       4.67
#> 145       3.93
#> 146       3.80
#> 147       5.00
#> 148       3.67
#> 149       4.30
#> 150       3.73
#> 151       3.41
#> 152       3.63
#> 153       3.59
#> 154       5.34
#> 155       4.64
#> 156       5.02
#> 157       3.73
#> 158       4.06
#> 159       3.47
#> 160       3.57
#> 161       4.50
#> 162       4.48
#> 163       4.97
#> 164       3.99
#> 165       2.71
#> 166       3.35
#> 167       4.06
#> 168       3.73
#> 169       4.36
#> 170       2.39
#> 171       5.03
#> 172       5.27
#> 173       3.41
#> 174       2.88
#> 175       4.13
#> 176       2.19
#> 177       3.84
#> 178       4.54
#> 179       4.13
#> 180       3.90
#> 181       3.54
#> 182       4.28
#> 183       4.86
#> 184       3.74
#> 185       5.38
#> 186       4.99
#> 187       1.42
#> 188       3.74
#> 189       3.70
#> 190       4.53
#> 191       4.04
#> 192       3.27
#> 193       3.80
#> 194       2.98
#> 195       4.52
#> 196       3.70
#> 197       4.23
#> 198       4.32
#> 199       4.25
#> 200       3.26
#> 201       4.52
#> 202       4.09
#> 203       4.12
#> 204       2.76
#> 205       3.11
#> 206       4.71
#> 207       2.83
#> 208       4.32
#> 209       2.67
#> 210       4.16
#> 211       2.21
#> 212       2.91
#> 213       4.23
#> 214       5.51
#> 215       3.96
#> 216       3.96
#> 217       4.25
#> 218       3.15
#> 219       3.16
#> 220       3.72
#> 221       4.09
#> 222       3.68
#> 223       3.75
#> 224       3.11
#> 225       4.40
#> 226       4.59
#> 227       3.11
#> 228       4.09
#> 229       4.49
#> 230       3.84
#> 231       3.34
#> 232       3.39
#> 233       4.30
#> 234       2.64
#> 235       2.52
#> 236       5.06
#> 237       3.51
#> 238       3.80
#> 239       4.46
#> 240       4.13
#> 
#> $dictionary
#>              variable                      question         type n_levels block
#> region         region             Production region      nominal        3  <NA>
#> farm_size   farm_size            Farm-size category      ordinal        3  <NA>
#> extension   extension Received technical assistance      nominal        4  <NA>
#> adoption     adoption  Technology-adoption category       binary        2  <NA>
#> soil_test   soil_test             Uses soil testing       binary        2  <NA>
#> irrigation irrigation             Irrigation system      nominal        3  <NA>
#> area_ha       area_ha                          <NA> quantitative       NA  <NA>
#> yield_t_ha yield_t_ha                          <NA> quantitative       NA  <NA>
#>            unit
#> region     <NA>
#> farm_size  <NA>
#> extension  <NA>
#> adoption   <NA>
#> soil_test  <NA>
#> irrigation <NA>
#> area_ha    <NA>
#> yield_t_ha <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> $provenance$source
#> [1] "agriFormFlow synthetic teaching data"
#> 
#> $provenance$purpose
#> [1] "overview vignette"
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```

The value of this object is not mathematical sophistication. It is
traceability. When labels, blocks, units, design information, or
provenance are attached early, later output can be interpreted without
reconstructing the questionnaire from memory.

## 6. Audit before analysis

A formal audit is useful because errors that look small in a spreadsheet
can have large inferential consequences.

``` r

aud <- form_audit(farmer_adoption)
aud
#> agriFormFlow data audit
#>  Rows: 240 | Variables: 8 | Duplicate rows: 0
#>    variable         type n_nonmissing missing_n missing_pct unique_n
#>      region      nominal          240         0           0        3
#>   farm_size      ordinal          240         0           0        3
#>   extension      nominal          240         0           0        4
#>    adoption       binary          240         0           0        2
#>   soil_test       binary          240         0           0        2
#>  irrigation      nominal          240         0           0        3
#>     area_ha quantitative          240         0           0      163
#>  yield_t_ha quantitative          240         0           0      153
#>  protected_n unlabelled_na_n
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
#>            0               0
```

The audit should be read as a list of questions, not as an automatic
cleaning prescription:

- Are categorical levels unexpectedly rare?
- Is a variable unusually high-cardinality for a form item?
- Are missing values concentrated in a particular field?
- Are some levels probably coding artifacts?
- Is a variable stored as text that should be declared ordered?
- Could a rare category be scientifically meaningful rather than an
  error?

Rare categories deserve special caution. Collapsing them may improve
expected counts or geometric stability, but it also changes the
estimand.
[`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
therefore defaults to flagging rather than silently combining levels.

``` r

form_sparse_categories(
  farmer_adoption,
  variables = c("region", "farm_size", "adoption"),
  min_n = 10,
  min_prop = 0.02,
  action = "flag"
)
#> Sparse-category audit | action: flag 
#> 0 flagged category rows
```

A level should be collapsed only when a substantive mapping is
defensible and documented.

## 7. Let the scientific question determine the plan

[`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
is a planning assistant. It does not decide what the research means.

``` r

plan_assoc <- form_plan(
  farmer_adoption,
  variables = c("extension", "adoption"),
  outcome = "adoption",
  goal = "association"
)
plan_assoc
#> agriFormFlow analysis plan
#> Goal: association 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                                                      CA
#>                                                                                                                                       reason
#>                     Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                   Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality.
cat(paste(interpret(plan_assoc), collapse = "\n"))
#> The analysis goal is 'association'.
#> quality: form_audit. Rationale: Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#> association: Pearson/exact/permutation selected by table diagnostics. Rationale: Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#> dimension: CA. Rationale: A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality.
```

For a dimensional question:

``` r

vars_mca <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

form_plan(
  farmer_adoption,
  variables = vars_mca,
  goal = "dimension"
)
#> agriFormFlow analysis plan
#> Goal: dimension 
#> 
#>        stage                                                  method
#>      quality                                              form_audit
#>  association Pearson/exact/permutation selected by table diagnostics
#>    dimension                               MCA (adjusted by default)
#>                                                                                                                                                   reason
#>                                 Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.
#>                               Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.
#>  Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.
```

The two plans should differ because the questions differ. A pairwise
association question asks whether two variables depart from independence
and how large that departure is. A dimensional question asks whether
many categories can be represented by a lower-dimensional geometric
structure. One is not a more advanced version of the other.

## 8. The minimum defensible two-way analysis

A frequent mistake is to reduce a categorical analysis to one p-value. A
useful analysis instead separates at least four pieces of evidence:

1.  the observed and expected table structure;
2.  the global test;
3.  the magnitude of association; and
4.  the cells that contribute most strongly to departure from
    independence.

``` r

tab <- assoc_table(farmer_adoption, "extension", "adoption")
test <- assoc_test(tab)
eff <- assoc_effect(tab, B = 199, seed = 101)
res <- assoc_residuals(tab, p_adjust = "BH")

tab
#> Contingency table: extension x adoption (n = 240.0)
#>              uy
#> ux            no yes
#>   cooperative 24  30
#>   none        26  23
#>   private     23  27
#>   public      37  50
#> Expected counts: min 22.46; 0.0% below 5
test
#> Association test: chisq 
#> Reason: Expected counts are adequate for the Pearson chi-square approximation. 
#> 
#>  Pearson's Chi-squared test
#> 
#> data:  tab
#> X-squared = 1.4563, df = 3, p-value = 0.6924
eff
#> Cramer's V = 0.000 (95.0% CI 0.000 to 0.198; multinomial bootstrap)
head(res)
#>           row column observed expected    residual contribution_chisq   p_value
#> 1 cooperative     no       24 24.75000 -0.23267877       0.0227272727 0.8160109
#> 2        none     no       26 22.45833  1.13826086       0.5585188621 0.2550116
#> 3     private     no       23 22.91667  0.02658311       0.0003030303 0.9787922
#> 4      public     no       37 39.87500 -0.77478526       0.2072884013 0.4384666
#> 5 cooperative    yes       30 29.25000  0.23267877       0.0192307692 0.8160109
#> 6        none    yes       23 26.54167 -1.13826086       0.4725928833 0.2550116
#>   p_adjusted      direction
#> 1  0.9787922 below expected
#> 2  0.8769331 above expected
#> 3  0.9787922 above expected
#> 4  0.8769331 below expected
#> 5  0.9787922 above expected
#> 6  0.8769331 below expected
```

The interpretation should proceed in that order. The global test asks
whether independence is plausible under the selected test. The effect
size asks whether the magnitude is trivial, moderate, or substantial on
the chosen scale. Adjusted residuals identify cells that contribute to
the pattern, with multiplicity control when many cells are inspected.

``` r

cat(report_text(test), "\n")
#> Method: chisq. Expected counts are adequate for the Pearson chi-square approximation. p = 0.692. The data do not provide strong evidence against the null association model at the 0.05 level. Statistical association alone should not be interpreted as causation.
cat(report_text(eff), "\n")
#> Bias-corrected Cramer's V is 0.000 with a 95% interval from 0.000 to 0.198. Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
```

``` r

autoplot_form(tab, type = "residual")
```

![](v00-overview_files/figure-html/residual-plot-1.png)

A statistically detectable result should not be translated into a causal
statement. If extension contact and adoption are associated in a
cross-sectional observational survey, the result does not establish that
extension caused adoption. Farmers who seek extension may already differ
in resources, education, farm type, market orientation, or previous
technology use.

## 9. Know when the ordinary table is not enough

The package deliberately exposes special structures that are often
hidden by a generic chi-squared workflow.

### 9.1 Ordinal association

If both variables have meaningful order, a nominal effect such as
Cramer’s V may discard information about direction.

``` r

ord <- data.frame(
  farm_size = ordered(
    sample(c("Small", "Medium", "Large"), 120, replace = TRUE),
    levels = c("Small", "Medium", "Large")
  ),
  adoption_frequency = ordered(
    sample(c("Never", "Sometimes", "Often", "Always"), 120, replace = TRUE),
    levels = c("Never", "Sometimes", "Often", "Always")
  )
)
assoc_ordinal(ord, "farm_size", "adoption_frequency")
#> Ordinal association measures
#>                measure    estimate   conf_low  conf_high
#>  Goodman-Kruskal gamma -0.12905959 -0.3512180 0.09309886
#>    Somers D row|column -0.08508658 -0.2320095 0.06183638
#>    Somers D column|row -0.09717202 -0.2650762 0.07073213
#>          Kendall tau-b -0.09092873 -0.2481440 0.06628655
#>           Stuart tau-c -0.09520833 -0.2599112 0.06949452
#> 
#>  Asymptotic Linear-by-Linear Association Test
#> 
#> data:  .y (ordered) by .x (Small < Medium < Large)
#> Z = -1.1582, p-value = 0.2468
#> alternative hypothesis: two.sided
```

The ordinal vignette in `v03-contingency-tables.Rmd` explains gamma,
Somers’ D, tau-type measures, directionality, ties, and the distinction
between ordinal association and an ordinal regression model.

### 9.2 Paired responses

Before/after or repeated responses from the same farmer are not
independent samples.

``` r

paired <- data.frame(
  before = factor(c("No", "No", "Yes", "No", "Yes", "Yes", "No", "Yes")),
  after  = factor(c("Yes", "No", "Yes", "Yes", "Yes", "No", "Yes", "Yes"))
)
assoc_paired(paired, before = "before", after = "after", method = "auto")
#> Paired categorical analysis | mcnemar 
#> 
#>  McNemar's Chi-squared test with continuity correction
#> 
#> data:  tab
#> McNemar's chi-squared = 0.25, df = 1, p-value = 0.6171
```

The appropriate test depends on the number of categories and occasions.
McNemar, exact McNemar, Stuart-Maxwell, Bowker, and Cochran Q answer
different paired-data questions.

### 9.3 Stratified association

A region, production system, or farm-size class can act as a
stratification variable. A pooled table may then obscure heterogeneity.

``` r

assoc_stratified(
  farmer_adoption,
  x = "extension",
  y = "adoption",
  strata = "region"
)
#> Stratified categorical association
#>             Chisq Df      Prob
#> cor     0.3154707  1 0.5743424
#> rmeans    1.39139  3 0.7075541
#> cmeans  0.3154707  1 0.5743424
#> general   1.39139  3 0.7075541
```

This is useful when the scientific question is explicitly conditional
and a full regression model would be unnecessary for the intended
descriptive/inferential scope.

### 9.4 Multiple-response questions

A “select all that apply” item does not create independent binary
observations. One respondent may select several options, generating
within-person dependence. Classical Pearson inference on a table of
marginal checkbox totals can therefore be invalid. The `MRCV` methods
integrated by
[`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
were developed specifically for such structures ([Bilder and Loughin
2004](#ref-bilderLoughin2004); [Koziol and Bilder
2014](#ref-koziolBilder2014)).

## 10. Complex survey design changes the inferential problem

If the sample is stratified, clustered, or unequally weighted, ordinary
formulas based on simple random sampling can misrepresent precision.
Rao-Scott corrections and the `survey` framework address this
design-based problem ([Rao and Scott 1981](#ref-raoScott1981),
[1984](#ref-raoScott1984); [Lumley 2010](#ref-lumley2010)).

``` r

data(weighted_extension)

des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

des
#> agriFormFlow survey design
#> $weights
#> [1] "weight"
#> 
#> $strata
#> [1] "stratum"
#> 
#> $cluster
#> [1] "psu"
#> 
#> $fpc
#> NULL
#> 
#> $nest
#> [1] TRUE
#> 
#> survey.design object created.
form_weight_diagnostics(des)
#> Survey-weight diagnostics
#>  raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#>    360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>  kish_ess ess_ratio kish_design_effect design_df
#>  326.5255 0.9070153           1.102517        51
```

Weighted summaries:

``` r

form_survey_summary(
  des,
  variables = c("extension_contact", "soil_test", "adoption")
)
#> Design-aware survey summary
#>           variable category  estimate         se  conf_low conf_high
#>  extension_contact       no 0.4182367 0.03372917 0.3521288 0.4843447
#>  extension_contact      yes 0.5817633 0.03372917 0.5156553 0.6478712
#>          soil_test       no 0.5400591 0.02682519 0.4874827 0.5926355
#>          soil_test      yes 0.4599409 0.02682519 0.4073645 0.5125173
#>           adoption       no 0.5023431 0.03186886 0.4398813 0.5648049
#>           adoption      yes 0.4976569 0.03186886 0.4351951 0.5601187
```

Design-adjusted association:

``` r

assoc_test(
  des,
  x = "extension_contact",
  y = "adoption",
  method = "rao_scott"
)
#> Association test: rao_scott 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 18.44, ndf = 1, ddf = 51, p-value = 7.862e-05
```

A weighted percentage and its confidence interval are inferential
quantities defined by the survey design. Simply repeating rows according
to weight, or using weights only in the numerator of a percentage while
applying an ordinary chi-squared test, is not an adequate substitute.

The complex-survey vignette develops calibration, raking,
post-stratification, domains, replicate weights, effective sample size,
design effect, and weight diagnostics in detail.

## 11. Correspondence analysis: geometry for a two-way table

Correspondence analysis (CA) represents row and column profiles in a
common low-dimensional geometry based on chi-squared distance
([Greenacre 2017](#ref-greenacre2017)). It is especially helpful when a
contingency table has more than two levels per variable and the
scientific question concerns the pattern of associations rather than one
omnibus test.

``` r

ca_tab <- assoc_table(farmer_adoption, "region", "adoption")
ca1 <- ca_fit(ca_tab, nd = 2, backend = "native")
ca1
#> Correspondence analysis
#> Backend: native | n: 240 
#>   Dimension  Eigenvalue Percent
#> 1         1 0.002386248     100
#> Total inertia 0.002386 | chi-square/n 0.002386
ca_diagnostics(ca1, axes = 1:2)
#> $eigen
#>   dimension  eigenvalue percent cumulative
#> 1         1 0.002386248     100        100
#> 
#> $total_inertia
#> [1] 0.002386248
#> 
#> $chisq_over_n
#> [1] 0.002386248
#> 
#> $inertia_difference
#> [1] 4.336809e-19
#> 
#> $row_contrib
#>                    Dim1
#> Coastal zone 0.02906468
#> Highland     0.32475012
#> Interior     0.64618520
#> 
#> $row_cos2
#>              Dim1
#> Coastal zone    1
#> Highland        1
#> Interior        1
#> 
#> $col_contrib
#>          Dim1
#> no  0.5416667
#> yes 0.4583333
#> 
#> $col_cos2
#>     Dim1
#> no     1
#> yes    1
#> 
#> $row_points
#>                     point status      mass    distance2      inertia
#> Coastal zone Coastal zone active 0.2958333 0.0002344412 6.935553e-05
#> Highland         Highland active 0.3916667 0.0019785556 7.749343e-04
#> Interior         Interior active 0.3125000 0.0049342657 1.541958e-03
#>              inertia_share inertia_retained inertia_selected
#> Coastal zone    0.02906468     6.935553e-05     6.935553e-05
#> Highland        0.32475012     7.749343e-04     7.749343e-04
#> Interior        0.64618520     1.541958e-03     1.541958e-03
#>              contribution_selected cos2_retained cos2_selected
#> Coastal zone            0.02906468             1             1
#> Highland                0.32475012             1             1
#> Interior                0.64618520             1             1
#>              mean_contribution above_mean_inertia low_mass
#> Coastal zone         0.3333333              FALSE    FALSE
#> Highland             0.3333333              FALSE    FALSE
#> Interior             0.3333333               TRUE    FALSE
#> 
#> $col_points
#>     point status      mass   distance2     inertia inertia_share
#> no     no active 0.4583333 0.002820111 0.001292551     0.5416667
#> yes   yes active 0.5416667 0.002019133 0.001093697     0.4583333
#>     inertia_retained inertia_selected contribution_selected cos2_retained
#> no       0.001292551      0.001292551             0.5416667             1
#> yes      0.001093697      0.001093697             0.4583333             1
#>     cos2_selected mean_contribution above_mean_inertia low_mass
#> no              1               0.5               TRUE    FALSE
#> yes             1               0.5              FALSE    FALSE
#> 
#> $row_axes
#>          point axis status      mass  coordinate contribution cos2
#> 1 Coastal zone    1 active 0.2958333 -0.01531147   0.02906468    1
#> 2     Highland    1 active 0.3916667 -0.04448096   0.32475012    1
#> 3     Interior    1 active 0.3125000  0.07024433   0.64618520    1
#>   mean_contribution low_mass above_mean     side
#> 1         0.3333333    FALSE      FALSE negative
#> 2         0.3333333    FALSE      FALSE negative
#> 3         0.3333333    FALSE       TRUE positive
#> 
#> $col_axes
#>   point axis status      mass  coordinate contribution cos2 mean_contribution
#> 1    no    1 active 0.4583333  0.05310472    0.5416667    1               0.5
#> 2   yes    1 active 0.5416667 -0.04493476    0.4583333    1               0.5
#>   low_mass above_mean     side
#> 1    FALSE       TRUE positive
#> 2    FALSE      FALSE negative
#> 
#> $row_top_axes
#>          point axis status      mass  coordinate contribution cos2
#> 3     Interior    1 active 0.3125000  0.07024433   0.64618520    1
#> 2     Highland    1 active 0.3916667 -0.04448096   0.32475012    1
#> 1 Coastal zone    1 active 0.2958333 -0.01531147   0.02906468    1
#>   mean_contribution low_mass above_mean     side rank
#> 3         0.3333333    FALSE       TRUE positive    1
#> 2         0.3333333    FALSE      FALSE negative    2
#> 1         0.3333333    FALSE      FALSE negative    3
#> 
#> $col_top_axes
#>   point axis status      mass  coordinate contribution cos2 mean_contribution
#> 1    no    1 active 0.4583333  0.05310472    0.5416667    1               0.5
#> 2   yes    1 active 0.5416667 -0.04493476    0.4583333    1               0.5
#>   low_mass above_mean     side rank
#> 1    FALSE       TRUE positive    1
#> 2    FALSE      FALSE negative    2
#> 
#> $row_top_total
#>                     point status      mass    distance2      inertia
#> Interior         Interior active 0.3125000 0.0049342657 1.541958e-03
#> Highland         Highland active 0.3916667 0.0019785556 7.749343e-04
#> Coastal zone Coastal zone active 0.2958333 0.0002344412 6.935553e-05
#>              inertia_share inertia_retained inertia_selected
#> Interior        0.64618520     1.541958e-03     1.541958e-03
#> Highland        0.32475012     7.749343e-04     7.749343e-04
#> Coastal zone    0.02906468     6.935553e-05     6.935553e-05
#>              contribution_selected cos2_retained cos2_selected
#> Interior                0.64618520             1             1
#> Highland                0.32475012             1             1
#> Coastal zone            0.02906468             1             1
#>              mean_contribution above_mean_inertia low_mass rank
#> Interior             0.3333333               TRUE    FALSE    1
#> Highland             0.3333333              FALSE    FALSE    2
#> Coastal zone         0.3333333              FALSE    FALSE    3
#> 
#> $col_top_total
#>     point status      mass   distance2     inertia inertia_share
#> no     no active 0.4583333 0.002820111 0.001292551     0.5416667
#> yes   yes active 0.5416667 0.002019133 0.001093697     0.4583333
#>     inertia_retained inertia_selected contribution_selected cos2_retained
#> no       0.001292551      0.001292551             0.5416667             1
#> yes      0.001093697      0.001093697             0.4583333             1
#>     cos2_selected mean_contribution above_mean_inertia low_mass rank
#> no              1               0.5               TRUE    FALSE    1
#> yes             1               0.5              FALSE    FALSE    2
#> 
#> $row_top_selected
#>                     point status      mass    distance2      inertia
#> Interior         Interior active 0.3125000 0.0049342657 1.541958e-03
#> Highland         Highland active 0.3916667 0.0019785556 7.749343e-04
#> Coastal zone Coastal zone active 0.2958333 0.0002344412 6.935553e-05
#>              inertia_share inertia_retained inertia_selected
#> Interior        0.64618520     1.541958e-03     1.541958e-03
#> Highland        0.32475012     7.749343e-04     7.749343e-04
#> Coastal zone    0.02906468     6.935553e-05     6.935553e-05
#>              contribution_selected cos2_retained cos2_selected
#> Interior                0.64618520             1             1
#> Highland                0.32475012             1             1
#> Coastal zone            0.02906468             1             1
#>              mean_contribution above_mean_inertia low_mass rank
#> Interior             0.3333333               TRUE    FALSE    1
#> Highland             0.3333333              FALSE    FALSE    2
#> Coastal zone         0.3333333              FALSE    FALSE    3
#> 
#> $col_top_selected
#>     point status      mass   distance2     inertia inertia_share
#> no     no active 0.4583333 0.002820111 0.001292551     0.5416667
#> yes   yes active 0.5416667 0.002019133 0.001093697     0.4583333
#>     inertia_retained inertia_selected contribution_selected cos2_retained
#> no       0.001292551      0.001292551             0.5416667             1
#> yes      0.001093697      0.001093697             0.4583333             1
#>     cos2_selected mean_contribution above_mean_inertia low_mass rank
#> no              1               0.5               TRUE    FALSE    1
#> yes             1               0.5              FALSE    FALSE    2
#> 
#> $cells
#>            row column observed expected pearson_residual chisq_component
#> 1 Coastal zone     no       32 32.54167      -0.09495377     0.009016219
#> 2     Highland     no       41 43.08333      -0.31739795     0.100741457
#> 3     Interior     no       37 34.37500       0.44772150     0.200454545
#> 4 Coastal zone    yes       39 38.45833       0.08734477     0.007629108
#> 5     Highland    yes       53 50.91667       0.29196365     0.085242771
#> 6     Interior    yes       38 40.62500      -0.41184388     0.169615385
#>        inertia reference_share selected selected_share low_expected
#> 1 3.756758e-05      0.01574337     TRUE     0.01574337        FALSE
#> 2 4.197561e-04      0.17590632     TRUE     0.17590632        FALSE
#> 3 8.352273e-04      0.35001698     TRUE     0.35001698        FALSE
#> 4 3.178795e-05      0.01332131     TRUE     0.01332131        FALSE
#> 5 3.551782e-04      0.14884381     TRUE     0.14884381        FALSE
#> 6 7.067308e-04      0.29616822     TRUE     0.29616822        FALSE
#> 
#> $cell_top_reference
#>            row column observed expected pearson_residual chisq_component
#> 3     Interior     no       37 34.37500       0.44772150     0.200454545
#> 6     Interior    yes       38 40.62500      -0.41184388     0.169615385
#> 2     Highland     no       41 43.08333      -0.31739795     0.100741457
#> 5     Highland    yes       53 50.91667       0.29196365     0.085242771
#> 1 Coastal zone     no       32 32.54167      -0.09495377     0.009016219
#> 4 Coastal zone    yes       39 38.45833       0.08734477     0.007629108
#>        inertia reference_share selected selected_share low_expected rank
#> 3 8.352273e-04      0.35001698     TRUE     0.35001698        FALSE    1
#> 6 7.067308e-04      0.29616822     TRUE     0.29616822        FALSE    2
#> 2 4.197561e-04      0.17590632     TRUE     0.17590632        FALSE    3
#> 5 3.551782e-04      0.14884381     TRUE     0.14884381        FALSE    4
#> 1 3.756758e-05      0.01574337     TRUE     0.01574337        FALSE    5
#> 4 3.178795e-05      0.01332131     TRUE     0.01332131        FALSE    6
#> 
#> $cell_top_selected
#>            row column observed expected pearson_residual chisq_component
#> 3     Interior     no       37 34.37500       0.44772150     0.200454545
#> 6     Interior    yes       38 40.62500      -0.41184388     0.169615385
#> 2     Highland     no       41 43.08333      -0.31739795     0.100741457
#> 5     Highland    yes       53 50.91667       0.29196365     0.085242771
#> 1 Coastal zone     no       32 32.54167      -0.09495377     0.009016219
#> 4 Coastal zone    yes       39 38.45833       0.08734477     0.007629108
#>        inertia reference_share selected selected_share low_expected rank
#> 3 8.352273e-04      0.35001698     TRUE     0.35001698        FALSE    1
#> 6 7.067308e-04      0.29616822     TRUE     0.29616822        FALSE    2
#> 2 4.197561e-04      0.17590632     TRUE     0.17590632        FALSE    3
#> 5 3.551782e-04      0.14884381     TRUE     0.14884381        FALSE    4
#> 1 3.756758e-05      0.01574337     TRUE     0.01574337        FALSE    5
#> 4 3.178795e-05      0.01332131     TRUE     0.01332131        FALSE    6
#> 
#> $metadata
#> $metadata$method
#> [1] "CA"
#> 
#> $metadata$engine
#> [1] "native"
#> 
#> $metadata$n_reference
#> [1] 240
#> 
#> $metadata$survey_table
#> [1] FALSE
#> 
#> $metadata$axes
#> [1] 1
#> 
#> $metadata$retained_axes
#> [1] 1
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_mass
#> NULL
#> 
#> $metadata$min_cos2
#> NULL
#> 
#> $metadata$min_contribution
#> NULL
#> 
#> $metadata$sparse_mass
#> [1] 0.01
#> 
#> $metadata$expected_cutoff
#> [1] 5
#> 
#> $metadata$frequency_type
#> [1] "integer"
#> 
#> $metadata$is_subset
#> [1] FALSE
#> 
#> $metadata$reference_inertia
#> [1] 0.002386248
#> 
#> $metadata$selected_residual_inertia
#> [1] 0.002386248
#> 
#> $metadata$numerical_inertia_difference
#> [1] -4.336809e-19
#> 
#> $metadata$excluded
#> $metadata$excluded$rows
#> character(0)
#> 
#> $metadata$excluded$cols
#> character(0)
#> 
#> 
#> $metadata$scale
#> [1] "fraction"
#> 
#> $metadata$thresholds
#> [1] "descriptive only"
#> 
#> $metadata$inference
#> [1] "not performed"
#> 
#> $metadata$orientation
#> [1] "sign arbitrary; tied axes may rotate"
#> 
#> 
#> attr(,"class")
#> [1] "agri_ca_diagnostics" "list"
```

``` r

autoplot_form(ca1)
```

![](v00-overview_files/figure-html/ca-plot-1.png)

A CA map is not interpreted by Euclidean proximity alone. The analyst
should inspect row and column masses, inertia, contributions, squared
cosines, and the selected scaling. A visually extreme category with poor
representation quality should not dominate the narrative.

Permutation and bootstrap tools address two different questions:

``` r

ca_permute(ca1, B = 49, seed = 2026, nd = 2)
#> CA permutation test
#> Total inertia p = 0.82 
#>   axis    p
#> 1    1 0.82
ca_stability(ca1, B = 49, seed = 2026)
#> CA bootstrap stability
#> Backend: native | B: 49 
#> Successful: 49
```

Permutation asks whether the observed structure exceeds what would be
expected after destroying association under the chosen resampling
scheme. Bootstrap stability asks how much the coordinates and geometric
interpretation vary when the sample is perturbed.

## 12. MCA: several categorical variables in one geometric space

Multiple correspondence analysis (MCA) extends correspondence geometry
to several categorical variables. The `ca` implementation and related
geometric frameworks emphasize that raw inertia in MCA has properties
different from PCA variance percentages ([Nenadić and Greenacre
2007](#ref-nenadic2007); [Le Roux and Rouanet
2010](#ref-lerouxRouanet2010)).

``` r

mca <- mca_fit(
  farmer_adoption,
  active = vars_mca,
  method = "adjusted",
  nd = 3
)
mca
#> Multiple correspondence analysis
#> Method: adjusted | Engine: ca::mjca 
#>   Dimension        Value     Percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
mca_diagnostics(mca, axes = 1:2)
#> $method
#> [1] "adjusted"
#> 
#> $inertia
#>   dimension        value     percent
#> 1         1 1.246668e-02 47.73271365
#> 2         2 5.000144e-03 19.14467283
#> 3         3 1.536594e-03  5.88334850
#> 4         4 2.468926e-05  0.09453085
#> 
#> $category_contrib
#>                               Dim1         Dim2
#> region:Coastal zone   0.0006297297 1.101646e-01
#> region:Highland       0.0051380806 1.155620e-03
#> region:Interior       0.0109545481 8.115701e-02
#> farm_size:small       0.0435310405 6.082235e-02
#> farm_size:medium      0.0004700250 8.556760e-02
#> farm_size:large       0.1672106341 2.608877e-03
#> extension:cooperative 0.0617235942 4.800550e-02
#> extension:none        0.1922471894 3.241127e-02
#> extension:private     0.0001205695 2.957999e-01
#> extension:public      0.0200637902 1.093783e-02
#> adoption:no           0.0736494836 6.195632e-04
#> adoption:yes          0.0623187938 5.242458e-04
#> soil_test:no          0.2088892739 2.377208e-02
#> soil_test:yes         0.0895239745 1.018803e-02
#> irrigation:drip       0.0068128551 1.522161e-01
#> irrigation:rainfed    0.0281829978 9.031917e-05
#> irrigation:sprinkler  0.0285334200 8.395913e-02
#> 
#> $category_cos2
#>                               Dim1         Dim2
#> region:Coastal zone   0.0086277784 0.6053666494
#> region:Highland       0.1477681632 0.0133298958
#> region:Interior       0.1785767138 0.5306256507
#> farm_size:small       0.4473620156 0.2507004471
#> farm_size:medium      0.0103982455 0.7592421133
#> farm_size:large       0.7598336731 0.0047548850
#> extension:cooperative 0.5157728886 0.1608904117
#> extension:none        0.6915725368 0.0467633553
#> extension:private     0.0006409505 0.6306910958
#> extension:public      0.1899171279 0.0415254423
#> adoption:no           0.8690091167 0.0029320546
#> adoption:yes          0.8690091167 0.0029320546
#> soil_test:no          0.6288357251 0.0287025238
#> soil_test:yes         0.6288357251 0.0287025238
#> irrigation:drip       0.0596830057 0.5348279326
#> irrigation:rainfed    0.7218294975 0.0009278104
#> irrigation:sprinkler  0.3253333684 0.3839498840
#> 
#> $passive
#> character(0)
#> 
#> $categories
#>    dimension   variable     category                 label   role   n
#> 1          1     region Coastal zone   region:Coastal zone active  71
#> 2          1     region     Highland       region:Highland active  94
#> 3          1     region     Interior       region:Interior active  75
#> 4          1  farm_size        small       farm_size:small active 129
#> 5          1  farm_size       medium      farm_size:medium active  72
#> 6          1  farm_size        large       farm_size:large active  39
#> 7          1  extension  cooperative extension:cooperative active  54
#> 8          1  extension         none        extension:none active  49
#> 9          1  extension      private     extension:private active  50
#> 10         1  extension       public      extension:public active  87
#> 11         1   adoption           no           adoption:no active 110
#> 12         1   adoption          yes          adoption:yes active 130
#> 13         1  soil_test           no          soil_test:no active  72
#> 14         1  soil_test          yes         soil_test:yes active 168
#> 15         1 irrigation         drip       irrigation:drip active  41
#> 16         1 irrigation      rainfed    irrigation:rainfed active 131
#> 17         1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 18         2     region Coastal zone   region:Coastal zone active  71
#> 19         2     region     Highland       region:Highland active  94
#> 20         2     region     Interior       region:Interior active  75
#> 21         2  farm_size        small       farm_size:small active 129
#> 22         2  farm_size       medium      farm_size:medium active  72
#> 23         2  farm_size        large       farm_size:large active  39
#> 24         2  extension  cooperative extension:cooperative active  54
#> 25         2  extension         none        extension:none active  49
#> 26         2  extension      private     extension:private active  50
#> 27         2  extension       public      extension:public active  87
#> 28         2   adoption           no           adoption:no active 110
#> 29         2   adoption          yes          adoption:yes active 130
#> 30         2  soil_test           no          soil_test:no active  72
#> 31         2  soil_test          yes         soil_test:yes active 168
#> 32         2 irrigation         drip       irrigation:drip active  41
#> 33         2 irrigation      rainfed    irrigation:rainfed active 131
#> 34         2 irrigation    sprinkler  irrigation:sprinkler active  68
#>    proportion       mass   coordinate contribution         cos2 cos2_selected
#> 1   0.2958333 0.04930556  0.012618406 6.297297e-04 0.0086277784            NA
#> 2   0.3916667 0.06527778  0.031325147 5.138081e-03 0.1477681632            NA
#> 3   0.3125000 0.05208333 -0.051206276 1.095455e-02 0.1785767138            NA
#> 4   0.5375000 0.08958333 -0.077832550 4.353104e-02 0.4473620156            NA
#> 5   0.3000000 0.05000000 -0.010825571 4.700250e-04 0.0103982455            NA
#> 6   0.1625000 0.02708333  0.277431796 1.672106e-01 0.7598336731            NA
#> 7   0.2250000 0.03750000  0.143246927 6.172359e-02 0.5157728886            NA
#> 8   0.2041667 0.03402778 -0.265392441 1.922472e-01 0.6915725368            NA
#> 9   0.2083333 0.03472222 -0.006579462 1.205695e-04 0.0006409505            NA
#> 10  0.3625000 0.06041667  0.064343318 2.006379e-02 0.1899171279            NA
#> 11  0.4583333 0.07638889 -0.109633960 7.364948e-02 0.8690091167            NA
#> 12  0.5416667 0.09027778  0.092767197 6.231879e-02 0.8690091167            NA
#> 13  0.3000000 0.05000000 -0.228217221 2.088893e-01 0.6288357251            NA
#> 14  0.7000000 0.11666667  0.097807380 8.952397e-02 0.6288357251            NA
#> 15  0.1708333 0.02847222  0.054617176 6.812855e-03 0.0596830057            NA
#> 16  0.5458333 0.09097222 -0.062146194 2.818300e-02 0.7218294975            NA
#> 17  0.2833333 0.04722222  0.086791870 2.853342e-02 0.3253333684            NA
#> 18  0.2958333 0.04930556 -0.105697391 1.101646e-01 0.6053666494            NA
#> 19  0.3916667 0.06527778  0.009408406 1.155620e-03 0.0133298958            NA
#> 20  0.3125000 0.05208333  0.088268328 8.115701e-02 0.5306256507            NA
#> 21  0.5375000 0.08958333  0.058265202 6.082235e-02 0.2507004471            NA
#> 22  0.3000000 0.05000000 -0.092504087 8.556760e-02 0.7592421133            NA
#> 23  0.1625000 0.02708333 -0.021946586 2.608877e-03 0.0047548850            NA
#> 24  0.2250000 0.03750000 -0.080005739 4.800550e-02 0.1608904117            NA
#> 25  0.2041667 0.03402778 -0.069011666 3.241127e-02 0.0467633553            NA
#> 26  0.2083333 0.03472222  0.206388966 2.957999e-01 0.6306910958            NA
#> 27  0.3625000 0.06041667 -0.030086975 1.093783e-02 0.0415254423            NA
#> 28  0.4583333 0.07638889 -0.006368233 6.195632e-04 0.0029320546            NA
#> 29  0.5416667 0.09027778  0.005388505 5.242458e-04 0.0029320546            NA
#> 30  0.3000000 0.05000000 -0.048757323 2.377208e-02 0.0287025238            NA
#> 31  0.7000000 0.11666667  0.020895996 1.018803e-02 0.0287025238            NA
#> 32  0.1708333 0.02847222  0.163497432 1.522161e-01 0.5348279326            NA
#> 33  0.5458333 0.09097222 -0.002228060 9.031917e-05 0.0009278104            NA
#> 34  0.2833333 0.04722222 -0.094287043 8.395913e-02 0.3839498840            NA
#>    distance2_full mean_coordinate      v_test sparse above_average
#> 1              NA     0.029350872   0.5771117  FALSE         FALSE
#> 2              NA     0.072863430   1.7735774  FALSE         FALSE
#> 3              NA    -0.119107658  -2.4360230  FALSE         FALSE
#> 4              NA    -0.181041339  -5.9205786  FALSE         FALSE
#> 5              NA    -0.025180671  -0.5000713  FALSE         FALSE
#> 6              NA     0.645316437   8.6230327  FALSE          TRUE
#> 7              NA     0.333197556   5.4462208  FALSE          TRUE
#> 8              NA    -0.617312461  -9.4850458  FALSE          TRUE
#> 9              NA    -0.015304067  -0.2381596  FALSE         FALSE
#> 10             NA     0.149664895   3.4236305  FALSE         FALSE
#> 11             NA    -0.255012574  -7.1160549  FALSE          TRUE
#> 12             NA     0.215779870   7.1160549  FALSE          TRUE
#> 13             NA    -0.530841547 -10.5421586  FALSE          TRUE
#> 14             NA     0.227503520  10.5421586  FALSE          TRUE
#> 15             NA     0.127041535   1.7492994  FALSE         FALSE
#> 16             NA    -0.144554305  -4.8073579  FALSE         FALSE
#> 17             NA     0.201881044   3.8506922  FALSE         FALSE
#> 18             NA    -0.337208712  -7.1141116  FALSE          TRUE
#> 19             NA     0.030015845   0.7839243  FALSE         FALSE
#> 20             NA     0.281604387   6.1796537  FALSE          TRUE
#> 21             NA     0.185884757   6.5224868  FALSE          TRUE
#> 22             NA    -0.295117823  -6.2884427  FALSE          TRUE
#> 23             NA    -0.070016676  -1.0038569  FALSE         FALSE
#> 24             NA    -0.255244068  -4.4764334  FALSE         FALSE
#> 25             NA    -0.220169437  -3.6297311  FALSE         FALSE
#> 26             NA     0.658447260  10.9942412  FALSE          TRUE
#> 27             NA    -0.095987137  -2.3559334  FALSE         FALSE
#> 28             NA    -0.020316714  -0.6082949  FALSE         FALSE
#> 29             NA     0.017191066   0.6082949  FALSE         FALSE
#> 30             NA    -0.155551560  -3.3145307  FALSE         FALSE
#> 31             NA     0.066664954   3.3145307  FALSE         FALSE
#> 32             NA     0.521609454   7.7063177  FALSE          TRUE
#> 33             NA    -0.007108228  -0.2536412  FALSE         FALSE
#> 34             NA    -0.300806026  -6.1562015  FALSE          TRUE
#> 
#> $variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1     region active                 3  0.016722358 0.026057972
#> 2          1  farm_size active                 3  0.211211700 0.329125142
#> 3          1  extension active                 4  0.274155143 0.427208108
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1  soil_test active                 2  0.298413248 0.465008818
#> 6          1 irrigation active                 3  0.063529273 0.098995847
#> 7          2     region active                 3  0.192477187 0.260529129
#> 8          2  farm_size active                 3  0.148998828 0.201678627
#> 9          2  extension active                 4  0.387154464 0.524036208
#> 10         2   adoption active                 2  0.001143809 0.001548212
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2 irrigation active                 3  0.236265598 0.319799304
#>    category_count_reference above_average
#> 1                 0.1764706         FALSE
#> 2                 0.1764706          TRUE
#> 3                 0.2352941          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1176471          TRUE
#> 6                 0.1764706         FALSE
#> 7                 0.1764706          TRUE
#> 8                 0.1764706         FALSE
#> 9                 0.2352941          TRUE
#> 10                0.1176471         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1764706          TRUE
#> 
#> $individuals
#>     dimension individual        mass    coordinate contribution cos2
#> 1           1          1 0.004166667 -3.017920e-01 1.461209e-03   NA
#> 2           1          2 0.004166667 -1.085824e+00 1.891543e-02   NA
#> 3           1          3 0.004166667  6.584506e-01 6.955740e-03   NA
#> 4           1          4 0.004166667 -4.661081e-01 3.485541e-03   NA
#> 5           1          5 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 6           1          6 0.004166667 -4.771733e-01 3.652996e-03   NA
#> 7           1          7 0.004166667  5.127474e-01 4.217973e-03   NA
#> 8           1          8 0.004166667  4.406495e-01 3.115182e-03   NA
#> 9           1          9 0.004166667  7.177121e-02 8.264135e-05   NA
#> 10          1         10 0.004166667 -4.017002e-01 2.588815e-03   NA
#> 11          1         11 0.004166667  8.928913e-02 1.279069e-04   NA
#> 12          1         12 0.004166667  2.694273e-01 1.164609e-03   NA
#> 13          1         13 0.004166667 -1.062651e+00 1.811667e-02   NA
#> 14          1         14 0.004166667 -6.039168e-01 5.851284e-03   NA
#> 15          1         15 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 16          1         16 0.004166667 -9.053691e-02 1.315068e-04   NA
#> 17          1         17 0.004166667  1.060810e+00 1.805393e-02   NA
#> 18          1         18 0.004166667 -1.062651e+00 1.811667e-02   NA
#> 19          1         19 0.004166667 -3.296023e-01 1.742919e-03   NA
#> 20          1         20 0.004166667  9.709536e-01 1.512495e-02   NA
#> 21          1         21 0.004166667  5.406710e-01 4.689894e-03   NA
#> 22          1         22 0.004166667 -3.128572e-01 1.570324e-03   NA
#> 23          1         23 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 24          1         24 0.004166667 -7.995151e-01 1.025534e-02   NA
#> 25          1         25 0.004166667 -1.683072e-01 4.544671e-04   NA
#> 26          1         26 0.004166667 -3.713066e-01 2.211884e-03   NA
#> 27          1         27 0.004166667  8.170597e-01 1.071037e-02   NA
#> 28          1         28 0.004166667 -9.626296e-01 1.486673e-02   NA
#> 29          1         29 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 30          1         30 0.004166667  3.174545e-01 1.616814e-03   NA
#> 31          1         31 0.004166667  6.634135e-01 7.060990e-03   NA
#> 32          1         32 0.004166667  3.398400e-02 1.852874e-05   NA
#> 33          1         33 0.004166667  4.406495e-01 3.115182e-03   NA
#> 34          1         34 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 35          1         35 0.004166667  2.867555e-01 1.319230e-03   NA
#> 36          1         36 0.004166667  4.406495e-01 3.115182e-03   NA
#> 37          1         37 0.004166667  6.409052e-01 6.589986e-03   NA
#> 38          1         38 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 39          1         39 0.004166667  4.127258e-01 2.732878e-03   NA
#> 40          1         40 0.004166667  4.082067e-01 2.673359e-03   NA
#> 41          1         41 0.004166667  4.174761e-01 2.796148e-03   NA
#> 42          1         42 0.004166667  1.904055e-01 5.816425e-04   NA
#> 43          1         43 0.004166667 -4.768678e-01 3.648320e-03   NA
#> 44          1         44 0.004166667  9.484609e-03 1.443231e-06   NA
#> 45          1         45 0.004166667 -1.385642e-01 3.080341e-04   NA
#> 46          1         46 0.004166667 -1.536927e-02 3.789688e-06   NA
#> 47          1         47 0.004166667 -1.073239e-02 1.847949e-06   NA
#> 48          1         48 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 49          1         49 0.004166667  2.904271e-01 1.353228e-03   NA
#> 50          1         50 0.004166667  3.646986e-01 2.133856e-03   NA
#> 51          1         51 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 52          1         52 0.004166667  4.185849e-01 2.811021e-03   NA
#> 53          1         53 0.004166667 -1.896623e-01 5.771105e-04   NA
#> 54          1         54 0.004166667 -7.605263e-01 9.279517e-03   NA
#> 55          1         55 0.004166667 -7.042438e-01 7.956883e-03   NA
#> 56          1         56 0.004166667 -5.759932e-01 5.322696e-03   NA
#> 57          1         57 0.004166667 -1.169775e-02 2.195338e-06   NA
#> 58          1         58 0.004166667 -6.605048e-01 6.999207e-03   NA
#> 59          1         59 0.004166667 -5.154810e-02 4.263069e-05   NA
#> 60          1         60 0.004166667  3.347828e-01 1.798139e-03   NA
#> 61          1         61 0.004166667 -1.385642e-01 3.080341e-04   NA
#> 62          1         62 0.004166667 -5.193554e-01 4.327392e-03   NA
#> 63          1         63 0.004166667  8.170597e-01 1.071037e-02   NA
#> 64          1         64 0.004166667  9.513425e-02 1.452014e-04   NA
#> 65          1         65 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 66          1         66 0.004166667  4.127258e-01 2.732878e-03   NA
#> 67          1         67 0.004166667 -8.964078e-02 1.289164e-04   NA
#> 68          1         68 0.004166667  1.088733e+00 1.901691e-02   NA
#> 69          1         69 0.004166667  3.081852e-01 1.523774e-03   NA
#> 70          1         70 0.004166667 -1.117193e-01 2.002410e-04   NA
#> 71          1         71 0.004166667  2.129139e-01 7.272856e-04   NA
#> 72          1         72 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 73          1         73 0.004166667  7.763025e-02 9.668496e-05   NA
#> 74          1         74 0.004166667 -3.915236e-01 2.459308e-03   NA
#> 75          1         75 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 76          1         76 0.004166667 -1.169775e-02 2.195338e-06   NA
#> 77          1         77 0.004166667 -4.805975e-01 3.705612e-03   NA
#> 78          1         78 0.004166667 -4.819235e-01 3.726088e-03   NA
#> 79          1         79 0.004166667  5.363645e-01 4.615482e-03   NA
#> 80          1         80 0.004166667  1.532974e-02 3.770216e-06   NA
#> 81          1         81 0.004166667  3.183507e-01 1.625955e-03   NA
#> 82          1         82 0.004166667  1.904055e-01 5.816425e-04   NA
#> 83          1         83 0.004166667 -3.269753e-02 1.715247e-05   NA
#> 84          1         84 0.004166667  1.331094e-01 2.842591e-04   NA
#> 85          1         85 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 86          1         86 0.004166667  2.803749e-01 1.261175e-03   NA
#> 87          1         87 0.004166667  2.183292e-01 7.647516e-04   NA
#> 88          1         88 0.004166667  1.904055e-01 5.816425e-04   NA
#> 89          1         89 0.004166667  1.951558e-01 6.110260e-04   NA
#> 90          1         90 0.004166667 -4.862117e-01 3.792694e-03   NA
#> 91          1         91 0.004166667  4.406495e-01 3.115182e-03   NA
#> 92          1         92 0.004166667 -9.115315e-01 1.333031e-02   NA
#> 93          1         93 0.004166667 -3.535485e-01 2.005372e-03   NA
#> 94          1         94 0.004166667  1.081061e-02 1.874984e-06   NA
#> 95          1         95 0.004166667  1.060819e-01 1.805425e-04   NA
#> 96          1         96 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 97          1         97 0.004166667  5.406710e-01 4.689894e-03   NA
#> 98          1         98 0.004166667  1.635606e-01 4.291949e-04   NA
#> 99          1         99 0.004166667  9.229263e-01 1.366567e-02   NA
#> 100         1        100 0.004166667  7.866084e-01 9.926911e-03   NA
#> 101         1        101 0.004166667 -8.837212e-01 1.252932e-02   NA
#> 102         1        102 0.004166667  1.904055e-01 5.816425e-04   NA
#> 103         1        103 0.004166667  9.513425e-02 1.452014e-04   NA
#> 104         1        104 0.004166667 -5.862333e-01 5.513633e-03   NA
#> 105         1        105 0.004166667  1.332409e-01 2.848208e-04   NA
#> 106         1        106 0.004166667  7.486333e-01 8.991564e-03   NA
#> 107         1        107 0.004166667 -2.741739e-01 1.206005e-03   NA
#> 108         1        108 0.004166667  6.305270e-01 6.378291e-03   NA
#> 109         1        109 0.004166667  2.331309e-01 8.719601e-04   NA
#> 110         1        110 0.004166667  2.082770e-01 6.959526e-04   NA
#> 111         1        111 0.004166667  6.148431e-01 6.064925e-03   NA
#> 112         1        112 0.004166667  3.694488e-01 2.189805e-03   NA
#> 113         1        113 0.004166667 -5.193554e-01 4.327392e-03   NA
#> 114         1        114 0.004166667 -1.303321e-01 2.725208e-04   NA
#> 115         1        115 0.004166667  1.851036e-01 5.497014e-04   NA
#> 116         1        116 0.004166667 -1.303321e-01 2.725208e-04   NA
#> 117         1        117 0.004166667 -1.999024e-01 6.411103e-04   NA
#> 118         1        118 0.004166667 -3.017920e-01 1.461209e-03   NA
#> 119         1        119 0.004166667  2.183292e-01 7.647516e-04   NA
#> 120         1        120 0.004166667 -6.991881e-01 7.843050e-03   NA
#> 121         1        121 0.004166667  1.951558e-01 6.110260e-04   NA
#> 122         1        122 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 123         1        123 0.004166667  5.584291e-01 5.003029e-03   NA
#> 124         1        124 0.004166667 -4.983556e-01 3.984517e-03   NA
#> 125         1        125 0.004166667  5.584291e-01 5.003029e-03   NA
#> 126         1        126 0.004166667 -5.661296e-01 5.141960e-03   NA
#> 127         1        127 0.004166667 -2.062830e-01 6.826901e-04   NA
#> 128         1        128 0.004166667  1.622586e-02 4.223889e-06   NA
#> 129         1        129 0.004166667  2.129139e-01 7.272856e-04   NA
#> 130         1        130 0.004166667  9.513425e-02 1.452014e-04   NA
#> 131         1        131 0.004166667  1.904055e-01 5.816425e-04   NA
#> 132         1        132 0.004166667 -5.613794e-01 5.056032e-03   NA
#> 133         1        133 0.004166667 -2.069906e-01 6.873817e-04   NA
#> 134         1        134 0.004166667  1.237655e-01 2.457513e-04   NA
#> 135         1        135 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 136         1        136 0.004166667  9.430300e-01 1.426750e-02   NA
#> 137         1        137 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 138         1        138 0.004166667  3.872069e-01 2.405377e-03   NA
#> 139         1        139 0.004166667  2.635822e-01 1.114625e-03   NA
#> 140         1        140 0.004166667  2.106225e-01 7.117159e-04   NA
#> 141         1        141 0.004166667 -5.382060e-01 4.647228e-03   NA
#> 142         1        142 0.004166667  6.257377e-02 6.281763e-05   NA
#> 143         1        143 0.004166667  4.563721e-01 3.341451e-03   NA
#> 144         1        144 0.004166667  7.432181e-01 8.861953e-03   NA
#> 145         1        145 0.004166667  1.124625e-01 2.029142e-04   NA
#> 146         1        146 0.004166667 -5.762987e-01 5.328343e-03   NA
#> 147         1        147 0.004166667  3.081852e-01 1.523774e-03   NA
#> 148         1        148 0.004166667 -3.128572e-01 1.570324e-03   NA
#> 149         1        149 0.004166667  6.148431e-01 6.064925e-03   NA
#> 150         1        150 0.004166667 -1.073239e-02 1.847949e-06   NA
#> 151         1        151 0.004166667  1.532974e-02 3.770216e-06   NA
#> 152         1        152 0.004166667  7.486333e-01 8.991564e-03   NA
#> 153         1        153 0.004166667 -5.299508e-01 4.505759e-03   NA
#> 154         1        154 0.004166667  7.418921e-01 8.830359e-03   NA
#> 155         1        155 0.004166667  1.635606e-01 4.291949e-04   NA
#> 156         1        156 0.004166667  4.348043e-01 3.033085e-03   NA
#> 157         1        157 0.004166667 -7.393206e-02 8.769251e-05   NA
#> 158         1        158 0.004166667  9.229263e-01 1.366567e-02   NA
#> 159         1        159 0.004166667 -9.905532e-01 1.574173e-02   NA
#> 160         1        160 0.004166667  4.361303e-01 3.051613e-03   NA
#> 161         1        161 0.004166667  6.938648e-01 7.724078e-03   NA
#> 162         1        162 0.004166667 -2.747746e-02 1.211295e-05   NA
#> 163         1        163 0.004166667  3.183507e-01 1.625955e-03   NA
#> 164         1        164 0.004166667  8.384894e-01 1.127956e-02   NA
#> 165         1        165 0.004166667 -1.536927e-02 3.789688e-06   NA
#> 166         1        166 0.004166667  9.584185e-02 1.473694e-04   NA
#> 167         1        167 0.004166667  1.766312e-01 5.005321e-04   NA
#> 168         1        168 0.004166667  1.532974e-02 3.770216e-06   NA
#> 169         1        169 0.004166667  3.129354e-01 1.571109e-03   NA
#> 170         1        170 0.004166667 -5.704536e-01 5.220805e-03   NA
#> 171         1        171 0.004166667  1.635606e-01 4.291949e-04   NA
#> 172         1        172 0.004166667  1.951558e-01 6.110260e-04   NA
#> 173         1        173 0.004166667 -7.361267e-02 8.693647e-05   NA
#> 174         1        174 0.004166667  7.866084e-01 9.926911e-03   NA
#> 175         1        175 0.004166667  4.361303e-01 3.051613e-03   NA
#> 176         1        176 0.004166667  4.847341e-02 3.769677e-05   NA
#> 177         1        177 0.004166667  2.904271e-01 1.353228e-03   NA
#> 178         1        178 0.004166667  2.283807e-01 8.367884e-04   NA
#> 179         1        179 0.004166667  5.305055e-01 4.515197e-03   NA
#> 180         1        180 0.004166667 -7.682329e-01 9.468534e-03   NA
#> 181         1        181 0.004166667 -8.379566e-02 1.126523e-04   NA
#> 182         1        182 0.004166667  4.361303e-01 3.051613e-03   NA
#> 183         1        183 0.004166667  2.588319e-01 1.074812e-03   NA
#> 184         1        184 0.004166667  5.343633e-02 4.581105e-05   NA
#> 185         1        185 0.004166667  3.361088e-01 1.812411e-03   NA
#> 186         1        186 0.004166667  1.012782e+00 1.645619e-02   NA
#> 187         1        187 0.004166667 -4.983556e-01 3.984517e-03   NA
#> 188         1        188 0.004166667  5.540481e-01 4.924837e-03   NA
#> 189         1        189 0.004166667  9.513425e-02 1.452014e-04   NA
#> 190         1        190 0.004166667 -7.472149e-02 8.957523e-05   NA
#> 191         1        191 0.004166667  3.233136e-01 1.677046e-03   NA
#> 192         1        192 0.004166667  3.518315e-01 1.985941e-03   NA
#> 193         1        193 0.004166667  8.384894e-01 1.127956e-02   NA
#> 194         1        194 0.004166667  3.398400e-02 1.852874e-05   NA
#> 195         1        195 0.004166667  2.385462e-01 9.129390e-04   NA
#> 196         1        196 0.004166667 -4.973903e-01 3.969095e-03   NA
#> 197         1        197 0.004166667 -6.884284e-01 7.603516e-03   NA
#> 198         1        198 0.004166667  1.904055e-01 5.816425e-04   NA
#> 199         1        199 0.004166667 -7.884499e-01 9.973444e-03   NA
#> 200         1        200 0.004166667  3.265799e-02 1.711102e-05   NA
#> 201         1        201 0.004166667 -2.738684e-01 1.203319e-03   NA
#> 202         1        202 0.004166667 -5.704536e-01 5.220805e-03   NA
#> 203         1        203 0.004166667 -6.763202e-01 7.338404e-03   NA
#> 204         1        204 0.004166667 -1.090575e+00 1.908129e-02   NA
#> 205         1        205 0.004166667  1.106010e-01 1.962525e-04   NA
#> 206         1        206 0.004166667 -1.117193e-01 2.002410e-04   NA
#> 207         1        207 0.004166667 -8.921091e-02 1.276829e-04   NA
#> 208         1        208 0.004166667  2.129139e-01 7.272856e-04   NA
#> 209         1        209 0.004166667 -2.481117e-01 9.876238e-04   NA
#> 210         1        210 0.004166667  4.406495e-01 3.115182e-03   NA
#> 211         1        211 0.004166667  1.622586e-02 4.223889e-06   NA
#> 212         1        212 0.004166667  2.999505e-01 1.443432e-03   NA
#> 213         1        213 0.004166667 -7.995151e-01 1.025534e-02   NA
#> 214         1        214 0.004166667 -2.970418e-01 1.415572e-03   NA
#> 215         1        215 0.004166667 -3.741954e-01 2.246435e-03   NA
#> 216         1        216 0.004166667  2.183292e-01 7.647516e-04   NA
#> 217         1        217 0.004166667 -4.704320e-01 3.550510e-03   NA
#> 218         1        218 0.004166667 -6.039168e-01 5.851284e-03   NA
#> 219         1        219 0.004166667  2.124840e-01 7.243517e-04   NA
#> 220         1        220 0.004166667  2.129139e-01 7.272856e-04   NA
#> 221         1        221 0.004166667 -2.738684e-01 1.203319e-03   NA
#> 222         1        222 0.004166667 -8.403308e-01 1.132915e-02   NA
#> 223         1        223 0.004166667 -8.403308e-01 1.132915e-02   NA
#> 224         1        224 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 225         1        225 0.004166667  8.664130e-01 1.204334e-02   NA
#> 226         1        226 0.004166667  2.608946e-02 1.092011e-05   NA
#> 227         1        227 0.004166667  8.477587e-01 1.153032e-02   NA
#> 228         1        228 0.004166667  3.284022e-01 1.730251e-03   NA
#> 229         1        229 0.004166667  8.170597e-01 1.071037e-02   NA
#> 230         1        230 0.004166667  1.951558e-01 6.110260e-04   NA
#> 231         1        231 0.004166667 -1.185846e+00 2.256075e-02   NA
#> 232         1        232 0.004166667 -3.526524e-01 1.995219e-03   NA
#> 233         1        233 0.004166667  6.257377e-02 6.281763e-05   NA
#> 234         1        234 0.004166667  3.406419e-01 1.861628e-03   NA
#> 235         1        235 0.004166667 -8.964078e-02 1.289164e-04   NA
#> 236         1        236 0.004166667  2.904271e-01 1.353228e-03   NA
#> 237         1        237 0.004166667 -5.983772e-01 5.744430e-03   NA
#> 238         1        238 0.004166667  1.845604e-01 5.464797e-04   NA
#> 239         1        239 0.004166667 -6.936485e-01 7.719262e-03   NA
#> 240         1        240 0.004166667  9.709536e-01 1.512495e-02   NA
#> 241         2          1 0.004166667 -2.177561e-01 8.757973e-04   NA
#> 242         2          2 0.004166667 -3.078252e-01 1.750134e-03   NA
#> 243         2          3 0.004166667 -5.447094e-01 5.480154e-03   NA
#> 244         2          4 0.004166667 -9.542717e-01 1.681927e-02   NA
#> 245         2          5 0.004166667  5.384911e-01 5.355746e-03   NA
#> 246         2          6 0.004166667  1.243090e-01 2.854094e-04   NA
#> 247         2          7 0.004166667 -6.983545e-01 9.007720e-03   NA
#> 248         2          8 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 249         2          9 0.004166667 -3.535200e-01 2.308293e-03   NA
#> 250         2         10 0.004166667  4.164496e-01 3.203228e-03   NA
#> 251         2         11 0.004166667  5.331736e-01 5.250495e-03   NA
#> 252         2         12 0.004166667  7.217771e-01 9.622084e-03   NA
#> 253         2         13 0.004166667 -1.383356e-01 3.534524e-04   NA
#> 254         2         14 0.004166667 -2.454666e-01 1.112878e-03   NA
#> 255         2         15 0.004166667  6.749526e-01 8.414137e-03   NA
#> 256         2         16 0.004166667  6.438426e-01 7.656361e-03   NA
#> 257         2         17 0.004166667 -6.497092e-01 7.796525e-03   NA
#> 258         2         18 0.004166667 -1.383356e-01 3.534524e-04   NA
#> 259         2         19 0.004166667 -2.102150e-01 8.161882e-04   NA
#> 260         2         20 0.004166667 -2.607482e-01 1.255757e-03   NA
#> 261         2         21 0.004166667 -4.270515e-01 3.368398e-03   NA
#> 262         2         22 0.004166667  8.608246e-01 1.368650e-02   NA
#> 263         2         23 0.004166667  1.175815e-01 2.553531e-04   NA
#> 264         2         24 0.004166667  6.966525e-01 8.963867e-03   NA
#> 265         2         25 0.004166667 -3.742416e-01 2.586825e-03   NA
#> 266         2         26 0.004166667 -4.330621e-01 3.463884e-03   NA
#> 267         2         27 0.004166667  9.042180e-01 1.510112e-02   NA
#> 268         2         28 0.004166667 -4.936971e-01 4.501779e-03   NA
#> 269         2         29 0.004166667  7.524683e-02 1.045778e-04   NA
#> 270         2         30 0.004166667  1.141820e-01 2.408010e-04   NA
#> 271         2         31 0.004166667 -2.202447e-01 8.959300e-04   NA
#> 272         2         32 0.004166667 -7.643148e-05 1.078965e-10   NA
#> 273         2         33 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 274         2         34 0.004166667  7.524683e-02 1.045778e-04   NA
#> 275         2         35 0.004166667  1.093276e+00 2.207612e-02   NA
#> 276         2         36 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 277         2         37 0.004166667 -5.597618e-01 5.787213e-03   NA
#> 278         2         38 0.004166667  6.749526e-01 8.414137e-03   NA
#> 279         2         39 0.004166667 -3.429930e-01 2.172869e-03   NA
#> 280         2         40 0.004166667 -5.990305e-01 6.627670e-03   NA
#> 281         2         41 0.004166667 -2.411795e-01 1.074345e-03   NA
#> 282         2         42 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 283         2         43 0.004166667 -5.273565e-03 5.136550e-07   NA
#> 284         2         44 0.004166667  2.884811e-01 1.537084e-03   NA
#> 285         2         45 0.004166667  1.251438e+00 2.892554e-02   NA
#> 286         2         46 0.004166667  1.065566e+00 2.097121e-02   NA
#> 287         2         47 0.004166667  8.885351e-01 1.458183e-02   NA
#> 288         2         48 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 289         2         49 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 290         2         50 0.004166667  2.646021e-01 1.293152e-03   NA
#> 291         2         51 0.004166667  3.034535e-01 1.700776e-03   NA
#> 292         2         52 0.004166667 -3.427798e-01 2.170168e-03   NA
#> 293         2         53 0.004166667  6.749526e-01 8.414137e-03   NA
#> 294         2         54 0.004166667 -1.106251e-01 2.260323e-04   NA
#> 295         2         55 0.004166667  2.394775e-01 1.059235e-03   NA
#> 296         2         56 0.004166667  2.583647e-02 1.232905e-05   NA
#> 297         2         57 0.004166667 -5.090830e-01 4.786744e-03   NA
#> 298         2         58 0.004166667 -4.659866e-01 4.010605e-03   NA
#> 299         2         59 0.004166667 -1.634350e-01 4.933478e-04   NA
#> 300         2         60 0.004166667  4.856812e-01 4.356779e-03   NA
#> 301         2         61 0.004166667  1.251438e+00 2.892554e-02   NA
#> 302         2         62 0.004166667  5.298945e-01 5.186111e-03   NA
#> 303         2         63 0.004166667  9.042180e-01 1.510112e-02   NA
#> 304         2         64 0.004166667  3.311640e-01 2.025579e-03   NA
#> 305         2         65 0.004166667  5.384911e-01 5.355746e-03   NA
#> 306         2         66 0.004166667 -3.429930e-01 2.172869e-03   NA
#> 307         2         67 0.004166667  3.195911e-01 1.886481e-03   NA
#> 308         2         68 0.004166667 -3.784062e-01 2.644718e-03   NA
#> 309         2         69 0.004166667 -2.436690e-01 1.096639e-03   NA
#> 310         2         70 0.004166667 -1.537215e-01 4.364479e-04   NA
#> 311         2         71 0.004166667  2.135060e-01 8.419440e-04   NA
#> 312         2         72 0.004166667  4.753633e-02 4.173634e-05   NA
#> 313         2         73 0.004166667 -3.533068e-01 2.305510e-03   NA
#> 314         2         74 0.004166667  1.669919e-01 5.150551e-04   NA
#> 315         2         75 0.004166667  3.034535e-01 1.700776e-03   NA
#> 316         2         76 0.004166667 -5.090830e-01 4.786744e-03   NA
#> 317         2         77 0.004166667 -4.355516e-01 3.503823e-03   NA
#> 318         2         78 0.004166667  2.249552e-02 9.346632e-06   NA
#> 319         2         79 0.004166667 -4.604378e-01 3.915659e-03   NA
#> 320         2         80 0.004166667  8.647149e-02 1.381048e-04   NA
#> 321         2         81 0.004166667 -2.100695e-01 8.150587e-04   NA
#> 322         2         82 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 323         2         83 0.004166667  6.940666e-01 8.897444e-03   NA
#> 324         2         84 0.004166667 -3.118647e-02 1.796368e-05   NA
#> 325         2         85 0.004166667  4.753633e-02 4.173634e-05   NA
#> 326         2         86 0.004166667 -2.361279e-01 1.029811e-03   NA
#> 327         2         87 0.004166667  1.452920e-01 3.898940e-04   NA
#> 328         2         88 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 329         2         89 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 330         2         90 0.004166667 -7.537351e-02 1.049302e-04   NA
#> 331         2         91 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 332         2         92 0.004166667  8.278793e-02 1.265893e-04   NA
#> 333         2         93 0.004166667 -1.953586e-01 7.049005e-04   NA
#> 334         2         94 0.004166667 -1.695660e-01 5.310562e-04   NA
#> 335         2         95 0.004166667 -6.267410e-01 7.255030e-03   NA
#> 336         2         96 0.004166667  1.175815e-01 2.553531e-04   NA
#> 337         2         97 0.004166667 -4.270515e-01 3.368398e-03   NA
#> 338         2         98 0.004166667  1.279148e+00 3.022071e-02   NA
#> 339         2         99 0.004166667  3.468469e-01 2.221972e-03   NA
#> 340         2        100 0.004166667 -4.061167e-01 3.046244e-03   NA
#> 341         2        101 0.004166667  7.524683e-02 1.045778e-04   NA
#> 342         2        102 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 343         2        103 0.004166667  3.311640e-01 2.025579e-03   NA
#> 344         2        104 0.004166667  2.799880e-01 1.447911e-03   NA
#> 345         2        105 0.004166667  5.036064e-02 4.684308e-05   NA
#> 346         2        106 0.004166667 -4.376625e-02 3.537868e-05   NA
#> 347         2        107 0.004166667  1.831296e-01 6.194123e-04   NA
#> 348         2        108 0.004166667 -8.160125e-01 1.229863e-02   NA
#> 349         2        109 0.004166667 -3.865480e-01 2.759750e-03   NA
#> 350         2        110 0.004166667  3.905367e-01 2.816999e-03   NA
#> 351         2        111 0.004166667  2.423018e-01 1.084367e-03   NA
#> 352         2        112 0.004166667  3.664156e-01 2.479767e-03   NA
#> 353         2        113 0.004166667  5.298945e-01 5.186111e-03   NA
#> 354         2        114 0.004166667 -7.365920e-01 1.002114e-02   NA
#> 355         2        115 0.004166667  2.210471e-01 9.024698e-04   NA
#> 356         2        116 0.004166667 -7.365920e-01 1.002114e-02   NA
#> 357         2        117 0.004166667  9.291042e-01 1.594380e-02   NA
#> 358         2        118 0.004166667 -2.177561e-01 8.757973e-04   NA
#> 359         2        119 0.004166667  1.452920e-01 3.898940e-04   NA
#> 360         2        120 0.004166667  2.117084e-01 8.278263e-04   NA
#> 361         2        121 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 362         2        122 0.004166667  1.175815e-01 2.553531e-04   NA
#> 363         2        123 0.004166667 -1.893479e-01 6.621921e-04   NA
#> 364         2        124 0.004166667 -6.732551e-01 8.371867e-03   NA
#> 365         2        125 0.004166667 -1.893479e-01 6.621921e-04   NA
#> 366         2        126 0.004166667 -5.989101e-01 6.625007e-03   NA
#> 367         2        127 0.004166667 -4.003000e-01 2.959607e-03   NA
#> 368         2        128 0.004166667 -2.377800e-01 1.044272e-03   NA
#> 369         2        129 0.004166667  2.135060e-01 8.419440e-04   NA
#> 370         2        130 0.004166667  3.311640e-01 2.025579e-03   NA
#> 371         2        131 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 372         2        132 0.004166667 -4.970967e-01 4.563990e-03   NA
#> 373         2        133 0.004166667  3.034535e-01 1.700776e-03   NA
#> 374         2        134 0.004166667 -1.012864e-01 1.894809e-04   NA
#> 375         2        135 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 376         2        136 0.004166667 -5.320513e-01 5.228414e-03   NA
#> 377         2        137 0.004166667  1.175815e-01 2.553531e-04   NA
#> 378         2        138 0.004166667  6.041191e-01 6.740749e-03   NA
#> 379         2        139 0.004166667  9.237867e-01 1.576182e-02   NA
#> 380         2        140 0.004166667 -7.260650e-01 9.736750e-03   NA
#> 381         2        141 0.004166667 -3.276071e-01 1.982301e-03   NA
#> 382         2        142 0.004166667  2.368916e-01 1.036483e-03   NA
#> 383         2        143 0.004166667 -6.962234e-01 8.952827e-03   NA
#> 384         2        144 0.004166667  2.444773e-02 1.103926e-05   NA
#> 385         2        145 0.004166667  7.026631e-01 9.119212e-03   NA
#> 386         2        146 0.004166667  1.554191e-01 4.461404e-04   NA
#> 387         2        147 0.004166667 -2.436690e-01 1.096639e-03   NA
#> 388         2        148 0.004166667  8.608246e-01 1.368650e-02   NA
#> 389         2        149 0.004166667  2.423018e-01 1.084367e-03   NA
#> 390         2        150 0.004166667  8.885351e-01 1.458183e-02   NA
#> 391         2        151 0.004166667  8.647149e-02 1.381048e-04   NA
#> 392         2        152 0.004166667 -4.376625e-02 3.537868e-05   NA
#> 393         2        153 0.004166667  6.300906e-01 7.332786e-03   NA
#> 394         2        154 0.004166667  4.824948e-01 4.299801e-03   NA
#> 395         2        155 0.004166667  1.279148e+00 3.022071e-02   NA
#> 396         2        156 0.004166667  1.303197e-01 3.136771e-04   NA
#> 397         2        157 0.004166667 -5.071651e-01 4.750745e-03   NA
#> 398         2        158 0.004166667  3.468469e-01 2.221972e-03   NA
#> 399         2        159 0.004166667 -7.650002e-01 1.080901e-02   NA
#> 400         2        160 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 401         2        161 0.004166667  1.090090e+00 2.194763e-02   NA
#> 402         2        162 0.004166667 -1.825045e-01 6.151911e-04   NA
#> 403         2        163 0.004166667 -2.100695e-01 8.150587e-04   NA
#> 404         2        164 0.004166667 -4.327273e-01 3.458530e-03   NA
#> 405         2        165 0.004166667  1.065566e+00 2.097121e-02   NA
#> 406         2        166 0.004166667 -3.725895e-01 2.564036e-03   NA
#> 407         2        167 0.004166667 -3.802038e-01 2.669905e-03   NA
#> 408         2        168 0.004166667  8.647149e-02 1.381048e-04   NA
#> 409         2        169 0.004166667 -1.418555e-01 3.716681e-04   NA
#> 410         2        170 0.004166667 -4.659055e-02 4.009209e-05   NA
#> 411         2        171 0.004166667  1.279148e+00 3.022071e-02   NA
#> 412         2        172 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 413         2        173 0.004166667 -4.345249e-01 3.487324e-03   NA
#> 414         2        174 0.004166667 -4.061167e-01 3.046244e-03   NA
#> 415         2        175 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 416         2        176 0.004166667 -5.187965e-01 4.971152e-03   NA
#> 417         2        177 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 418         2        178 0.004166667 -4.883615e-01 4.404999e-03   NA
#> 419         2        179 0.004166667 -4.606510e-01 3.919286e-03   NA
#> 420         2        180 0.004166667 -9.819822e-01 1.781026e-02   NA
#> 421         2        181 0.004166667  1.175815e-01 2.553531e-04   NA
#> 422         2        182 0.004166667 -3.277274e-01 1.983758e-03   NA
#> 423         2        183 0.004166667  8.219732e-01 1.247896e-02   NA
#> 424         2        184 0.004166667 -1.943318e-01 6.975108e-04   NA
#> 425         2        185 0.004166667  2.763407e-02 1.410433e-05   NA
#> 426         2        186 0.004166667 -4.211416e-02 3.275815e-05   NA
#> 427         2        187 0.004166667 -6.732551e-01 8.371867e-03   NA
#> 428         2        188 0.004166667  6.501681e-02 7.807543e-05   NA
#> 429         2        189 0.004166667  3.311640e-01 2.025579e-03   NA
#> 430         2        190 0.004166667 -3.329246e-01 2.047174e-03   NA
#> 431         2        191 0.004166667  1.143952e-01 2.417011e-04   NA
#> 432         2        192 0.004166667 -5.968993e-01 6.580595e-03   NA
#> 433         2        193 0.004166667 -4.327273e-01 3.458530e-03   NA
#> 434         2        194 0.004166667 -7.643148e-05 1.078965e-10   NA
#> 435         2        195 0.004166667 -4.547620e-01 3.819717e-03   NA
#> 436         2        196 0.004166667  7.243630e-01 9.691154e-03   NA
#> 437         2        197 0.004166667 -7.372897e-01 1.004013e-02   NA
#> 438         2        198 0.004166667 -1.260110e-01 2.932784e-04   NA
#> 439         2        199 0.004166667 -3.819282e-01 2.694178e-03   NA
#> 440         2        200 0.004166667  4.579707e-01 3.873810e-03   NA
#> 441         2        201 0.004166667  5.354697e-02 5.295815e-05   NA
#> 442         2        202 0.004166667 -4.659055e-02 4.009209e-05   NA
#> 443         2        203 0.004166667  5.107806e-01 4.818720e-03   NA
#> 444         2        204 0.004166667 -4.096387e-01 3.099309e-03   NA
#> 445         2        205 0.004166667 -3.707035e-01 2.538145e-03   NA
#> 446         2        206 0.004166667 -1.537215e-01 4.364479e-04   NA
#> 447         2        207 0.004166667  1.857955e-01 6.375781e-04   NA
#> 448         2        208 0.004166667  2.135060e-01 8.419440e-04   NA
#> 449         2        209 0.004166667 -6.189340e-01 7.075412e-03   NA
#> 450         2        210 0.004166667 -7.168995e-02 9.492477e-05   NA
#> 451         2        211 0.004166667 -2.377800e-01 1.044272e-03   NA
#> 452         2        212 0.004166667 -5.702888e-01 6.006931e-03   NA
#> 453         2        213 0.004166667  6.966525e-01 8.963867e-03   NA
#> 454         2        214 0.004166667 -1.159426e-01 2.482842e-04   NA
#> 455         2        215 0.004166667  5.384911e-01 5.355746e-03   NA
#> 456         2        216 0.004166667  1.452920e-01 3.898940e-04   NA
#> 457         2        217 0.004166667 -4.019521e-01 2.984087e-03   NA
#> 458         2        218 0.004166667 -2.454666e-01 1.112878e-03   NA
#> 459         2        219 0.004166667  3.473016e-01 2.227802e-03   NA
#> 460         2        220 0.004166667  2.135060e-01 8.419440e-04   NA
#> 461         2        221 0.004166667  5.354697e-02 5.295815e-05   NA
#> 462         2        222 0.004166667 -3.553176e-01 2.331827e-03   NA
#> 463         2        223 0.004166667 -3.553176e-01 2.331827e-03   NA
#> 464         2        224 0.004166667  4.753633e-02 4.173634e-05   NA
#> 465         2        225 0.004166667 -1.614242e-01 4.812828e-04   NA
#> 466         2        226 0.004166667 -8.625266e-01 1.374067e-02   NA
#> 467         2        227 0.004166667 -7.487629e-02 1.035503e-04   NA
#> 468         2        228 0.004166667 -8.437230e-01 1.314809e-02   NA
#> 469         2        229 0.004166667  9.042180e-01 1.510112e-02   NA
#> 470         2        230 0.004166667 -2.419754e-02 1.081447e-05   NA
#> 471         2        231 0.004166667  4.753633e-02 4.173634e-05   NA
#> 472         2        232 0.004166667 -5.196100e-01 4.986755e-03   NA
#> 473         2        233 0.004166667  2.368916e-01 1.036483e-03   NA
#> 474         2        234 0.004166667  4.858944e-01 4.360605e-03   NA
#> 475         2        235 0.004166667  3.195911e-01 1.886481e-03   NA
#> 476         2        236 0.004166667 -4.813725e-01 4.279821e-03   NA
#> 477         2        237 0.004166667 -3.178936e-01 1.866494e-03   NA
#> 478         2        238 0.004166667  7.599858e-02 1.066778e-04   NA
#> 479         2        239 0.004166667  1.392814e-01 3.583019e-04   NA
#> 480         2        240 0.004166667 -2.607482e-01 1.255757e-03   NA
#>     cos2_selected above_average distance2_full distance_selected atypical
#> 1              NA         FALSE             NA        0.37215068    FALSE
#> 2              NA          TRUE             NA        1.12861472    FALSE
#> 3              NA          TRUE             NA        0.85455578    FALSE
#> 4              NA         FALSE             NA        1.06202220    FALSE
#> 5              NA         FALSE             NA        0.65573989    FALSE
#> 6              NA         FALSE             NA        0.49309946    FALSE
#> 7              NA          TRUE             NA        0.86637687    FALSE
#> 8              NA         FALSE             NA        0.44644304    FALSE
#> 9              NA         FALSE             NA        0.36073188    FALSE
#> 10             NA         FALSE             NA        0.57861325    FALSE
#> 11             NA         FALSE             NA        0.54059838    FALSE
#> 12             NA         FALSE             NA        0.77042404    FALSE
#> 13             NA          TRUE             NA        1.07161753    FALSE
#> 14             NA          TRUE             NA        0.65189675    FALSE
#> 15             NA         FALSE             NA        0.70109404    FALSE
#> 16             NA         FALSE             NA        0.65017708    FALSE
#> 17             NA          TRUE             NA        1.24396110    FALSE
#> 18             NA          TRUE             NA        1.07161753    FALSE
#> 19             NA         FALSE             NA        0.39093222    FALSE
#> 20             NA          TRUE             NA        1.00535593    FALSE
#> 21             NA          TRUE             NA        0.68898334    FALSE
#> 22             NA         FALSE             NA        0.91591408    FALSE
#> 23             NA         FALSE             NA        0.14438535    FALSE
#> 24             NA          TRUE             NA        1.06044760    FALSE
#> 25             NA         FALSE             NA        0.41034628    FALSE
#> 26             NA         FALSE             NA        0.57044842    FALSE
#> 27             NA          TRUE             NA        1.21868646    FALSE
#> 28             NA          TRUE             NA        1.08184684    FALSE
#> 29             NA          TRUE             NA        0.88691896    FALSE
#> 30             NA         FALSE             NA        0.33736467    FALSE
#> 31             NA          TRUE             NA        0.69901737    FALSE
#> 32             NA         FALSE             NA        0.03398408    FALSE
#> 33             NA         FALSE             NA        0.44644304    FALSE
#> 34             NA          TRUE             NA        0.88691896    FALSE
#> 35             NA         FALSE             NA        1.13025736    FALSE
#> 36             NA         FALSE             NA        0.44644304    FALSE
#> 37             NA          TRUE             NA        0.85093637    FALSE
#> 38             NA         FALSE             NA        0.70109404    FALSE
#> 39             NA         FALSE             NA        0.53664404    FALSE
#> 40             NA         FALSE             NA        0.72489328    FALSE
#> 41             NA         FALSE             NA        0.48213466    FALSE
#> 42             NA         FALSE             NA        0.22832664    FALSE
#> 43             NA         FALSE             NA        0.47689698    FALSE
#> 44             NA         FALSE             NA        0.28863697    FALSE
#> 45             NA         FALSE             NA        1.25908551     TRUE
#> 46             NA         FALSE             NA        1.06567658    FALSE
#> 47             NA         FALSE             NA        0.88859990    FALSE
#> 48             NA          TRUE             NA        1.16497084    FALSE
#> 49             NA         FALSE             NA        0.56219872    FALSE
#> 50             NA         FALSE             NA        0.45057665    FALSE
#> 51             NA         FALSE             NA        0.36732697    FALSE
#> 52             NA         FALSE             NA        0.54102801    FALSE
#> 53             NA         FALSE             NA        0.70109404    FALSE
#> 54             NA          TRUE             NA        0.76852987    FALSE
#> 55             NA          TRUE             NA        0.74384731    FALSE
#> 56             NA          TRUE             NA        0.57657238    FALSE
#> 57             NA         FALSE             NA        0.50921741    FALSE
#> 58             NA          TRUE             NA        0.80833786    FALSE
#> 59             NA         FALSE             NA        0.17137155    FALSE
#> 60             NA         FALSE             NA        0.58988619    FALSE
#> 61             NA         FALSE             NA        1.25908551     TRUE
#> 62             NA          TRUE             NA        0.74196916    FALSE
#> 63             NA          TRUE             NA        1.21868646    FALSE
#> 64             NA         FALSE             NA        0.34455783    FALSE
#> 65             NA         FALSE             NA        0.65573989    FALSE
#> 66             NA         FALSE             NA        0.53664404    FALSE
#> 67             NA         FALSE             NA        0.33192464    FALSE
#> 68             NA          TRUE             NA        1.15261935    FALSE
#> 69             NA         FALSE             NA        0.39287746    FALSE
#> 70             NA         FALSE             NA        0.19003027    FALSE
#> 71             NA         FALSE             NA        0.30152470    FALSE
#> 72             NA          TRUE             NA        1.18679841    FALSE
#> 73             NA         FALSE             NA        0.36173491    FALSE
#> 74             NA         FALSE             NA        0.42564898    FALSE
#> 75             NA         FALSE             NA        0.36732697    FALSE
#> 76             NA         FALSE             NA        0.50921741    FALSE
#> 77             NA         FALSE             NA        0.64859783    FALSE
#> 78             NA         FALSE             NA        0.48244826    FALSE
#> 79             NA          TRUE             NA        0.70688745    FALSE
#> 80             NA         FALSE             NA        0.08781981    FALSE
#> 81             NA         FALSE             NA        0.38141360    FALSE
#> 82             NA         FALSE             NA        0.22832664    FALSE
#> 83             NA         FALSE             NA        0.69483634    FALSE
#> 84             NA         FALSE             NA        0.13671396    FALSE
#> 85             NA          TRUE             NA        1.18679841    FALSE
#> 86             NA         FALSE             NA        0.36656035    FALSE
#> 87             NA         FALSE             NA        0.26225445    FALSE
#> 88             NA         FALSE             NA        0.22832664    FALSE
#> 89             NA         FALSE             NA        0.19665019    FALSE
#> 90             NA         FALSE             NA        0.49201934    FALSE
#> 91             NA         FALSE             NA        0.44644304    FALSE
#> 92             NA          TRUE             NA        0.91528326    FALSE
#> 93             NA         FALSE             NA        0.40393256    FALSE
#> 94             NA         FALSE             NA        0.16991026    FALSE
#> 95             NA         FALSE             NA        0.63565529    FALSE
#> 96             NA         FALSE             NA        0.14438535    FALSE
#> 97             NA          TRUE             NA        0.68898334    FALSE
#> 98             NA         FALSE             NA        1.28956278     TRUE
#> 99             NA          TRUE             NA        0.98594918    FALSE
#> 100            NA          TRUE             NA        0.88525907    FALSE
#> 101            NA          TRUE             NA        0.88691896    FALSE
#> 102            NA         FALSE             NA        0.22832664    FALSE
#> 103            NA         FALSE             NA        0.34455783    FALSE
#> 104            NA          TRUE             NA        0.64966355    FALSE
#> 105            NA         FALSE             NA        0.14244058    FALSE
#> 106            NA          TRUE             NA        0.74991154    FALSE
#> 107            NA         FALSE             NA        0.32970858    FALSE
#> 108            NA          TRUE             NA        1.03123260    FALSE
#> 109            NA         FALSE             NA        0.45140819    FALSE
#> 110            NA         FALSE             NA        0.44260390    FALSE
#> 111            NA          TRUE             NA        0.66086470    FALSE
#> 112            NA         FALSE             NA        0.52033911    FALSE
#> 113            NA          TRUE             NA        0.74196916    FALSE
#> 114            NA         FALSE             NA        0.74803357    FALSE
#> 115            NA         FALSE             NA        0.28831438    FALSE
#> 116            NA         FALSE             NA        0.74803357    FALSE
#> 117            NA         FALSE             NA        0.95036598    FALSE
#> 118            NA         FALSE             NA        0.37215068    FALSE
#> 119            NA         FALSE             NA        0.26225445    FALSE
#> 120            NA          TRUE             NA        0.73053711    FALSE
#> 121            NA         FALSE             NA        0.19665019    FALSE
#> 122            NA         FALSE             NA        0.14438535    FALSE
#> 123            NA          TRUE             NA        0.58965727    FALSE
#> 124            NA         FALSE             NA        0.83763405    FALSE
#> 125            NA          TRUE             NA        0.58965727    FALSE
#> 126            NA          TRUE             NA        0.82413355    FALSE
#> 127            NA         FALSE             NA        0.45032514    FALSE
#> 128            NA         FALSE             NA        0.23833295    FALSE
#> 129            NA         FALSE             NA        0.30152470    FALSE
#> 130            NA         FALSE             NA        0.34455783    FALSE
#> 131            NA         FALSE             NA        0.22832664    FALSE
#> 132            NA          TRUE             NA        0.74983458    FALSE
#> 133            NA         FALSE             NA        0.36732697    FALSE
#> 134            NA         FALSE             NA        0.15992757    FALSE
#> 135            NA          TRUE             NA        1.16497084    FALSE
#> 136            NA          TRUE             NA        1.08276690    FALSE
#> 137            NA         FALSE             NA        0.14438535    FALSE
#> 138            NA         FALSE             NA        0.71755775    FALSE
#> 139            NA         FALSE             NA        0.96065467    FALSE
#> 140            NA         FALSE             NA        0.75599753    FALSE
#> 141            NA          TRUE             NA        0.63007310    FALSE
#> 142            NA         FALSE             NA        0.24501652    FALSE
#> 143            NA         FALSE             NA        0.83246770    FALSE
#> 144            NA          TRUE             NA        0.74362005    FALSE
#> 145            NA         FALSE             NA        0.71160615    FALSE
#> 146            NA          TRUE             NA        0.59688798    FALSE
#> 147            NA         FALSE             NA        0.39287746    FALSE
#> 148            NA         FALSE             NA        0.91591408    FALSE
#> 149            NA          TRUE             NA        0.66086470    FALSE
#> 150            NA         FALSE             NA        0.88859990    FALSE
#> 151            NA         FALSE             NA        0.08781981    FALSE
#> 152            NA          TRUE             NA        0.74991154    FALSE
#> 153            NA          TRUE             NA        0.82332375    FALSE
#> 154            NA          TRUE             NA        0.88498875    FALSE
#> 155            NA         FALSE             NA        1.28956278     TRUE
#> 156            NA         FALSE             NA        0.45391410    FALSE
#> 157            NA         FALSE             NA        0.51252549    FALSE
#> 158            NA          TRUE             NA        0.98594918    FALSE
#> 159            NA          TRUE             NA        1.25156738    FALSE
#> 160            NA         FALSE             NA        0.54554096    FALSE
#> 161            NA          TRUE             NA        1.29218589     TRUE
#> 162            NA         FALSE             NA        0.18456137    FALSE
#> 163            NA         FALSE             NA        0.38141360    FALSE
#> 164            NA          TRUE             NA        0.94356626    FALSE
#> 165            NA         FALSE             NA        1.06567658    FALSE
#> 166            NA         FALSE             NA        0.38471883    FALSE
#> 167            NA         FALSE             NA        0.41922966    FALSE
#> 168            NA         FALSE             NA        0.08781981    FALSE
#> 169            NA         FALSE             NA        0.34358633    FALSE
#> 170            NA          TRUE             NA        0.57235299    FALSE
#> 171            NA         FALSE             NA        1.28956278     TRUE
#> 172            NA         FALSE             NA        0.19665019    FALSE
#> 173            NA         FALSE             NA        0.44071610    FALSE
#> 174            NA          TRUE             NA        0.88525907    FALSE
#> 175            NA         FALSE             NA        0.54554096    FALSE
#> 176            NA         FALSE             NA        0.52105613    FALSE
#> 177            NA         FALSE             NA        0.56219872    FALSE
#> 178            NA         FALSE             NA        0.53912398    FALSE
#> 179            NA          TRUE             NA        0.70259192    FALSE
#> 180            NA          TRUE             NA        1.24678416    FALSE
#> 181            NA         FALSE             NA        0.14438535    FALSE
#> 182            NA         FALSE             NA        0.54554096    FALSE
#> 183            NA         FALSE             NA        0.86176209    FALSE
#> 184            NA         FALSE             NA        0.20154480    FALSE
#> 185            NA         FALSE             NA        0.33724290    FALSE
#> 186            NA          TRUE             NA        1.01365762    FALSE
#> 187            NA         FALSE             NA        0.83763405    FALSE
#> 188            NA          TRUE             NA        0.55784987    FALSE
#> 189            NA         FALSE             NA        0.34455783    FALSE
#> 190            NA         FALSE             NA        0.34120679    FALSE
#> 191            NA         FALSE             NA        0.34295472    FALSE
#> 192            NA         FALSE             NA        0.69287388    FALSE
#> 193            NA          TRUE             NA        0.94356626    FALSE
#> 194            NA         FALSE             NA        0.03398408    FALSE
#> 195            NA         FALSE             NA        0.51352965    FALSE
#> 196            NA         FALSE             NA        0.87869156    FALSE
#> 197            NA          TRUE             NA        1.00872678    FALSE
#> 198            NA         FALSE             NA        0.22832664    FALSE
#> 199            NA          TRUE             NA        0.87608355    FALSE
#> 200            NA         FALSE             NA        0.45913361    FALSE
#> 201            NA         FALSE             NA        0.27905408    FALSE
#> 202            NA          TRUE             NA        0.57235299    FALSE
#> 203            NA          TRUE             NA        0.84752923    FALSE
#> 204            NA          TRUE             NA        1.16497084    FALSE
#> 205            NA         FALSE             NA        0.38685098    FALSE
#> 206            NA         FALSE             NA        0.19003027    FALSE
#> 207            NA         FALSE             NA        0.20610327    FALSE
#> 208            NA         FALSE             NA        0.30152470    FALSE
#> 209            NA         FALSE             NA        0.66681240    FALSE
#> 210            NA         FALSE             NA        0.44644304    FALSE
#> 211            NA         FALSE             NA        0.23833295    FALSE
#> 212            NA         FALSE             NA        0.64435985    FALSE
#> 213            NA          TRUE             NA        1.06044760    FALSE
#> 214            NA         FALSE             NA        0.31886754    FALSE
#> 215            NA         FALSE             NA        0.65573989    FALSE
#> 216            NA         FALSE             NA        0.26225445    FALSE
#> 217            NA         FALSE             NA        0.61876632    FALSE
#> 218            NA          TRUE             NA        0.65189675    FALSE
#> 219            NA         FALSE             NA        0.40714603    FALSE
#> 220            NA         FALSE             NA        0.30152470    FALSE
#> 221            NA         FALSE             NA        0.27905408    FALSE
#> 222            NA          TRUE             NA        0.91236312    FALSE
#> 223            NA          TRUE             NA        0.91236312    FALSE
#> 224            NA          TRUE             NA        1.18679841    FALSE
#> 225            NA          TRUE             NA        0.88132242    FALSE
#> 226            NA         FALSE             NA        0.86292108    FALSE
#> 227            NA          TRUE             NA        0.85105892    FALSE
#> 228            NA         FALSE             NA        0.90538194    FALSE
#> 229            NA          TRUE             NA        1.21868646    FALSE
#> 230            NA         FALSE             NA        0.19665019    FALSE
#> 231            NA          TRUE             NA        1.18679841    FALSE
#> 232            NA         FALSE             NA        0.62797952    FALSE
#> 233            NA         FALSE             NA        0.24501652    FALSE
#> 234            NA         FALSE             NA        0.59340560    FALSE
#> 235            NA         FALSE             NA        0.33192464    FALSE
#> 236            NA         FALSE             NA        0.56219872    FALSE
#> 237            NA          TRUE             NA        0.67757773    FALSE
#> 238            NA         FALSE             NA        0.19959542    FALSE
#> 239            NA          TRUE             NA        0.70749381    FALSE
#> 240            NA          TRUE             NA        1.00535593    FALSE
#> 241            NA         FALSE             NA        0.37215068    FALSE
#> 242            NA         FALSE             NA        1.12861472    FALSE
#> 243            NA          TRUE             NA        0.85455578    FALSE
#> 244            NA          TRUE             NA        1.06202220    FALSE
#> 245            NA          TRUE             NA        0.65573989    FALSE
#> 246            NA         FALSE             NA        0.49309946    FALSE
#> 247            NA          TRUE             NA        0.86637687    FALSE
#> 248            NA         FALSE             NA        0.44644304    FALSE
#> 249            NA         FALSE             NA        0.36073188    FALSE
#> 250            NA         FALSE             NA        0.57861325    FALSE
#> 251            NA          TRUE             NA        0.54059838    FALSE
#> 252            NA          TRUE             NA        0.77042404    FALSE
#> 253            NA         FALSE             NA        1.07161753    FALSE
#> 254            NA         FALSE             NA        0.65189675    FALSE
#> 255            NA          TRUE             NA        0.70109404    FALSE
#> 256            NA          TRUE             NA        0.65017708    FALSE
#> 257            NA          TRUE             NA        1.24396110    FALSE
#> 258            NA         FALSE             NA        1.07161753    FALSE
#> 259            NA         FALSE             NA        0.39093222    FALSE
#> 260            NA         FALSE             NA        1.00535593    FALSE
#> 261            NA         FALSE             NA        0.68898334    FALSE
#> 262            NA          TRUE             NA        0.91591408    FALSE
#> 263            NA         FALSE             NA        0.14438535    FALSE
#> 264            NA          TRUE             NA        1.06044760    FALSE
#> 265            NA         FALSE             NA        0.41034628    FALSE
#> 266            NA         FALSE             NA        0.57044842    FALSE
#> 267            NA          TRUE             NA        1.21868646    FALSE
#> 268            NA          TRUE             NA        1.08184684    FALSE
#> 269            NA         FALSE             NA        0.88691896    FALSE
#> 270            NA         FALSE             NA        0.33736467    FALSE
#> 271            NA         FALSE             NA        0.69901737    FALSE
#> 272            NA         FALSE             NA        0.03398408    FALSE
#> 273            NA         FALSE             NA        0.44644304    FALSE
#> 274            NA         FALSE             NA        0.88691896    FALSE
#> 275            NA          TRUE             NA        1.13025736    FALSE
#> 276            NA         FALSE             NA        0.44644304    FALSE
#> 277            NA          TRUE             NA        0.85093637    FALSE
#> 278            NA          TRUE             NA        0.70109404    FALSE
#> 279            NA         FALSE             NA        0.53664404    FALSE
#> 280            NA          TRUE             NA        0.72489328    FALSE
#> 281            NA         FALSE             NA        0.48213466    FALSE
#> 282            NA         FALSE             NA        0.22832664    FALSE
#> 283            NA         FALSE             NA        0.47689698    FALSE
#> 284            NA         FALSE             NA        0.28863697    FALSE
#> 285            NA          TRUE             NA        1.25908551     TRUE
#> 286            NA          TRUE             NA        1.06567658    FALSE
#> 287            NA          TRUE             NA        0.88859990    FALSE
#> 288            NA         FALSE             NA        1.16497084    FALSE
#> 289            NA          TRUE             NA        0.56219872    FALSE
#> 290            NA         FALSE             NA        0.45057665    FALSE
#> 291            NA         FALSE             NA        0.36732697    FALSE
#> 292            NA         FALSE             NA        0.54102801    FALSE
#> 293            NA          TRUE             NA        0.70109404    FALSE
#> 294            NA         FALSE             NA        0.76852987    FALSE
#> 295            NA         FALSE             NA        0.74384731    FALSE
#> 296            NA         FALSE             NA        0.57657238    FALSE
#> 297            NA          TRUE             NA        0.50921741    FALSE
#> 298            NA         FALSE             NA        0.80833786    FALSE
#> 299            NA         FALSE             NA        0.17137155    FALSE
#> 300            NA          TRUE             NA        0.58988619    FALSE
#> 301            NA          TRUE             NA        1.25908551     TRUE
#> 302            NA          TRUE             NA        0.74196916    FALSE
#> 303            NA          TRUE             NA        1.21868646    FALSE
#> 304            NA         FALSE             NA        0.34455783    FALSE
#> 305            NA          TRUE             NA        0.65573989    FALSE
#> 306            NA         FALSE             NA        0.53664404    FALSE
#> 307            NA         FALSE             NA        0.33192464    FALSE
#> 308            NA         FALSE             NA        1.15261935    FALSE
#> 309            NA         FALSE             NA        0.39287746    FALSE
#> 310            NA         FALSE             NA        0.19003027    FALSE
#> 311            NA         FALSE             NA        0.30152470    FALSE
#> 312            NA         FALSE             NA        1.18679841    FALSE
#> 313            NA         FALSE             NA        0.36173491    FALSE
#> 314            NA         FALSE             NA        0.42564898    FALSE
#> 315            NA         FALSE             NA        0.36732697    FALSE
#> 316            NA          TRUE             NA        0.50921741    FALSE
#> 317            NA         FALSE             NA        0.64859783    FALSE
#> 318            NA         FALSE             NA        0.48244826    FALSE
#> 319            NA         FALSE             NA        0.70688745    FALSE
#> 320            NA         FALSE             NA        0.08781981    FALSE
#> 321            NA         FALSE             NA        0.38141360    FALSE
#> 322            NA         FALSE             NA        0.22832664    FALSE
#> 323            NA          TRUE             NA        0.69483634    FALSE
#> 324            NA         FALSE             NA        0.13671396    FALSE
#> 325            NA         FALSE             NA        1.18679841    FALSE
#> 326            NA         FALSE             NA        0.36656035    FALSE
#> 327            NA         FALSE             NA        0.26225445    FALSE
#> 328            NA         FALSE             NA        0.22832664    FALSE
#> 329            NA         FALSE             NA        0.19665019    FALSE
#> 330            NA         FALSE             NA        0.49201934    FALSE
#> 331            NA         FALSE             NA        0.44644304    FALSE
#> 332            NA         FALSE             NA        0.91528326    FALSE
#> 333            NA         FALSE             NA        0.40393256    FALSE
#> 334            NA         FALSE             NA        0.16991026    FALSE
#> 335            NA          TRUE             NA        0.63565529    FALSE
#> 336            NA         FALSE             NA        0.14438535    FALSE
#> 337            NA         FALSE             NA        0.68898334    FALSE
#> 338            NA          TRUE             NA        1.28956278     TRUE
#> 339            NA         FALSE             NA        0.98594918    FALSE
#> 340            NA         FALSE             NA        0.88525907    FALSE
#> 341            NA         FALSE             NA        0.88691896    FALSE
#> 342            NA         FALSE             NA        0.22832664    FALSE
#> 343            NA         FALSE             NA        0.34455783    FALSE
#> 344            NA         FALSE             NA        0.64966355    FALSE
#> 345            NA         FALSE             NA        0.14244058    FALSE
#> 346            NA         FALSE             NA        0.74991154    FALSE
#> 347            NA         FALSE             NA        0.32970858    FALSE
#> 348            NA          TRUE             NA        1.03123260    FALSE
#> 349            NA         FALSE             NA        0.45140819    FALSE
#> 350            NA         FALSE             NA        0.44260390    FALSE
#> 351            NA         FALSE             NA        0.66086470    FALSE
#> 352            NA         FALSE             NA        0.52033911    FALSE
#> 353            NA          TRUE             NA        0.74196916    FALSE
#> 354            NA          TRUE             NA        0.74803357    FALSE
#> 355            NA         FALSE             NA        0.28831438    FALSE
#> 356            NA          TRUE             NA        0.74803357    FALSE
#> 357            NA          TRUE             NA        0.95036598    FALSE
#> 358            NA         FALSE             NA        0.37215068    FALSE
#> 359            NA         FALSE             NA        0.26225445    FALSE
#> 360            NA         FALSE             NA        0.73053711    FALSE
#> 361            NA         FALSE             NA        0.19665019    FALSE
#> 362            NA         FALSE             NA        0.14438535    FALSE
#> 363            NA         FALSE             NA        0.58965727    FALSE
#> 364            NA          TRUE             NA        0.83763405    FALSE
#> 365            NA         FALSE             NA        0.58965727    FALSE
#> 366            NA          TRUE             NA        0.82413355    FALSE
#> 367            NA         FALSE             NA        0.45032514    FALSE
#> 368            NA         FALSE             NA        0.23833295    FALSE
#> 369            NA         FALSE             NA        0.30152470    FALSE
#> 370            NA         FALSE             NA        0.34455783    FALSE
#> 371            NA         FALSE             NA        0.22832664    FALSE
#> 372            NA          TRUE             NA        0.74983458    FALSE
#> 373            NA         FALSE             NA        0.36732697    FALSE
#> 374            NA         FALSE             NA        0.15992757    FALSE
#> 375            NA         FALSE             NA        1.16497084    FALSE
#> 376            NA          TRUE             NA        1.08276690    FALSE
#> 377            NA         FALSE             NA        0.14438535    FALSE
#> 378            NA          TRUE             NA        0.71755775    FALSE
#> 379            NA          TRUE             NA        0.96065467    FALSE
#> 380            NA          TRUE             NA        0.75599753    FALSE
#> 381            NA         FALSE             NA        0.63007310    FALSE
#> 382            NA         FALSE             NA        0.24501652    FALSE
#> 383            NA          TRUE             NA        0.83246770    FALSE
#> 384            NA         FALSE             NA        0.74362005    FALSE
#> 385            NA          TRUE             NA        0.71160615    FALSE
#> 386            NA         FALSE             NA        0.59688798    FALSE
#> 387            NA         FALSE             NA        0.39287746    FALSE
#> 388            NA          TRUE             NA        0.91591408    FALSE
#> 389            NA         FALSE             NA        0.66086470    FALSE
#> 390            NA          TRUE             NA        0.88859990    FALSE
#> 391            NA         FALSE             NA        0.08781981    FALSE
#> 392            NA         FALSE             NA        0.74991154    FALSE
#> 393            NA          TRUE             NA        0.82332375    FALSE
#> 394            NA          TRUE             NA        0.88498875    FALSE
#> 395            NA          TRUE             NA        1.28956278     TRUE
#> 396            NA         FALSE             NA        0.45391410    FALSE
#> 397            NA          TRUE             NA        0.51252549    FALSE
#> 398            NA         FALSE             NA        0.98594918    FALSE
#> 399            NA          TRUE             NA        1.25156738    FALSE
#> 400            NA         FALSE             NA        0.54554096    FALSE
#> 401            NA          TRUE             NA        1.29218589     TRUE
#> 402            NA         FALSE             NA        0.18456137    FALSE
#> 403            NA         FALSE             NA        0.38141360    FALSE
#> 404            NA         FALSE             NA        0.94356626    FALSE
#> 405            NA          TRUE             NA        1.06567658    FALSE
#> 406            NA         FALSE             NA        0.38471883    FALSE
#> 407            NA         FALSE             NA        0.41922966    FALSE
#> 408            NA         FALSE             NA        0.08781981    FALSE
#> 409            NA         FALSE             NA        0.34358633    FALSE
#> 410            NA         FALSE             NA        0.57235299    FALSE
#> 411            NA          TRUE             NA        1.28956278     TRUE
#> 412            NA         FALSE             NA        0.19665019    FALSE
#> 413            NA         FALSE             NA        0.44071610    FALSE
#> 414            NA         FALSE             NA        0.88525907    FALSE
#> 415            NA         FALSE             NA        0.54554096    FALSE
#> 416            NA          TRUE             NA        0.52105613    FALSE
#> 417            NA          TRUE             NA        0.56219872    FALSE
#> 418            NA          TRUE             NA        0.53912398    FALSE
#> 419            NA         FALSE             NA        0.70259192    FALSE
#> 420            NA          TRUE             NA        1.24678416    FALSE
#> 421            NA         FALSE             NA        0.14438535    FALSE
#> 422            NA         FALSE             NA        0.54554096    FALSE
#> 423            NA          TRUE             NA        0.86176209    FALSE
#> 424            NA         FALSE             NA        0.20154480    FALSE
#> 425            NA         FALSE             NA        0.33724290    FALSE
#> 426            NA         FALSE             NA        1.01365762    FALSE
#> 427            NA          TRUE             NA        0.83763405    FALSE
#> 428            NA         FALSE             NA        0.55784987    FALSE
#> 429            NA         FALSE             NA        0.34455783    FALSE
#> 430            NA         FALSE             NA        0.34120679    FALSE
#> 431            NA         FALSE             NA        0.34295472    FALSE
#> 432            NA          TRUE             NA        0.69287388    FALSE
#> 433            NA         FALSE             NA        0.94356626    FALSE
#> 434            NA         FALSE             NA        0.03398408    FALSE
#> 435            NA         FALSE             NA        0.51352965    FALSE
#> 436            NA          TRUE             NA        0.87869156    FALSE
#> 437            NA          TRUE             NA        1.00872678    FALSE
#> 438            NA         FALSE             NA        0.22832664    FALSE
#> 439            NA         FALSE             NA        0.87608355    FALSE
#> 440            NA         FALSE             NA        0.45913361    FALSE
#> 441            NA         FALSE             NA        0.27905408    FALSE
#> 442            NA         FALSE             NA        0.57235299    FALSE
#> 443            NA          TRUE             NA        0.84752923    FALSE
#> 444            NA         FALSE             NA        1.16497084    FALSE
#> 445            NA         FALSE             NA        0.38685098    FALSE
#> 446            NA         FALSE             NA        0.19003027    FALSE
#> 447            NA         FALSE             NA        0.20610327    FALSE
#> 448            NA         FALSE             NA        0.30152470    FALSE
#> 449            NA          TRUE             NA        0.66681240    FALSE
#> 450            NA         FALSE             NA        0.44644304    FALSE
#> 451            NA         FALSE             NA        0.23833295    FALSE
#> 452            NA          TRUE             NA        0.64435985    FALSE
#> 453            NA          TRUE             NA        1.06044760    FALSE
#> 454            NA         FALSE             NA        0.31886754    FALSE
#> 455            NA          TRUE             NA        0.65573989    FALSE
#> 456            NA         FALSE             NA        0.26225445    FALSE
#> 457            NA         FALSE             NA        0.61876632    FALSE
#> 458            NA         FALSE             NA        0.65189675    FALSE
#> 459            NA         FALSE             NA        0.40714603    FALSE
#> 460            NA         FALSE             NA        0.30152470    FALSE
#> 461            NA         FALSE             NA        0.27905408    FALSE
#> 462            NA         FALSE             NA        0.91236312    FALSE
#> 463            NA         FALSE             NA        0.91236312    FALSE
#> 464            NA         FALSE             NA        1.18679841    FALSE
#> 465            NA         FALSE             NA        0.88132242    FALSE
#> 466            NA          TRUE             NA        0.86292108    FALSE
#> 467            NA         FALSE             NA        0.85105892    FALSE
#> 468            NA          TRUE             NA        0.90538194    FALSE
#> 469            NA          TRUE             NA        1.21868646    FALSE
#> 470            NA         FALSE             NA        0.19665019    FALSE
#> 471            NA         FALSE             NA        1.18679841    FALSE
#> 472            NA          TRUE             NA        0.62797952    FALSE
#> 473            NA         FALSE             NA        0.24501652    FALSE
#> 474            NA          TRUE             NA        0.59340560    FALSE
#> 475            NA         FALSE             NA        0.33192464    FALSE
#> 476            NA          TRUE             NA        0.56219872    FALSE
#> 477            NA         FALSE             NA        0.67757773    FALSE
#> 478            NA         FALSE             NA        0.19959542    FALSE
#> 479            NA         FALSE             NA        0.70749381    FALSE
#> 480            NA         FALSE             NA        1.00535593    FALSE
#> 
#> $variable_contrib
#>                  Dim1        Dim2
#> region     0.01672236 0.192477187
#> farm_size  0.21121170 0.148998828
#> extension  0.27415514 0.387154464
#> adoption   0.13596828 0.001143809
#> soil_test  0.29841325 0.033960115
#> irrigation 0.06352927 0.236265598
#> 
#> $eta2
#>                  Dim1        Dim2
#> region     0.02605797 0.260529129
#> farm_size  0.32912514 0.201678627
#> extension  0.42720811 0.524036208
#> adoption   0.21187547 0.001548212
#> soil_test  0.46500882 0.045967002
#> irrigation 0.09899585 0.319799304
#> 
#> $v_test
#>                              Dim1       Dim2
#> region:Coastal zone     0.5771117 -7.1141116
#> region:Highland         1.7735774  0.7839243
#> region:Interior        -2.4360230  6.1796537
#> farm_size:small        -5.9205786  6.5224868
#> farm_size:medium       -0.5000713 -6.2884427
#> farm_size:large         8.6230327 -1.0038569
#> extension:cooperative   5.4462208 -4.4764334
#> extension:none         -9.4850458 -3.6297311
#> extension:private      -0.2381596 10.9942412
#> extension:public        3.4236305 -2.3559334
#> adoption:no            -7.1160549 -0.6082949
#> adoption:yes            7.1160549  0.6082949
#> soil_test:no          -10.5421586 -3.3145307
#> soil_test:yes          10.5421586  3.3145307
#> irrigation:drip         1.7492994  7.7063177
#> irrigation:rainfed     -4.8073579 -0.2536412
#> irrigation:sprinkler    3.8506922 -6.1562015
#> 
#> $individual_contrib
#>             Dim1         Dim2
#> 1   1.461209e-03 8.757973e-04
#> 2   1.891543e-02 1.750134e-03
#> 3   6.955740e-03 5.480154e-03
#> 4   3.485541e-03 1.681927e-02
#> 5   2.246435e-03 5.355746e-03
#> 6   3.652996e-03 2.854094e-04
#> 7   4.217973e-03 9.007720e-03
#> 8   3.115182e-03 9.492477e-05
#> 9   8.264135e-05 2.308293e-03
#> 10  2.588815e-03 3.203228e-03
#> 11  1.279069e-04 5.250495e-03
#> 12  1.164609e-03 9.622084e-03
#> 13  1.811667e-02 3.534524e-04
#> 14  5.851284e-03 1.112878e-03
#> 15  5.771105e-04 8.414137e-03
#> 16  1.315068e-04 7.656361e-03
#> 17  1.805393e-02 7.796525e-03
#> 18  1.811667e-02 3.534524e-04
#> 19  1.742919e-03 8.161882e-04
#> 20  1.512495e-02 1.255757e-03
#> 21  4.689894e-03 3.368398e-03
#> 22  1.570324e-03 1.368650e-02
#> 23  1.126523e-04 2.553531e-04
#> 24  1.025534e-02 8.963867e-03
#> 25  4.544671e-04 2.586825e-03
#> 26  2.211884e-03 3.463884e-03
#> 27  1.071037e-02 1.510112e-02
#> 28  1.486673e-02 4.501779e-03
#> 29  1.252932e-02 1.045778e-04
#> 30  1.616814e-03 2.408010e-04
#> 31  7.060990e-03 8.959300e-04
#> 32  1.852874e-05 1.078965e-10
#> 33  3.115182e-03 9.492477e-05
#> 34  1.252932e-02 1.045778e-04
#> 35  1.319230e-03 2.207612e-02
#> 36  3.115182e-03 9.492477e-05
#> 37  6.589986e-03 5.787213e-03
#> 38  5.771105e-04 8.414137e-03
#> 39  2.732878e-03 2.172869e-03
#> 40  2.673359e-03 6.627670e-03
#> 41  2.796148e-03 1.074345e-03
#> 42  5.816425e-04 2.932784e-04
#> 43  3.648320e-03 5.136550e-07
#> 44  1.443231e-06 1.537084e-03
#> 45  3.080341e-04 2.892554e-02
#> 46  3.789688e-06 2.097121e-02
#> 47  1.847949e-06 1.458183e-02
#> 48  1.908129e-02 3.099309e-03
#> 49  1.353228e-03 4.279821e-03
#> 50  2.133856e-03 1.293152e-03
#> 51  6.873817e-04 1.700776e-03
#> 52  2.811021e-03 2.170168e-03
#> 53  5.771105e-04 8.414137e-03
#> 54  9.279517e-03 2.260323e-04
#> 55  7.956883e-03 1.059235e-03
#> 56  5.322696e-03 1.232905e-05
#> 57  2.195338e-06 4.786744e-03
#> 58  6.999207e-03 4.010605e-03
#> 59  4.263069e-05 4.933478e-04
#> 60  1.798139e-03 4.356779e-03
#> 61  3.080341e-04 2.892554e-02
#> 62  4.327392e-03 5.186111e-03
#> 63  1.071037e-02 1.510112e-02
#> 64  1.452014e-04 2.025579e-03
#> 65  2.246435e-03 5.355746e-03
#> 66  2.732878e-03 2.172869e-03
#> 67  1.289164e-04 1.886481e-03
#> 68  1.901691e-02 2.644718e-03
#> 69  1.523774e-03 1.096639e-03
#> 70  2.002410e-04 4.364479e-04
#> 71  7.272856e-04 8.419440e-04
#> 72  2.256075e-02 4.173634e-05
#> 73  9.668496e-05 2.305510e-03
#> 74  2.459308e-03 5.150551e-04
#> 75  6.873817e-04 1.700776e-03
#> 76  2.195338e-06 4.786744e-03
#> 77  3.705612e-03 3.503823e-03
#> 78  3.726088e-03 9.346632e-06
#> 79  4.615482e-03 3.915659e-03
#> 80  3.770216e-06 1.381048e-04
#> 81  1.625955e-03 8.150587e-04
#> 82  5.816425e-04 2.932784e-04
#> 83  1.715247e-05 8.897444e-03
#> 84  2.842591e-04 1.796368e-05
#> 85  2.256075e-02 4.173634e-05
#> 86  1.261175e-03 1.029811e-03
#> 87  7.647516e-04 3.898940e-04
#> 88  5.816425e-04 2.932784e-04
#> 89  6.110260e-04 1.081447e-05
#> 90  3.792694e-03 1.049302e-04
#> 91  3.115182e-03 9.492477e-05
#> 92  1.333031e-02 1.265893e-04
#> 93  2.005372e-03 7.049005e-04
#> 94  1.874984e-06 5.310562e-04
#> 95  1.805425e-04 7.255030e-03
#> 96  1.126523e-04 2.553531e-04
#> 97  4.689894e-03 3.368398e-03
#> 98  4.291949e-04 3.022071e-02
#> 99  1.366567e-02 2.221972e-03
#> 100 9.926911e-03 3.046244e-03
#> 101 1.252932e-02 1.045778e-04
#> 102 5.816425e-04 2.932784e-04
#> 103 1.452014e-04 2.025579e-03
#> 104 5.513633e-03 1.447911e-03
#> 105 2.848208e-04 4.684308e-05
#> 106 8.991564e-03 3.537868e-05
#> 107 1.206005e-03 6.194123e-04
#> 108 6.378291e-03 1.229863e-02
#> 109 8.719601e-04 2.759750e-03
#> 110 6.959526e-04 2.816999e-03
#> 111 6.064925e-03 1.084367e-03
#> 112 2.189805e-03 2.479767e-03
#> 113 4.327392e-03 5.186111e-03
#> 114 2.725208e-04 1.002114e-02
#> 115 5.497014e-04 9.024698e-04
#> 116 2.725208e-04 1.002114e-02
#> 117 6.411103e-04 1.594380e-02
#> 118 1.461209e-03 8.757973e-04
#> 119 7.647516e-04 3.898940e-04
#> 120 7.843050e-03 8.278263e-04
#> 121 6.110260e-04 1.081447e-05
#> 122 1.126523e-04 2.553531e-04
#> 123 5.003029e-03 6.621921e-04
#> 124 3.984517e-03 8.371867e-03
#> 125 5.003029e-03 6.621921e-04
#> 126 5.141960e-03 6.625007e-03
#> 127 6.826901e-04 2.959607e-03
#> 128 4.223889e-06 1.044272e-03
#> 129 7.272856e-04 8.419440e-04
#> 130 1.452014e-04 2.025579e-03
#> 131 5.816425e-04 2.932784e-04
#> 132 5.056032e-03 4.563990e-03
#> 133 6.873817e-04 1.700776e-03
#> 134 2.457513e-04 1.894809e-04
#> 135 1.908129e-02 3.099309e-03
#> 136 1.426750e-02 5.228414e-03
#> 137 1.126523e-04 2.553531e-04
#> 138 2.405377e-03 6.740749e-03
#> 139 1.114625e-03 1.576182e-02
#> 140 7.117159e-04 9.736750e-03
#> 141 4.647228e-03 1.982301e-03
#> 142 6.281763e-05 1.036483e-03
#> 143 3.341451e-03 8.952827e-03
#> 144 8.861953e-03 1.103926e-05
#> 145 2.029142e-04 9.119212e-03
#> 146 5.328343e-03 4.461404e-04
#> 147 1.523774e-03 1.096639e-03
#> 148 1.570324e-03 1.368650e-02
#> 149 6.064925e-03 1.084367e-03
#> 150 1.847949e-06 1.458183e-02
#> 151 3.770216e-06 1.381048e-04
#> 152 8.991564e-03 3.537868e-05
#> 153 4.505759e-03 7.332786e-03
#> 154 8.830359e-03 4.299801e-03
#> 155 4.291949e-04 3.022071e-02
#> 156 3.033085e-03 3.136771e-04
#> 157 8.769251e-05 4.750745e-03
#> 158 1.366567e-02 2.221972e-03
#> 159 1.574173e-02 1.080901e-02
#> 160 3.051613e-03 1.983758e-03
#> 161 7.724078e-03 2.194763e-02
#> 162 1.211295e-05 6.151911e-04
#> 163 1.625955e-03 8.150587e-04
#> 164 1.127956e-02 3.458530e-03
#> 165 3.789688e-06 2.097121e-02
#> 166 1.473694e-04 2.564036e-03
#> 167 5.005321e-04 2.669905e-03
#> 168 3.770216e-06 1.381048e-04
#> 169 1.571109e-03 3.716681e-04
#> 170 5.220805e-03 4.009209e-05
#> 171 4.291949e-04 3.022071e-02
#> 172 6.110260e-04 1.081447e-05
#> 173 8.693647e-05 3.487324e-03
#> 174 9.926911e-03 3.046244e-03
#> 175 3.051613e-03 1.983758e-03
#> 176 3.769677e-05 4.971152e-03
#> 177 1.353228e-03 4.279821e-03
#> 178 8.367884e-04 4.404999e-03
#> 179 4.515197e-03 3.919286e-03
#> 180 9.468534e-03 1.781026e-02
#> 181 1.126523e-04 2.553531e-04
#> 182 3.051613e-03 1.983758e-03
#> 183 1.074812e-03 1.247896e-02
#> 184 4.581105e-05 6.975108e-04
#> 185 1.812411e-03 1.410433e-05
#> 186 1.645619e-02 3.275815e-05
#> 187 3.984517e-03 8.371867e-03
#> 188 4.924837e-03 7.807543e-05
#> 189 1.452014e-04 2.025579e-03
#> 190 8.957523e-05 2.047174e-03
#> 191 1.677046e-03 2.417011e-04
#> 192 1.985941e-03 6.580595e-03
#> 193 1.127956e-02 3.458530e-03
#> 194 1.852874e-05 1.078965e-10
#> 195 9.129390e-04 3.819717e-03
#> 196 3.969095e-03 9.691154e-03
#> 197 7.603516e-03 1.004013e-02
#> 198 5.816425e-04 2.932784e-04
#> 199 9.973444e-03 2.694178e-03
#> 200 1.711102e-05 3.873810e-03
#> 201 1.203319e-03 5.295815e-05
#> 202 5.220805e-03 4.009209e-05
#> 203 7.338404e-03 4.818720e-03
#> 204 1.908129e-02 3.099309e-03
#> 205 1.962525e-04 2.538145e-03
#> 206 2.002410e-04 4.364479e-04
#> 207 1.276829e-04 6.375781e-04
#> 208 7.272856e-04 8.419440e-04
#> 209 9.876238e-04 7.075412e-03
#> 210 3.115182e-03 9.492477e-05
#> 211 4.223889e-06 1.044272e-03
#> 212 1.443432e-03 6.006931e-03
#> 213 1.025534e-02 8.963867e-03
#> 214 1.415572e-03 2.482842e-04
#> 215 2.246435e-03 5.355746e-03
#> 216 7.647516e-04 3.898940e-04
#> 217 3.550510e-03 2.984087e-03
#> 218 5.851284e-03 1.112878e-03
#> 219 7.243517e-04 2.227802e-03
#> 220 7.272856e-04 8.419440e-04
#> 221 1.203319e-03 5.295815e-05
#> 222 1.132915e-02 2.331827e-03
#> 223 1.132915e-02 2.331827e-03
#> 224 2.256075e-02 4.173634e-05
#> 225 1.204334e-02 4.812828e-04
#> 226 1.092011e-05 1.374067e-02
#> 227 1.153032e-02 1.035503e-04
#> 228 1.730251e-03 1.314809e-02
#> 229 1.071037e-02 1.510112e-02
#> 230 6.110260e-04 1.081447e-05
#> 231 2.256075e-02 4.173634e-05
#> 232 1.995219e-03 4.986755e-03
#> 233 6.281763e-05 1.036483e-03
#> 234 1.861628e-03 4.360605e-03
#> 235 1.289164e-04 1.886481e-03
#> 236 1.353228e-03 4.279821e-03
#> 237 5.744430e-03 1.866494e-03
#> 238 5.464797e-04 1.066778e-04
#> 239 7.719262e-03 3.583019e-04
#> 240 1.512495e-02 1.255757e-03
#> 
#> $individual_cos2
#>     Dim1 Dim2
#> 1     NA   NA
#> 2     NA   NA
#> 3     NA   NA
#> 4     NA   NA
#> 5     NA   NA
#> 6     NA   NA
#> 7     NA   NA
#> 8     NA   NA
#> 9     NA   NA
#> 10    NA   NA
#> 11    NA   NA
#> 12    NA   NA
#> 13    NA   NA
#> 14    NA   NA
#> 15    NA   NA
#> 16    NA   NA
#> 17    NA   NA
#> 18    NA   NA
#> 19    NA   NA
#> 20    NA   NA
#> 21    NA   NA
#> 22    NA   NA
#> 23    NA   NA
#> 24    NA   NA
#> 25    NA   NA
#> 26    NA   NA
#> 27    NA   NA
#> 28    NA   NA
#> 29    NA   NA
#> 30    NA   NA
#> 31    NA   NA
#> 32    NA   NA
#> 33    NA   NA
#> 34    NA   NA
#> 35    NA   NA
#> 36    NA   NA
#> 37    NA   NA
#> 38    NA   NA
#> 39    NA   NA
#> 40    NA   NA
#> 41    NA   NA
#> 42    NA   NA
#> 43    NA   NA
#> 44    NA   NA
#> 45    NA   NA
#> 46    NA   NA
#> 47    NA   NA
#> 48    NA   NA
#> 49    NA   NA
#> 50    NA   NA
#> 51    NA   NA
#> 52    NA   NA
#> 53    NA   NA
#> 54    NA   NA
#> 55    NA   NA
#> 56    NA   NA
#> 57    NA   NA
#> 58    NA   NA
#> 59    NA   NA
#> 60    NA   NA
#> 61    NA   NA
#> 62    NA   NA
#> 63    NA   NA
#> 64    NA   NA
#> 65    NA   NA
#> 66    NA   NA
#> 67    NA   NA
#> 68    NA   NA
#> 69    NA   NA
#> 70    NA   NA
#> 71    NA   NA
#> 72    NA   NA
#> 73    NA   NA
#> 74    NA   NA
#> 75    NA   NA
#> 76    NA   NA
#> 77    NA   NA
#> 78    NA   NA
#> 79    NA   NA
#> 80    NA   NA
#> 81    NA   NA
#> 82    NA   NA
#> 83    NA   NA
#> 84    NA   NA
#> 85    NA   NA
#> 86    NA   NA
#> 87    NA   NA
#> 88    NA   NA
#> 89    NA   NA
#> 90    NA   NA
#> 91    NA   NA
#> 92    NA   NA
#> 93    NA   NA
#> 94    NA   NA
#> 95    NA   NA
#> 96    NA   NA
#> 97    NA   NA
#> 98    NA   NA
#> 99    NA   NA
#> 100   NA   NA
#> 101   NA   NA
#> 102   NA   NA
#> 103   NA   NA
#> 104   NA   NA
#> 105   NA   NA
#> 106   NA   NA
#> 107   NA   NA
#> 108   NA   NA
#> 109   NA   NA
#> 110   NA   NA
#> 111   NA   NA
#> 112   NA   NA
#> 113   NA   NA
#> 114   NA   NA
#> 115   NA   NA
#> 116   NA   NA
#> 117   NA   NA
#> 118   NA   NA
#> 119   NA   NA
#> 120   NA   NA
#> 121   NA   NA
#> 122   NA   NA
#> 123   NA   NA
#> 124   NA   NA
#> 125   NA   NA
#> 126   NA   NA
#> 127   NA   NA
#> 128   NA   NA
#> 129   NA   NA
#> 130   NA   NA
#> 131   NA   NA
#> 132   NA   NA
#> 133   NA   NA
#> 134   NA   NA
#> 135   NA   NA
#> 136   NA   NA
#> 137   NA   NA
#> 138   NA   NA
#> 139   NA   NA
#> 140   NA   NA
#> 141   NA   NA
#> 142   NA   NA
#> 143   NA   NA
#> 144   NA   NA
#> 145   NA   NA
#> 146   NA   NA
#> 147   NA   NA
#> 148   NA   NA
#> 149   NA   NA
#> 150   NA   NA
#> 151   NA   NA
#> 152   NA   NA
#> 153   NA   NA
#> 154   NA   NA
#> 155   NA   NA
#> 156   NA   NA
#> 157   NA   NA
#> 158   NA   NA
#> 159   NA   NA
#> 160   NA   NA
#> 161   NA   NA
#> 162   NA   NA
#> 163   NA   NA
#> 164   NA   NA
#> 165   NA   NA
#> 166   NA   NA
#> 167   NA   NA
#> 168   NA   NA
#> 169   NA   NA
#> 170   NA   NA
#> 171   NA   NA
#> 172   NA   NA
#> 173   NA   NA
#> 174   NA   NA
#> 175   NA   NA
#> 176   NA   NA
#> 177   NA   NA
#> 178   NA   NA
#> 179   NA   NA
#> 180   NA   NA
#> 181   NA   NA
#> 182   NA   NA
#> 183   NA   NA
#> 184   NA   NA
#> 185   NA   NA
#> 186   NA   NA
#> 187   NA   NA
#> 188   NA   NA
#> 189   NA   NA
#> 190   NA   NA
#> 191   NA   NA
#> 192   NA   NA
#> 193   NA   NA
#> 194   NA   NA
#> 195   NA   NA
#> 196   NA   NA
#> 197   NA   NA
#> 198   NA   NA
#> 199   NA   NA
#> 200   NA   NA
#> 201   NA   NA
#> 202   NA   NA
#> 203   NA   NA
#> 204   NA   NA
#> 205   NA   NA
#> 206   NA   NA
#> 207   NA   NA
#> 208   NA   NA
#> 209   NA   NA
#> 210   NA   NA
#> 211   NA   NA
#> 212   NA   NA
#> 213   NA   NA
#> 214   NA   NA
#> 215   NA   NA
#> 216   NA   NA
#> 217   NA   NA
#> 218   NA   NA
#> 219   NA   NA
#> 220   NA   NA
#> 221   NA   NA
#> 222   NA   NA
#> 223   NA   NA
#> 224   NA   NA
#> 225   NA   NA
#> 226   NA   NA
#> 227   NA   NA
#> 228   NA   NA
#> 229   NA   NA
#> 230   NA   NA
#> 231   NA   NA
#> 232   NA   NA
#> 233   NA   NA
#> 234   NA   NA
#> 235   NA   NA
#> 236   NA   NA
#> 237   NA   NA
#> 238   NA   NA
#> 239   NA   NA
#> 240   NA   NA
#> 
#> $rankings
#> $rankings$categories
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  extension         none        extension:none active  49
#> 3          1  farm_size        large       farm_size:large active  39
#> 4          1  soil_test          yes         soil_test:yes active 168
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  extension  cooperative extension:cooperative active  54
#> 8          1  farm_size        small       farm_size:small active 129
#> 9          1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 10         1 irrigation      rainfed    irrigation:rainfed active 131
#> 11         2  extension      private     extension:private active  50
#> 12         2 irrigation         drip       irrigation:drip active  41
#> 13         2     region Coastal zone   region:Coastal zone active  71
#> 14         2  farm_size       medium      farm_size:medium active  72
#> 15         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 16         2     region     Interior       region:Interior active  75
#> 17         2  farm_size        small       farm_size:small active 129
#> 18         2  extension  cooperative extension:cooperative active  54
#> 19         2  extension         none        extension:none active  49
#> 20         2  soil_test           no          soil_test:no active  72
#>    proportion       mass  coordinate contribution       cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.62883573            NA
#> 2   0.2041667 0.03402778 -0.26539244   0.19224719 0.69157254            NA
#> 3   0.1625000 0.02708333  0.27743180   0.16721063 0.75983367            NA
#> 4   0.7000000 0.11666667  0.09780738   0.08952397 0.62883573            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.86900912            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.86900912            NA
#> 7   0.2250000 0.03750000  0.14324693   0.06172359 0.51577289            NA
#> 8   0.5375000 0.08958333 -0.07783255   0.04353104 0.44736202            NA
#> 9   0.2833333 0.04722222  0.08679187   0.02853342 0.32533337            NA
#> 10  0.5458333 0.09097222 -0.06214619   0.02818300 0.72182950            NA
#> 11  0.2083333 0.03472222  0.20638897   0.29579985 0.63069110            NA
#> 12  0.1708333 0.02847222  0.16349743   0.15221615 0.53482793            NA
#> 13  0.2958333 0.04930556 -0.10569739   0.11016455 0.60536665            NA
#> 14  0.3000000 0.05000000 -0.09250409   0.08556760 0.75924211            NA
#> 15  0.2833333 0.04722222 -0.09428704   0.08395913 0.38394988            NA
#> 16  0.3125000 0.05208333  0.08826833   0.08115701 0.53062565            NA
#> 17  0.5375000 0.08958333  0.05826520   0.06082235 0.25070045            NA
#> 18  0.2250000 0.03750000 -0.08000574   0.04800550 0.16089041            NA
#> 19  0.2041667 0.03402778 -0.06901167   0.03241127 0.04676336            NA
#> 20  0.3000000 0.05000000 -0.04875732   0.02377208 0.02870252            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 3              NA       0.6453164   8.623033  FALSE          TRUE
#> 4              NA       0.2275035  10.542159  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA       0.3331976   5.446221  FALSE          TRUE
#> 8              NA      -0.1810413  -5.920579  FALSE         FALSE
#> 9              NA       0.2018810   3.850692  FALSE         FALSE
#> 10             NA      -0.1445543  -4.807358  FALSE         FALSE
#> 11             NA       0.6584473  10.994241  FALSE          TRUE
#> 12             NA       0.5216095   7.706318  FALSE          TRUE
#> 13             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 14             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 15             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 16             NA       0.2816044   6.179654  FALSE          TRUE
#> 17             NA       0.1858848   6.522487  FALSE          TRUE
#> 18             NA      -0.2552441  -4.476433  FALSE         FALSE
#> 19             NA      -0.2201694  -3.629731  FALSE         FALSE
#> 20             NA      -0.1555516  -3.314531  FALSE         FALSE
#> 
#> $rankings$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
#> 
#> $rankings$eta2
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average
#> 1                 0.1176471          TRUE
#> 2                 0.2352941          TRUE
#> 3                 0.1764706          TRUE
#> 4                 0.1176471         FALSE
#> 5                 0.1764706         FALSE
#> 6                 0.1764706         FALSE
#> 7                 0.2352941          TRUE
#> 8                 0.1764706          TRUE
#> 9                 0.1764706          TRUE
#> 10                0.1764706         FALSE
#> 11                0.1176471         FALSE
#> 12                0.1176471         FALSE
#> 
#> $rankings$v_test
#>    dimension   variable     category                 label   role   n
#> 1          1  soil_test           no          soil_test:no active  72
#> 2          1  soil_test          yes         soil_test:yes active 168
#> 3          1  extension         none        extension:none active  49
#> 4          1  farm_size        large       farm_size:large active  39
#> 5          1   adoption           no           adoption:no active 110
#> 6          1   adoption          yes          adoption:yes active 130
#> 7          1  farm_size        small       farm_size:small active 129
#> 8          1  extension  cooperative extension:cooperative active  54
#> 9          1 irrigation      rainfed    irrigation:rainfed active 131
#> 10         1 irrigation    sprinkler  irrigation:sprinkler active  68
#> 11         2  extension      private     extension:private active  50
#> 12         2 irrigation         drip       irrigation:drip active  41
#> 13         2     region Coastal zone   region:Coastal zone active  71
#> 14         2  farm_size        small       farm_size:small active 129
#> 15         2  farm_size       medium      farm_size:medium active  72
#> 16         2     region     Interior       region:Interior active  75
#> 17         2 irrigation    sprinkler  irrigation:sprinkler active  68
#> 18         2  extension  cooperative extension:cooperative active  54
#> 19         2  extension         none        extension:none active  49
#> 20         2  soil_test           no          soil_test:no active  72
#>    proportion       mass  coordinate contribution       cos2 cos2_selected
#> 1   0.3000000 0.05000000 -0.22821722   0.20888927 0.62883573            NA
#> 2   0.7000000 0.11666667  0.09780738   0.08952397 0.62883573            NA
#> 3   0.2041667 0.03402778 -0.26539244   0.19224719 0.69157254            NA
#> 4   0.1625000 0.02708333  0.27743180   0.16721063 0.75983367            NA
#> 5   0.4583333 0.07638889 -0.10963396   0.07364948 0.86900912            NA
#> 6   0.5416667 0.09027778  0.09276720   0.06231879 0.86900912            NA
#> 7   0.5375000 0.08958333 -0.07783255   0.04353104 0.44736202            NA
#> 8   0.2250000 0.03750000  0.14324693   0.06172359 0.51577289            NA
#> 9   0.5458333 0.09097222 -0.06214619   0.02818300 0.72182950            NA
#> 10  0.2833333 0.04722222  0.08679187   0.02853342 0.32533337            NA
#> 11  0.2083333 0.03472222  0.20638897   0.29579985 0.63069110            NA
#> 12  0.1708333 0.02847222  0.16349743   0.15221615 0.53482793            NA
#> 13  0.2958333 0.04930556 -0.10569739   0.11016455 0.60536665            NA
#> 14  0.5375000 0.08958333  0.05826520   0.06082235 0.25070045            NA
#> 15  0.3000000 0.05000000 -0.09250409   0.08556760 0.75924211            NA
#> 16  0.3125000 0.05208333  0.08826833   0.08115701 0.53062565            NA
#> 17  0.2833333 0.04722222 -0.09428704   0.08395913 0.38394988            NA
#> 18  0.2250000 0.03750000 -0.08000574   0.04800550 0.16089041            NA
#> 19  0.2041667 0.03402778 -0.06901167   0.03241127 0.04676336            NA
#> 20  0.3000000 0.05000000 -0.04875732   0.02377208 0.02870252            NA
#>    distance2_full mean_coordinate     v_test sparse above_average
#> 1              NA      -0.5308415 -10.542159  FALSE          TRUE
#> 2              NA       0.2275035  10.542159  FALSE          TRUE
#> 3              NA      -0.6173125  -9.485046  FALSE          TRUE
#> 4              NA       0.6453164   8.623033  FALSE          TRUE
#> 5              NA      -0.2550126  -7.116055  FALSE          TRUE
#> 6              NA       0.2157799   7.116055  FALSE          TRUE
#> 7              NA      -0.1810413  -5.920579  FALSE         FALSE
#> 8              NA       0.3331976   5.446221  FALSE          TRUE
#> 9              NA      -0.1445543  -4.807358  FALSE         FALSE
#> 10             NA       0.2018810   3.850692  FALSE         FALSE
#> 11             NA       0.6584473  10.994241  FALSE          TRUE
#> 12             NA       0.5216095   7.706318  FALSE          TRUE
#> 13             NA      -0.3372087  -7.114112  FALSE          TRUE
#> 14             NA       0.1858848   6.522487  FALSE          TRUE
#> 15             NA      -0.2951178  -6.288443  FALSE          TRUE
#> 16             NA       0.2816044   6.179654  FALSE          TRUE
#> 17             NA      -0.3008060  -6.156202  FALSE          TRUE
#> 18             NA      -0.2552441  -4.476433  FALSE         FALSE
#> 19             NA      -0.2201694  -3.629731  FALSE         FALSE
#> 20             NA      -0.1555516  -3.314531  FALSE         FALSE
#> 
#> $rankings$individuals
#>    dimension individual        mass coordinate contribution cos2 cos2_selected
#> 1          1         72 0.004166667 -1.1858460   0.02256075   NA            NA
#> 2          1         85 0.004166667 -1.1858460   0.02256075   NA            NA
#> 3          1        224 0.004166667 -1.1858460   0.02256075   NA            NA
#> 4          1        231 0.004166667 -1.1858460   0.02256075   NA            NA
#> 5          1         48 0.004166667 -1.0905747   0.01908129   NA            NA
#> 6          1        135 0.004166667 -1.0905747   0.01908129   NA            NA
#> 7          1        204 0.004166667 -1.0905747   0.01908129   NA            NA
#> 8          1         68 0.004166667  1.0887333   0.01901691   NA            NA
#> 9          1          2 0.004166667 -1.0858245   0.01891543   NA            NA
#> 10         1         13 0.004166667 -1.0626511   0.01811667   NA            NA
#> 11         2         98 0.004166667  1.2791482   0.03022071   NA            NA
#> 12         2        155 0.004166667  1.2791482   0.03022071   NA            NA
#> 13         2        171 0.004166667  1.2791482   0.03022071   NA            NA
#> 14         2         45 0.004166667  1.2514377   0.02892554   NA            NA
#> 15         2         61 0.004166667  1.2514377   0.02892554   NA            NA
#> 16         2         35 0.004166667  1.0932762   0.02207612   NA            NA
#> 17         2        161 0.004166667  1.0900899   0.02194763   NA            NA
#> 18         2         46 0.004166667  1.0655657   0.02097121   NA            NA
#> 19         2        165 0.004166667  1.0655657   0.02097121   NA            NA
#> 20         2        180 0.004166667 -0.9819822   0.01781026   NA            NA
#>    above_average distance2_full distance_selected atypical
#> 1           TRUE             NA          1.186798    FALSE
#> 2           TRUE             NA          1.186798    FALSE
#> 3           TRUE             NA          1.186798    FALSE
#> 4           TRUE             NA          1.186798    FALSE
#> 5           TRUE             NA          1.164971    FALSE
#> 6           TRUE             NA          1.164971    FALSE
#> 7           TRUE             NA          1.164971    FALSE
#> 8           TRUE             NA          1.152619    FALSE
#> 9           TRUE             NA          1.128615    FALSE
#> 10          TRUE             NA          1.071618    FALSE
#> 11          TRUE             NA          1.289563     TRUE
#> 12          TRUE             NA          1.289563     TRUE
#> 13          TRUE             NA          1.289563     TRUE
#> 14          TRUE             NA          1.259086     TRUE
#> 15          TRUE             NA          1.259086     TRUE
#> 16          TRUE             NA          1.130257    FALSE
#> 17          TRUE             NA          1.292186     TRUE
#> 18          TRUE             NA          1.065677    FALSE
#> 19          TRUE             NA          1.065677    FALSE
#> 20          TRUE             NA          1.246784    FALSE
#> 
#> 
#> $metadata
#> $metadata$method
#> [1] "adjusted"
#> 
#> $metadata$weight_type
#> [1] "equal"
#> 
#> $metadata$design_inference
#> [1] FALSE
#> 
#> $metadata$effective_n
#> [1] 240
#> 
#> $metadata$v_test_available
#> [1] TRUE
#> 
#> $metadata$v_test_definition
#> [1] "descriptive random-group standardized mean, not a calibrated p-value"
#> 
#> $metadata$category_cos2
#> [1] "backend method-specific quality; adjusted may be clipped by ca"
#> 
#> $metadata$individual_contribution
#> [1] "projected score-cloud share, not adjusted/Burt inertia contribution"
#> 
#> $metadata$eta2
#> [1] "weighted score variance explained by all levels, including passive levels"
#> 
#> $metadata$sparse_prop
#> [1] 0.01
#> 
#> $metadata$sparse_n
#> [1] 5
#> 
#> $metadata$outlier_prob
#> [1] 0.975
#> 
#> $metadata$outlier_cutoff
#> [1] 1.251755
#> 
#> $metadata$outlier_definition
#> [1] "unweighted empirical quantile of centered selected-axis distances; no automatic exclusion"
#> 
#> $metadata$engine
#> [1] "ca::mjca"
#> 
#> $metadata$axes
#> [1] 1 2
#> 
#> $metadata$top_n
#> [1] 10
#> 
#> $metadata$min_contribution
#> NULL
#> 
#> $metadata$min_cos2
#> NULL
#> 
#> $metadata$exclude_sparse
#> [1] FALSE
#> 
#> $metadata$design_present
#> [1] FALSE
#> 
#> $metadata$inertia_type
#> [1] "adjusted"
#> 
#> 
#> attr(,"class")
#> [1] "agri_mca_diagnostics" "list"
```

``` r

desc <- mca_dimdesc(mca, axes = 1:2, top = 6, engine = "native")
desc$variables
#>    dimension   variable   role active_categories contribution        eta2
#> 1          1  soil_test active                 2  0.298413248 0.465008818
#> 2          1  extension active                 4  0.274155143 0.427208108
#> 3          1  farm_size active                 3  0.211211700 0.329125142
#> 4          1   adoption active                 2  0.135968277 0.211875472
#> 5          1 irrigation active                 3  0.063529273 0.098995847
#> 6          1     region active                 3  0.016722358 0.026057972
#> 7          2  extension active                 4  0.387154464 0.524036208
#> 8          2 irrigation active                 3  0.236265598 0.319799304
#> 9          2     region active                 3  0.192477187 0.260529129
#> 10         2  farm_size active                 3  0.148998828 0.201678627
#> 11         2  soil_test active                 2  0.033960115 0.045967002
#> 12         2   adoption active                 2  0.001143809 0.001548212
#>    category_count_reference above_average p_value
#> 1                 0.1176471          TRUE      NA
#> 2                 0.2352941          TRUE      NA
#> 3                 0.1764706          TRUE      NA
#> 4                 0.1176471         FALSE      NA
#> 5                 0.1764706         FALSE      NA
#> 6                 0.1764706         FALSE      NA
#> 7                 0.2352941          TRUE      NA
#> 8                 0.1764706          TRUE      NA
#> 9                 0.1764706          TRUE      NA
#> 10                0.1764706         FALSE      NA
#> 11                0.1176471         FALSE      NA
#> 12                0.1176471         FALSE      NA
desc$categories
#>    dimension   variable     category               label   role   n proportion
#> 1          1  soil_test           no        soil_test:no active  72  0.3000000
#> 2          1  soil_test          yes       soil_test:yes active 168  0.7000000
#> 3          1  extension         none      extension:none active  49  0.2041667
#> 4          1  farm_size        large     farm_size:large active  39  0.1625000
#> 5          1   adoption           no         adoption:no active 110  0.4583333
#> 6          1   adoption          yes        adoption:yes active 130  0.5416667
#> 7          2  extension      private   extension:private active  50  0.2083333
#> 8          2 irrigation         drip     irrigation:drip active  41  0.1708333
#> 9          2     region Coastal zone region:Coastal zone active  71  0.2958333
#> 10         2  farm_size        small     farm_size:small active 129  0.5375000
#> 11         2  farm_size       medium    farm_size:medium active  72  0.3000000
#> 12         2     region     Interior     region:Interior active  75  0.3125000
#>          mass  coordinate contribution      cos2 cos2_selected distance2_full
#> 1  0.05000000 -0.22821722   0.20888927 0.6288357            NA             NA
#> 2  0.11666667  0.09780738   0.08952397 0.6288357            NA             NA
#> 3  0.03402778 -0.26539244   0.19224719 0.6915725            NA             NA
#> 4  0.02708333  0.27743180   0.16721063 0.7598337            NA             NA
#> 5  0.07638889 -0.10963396   0.07364948 0.8690091            NA             NA
#> 6  0.09027778  0.09276720   0.06231879 0.8690091            NA             NA
#> 7  0.03472222  0.20638897   0.29579985 0.6306911            NA             NA
#> 8  0.02847222  0.16349743   0.15221615 0.5348279            NA             NA
#> 9  0.04930556 -0.10569739   0.11016455 0.6053666            NA             NA
#> 10 0.08958333  0.05826520   0.06082235 0.2507004            NA             NA
#> 11 0.05000000 -0.09250409   0.08556760 0.7592421            NA             NA
#> 12 0.05208333  0.08826833   0.08115701 0.5306257            NA             NA
#>    mean_coordinate     v_test sparse above_average
#> 1       -0.5308415 -10.542159  FALSE          TRUE
#> 2        0.2275035  10.542159  FALSE          TRUE
#> 3       -0.6173125  -9.485046  FALSE          TRUE
#> 4        0.6453164   8.623033  FALSE          TRUE
#> 5       -0.2550126  -7.116055  FALSE          TRUE
#> 6        0.2157799   7.116055  FALSE          TRUE
#> 7        0.6584473  10.994241  FALSE          TRUE
#> 8        0.5216095   7.706318  FALSE          TRUE
#> 9       -0.3372087  -7.114112  FALSE          TRUE
#> 10       0.1858848   6.522487  FALSE          TRUE
#> 11      -0.2951178  -6.288443  FALSE          TRUE
#> 12       0.2816044   6.179654  FALSE          TRUE
cat(paste(interpret(desc), collapse = "\n"))
#> MCA dimensions were described from the stored scores.
#> Dimension 1: soil_test has descriptive eta-squared 0.465.
#> Dimension 1: extension has descriptive eta-squared 0.427.
#> Dimension 1: farm_size has descriptive eta-squared 0.329.
#> Dimension 2: extension has descriptive eta-squared 0.524.
#> Dimension 2: irrigation has descriptive eta-squared 0.320.
#> Dimension 2: region has descriptive eta-squared 0.261.
#> No confirmatory p-values are inferred from data-selected axes.
```

``` r

autoplot_form(mca)
```

![](v00-overview_files/figure-html/mca-map-1.png)

[`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md)
is particularly useful because it reduces a common source of
subjectivity. Instead of naming Dimension 1 from one visually striking
label, it ranks variables and categories according to how strongly they
structure the stored axis.

The next questions concern stability and inferential strength:

``` r

mca_permute(
  farmer_adoption,
  active = vars_mca,
  method = "indicator",
  B = 49,
  seed = 2026,
  nd = 2
)
#> MCA permutation test
#>   axis    p
#> 1    1 0.02
#> 2    2 0.04

mca_stability(
  farmer_adoption,
  active = vars_mca,
  method = "indicator",
  B = 29,
  seed = 2026
)
#> MCA bootstrap stability
#> Backend: native | B: 29 
#> Successful: 29
```

## 13. Advanced MCA solves specific scientific problems

Advanced variants should be used because the scientific structure
requires them, not because they are more sophisticated.

- **Ordered MCA** is useful when the ranking of categories is itself
  substantive and the variables are genuinely ordered. `MCAvariants`
  implements ordered MCA through orthogonal-polynomial decompositions
  ([Lombardo and Beh 2023](#ref-mcavariants2023); [Beh and Lombardo
  2014](#ref-behLombardo2014)).
- **Between-class MCA** asks how much of a categorical space is
  associated with a predefined grouping variable such as region or
  production system. `GDAtools` provides geometric tools for this
  structured-data perspective ([Robette 2026](#ref-gdatools2025); [Le
  Roux and Rouanet 2005](#ref-lerouxRouanet2005)).
- **Specific MCA** can remove selected categories from the active
  geometry while retaining the respondents, which is useful for semantic
  nonresponse or categories that should not define distance.
- **Subset CA** asks a focused geometric question about selected rows or
  columns without pretending that the subset is the original table.

These methods are developed in `v08-advanced-mca.Rmd`.

## 14. Mixed qualitative and quantitative farm data

Not every agricultural form is purely categorical. Farm area, labor
units, yield indices, or gross-margin indices may appear beside
production system, irrigation type, credit access, and market channel.

For such data, arbitrarily coding categories as integers and running PCA
changes the geometry. Factorial methods for mixed data are designed to
balance quantitative and qualitative information. `FactoMineR` and
`PCAmixdata` provide established implementations ([Lê et al.
2008](#ref-le2008); [Chavent et al. 2022](#ref-chavent2022)).

``` r

data(mixed_farm_survey)

mixed1 <- mixed_fit(
  mixed_farm_survey,
  variables = c(
    "production_system", "area_ha", "labor_units", "irrigation",
    "market", "credit", "yield_index", "gross_margin_index"
  ),
  nd = 3,
  backend = "FactoMineR"
)
mixed1
#> Mixed-data factor analysis
#> Engine: FactoMineR::FAMD 
#> Quantitative: area_ha, labor_units, yield_index, gross_margin_index 
#> Categorical: production_system, irrigation, market, credit
cat(paste(interpret(mixed1), collapse = "\n"))
#> Mixed-data factor analysis used FactoMineR::FAMD with 4 quantitative and 4 categorical variables.
#> Interpret dimensions from variable/category contributions and representation quality, not from axis position alone.
```

The mixed-data vignette compares FAMD/PCAmix logic, supplementary
information, thematic blocks, and MFA.

## 15. Typologies are summaries, not natural laws

A common extension objective is to identify farmer typologies.
[`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md)
clusters respondents in a retained factor space rather than applying a
distance algorithm directly to arbitrary raw codes.

``` r

m_for_cluster <- mca_fit(
  farmer_adoption,
  active = vars_mca,
  method = "indicator",
  nd = 4
)

typ <- form_typology(
  m_for_cluster,
  dims = 1:3,
  k = 3,
  method = "ward",
  seed = 2026
)
typ
#> Exploratory typology
#> Method: ward | k: 3 | dimensions: 1,2,3 
#>  k silhouette
#>  2  0.2333746
#>  3  0.2483301
#>  4  0.2854708
#>  5  0.2716552
#>  6  0.2361168
head(typ$profiles, 12)
#>    cluster variable_value proportion  variable
#> 1        1   Coastal zone  0.3913043    region
#> 2        2   Coastal zone  0.3846154    region
#> 3        3   Coastal zone  0.1038961    region
#> 4        1       Highland  0.2608696    region
#> 5        2       Highland  0.3931624    region
#> 6        3       Highland  0.4675325    region
#> 7        1       Interior  0.3478261    region
#> 8        2       Interior  0.2222222    region
#> 9        3       Interior  0.4285714    region
#> 10       1          small  0.6956522 farm_size
#> 11       2          small  0.4273504 farm_size
#> 12       3          small  0.6103896 farm_size
```

Cluster solutions are algorithm- and tuning-dependent. They should be
checked across plausible numbers of groups, retained dimensions, and
clustering procedures. The classical cluster-analysis literature
emphasizes that a clustering method creates a partition under a chosen
dissimilarity and algorithm; it does not discover an unquestionable
biological truth ([Kaufman and Rousseeuw
1990](#ref-kaufmanRousseeuw1990)).

## 16. Missing values and questionnaire semantics

Missingness in forms is often semantic. Consider three superficially
blank responses:

- a farmer was not asked irrigation-maintenance questions because the
  farm is rainfed;
- a respondent refused to answer a credit question;
- a data collector accidentally omitted a field.

These mechanisms should not automatically become the same `NA`.
[`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md)
can use explicit rules to convert questionnaire codes into
metadata-aware missing or passive categories. For incomplete
multivariate categorical data,
[`form_impute_mca()`](https://wep69.github.io/agriFormFlow/reference/form_impute_mca.md)
delegates to `missMDA`, whose methods use regularized iterative
factorial reconstruction ([Josse and Husson 2016](#ref-josse2016)).

Imputation is not always appropriate. If “not applicable” is
substantively meaningful, treating it as a missing value to be predicted
can invent information. The missing/multiselect/Likert vignette develops
this distinction.

## 17. Likert blocks and scale scores

Ordered response items can be summarized as distributions without
assuming that adjacent categories are equally spaced.

``` r

set.seed(2026)
likert_demo <- data.frame(
  soil_confidence = ordered(
    sample(c("Very low", "Low", "Moderate", "High", "Very high"), 80, TRUE),
    levels = c("Very low", "Low", "Moderate", "High", "Very high")
  ),
  fertilizer_confidence = ordered(
    sample(c("Very low", "Low", "Moderate", "High", "Very high"), 80, TRUE),
    levels = c("Very low", "Low", "Moderate", "High", "Very high")
  )
)

form_likert(
  likert_demo,
  items = c("soil_confidence", "fertilizer_confidence")
)
#> Ordinal/Likert block
#> Items: soil_confidence, fertilizer_confidence 
#>                   item  n median_category median_score IQR
#>        soil_confidence 80            High            4   3
#>  fertilizer_confidence 80        Moderate            3   2
```

[`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
can compute an internal-consistency summary when a set of items was
designed to measure one construct. Coefficient alpha has a long
methodological history ([Cronbach 1951](#ref-cronbach1951)), but a high
alpha does not prove unidimensionality, validity, or biological
relevance. Scale construction should be driven by instrument design and
construct validation, not by maximizing alpha after inspecting the data.

## 18. Integrated analysis object

For a standard workflow,
[`form_analysis()`](https://wep69.github.io/agriFormFlow/reference/form_analysis.md)
orchestrates the audit, plan, summaries, association results, effect
sizes, and optional MCA into one object.

``` r

analysis <- form_analysis(
  farmer_adoption,
  outcome = "adoption",
  mca_variables = vars_mca,
  mca_method = "indicator",
  effect_B = 49,
  seed = 2026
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

Automation is useful here because it standardizes repetitive steps. It
is not intended to hide assumptions. If the focal comparison is paired,
stratified, ordinal, multiple-response, or design-weighted, call the
corresponding lower-level function explicitly so that the statistical
structure remains visible.

## 19. Reproducible reports and interactive exploration

Deterministic textual interpretation can be useful when teaching or
preparing a methods appendix:

``` r

cat(report_text(test, style = "article"), "\n")
#> Method: chisq. Expected counts are adequate for the Pearson chi-square approximation. p = 0.692. The data do not provide strong evidence against the null association model at the 0.05 level. Statistical association alone should not be interpreted as causation.
cat(report_text(eff, style = "article"), "\n")
#> Bias-corrected Cramer's V is 0.000 with a 95% interval from 0.000 to 0.198. Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
```

A full report can be written from an existing analysis object or
directly from data.

``` r

form_report(
  analysis,
  output_file = "agriFormFlow_overview_report.html",
  format = "html",
  title = "Agricultural questionnaire analysis",
  plots = TRUE
)
```

The Shiny interface provides interactive access to the same analysis
grammar:

``` r

app <- run_form_app(farmer_adoption, launch = FALSE)
class(app)
#> [1] "shiny.appobj"
```

The application is a convenience layer, not a separate statistical
implementation. Reproducible scripted analyses remain preferable for
final scientific work because parameters, transformations, and seeds are
easier to audit.

## 20. A practical decision guide

| Research question | Start with | Escalate when needed |
|----|----|----|
| What is in my questionnaire dataset? | [`form_summary()`](https://wep69.github.io/agriFormFlow/reference/form_summary.md) | [`form_dictionary()`](https://wep69.github.io/agriFormFlow/reference/form_dictionary.md), [`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md) |
| Are two nominal variables associated? | [`assoc_table()`](https://wep69.github.io/agriFormFlow/reference/assoc_table.md) + [`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md) | [`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md), [`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md) |
| Are categories ordered? | [`assoc_ordinal()`](https://wep69.github.io/agriFormFlow/reference/assoc_ordinal.md) | ordered MCA for multivariate structure |
| Are responses measured on the same farmer twice? | [`assoc_paired()`](https://wep69.github.io/agriFormFlow/reference/assoc_paired.md) | choose exact/multicategory/repeated method |
| Do I need to control for a stratum? | [`assoc_stratified()`](https://wep69.github.io/agriFormFlow/reference/assoc_stratified.md) | regression belongs outside this package’s core scope |
| Is a question “select all that apply”? | [`form_multiselect()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect.md) | [`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md) |
| Does the survey have weights/strata/PSUs? | [`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md) | calibration, domains, replicate designs |
| Do I need a map of a two-way table? | [`ca_fit()`](https://wep69.github.io/agriFormFlow/reference/ca_fit.md) | permutation and stability |
| Do I have several categorical variables? | [`mca_fit()`](https://wep69.github.io/agriFormFlow/reference/mca_fit.md) | [`mca_dimdesc()`](https://wep69.github.io/agriFormFlow/reference/mca_dimdesc.md), advanced MCA |
| Do ordered categories define the geometry? | [`mca_ordered()`](https://wep69.github.io/agriFormFlow/reference/mca_ordered.md) | compare with nominal MCA as sensitivity analysis |
| Do predefined groups structure the MCA space? | [`mca_between()`](https://wep69.github.io/agriFormFlow/reference/mca_between.md) | inspect group inertia and category interpretation |
| Do I have categorical and numeric variables? | [`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md) | [`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md) for thematic groups |
| Do I need exploratory farmer groups? | [`form_typology()`](https://wep69.github.io/agriFormFlow/reference/form_typology.md) | sensitivity to k, dimensions and algorithm |
| Do I need a reproducible deliverable? | [`form_report()`](https://wep69.github.io/agriFormFlow/reference/form_report.md) | add advanced results through `extras` |

## 21. Common mistakes

### 21.1 Converting all categories to numbers

A code `1 = North`, `2 = South`, `3 = Coast` has no meaningful
arithmetic distance. Numeric storage does not make a variable
quantitative.

### 21.2 Reporting only the p-value

A p-value does not show which cells differ, how large the association
is, or whether the result is practically important. Pair
[`assoc_test()`](https://wep69.github.io/agriFormFlow/reference/assoc_test.md)
with
[`assoc_effect()`](https://wep69.github.io/agriFormFlow/reference/assoc_effect.md)
and, when appropriate,
[`assoc_residuals()`](https://wep69.github.io/agriFormFlow/reference/assoc_residuals.md).

### 21.3 Treating every checkbox as an independent Bernoulli sample

Responses from one respondent are dependent. Use multiple-response
methods when inference concerns a select-all question ([Bilder and
Loughin 2004](#ref-bilderLoughin2004)).

### 21.4 Ignoring survey design

Weights and clusters are not decorations. Use
[`form_design()`](https://wep69.github.io/agriFormFlow/reference/form_design.md)
and design-aware methods when the sample design requires them ([Lumley
2010](#ref-lumley2010)).

### 21.5 Naming MCA axes from visual intuition alone

Use contribution, cos-squared quality, dimension description, and
stability. A label should summarize the structure supported by several
categories, not one attractive point.

### 21.6 Treating clusters as validated classes

Typologies are exploratory unless external validation, stability, and
scientific reproducibility support stronger claims.

### 21.7 Collapsing rare categories automatically

A rare level may represent an important production system or emerging
practice.
[`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
should flag first; collapsing requires a declared mapping and a
scientific reason.

### 21.8 Imputing structural nonresponse

“Not applicable” is often information, not missing data. Preserve
questionnaire logic before invoking imputation.

## 22. Minimum reporting checklist

Before a categorical questionnaire analysis leaves the notebook, thesis,
report, or manuscript, document:

study population and sampling frame;

questionnaire source and coding rules;

unit of observation and whether repeated responses occur;

handling of missing, refused, unknown, and not-applicable responses;

survey weights, strata, clusters, FPCs, calibration or replicate weights
when applicable;

variables treated as nominal versus ordered;

contingency-table test and why it was chosen;

expected-cell diagnostics or sparse-data strategy;

effect size and interval, not only significance;

multiplicity adjustment for post-hoc residuals when interpreted;

CA/MCA variant and retained dimensions;

contributions and representation quality used to interpret maps;

supplementary/passive categories and why they were not active;

bootstrap or permutation settings and seeds when used;

clustering dimensions, method, k, and sensitivity checks for typologies;

software/package versions and optional backends;

clear separation between association, prediction, and causality.

## 23. Recommended reading paths

**First applied analysis:** `v01-form-data.Rmd` -\> `v02-data-audit.Rmd`
-\> `v03-contingency-tables.Rmd` -\> `v04-effect-sizes.Rmd`.

**Probability sample:** continue to `v05-complex-surveys.Rmd`.

**Geometric categorical analysis:** continue to
`v06-correspondence-analysis.Rmd`, `v07-mca.Rmd`, and
`v08-advanced-mca.Rmd`.

**Mixed qualitative/quantitative data and typologies:** read
`v09-mixed-data.Rmd` and `v10-farmer-typologies.Rmd`.

**Questionnaire special structures:** read
`v11-missing-multiselect-likert.Rmd`.

**Complete applied examples:** read `v12-agronomic-case-studies.Rmd`.

**Communication and software assurance:** finish with
`v13-reporting-interface.Rmd` and `v14-validation.Rmd`.

## 24. A single starter script

The following script is intentionally compact. It is a suitable first
file for a new analysis after the questionnaire coding has been
reviewed.

``` r

library(agriFormFlow)

# 1. Inspect optional capabilities.
form_capabilities()

# 2. Import or load data.
data(farmer_adoption)
d <- farmer_adoption

# 3. Audit and plan.
aud <- form_audit(d)
plan <- form_plan(
  d,
  variables = c("extension", "adoption"),
  outcome = "adoption",
  goal = "association"
)
print(aud)
print(plan)

# 4. Describe before testing.
form_summary(d, c("extension", "adoption"))

# 5. Focal two-way analysis.
tab <- assoc_table(d, "extension", "adoption")
test <- assoc_test(tab)
effect <- assoc_effect(tab, B = 999, seed = 260822)
residuals <- assoc_residuals(tab, p_adjust = "BH")

print(tab)
print(test)
print(effect)
print(residuals)

# 6. Optional multivariate categorical structure.
vars <- c(
  "region", "farm_size", "extension",
  "adoption", "soil_test", "irrigation"
)

if (requireNamespace("ca", quietly = TRUE)) {
  mca <- mca_fit(d, active = vars, method = "adjusted", nd = 3)
  print(mca_diagnostics(mca, axes = 1:2))
  print(mca_dimdesc(mca, axes = 1:2, top = 8))
  print(autoplot_form(mca))
}

# 7. Integrated object and report.
analysis <- form_analysis(
  d,
  outcome = "adoption",
  mca_variables = vars,
  effect_B = 199,
  seed = 260822
)

form_report(
  analysis,
  output_file = "agriFormFlow_analysis.html",
  format = "html",
  plots = TRUE
)
```

## 25. From questionnaire item to estimand

A useful way to understand the package is to follow one scientific
question from the instrument to the final statement. Suppose the
questionnaire asks whether a farm receives technical assistance and
whether it adopted a target practice. The raw columns are not yet the
estimand. The analyst first defines what population is represented,
whether the variables are binary or multicategory, how nonresponse is
encoded, and whether the observations arise from a complex sampling
design.

For a simple random sample, the focal estimand might be a population
association between assistance source and adoption status. For a
stratified cluster sample with unequal probabilities of selection, the
corresponding estimand becomes design-weighted. If adoption was recorded
before and after an intervention on the same farms, the estimand changes
again because responses are paired. If adoption is an ordered stage
rather than yes/no, an ordinal association measure may carry information
that a nominal coefficient discards.

This is why `agriFormFlow` begins with
[`form_audit()`](https://wep69.github.io/agriFormFlow/reference/form_audit.md)
and
[`form_plan()`](https://wep69.github.io/agriFormFlow/reference/form_plan.md)
rather than a single “analyze questionnaire” button. The same labels can
correspond to different statistical questions depending on design and
measurement structure.

A practical pre-analysis template is:

``` text
Target population: __________________________
Sampling design: ____________________________
Experimental/observational unit: ____________
Focal question: _____________________________
Outcome scale: ______________________________
Predictor/group scale: ______________________
Repeated/paired? ____________________________
Ordered? ___________________________________
Weights/strata/clusters? ____________________
Missing/non-applicable codes: _______________
Primary estimand: ___________________________
Sensitivity analysis: _______________________
```

Completing this template before running a test prevents many downstream
ambiguities.

## 26. Worked interpretation exercise: association is not mechanism

Assume `extension=yes` farms show a higher adoption proportion than
`extension=no` farms and the global test is statistically detectable.
Three statements are possible:

1.  “Extension contact was associated with adoption in the surveyed
    farms.”
2.  “Extension contact increased adoption.”
3.  “Farmers who adopt technologies are more likely to seek extension
    services.”

Only the first follows directly from an ordinary cross-sectional
association analysis. The second imposes a causal direction from
extension to adoption. The third imposes the reverse direction. Either
causal statement could be scientifically plausible, but neither is
established by the contingency table alone.

The package therefore treats interpretation as an auditable layer, not
as a mechanism generator.
[`interpret()`](https://wep69.github.io/agriFormFlow/reference/interpret.md)
and
[`report_text()`](https://wep69.github.io/agriFormFlow/reference/report_text.md)
summarize the statistical object; they do not infer the causal design
that produced it.

## 27. Worked interpretation exercise: a significant table with weak practical separation

Large surveys can produce small p-values for modest departures from
independence. Suppose two farm groups differ in adoption by only a few
percentage points but the sample contains several thousand farms. A
chi-squared test may strongly reject independence while Cramer’s V
remains small.

A defensible report should state both facts. The global test describes
evidence against exact independence; the effect size describes the
magnitude of the pattern. The policy importance of a few percentage
points then depends on the number of farms affected, intervention cost,
and scientific context, not on the p-value alone.

This three-layer interpretation is useful throughout the package:

- **evidence:** is the observed pattern inconsistent with a null
  structure?
- **magnitude:** how large is the association or geometric contrast?
- **meaning:** is that magnitude scientifically or operationally
  important?

## 28. Worked interpretation exercise: sparse categories

Suppose only four farms select an uncommon irrigation technology. The
category is real and scientifically important because it represents an
emerging practice. The correct response is not automatically to collapse
it into “other”. Instead:

1.  confirm that the category is not a coding error;
2.  keep it if the scientific distinction matters;
3.  inspect expected counts for ordinary table inference;
4.  use exact or Monte Carlo alternatives when appropriate;
5.  consider whether the rare level should be passive in a geometric
    analysis;
6.  report its limited sample support explicitly.

[`form_sparse_categories()`](https://wep69.github.io/agriFormFlow/reference/form_sparse_categories.md)
is deliberately conservative for this reason. It identifies sparse
levels but does not silently redefine the questionnaire.

## 29. Integrated survey-design example

The `weighted_extension` dataset illustrates how design information
propagates through the workflow.

``` r

data(weighted_extension)

des <- form_design(
  weighted_extension,
  weights = "weight",
  strata = "stratum",
  cluster = "psu"
)

form_weight_diagnostics(des)$summary
#>   raw_n sum_weights   min      q1 median     mean    q3   max cv_weights
#> 1   360     468.395 0.541 0.98175 1.3985 1.301097 1.623 2.006  0.3206287
#>   kish_ess ess_ratio kish_design_effect design_df
#> 1 326.5255 0.9070153           1.102517        51
form_survey_summary(des, c("extension_contact", "adoption", "area_ha"))
#> Design-aware survey summary
#>           variable category   estimate         se   conf_low  conf_high
#>  extension_contact       no  0.4182367 0.03372917  0.3521288  0.4843447
#>  extension_contact      yes  0.5817633 0.03372917  0.5156553  0.6478712
#>           adoption       no  0.5023431 0.03186886  0.4398813  0.5648049
#>           adoption      yes  0.4976569 0.03186886  0.4351951  0.5601187
#>            area_ha     <NA> 15.2303810 0.84190187 13.5802836 16.8804783

survey_tab <- assoc_table(des, "extension_contact", "adoption")
survey_test <- assoc_test(des, "extension_contact", "adoption")
survey_eff <- assoc_effect(survey_tab, B = 49, seed = 260823)

survey_test
#> Association test: rao_scott 
#> Reason: Complex survey design detected; second-order Rao-Scott F correction is used. 
#> 
#>  Pearson's X^2: Rao & Scott adjustment
#> 
#> data:  survey::svychisq(stats::as.formula(paste0("~", at$x, "+", at$y)),     des, statistic = "F")
#> F = 18.44, ndf = 1, ddf = 51, p-value = 7.862e-05
survey_eff
#> Cramer's V = 0.286 (95.0% CI 0.187 to 0.402; survey bootstrap replicate weights)
```

The key lesson is not that weighted results are always dramatically
different from naive results. Sometimes they are similar. The
design-aware analysis is required because it corresponds to the way the
sample was selected and therefore to the intended variance estimation
and population representation ([Rao and Scott 1981](#ref-raoScott1981),
[1984](#ref-raoScott1984); [Lumley 2010](#ref-lumley2010)).

## 30. Integrated MCA interpretation exercise

An MCA result should be read in layers. First inspect the
method-specific inertia. Next identify which categories contribute to
each dimension. Then verify which of those categories are adequately
represented by the displayed axes. Only after those checks should the
dimension receive a substantive label.

For example, if `extension=public`, `soil_test=yes`, and `adoption=yes`
contribute strongly to one side of Dimension 1 while `extension=none`,
`soil_test=no`, and `adoption=no` contribute to the other, the dimension
may reasonably be described as a technical-support and
management-adoption contrast. Calling it “progressiveness” would add an
unmeasured value judgment; calling it “effect of extension” would add
causality.

Bootstrap stability adds a final layer: are those positions reasonably
persistent under resampling? A high-contribution category with unstable
coordinates can still define the observed sample while requiring caution
about fine geometric claims.

## 31. Integrated mixed-data interpretation exercise

Agronomic forms often contain both measured quantities and questionnaire
categories. Consider `mixed_farm_survey`, where cultivated area, labor,
yield index, and gross-margin index coexist with irrigation, credit,
market channel, and production system.

The important decision is not how to convert everything to numbers. It
is whether the scientific goal is a single mixed factor space or a
block-balanced analysis.
[`mixed_fit()`](https://wep69.github.io/agriFormFlow/reference/mixed_fit.md)
supports FAMD/PCAmix-style integration;
[`mfa_fit()`](https://wep69.github.io/agriFormFlow/reference/mfa_fit.md)
is appropriate when thematic groups themselves should receive balanced
influence ([Lê et al. 2008](#ref-le2008); [Chavent et al.
2022](#ref-chavent2022)).

If a factor dimension combines large cultivated area, high gross-margin
index, irrigated production, and wholesale market access, report the
joint configuration. Do not treat the factor axis as evidence that any
one of those variables causes another.

## 32. Integrated typology interpretation exercise

A typology should be the end of an exploratory chain, not the beginning.
First define the relevant questionnaire block. Then build a defensible
factor space. Next compare candidate numbers of clusters and inspect
profile stability. Finally, label groups from their observed variable
profiles.

A useful typology might identify a group characterized by regular soil
testing, public extension contact, and adoption of several recommended
practices. The label should reflect those observed features, for
example, “high technical-support management profile”, rather than a
value-laden term such as “advanced farmers”.

The package encourages sensitivity checks because clustering solutions
are conditional on retained dimensions and algorithm. Ward and k-means
need not agree exactly; material disagreement is evidence that the
segmentation is fragile ([Kaufman and Rousseeuw
1990](#ref-kaufmanRousseeuw1990)).

## 33. Questionnaire structures that need special handling

Three form structures deserve particular attention:

**Semantic missingness.** `DK`, `NAP`, refusal, and accidental
missingness may have different meanings.
[`form_missing()`](https://wep69.github.io/agriFormFlow/reference/form_missing.md)
keeps those distinctions explicit before imputation or specific MCA.

**Select-all-that-apply.** Respondents can contribute multiple
selections, so item indicators are dependent within respondent.
[`form_multiselect_assoc()`](https://wep69.github.io/agriFormFlow/reference/form_multiselect_assoc.md)
uses an MRCV framework for joint inference rather than pretending
checkbox items come from separate samples ([Bilder and Loughin
2004](#ref-bilderLoughin2004); [Koziol and Bilder
2014](#ref-koziolBilder2014)).

**Likert blocks.** Ordered categories should be summarized as ordered
distributions before a coded mean is treated as substantive.
[`form_scale()`](https://wep69.github.io/agriFormFlow/reference/form_scale.md)
is appropriate only when the items were designed as a common scale;
internal consistency does not establish construct validity ([Cronbach
1951](#ref-cronbach1951)).

## 34. A reviewer-oriented audit of an agriFormFlow analysis

When reviewing an analysis produced with this package, ask:

1.  Is the target population stated?
2.  Are sampling weights/strata/clusters used when the design requires
    them?
3.  Are ordered variables declared as ordered rather than numeric codes?
4.  Are `DK`, refusal, and `NAP` handled transparently?
5.  Are sparse categories justified rather than automatically collapsed?
6.  Are p-values accompanied by effect magnitude and observed
    percentages?
7.  Are CA/MCA interpretations supported by contribution and cos2?
8.  Are typologies described as exploratory?
9.  Are bootstrap/permutation procedures seeded and sufficiently
    replicated?
10. Can the reported tables and figures be regenerated from the saved
    analytical object?

This list is also useful for thesis supervision and methods review
because it focuses on the link between questionnaire design and
statistical claim.

## 35. What the package intentionally does not automate

`agriFormFlow` does not decide whether a convenience sample represents a
state or country. It does not infer a causal effect from a
cross-sectional table. It does not decide that two rare categories mean
the same thing. It does not validate a psychological or agronomic
construct merely because alpha is high. It does not determine that an
MCA axis is biologically meaningful because two labels are visually
close. It does not convert an exploratory cluster into a natural farmer
type.

These are not missing features. They are scientific decisions that
should remain visible to the researcher.

## 36. Analysis-to-manuscript bridge

A compact manuscript-ready sequence for a focal association is:

``` text
Methods
- questionnaire/sample design
- variable definitions and missing-code handling
- contingency method and sparse-table rule
- effect size and uncertainty method
- survey adjustment if applicable

Results
- observed conditional percentages
- global test statistic and p-value
- effect estimate with interval
- key adjusted residuals only when useful

Interpretation
- substantive pattern
- magnitude in agronomic context
- explicit non-causal wording unless design supports causality
```

For MCA or typologies, replace the test/effect section with method
variant, retained dimensions, contribution/cos2 diagnostics, stability
procedure, and cluster sensitivity. This keeps the statistical object
and manuscript claim aligned.

## 37. A compact quality rubric for a complete analysis

A high-quality `agriFormFlow` analysis can be graded against five
questions. **Design:** does the analysis represent the sampling and
measurement structure? **Transparency:** can every recode, exclusion,
and special missing code be reconstructed? **Inference:** does the
statistical procedure match nominal, ordinal, paired, stratified,
multiple-response, or survey structure? **Interpretation:** are
magnitude, uncertainty, and limitations discussed rather than only
p-values? **Reproducibility:** can another analyst regenerate tables,
maps, and reports from the archived script and package version?

These five questions are useful for teaching because they shift
attention from memorizing function names to evaluating scientific
workflow quality. A student may execute the correct R command yet still
produce a weak analysis if the questionnaire scale was misclassified or
the sampling design ignored.

## 38. Suggested practical exercise

Choose one bundled dataset and prepare a two-page analytical note
containing: the scientific question; variable definitions; one audit
table; one primary analysis; one effect or geometric diagnostic; one
figure; a five-sentence interpretation; two limitations; and the exact R
commands required to reproduce the result. Then exchange the note with
another analyst and ask whether the conclusion can be reconstructed
without verbal explanation. The exercise tests whether the workflow is
genuinely auditable.

## 39. Closing exercise for the overview

Before leaving this tutorial, select one workflow and explain it without
referring to function names. Describe the population, measurement
scales, design structure, estimand, uncertainty, interpretation limits,
and reproducibility evidence. Then map those decisions back to package
functions. If the scientific reasoning remains clear before the software
syntax is introduced, the workflow is being used as intended. This is
the central pedagogical objective of `agriFormFlow`: software should
make defensible decisions easier to execute and audit, not replace those
decisions.

A defensible workflow remains scientifically interpretable after the
software syntax is removed.

## 40. Final perspective

The package is most useful when it makes analytical decisions explicit
rather than invisible. A questionnaire is not merely a matrix waiting
for a statistical procedure. It is a measurement instrument with coding
rules, skip logic, ordered and unordered responses, possible repeated
answers, possible complex sampling, and scientific context.

The recommended progression is therefore:

**questionnaire semantics -\> metadata -\> audit -\> descriptive
structure -\> appropriate categorical inference -\> geometric analysis
when needed -\> uncertainty/stability -\> interpretation -\>
reproducible reporting.**

The advanced functions do not replace that sequence. They refine
individual stages when the data structure demands it. Ordered MCA
matters only when order is real. Calibration matters only when valid
population information exists. Multiple-response inference matters only
when respondents can select more than one option. Between-class MCA
matters only when a predefined grouping is scientifically meaningful.
Typologies matter only when exploratory segmentation helps answer the
agricultural question.

That is the analysis grammar of `agriFormFlow`: preserve the instrument,
use the simplest method that respects the data-generating structure, and
keep the path from raw form response to agronomic interpretation
auditable.

Agresti, Alan. 2018. *An Introduction to Categorical Data Analysis*. 3rd
ed. Wiley Series in Probability and Statistics. John Wiley & Sons.

Beh, Eric J., and Rosaria Lombardo, eds. 2014. *Correspondence Analysis:
Theory, Practice and New Strategies*. John Wiley & Sons.
<https://doi.org/10.1002/9781118762875>.

Bilder, Christopher R., and Thomas M. Loughin. 2004. “Testing for
Marginal Independence Between Two Categorical Variables with Multiple
Responses.” *Biometrics* 60 (1): 241–48.
<https://doi.org/10.1111/j.0006-341X.2004.00147.x>.

Chavent, Marie, Vanessa Kuentz-Simonet, Amaury Labenne, and Jérôme
Saracco. 2022. “Multivariate Analysis of Mixed Data. The r Package
PCAmixdata.” *Electronic Journal of Applied Statistical Analysis* 15
(3): 606–45. <https://doi.org/10.1285/i20705948v15n3p606>.

Cronbach, Lee J. 1951. “Coefficient Alpha and the Internal Structure of
Tests.” *Psychometrika* 16 (3): 297–334.
<https://doi.org/10.1007/BF02310555>.

Greenacre, Michael. 2017. *Correspondence Analysis in Practice*. 3rd ed.
Chapman & Hall/CRC Interdisciplinary Statistics. CRC Press.

Josse, Julie, and François Husson. 2016. “missMDA: A Package for
Handling Missing Values in Multivariate Data Analysis.” *Journal of
Statistical Software* 70 (1): 1–31.
<https://doi.org/10.18637/jss.v070.i01>.

Kaufman, Leonard, and Peter J. Rousseeuw. 1990. *Finding Groups in Data:
An Introduction to Cluster Analysis*. John Wiley & Sons.
<https://doi.org/10.1002/9780470316801>.

Koziol, Natalie A., and Christopher R. Bilder. 2014. “MRCV: A Package
for Analyzing Categorical Variables with Multiple Response Options.”
*The R Journal* 6 (1): 144–50. <https://doi.org/10.32614/RJ-2014-014>.

Le Roux, Brigitte, and Henry Rouanet. 2005. *Geometric Data Analysis:
From Correspondence Analysis to Structured Data Analysis*. Springer.
<https://doi.org/10.1007/1-4020-2236-0>.

Le Roux, Brigitte, and Henry Rouanet. 2010. *Multiple Correspondence
Analysis*. Vol. 163. Quantitative Applications in the Social Sciences.
SAGE Publications. <https://doi.org/10.4135/9781412993906>.

Lê, Sébastien, Julie Josse, and François Husson. 2008. “FactoMineR: An r
Package for Multivariate Analysis.” *Journal of Statistical Software* 25
(1): 1–18. <https://doi.org/10.18637/jss.v025.i01>.

Lombardo, Rosaria, and Eric J. Beh. 2023. *MCAvariants: Multiple
Correspondence Analysis Variants*.
<https://doi.org/10.32614/CRAN.package.MCAvariants>.

Lumley, Thomas. 2004. “Analysis of Complex Survey Samples.” *Journal of
Statistical Software* 9 (8): 1–19.
<https://doi.org/10.18637/jss.v009.i08>.

Lumley, Thomas. 2010. *Complex Surveys: A Guide to Analysis Using r*.
John Wiley & Sons. <https://doi.org/10.1002/9780470580066>.

Nenadić, Oleg, and Michael Greenacre. 2007. “Correspondence Analysis in
r, with Two- and Three-Dimensional Graphics: The Ca Package.” *Journal
of Statistical Software* 20 (3): 1–13.
<https://doi.org/10.18637/jss.v020.i03>.

Rao, J. N. K., and A. J. Scott. 1981. “The Analysis of Categorical Data
from Complex Sample Surveys: Chi-Squared Tests for Goodness of Fit and
Independence in Two-Way Tables.” *Journal of the American Statistical
Association* 76 (374): 221–30.
<https://doi.org/10.1080/01621459.1981.10477633>.

Rao, J. N. K., and A. J. Scott. 1984. “On Chi-Squared Tests for Multiway
Contingency Tables with Cell Proportions Estimated from Survey Data.”
*The Annals of Statistics* 12 (1): 46–60.
<https://doi.org/10.1214/aos/1176346391>.

Robette, Nicolas. 2026. *GDAtools: Geometric Data Analysis*.
<https://doi.org/10.32614/CRAN.package.GDAtools>.
