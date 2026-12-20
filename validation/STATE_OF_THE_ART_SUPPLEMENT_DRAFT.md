# State-of-the-art review for agriFormFlow

Original review: 2026-08-22. Research supplement: 2026-12-16.

Status: targeted narrative review and static source inspection; not a systematic review or runtime validation. Original connector references retained, not independently rechecked in this supplement.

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


## Research supplement for the next release

The source archive (0.2.0) contains 55 exports. The following proposals are not implemented or runtime-tested by this review. The current `form_scale()` uses `psych::alpha`; `form_typology()` supports Ward and k-means. Preserve existing interfaces and explicit backend failures.

| Module | Proposed extension | Candidate engines | Priority |
|---|---|---|---|
| Response quality | Longstring, response variability, duration, semantic consistency, flags and sensitivity without automatic deletion | Native checks, careless | High |
| Scale validation | Ordinal EFA, parallel analysis, omega, CFA, invariance with appropriate threshold identification | psych, lavaan, semTools | High |
| Item response models | Rasch, graded response, partial credit, item fit, DIF | mirt, mokken | Medium-high |
| Missing responses | Multiple imputation, Rubin pooling for supported estimands, MNAR sensitivity, skip logic | mice, missMDA, survey | High |
| Regression | Binary, nominal, ordinal, partial proportional odds, mixed ordinal, bias reduction | ordinal, survey, brglm2; sibling package integration | High |
| Typologies | Latent class probabilities, repeated starts, local independence, uncertainty, comparison with Ward | poLCA, glca, randomLCA | High |
| Survey inference | Design-aware variance, nonprobability integration when reference data and identification assumptions support it | survey, nonprobsampling | High |
| Geometry | Adjusted inertia, contributions, eta squared, cos squared, contribution biplots, total and partial bootstrap, axis alignment, optimal scaling | ca, FactoMineR, GDAtools, cabootcrs, Gifi | High |
| Open text | Transparent preprocessing, document-term matrices and human-validated themes | quanteda, stm | Medium |
| Preference designs | Discrete choice, best-worst scaling for appropriately designed instruments | gmnl, support.BWS | Medium |
| Longitudinal | Repeated responses and latent transitions | ordinal, LMest; sibling mixed-model workflows | Medium |
| Networks and prediction | Conditional networks, bootstrap stability, penalized prediction, nested validation | mgm, bootnet, glmnet, ranger | Medium |
| Generalized geometry | Phi-divergence MCA, power transformations and log-ratios with explicit zero handling | MCAtools; documented reference methods | Experimental |

## Verified CRAN snapshot

Versions observed on 2026-12-16; not installation results. Candidate engines not listed here require separate version and API verification.

| Package | Version | Official source |
|---|---|---|
| ca | 0.72 | https://cran.r-project.org/package=ca |
| FactoMineR | 2.18 | https://cran.r-project.org/package=FactoMineR |
| GDAtools | 2.3.1 | https://cran.r-project.org/package=GDAtools |
| factoextra | 2.2.0 | https://cran.r-project.org/package=factoextra |
| cabootcrs | 2.1.0 | https://cran.r-project.org/package=cabootcrs |
| MCAvariants | 2.6.1 | https://cran.r-project.org/package=MCAvariants |
| Gifi | 1.0-0 | https://cran.r-project.org/package=Gifi |
| MCAtools | 1.0.0 | https://cran.r-project.org/package=MCAtools |
| psych | 2.6.9 | https://cran.r-project.org/package=psych |
| lavaan | 0.7-4 | https://cran.r-project.org/package=lavaan |
| semTools | 0.5-10 | https://cran.r-project.org/package=semTools |
| mirt | 1.49 | https://cran.r-project.org/package=mirt |
| mokken | 3.1.2 | https://cran.r-project.org/package=mokken |
| mice | 3.20.0 | https://cran.r-project.org/package=mice |
| poLCA | 1.6.0.2 | https://cran.r-project.org/package=poLCA |
| glca | 1.4.2 | https://cran.r-project.org/package=glca |
| ordinal | 2026.7-26 | https://cran.r-project.org/package=ordinal |
| survey | 4.5 | https://cran.r-project.org/package=survey |
| nonprobsampling | 0.2.0 | https://cran.r-project.org/package=nonprobsampling |
| quanteda | 4.5.1 | https://cran.r-project.org/package=quanteda |
| LMest | 4.0.1 | https://cran.r-project.org/package=LMest |

## Evidence and methodological safeguards

- Nenadic and Greenacre (2007), Correspondence Analysis in R: https://doi.org/10.18637/jss.v020.i03. Reference for CA/MCA/JCA geometry and subset analyses.
- Greenacre (2013), Contribution Biplots: https://doi.org/10.1080/10618600.2012.702494. Distinguish contribution from distance from the origin.
- Greenacre (2009), Power transformations in correspondence analysis: https://doi.org/10.1016/j.csda.2008.09.001. Positive tables and log-ratio limits; structural zeros require separate treatment.
- Ringrose (2025), Alternative bootstrap confidence regions for multiple correspondence analysis: https://doi.org/10.1080/03610918.2024.2330716. Evaluate coverage before implementation; current cabootcrs release predates this article.
- Wu and Estabrook (2016), Identification of confirmatory factor analysis models of different levels of invariance for ordered categorical outcomes: https://doi.org/10.1007/s11336-016-9506-0.
- Chalmers (2012), mirt: https://doi.org/10.18637/jss.v048.i06.
- Van Buuren and Groothuis-Oudshoorn (2011), mice: https://doi.org/10.18637/jss.v045.i03.
- Ward and Meade (2023), Dealing with careless responding in survey data: https://doi.org/10.1146/annurev-psych-040422-045007.
- Weller et al. (2020), Latent Class Analysis: A Guide to Best Practice: https://doi.org/10.1177/0095798420930932.
- Chen, Li and Wu (2020), Doubly Robust Inference With Nonprobability Survey Samples: https://doi.org/10.1080/01621459.2019.1677241.
- Careless responding detection revisited (2024): https://doi.org/10.3758/s13428-024-02484-3.
- A unified framework for characterizing response quality in surveys with multi-item scales (2026): https://www.nature.com/articles/s44271-026-00463-2.
- Preferred Reporting Items for Complex Sample Survey Analysis: https://academic.oup.com/jssam/article/11/4/743/7136601.

## Validation gates

1. Preserve structural skips and distinguish nonresponse, explicit not-applicable categories and ordinary missingness. No automatic deletion or collapsing.
2. Simulate small samples, rare categories, separation, unequal weights, clustering and missingness. Assess bias, interval coverage, convergence, identification and stability, not only significance.
3. Compare raw and adjusted inertia against compatible reference conventions. Align axes and evaluate nearly tied eigenspaces; report failed replicates and effective replication counts.
4. Do not apply ordinary bootstrap to complex survey samples by default; respect primary sampling units, strata and replicate weights. Never claim population representativeness for convenience samples solely from size or weighting.
5. Validate probabilistic models with repeated starts, calibration, appropriate group-aware resampling and independent data where feasible. Avoid automatic class assignment as certain.
6. Keep new specialized engines optional and add explicit capability checks; verify minimum supported R, dependency versions and API signatures locally. R was unavailable in this environment. No tests, builds, or R CMD check were executed in this research supplement.
