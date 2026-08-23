# State-of-the-art review for agriFormFlow

Review date: 2026-08-22.

## Correspondence analysis and MCA

The conceptual basis follows Michael Greenacre's *Correspondence Analysis in Practice*, third edition (CRC Press, 2017), including profiles, masses, chi-square distances, inertia, standard and principal coordinates, contributions, supplementary points, MCA, joint correspondence analysis, subset CA, stability, inference, and permutation ideas.

The R package `ca` remains a key computational reference for simple CA, multiple/joint CA, adjusted MCA, supplementary categories, and subset row/column analysis. The package's core CA implementation is independently checked against `ca` rather than treated as an unverified replacement.

`FactoMineR` provides CA, MCA, FAMD, MFA, and related multivariate workflows. `GDAtools` adds specific MCA and bootstrap-oriented geometric data analysis. `cabootcrs` supplies bootstrap confidence regions for CA/MCA. `missMDA` provides regularized imputation for incomplete MCA/FAMD structures.

## Categorical association

`vcd` and `vcdExtra` provide mature categorical-data visualization and model-oriented tools. `coin` supports conditional permutation inference and `exact2x2` provides specialized exact methods. `agriFormFlow` uses its own stable interface for table diagnostics and method routing while leaving specialized algorithms to those packages when needed.

## Complex surveys

The `survey` package is the reference backend for weighted, stratified, clustered, and replicate-weight designs. In `agriFormFlow`, categorical association under a complex design is evaluated with `survey::svychisq(..., statistic = "F")`, corresponding to the second-order Rao-Scott F adjustment. Effect-size uncertainty is separated from simple multinomial bootstrap and can instead use survey bootstrap replicate weights.

## Online form sources

Optional connectors preserve the package's local-first core. `googlesheets4::read_sheet()` imports Google Sheets; `qualtRics::fetch_survey()` retrieves Qualtrics responses; `REDCapR::redcap_read()` imports REDCap records; and `ruODK::odata_submission_get()` retrieves and rectangles ODK Central submissions. Authentication remains under the control of each source package.

## Why a new integration layer

The reviewed ecosystem contains strong specialized implementations, but users analyzing agricultural questionnaires typically need to combine several packages manually. The contribution of `agriFormFlow` is therefore methodological orchestration: semantic nonresponse, design-aware planning, diagnostics before tests, effect sizes and uncertainty, correspondence geometry with interpretability safeguards, and one consistent reporting/application interface.

## Primary verification links

* Greenacre book information: https://www.routledge.com/Correspondence-Analysis-in-Practice/Greenacre/p/book/9780367782511
* `ca` package paper: https://doi.org/10.18637/jss.v020.i03
* Google Sheets read interface: https://googlesheets4.tidyverse.org/reference/range_read.html
* Qualtrics fetch interface: https://docs.ropensci.org/qualtRics/reference/fetch_survey.html
* REDCapR read interface: https://rdrr.io/cran/REDCapR/man/redcap_read.html
* ruODK OData submissions: https://docs.ropensci.org/ruODK/reference/odata_submission_get.html
