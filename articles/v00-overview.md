# agriFormFlow: From Agricultural Questionnaire to Reproducible Categorical Analysis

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
#> Bias-corrected Cramer's V is 0.000 with a 95% bootstrap interval from 0.000 to 0.198. Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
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
#> [1] -4.336809e-18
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
#>                               [,1]         [,2]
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
#>                               [,1]         [,2]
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
```

``` r

desc <- mca_dimdesc(mca, axes = 1:2, top = 6, engine = "native")
desc$variables
#>     dimension   variable        eta2      p_value
#> 1.5         1  soil_test 0.465008818 3.553491e-34
#> 1.3         1  extension 0.427208108 2.244648e-28
#> 1.2         1  farm_size 0.329125142 2.864308e-21
#> 1.4         1   adoption 0.211875472 5.475843e-14
#> 1.6         1 irrigation 0.098995847 4.316433e-06
#> 1.1         1     region 0.026057972 4.376966e-02
#> 2.3         2  extension 0.524036208 8.031989e-38
#> 2.6         2 irrigation 0.319799304 1.470595e-20
#> 2.1         2     region 0.260529129 2.931885e-16
#> 2.2         2  farm_size 0.201678627 2.558964e-12
#> 2.5         2  soil_test 0.045967002 8.285512e-04
#> 2.4         2   adoption 0.001548212 5.441040e-01
desc$categories
#>      dimension   variable     category   n mean_coordinate     v_test
#> 1.13         1  soil_test           no  72       0.5308415  10.520173
#> 1.14         1  soil_test          yes 168      -0.2275035 -10.520173
#> 1.8          1  extension         none  49       0.6173125   9.465265
#> 1.6          1  farm_size        large  39      -0.6453164  -8.605049
#> 1.11         1   adoption           no 110       0.2550126   7.101214
#> 1.12         1   adoption          yes 130      -0.2157799  -7.101214
#> 2.9          2  extension      private  50       0.6584473  10.971313
#> 2.15         2 irrigation         drip  41       0.5216095   7.690246
#> 2.1          2     region Coastal zone  71      -0.3372087  -7.099275
#> 2.4          2  farm_size        small 129       0.1858848   6.508884
#> 2.5          2  farm_size       medium  72      -0.2951178  -6.275328
#> 2.3          2     region     Interior  75       0.2816044   6.166766
cat(paste(interpret(desc), collapse = "\n"))
#> MCA dimensions were described from the stored individual geometry (1, 2).
#> Dimension 1: soil_test has eta-squared 0.465.
#> Dimension 1: extension has eta-squared 0.427.
#> Dimension 1: farm_size has eta-squared 0.329.
#> Dimension 2: extension has eta-squared 0.524.
#> Dimension 2: irrigation has eta-squared 0.320.
#> Dimension 2: region has eta-squared 0.261.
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
  structured-data perspective ([Robette 2025](#ref-gdatools2025); [Le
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
#> A pairwise effect-size association map was computed for the selected variables.
#> The MCA method is indicator using ca::mjca.
#> Dimension 1 accounts for 14.2% of the method-specific total inertia. Largest category contributors: soil_test:no, extension:none, farm_size:large, soil_test:yes, adoption:no.
#> Categories with cos-squared below 0.10 on dimension 1 should not be strongly interpreted on that axis: region:Coastal zone, region:Highland, region:Interior, farm_size:medium, extension:private, extension:public, irrigation:drip, irrigation:rainfed.
#> Dimension 2 accounts for 12.3% of the method-specific total inertia. Largest category contributors: extension:private, irrigation:drip, region:Coastal zone, farm_size:medium, irrigation:sprinkler.
#> Categories with cos-squared below 0.10 on dimension 2 should not be strongly interpreted on that axis: region:Highland, farm_size:large, extension:cooperative, extension:none, extension:public, adoption:no, adoption:yes, soil_test:no.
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
#> Bias-corrected Cramer's V is 0.000 with a 95% bootstrap interval from 0.000 to 0.198. Directional nominal measures are available; interpret their direction relative to the row/column prediction target.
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
and scientific context—not on the p-value alone.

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
practices. The label should reflect those observed features—for example,
“high technical-support management profile”—rather than a value-laden
term such as “advanced farmers”.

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

## 25. Final perspective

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

Robette, Nicolas. 2025. *GDAtools: Geometric Data Analysis*.
<https://doi.org/10.32614/CRAN.package.GDAtools>.
