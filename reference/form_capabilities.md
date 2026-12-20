# Inspect backend capabilities

Inspect backend capabilities

## Usage

``` r
form_capabilities()
```

## Value

Data frame of optional engines and availability.

## Examples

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
subset(form_capabilities(), available)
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
#> 20                     LimeSurvey      limonaid      TRUE
#> 21                interactive app         shiny      TRUE
#> 22             interactive tables            DT      TRUE
#> 23                categorical PCA          Gifi      TRUE
#> 24           interactive graphics        plotly      TRUE
#> 25             HTML widget export   htmlwidgets      TRUE
#> 26      sparse indicator spectrum        Matrix      TRUE
#> 27       nonprobability inference    nonprobsvy      TRUE
form_capabilities()[c("feature","backend","available")]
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
