# State-of-the-art review for agriFormFlow

Original review: 2026-08-22. Research supplement: 2026-12-16.

Status: targeted narrative review and static source inspection; not a systematic review or runtime validation. Original connector references retained, not independently rechecked in this supplement. Phase 02A adds a selective independent recheck and explicit evidence status below. Historical claims of numerical checks describe intended validation, not checks performed in this environment.

## Correspondence analysis and MCA

The conceptual basis follows Michael Greenacre's *Correspondence Analysis in Practice*, third edition (CRC Press, 2017), including profiles, masses, chi-square distances, inertia, standard and principal coordinates, contributions, supplementary points, MCA, joint correspondence analysis, subset CA, stability, inference, and permutation ideas.

The R package `ca` remains a key computational reference for simple CA, multiple/joint CA, adjusted MCA, supplementary categories, and subset row/column analysis. The core CA implementation must be checked independently against `ca`; numerical equivalence remains pending local execution.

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


## Phase 02A comparative synthesis and acceptance criteria

Rechecked on 2026-12-16 using CRAN HTML package records, HTML reference manuals and publisher or bibliographic records. This is a targeted narrative update, not a systematic review. The earlier snapshot above is historical; the table below distinguishes the packages independently reconfirmed in 02A. All other versions in that snapshot await another independent check before being used as dependency constraints.

| Reference | Confirmed version in 02A | Role and boundary |
|---|---|---|
| [ca](https://cran.r-project.org/package=ca) | 0.72 | CA, MCA, JCA, subset and adjusted inertia reference; choose identical scaling and active set. |
| [FactoMineR](https://cran.r-project.org/package=FactoMineR) | 2.18 | CA/MCA/FAMD/MFA, contributions, cos2, eta2 and category v.test; verify exact output convention. |
| [GDAtools](https://cran.r-project.org/package=GDAtools) | 2.3.1 | Specific MCA, class-specific analyses, weighted geometry and bootstrap validation; not interchangeable with ordinary MCA. |
| [factoextra](https://cran.r-project.org/package=factoextra) | 2.2.0 | Standardized extraction and plots; not an independent numerical engine for FactoMineR. |
| [cabootcrs](https://cran.r-project.org/package=cabootcrs) | 2.1.0 | Bootstrap ellipses; match target, resampling and confidence level. |
| [MCAvariants](https://cran.r-project.org/package=MCAvariants) | version not re-extracted in 02A | Ordered MCA via orthogonal polynomials; preserve restrictions and do not reinterpret as ordinary MCA. |
| [Gifi](https://cran.r-project.org/package=Gifi) | 1.0-0 | Optimal scaling: princals, homals, morals; compare distinct loss and geometry. |
| [MCAtools](https://cran.r-project.org/package=MCAtools) | 1.0.0 | Phi-divergence MCA; experimental candidate only. |
| [CAbiplot](https://cran.r-project.org/package=CAbiplot) | 0.1.0 | CA diagnostic graphics wrapper; benchmark presentation, not independent numerical truth. |
| [soc.ca](https://cran.r-project.org/package=soc.ca) | 0.8.2 | Specific and class-specific MCA of survey-like data; optional comparator. |
| [CAvariants](https://cran.r-project.org/package=CAvariants) | version not re-extracted in 02A | Ordered and nonsymmetric two-way CA; evaluate only with declared direction and ordering. |
| [survey](https://cran.r-project.org/package=survey) | 4.5 | Design-aware estimates, linearization and replicate weights, not evidence of representativeness for opt-in samples. |
| [nonprobsvy](https://cran.r-project.org/package=nonprobsvy) | 0.3.0 | IPW, mass imputation and doubly robust inference using appropriate reference information. |
| [nonprobsampling](https://cran.r-project.org/package=nonprobsampling) | 0.2.0 | Pseudo-weighting using external reference surveys; assess identification and overlap. |
| [psych](https://cran.r-project.org/package=psych) | 2.6.9 | Exploratory psychometrics; distinguish observed-score and latent-response reliability. |
| [lavaan](https://cran.r-project.org/package=lavaan) | 0.7-4 | Ordinal CFA and measurement invariance; validate identification. |
| [mirt](https://cran.r-project.org/package=mirt) | 1.49 | Item-response models; check convergence and local independence. |
| [mice](https://cran.r-project.org/package=mice) | 3.20.0 | Multiple imputation; protect structural missingness. |
| [poLCA](https://cran.r-project.org/package=poLCA) | 1.6.0.2 | Latent class analysis; multiple starts and label alignment. |

### Geometry contracts

For ordinary CA on nonnegative data with strictly positive active margins, the standardized residual matrix is D_r^(-1/2)(P-r c^T)D_c^(-1/2), where P is the relative-frequency table. Inertia equals Pearson chi-squared divided by the total count for a genuine count table. For weighted or fractional tables, the geometric identity still holds but the classical sampling interpretation is not automatic. For positive eigenvalue lambda_k, row contribution is r_i F_ik^2/lambda_k and row squared cosine is F_ik^2/d_i^2; columns are analogous. Contributions sum to one within each active cloud and axis, subject to numerical precision. Supplementary points do not contribute to fitting. Zero distance and zero eigenvalue require an explicit undefined-value convention, not division by zero. Cos2 uses the full distance even when retained axes are truncated.

For standard complete-disjunctive MCA, let Q be the number of active variables, J the number of active categories and lambda the indicator-matrix CA eigenvalues. For Q > 1 the Benzécri correction is (Q/(Q-1) * (lambda - 1/Q))^2 for lambda > 1/Q and zero otherwise. Its percentage denominator is the sum of corrected eigenvalues over the full spectrum. Greenacre percentages use adjusted total inertia Q/(Q-1) * (sum(lambda^2) - (J-Q)/Q^2). Do not renormalize using retained axes; if a denominator is zero or the fit does not satisfy the standard formulation, mark unavailable. Check against `ca::mjca` adjusted convention before release. Do not apply these equations blindly to specific, ordered, joint or generalized MCA. Variable contributions aggregate active category contributions; eta2 is a weighted between-category share of individual-score variance when the geometry supports it. Do not equate eta2 with contribution or a causal effect. Average-contribution thresholds are descriptive, not significance tests. For variables with unequal numbers of categories, document the baseline and do not assume equal contributions under a null model.

Rare categories can lie far from the origin without being influential: their masses matter. Report mass, distance, contribution, cos2 and sensitivity separately. Greenacre (2013), *The contributions of rare objects in correspondence analysis*, Ecology, DOI https://doi.org/10.1890/11-1730.1, directly supports this distinction. Assess a horseshoe through ordered gradients, plots and sensitivity to alternative encodings; do not mechanically remove the second axis. Contribution biplots must specify scaling. Category v-tests require a declared null and sampling model; avoid treating active-category exploratory scores as confirmatory evidence. For complex surveys require a design-aware variance or label the result descriptive.

### Inference and design contracts

For resampling, distinguish fixed-axis projection from total refitting and state the confidence-region target. Match separated axes by permutation and reflection. When eigenvalues are nearly tied, evaluate subspace stability with principal angles or a suitable Procrustes alignment; do not silently label rotated axes as independently identified. Report B requested, B valid by quantity, convergence and missing categories. Do not drop failed replicas silently. A bootstrap exceedance proportion is not a hypothesis-test p-value. Use an exchangeability plan for permutation and (b+1)/(B+1) for Monte Carlo tests with valid replicates; if the valid-replication criterion is unmet, suppress inference.

For small samples, inspect effective sample sizes, rank, category counts, separation, and model complexity; no universal minimum N. Kish effective N=(sum w)^2/sum(w^2) describes weight dispersion, not all components of survey design effect. Compare exact/Monte Carlo tests, bias-reduced logistic regression and parsimonious models where appropriate. Simulations should vary N, category imbalance, clustering, missingness and dimensionality and report Monte Carlo error, failures, coverage and bias. Bayesian models need prior sensitivity and diagnostics; no automatic fallback to a different estimand.

For opt-in forms, distinguish descriptive sample statistics from population inference. IPW, mass imputation and doubly robust estimators require reference data or justified auxiliary information, positivity and appropriate modeling assumptions. Report overlap, weights, effective sample size, uncertainty and sensitivity to unmeasured selection. Double robustness is conditional, not a general cure for selection bias.

### Evidence checks and open work

The following identifiers were independently matched to their topic in 02A: Greenacre contribution biplots (10.1080/10618600.2012.702494), power transformations (10.1016/j.csda.2008.09.001), rare objects (10.1890/11-1730.1), Ringrose alternative confidence regions (10.1080/03610918.2024.2330716, online 2024; issue cited as 2025 in the prior review), Wu and Estabrook (10.1007/s11336-016-9506-0), Chalmers (10.18637/jss.v048.i06), van Buuren and Groothuis-Oudshoorn (10.18637/jss.v045.i03), Ward and Meade (10.1146/annurev-psych-040422-045007), Weller et al. (10.1177/0095798420930932) and Chen, Li and Wu (10.1080/01621459.2019.1677241). The bibliography and connector URLs inherited from the original review have not all been rechecked individually. The 2024 and 2026 response-quality studies and complex-survey reporting link in the earlier supplement are retained for verification, not used as independently confirmed evidence in 02A. No package was installed or run. No runtime support is implied by a published package description.

### 03E implementation note

The ordinary indicator spectrum supports Benzecri and Greenacre percentage conventions with different denominators. See [SAS CORRESP adjusted inertia](https://support.sas.com/documentation/onlinedoc/statug/66103/HTML/default/statug_corresp_details13.htm) and Greenacre (2017). Optimal scaling is supplied by [Gifi PRINCALS](https://rdrr.io/cran/Gifi/man/princals.html), with engine-specific outputs, not reinterpreted as MCA inertia. Ordered MCA remains the conservative [MCAvariants](https://cran.r-project.org/web/packages/MCAvariants/index.html) adapter. Curvature is a descriptive diagnostic, not a test or detrending procedure. Runtime validation is pending.

### Response quality screening (09B)

Ward and Meade (2023), DOI 10.1146/annurev-psych-040422-045007, recommend complementary indicators rather than a single universal criterion. The package provides transparent descriptive screening for declared common-anchor blocks, raw agreement, extreme responses, duration, exact duplicate candidates, and analyst-defined consistency rules. Missing evaluations are distinguished from passing rules. The analysis is sample descriptive, not a validated person-fit or latent response-style classifier. See also *Careless responding detection revisited: Accuracy of direct and indirect measures* (2024), https://pmc.ncbi.nlm.nih.gov/articles/PMC11525390/, which documents limitations of longstring and within-person variability. No automatic deletion; sensitivity requires explicit reviewed exclusions. Runtime validation pending.

### Reliability implementation (09C)

The explicit scoring interface distinguishes observed-score alpha from ordinal latent-response alpha and standardized one-factor omega. See Gadermann et al. (2012), https://eric.ed.gov/?id=EJ977577, and the caution in Chalmers, https://doi.org/10.1177/0013164417727036. CFA composite reliability uses `semTools::compRelSEM`, including the observed ordinal scale option: https://search.r-project.org/CRAN/refmans/semTools/html/compRelSEM.html. No coefficient establishes dimensionality or validity. See validation/AUDIT_09C.md in the source repository for implementation scope and pending checks.

### 09E Item response theory implementation

The optional mirt engine is used for marginal maximum likelihood calibration, not a new IRT estimator. Rasch and PCM fix item slopes and estimate latent variance; GRM and GPCM use the documented engine families. Model-specific diagnostics, scoring and curves follow the engine contracts. DIF uses a prespecified anchor model and candidate-wise nested equality restrictions, with family-wise or false-discovery adjustments. Small-sample calibration, anchor sensitivity and multidimensional scoring require separate evaluation.

References: Chalmers RP (2012). mirt: A Multidimensional Item Response Theory Package for the R Environment. Journal of Statistical Software 48(6). https://doi.org/10.18637/jss.v048.i06. Engine documentation: https://philchalmers.github.io/mirt/reference/mirt.html ; https://philchalmers.github.io/mirt/reference/itemfit.html ; https://philchalmers.github.io/mirt/reference/fscores.html ; https://philchalmers.github.io/mirt/articles/tutorial-04-dif.html . Runtime compatibility has not been established here.

### 09G categorical regression adapters

- `stats::glm` (binomial logit) and `nnet::multinom` (baseline category logit).
- `ordinal::clm` (cumulative logit, nominal terms for partial proportional odds) and `ordinal::clmm` (one random intercept). Documentation: https://cran.r-project.org/package=ordinal .
- `brglm2::brglmFit` with `type = "AS_mean"` for explicit binary mean bias reduction. Documentation: https://search.r-project.org/CRAN/refmans/brglm2/html/brglmFit.html . Exact separation detection is optional via `detectseparation::detect_separation`.
- `lme4::glmer` for binary random-intercept models. Zero-random-effect predictions are not integrated marginal probabilities. Documentation: https://lme4.github.io/lme4/reference/predict.merMod.html .
- `survey::svyglm` and `survey::svyolr` with prepared positive-weight design. Documentation: https://r-survey.r-forge.r-project.org/pkgdown/docs/reference/svyolr.html .
- Paired scenario probability differences and unweighted apparent/external assessment are descriptive; design-based prediction uncertainty, cross-validation and inferential marginal effects remain open. See https://cran.r-project.org/package=marginaleffects for a future tested inference adapter. Engine objects are preserved; no direct dependency on agriGLMflow or mixedFlowR.

Consulted on 2026-12-17. No runtime engine validation in this environment.

### 09I Small-sample screening and prospective design

Kish effective sample size describes unequal weights only (AAPOR, *Common methods of estimating precision*, https://aapor.org/wp-content/uploads/2023/02/Task-Force-Report-FINAL.pdf). Conditional Fisher tests for independent integer counts use the documented `stats::fisher.test` exact or simulated fixed-margin procedure, without fallback (https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html). Prospective simulation follows the ADEMP principles in Morris, White and Crowther (2019), *Using simulation studies to evaluate statistical methods*, Statistics in Medicine, 38, 2074–2102, https://doi.org/10.1002/sim.8086. Conditional summaries and failure-aware denominators are distinguished. No general minimum sample size, post-hoc power, or automatic estimator switching. Actual engine recovery and interval coverage remain to be evaluated locally.

## 09J Voluntary and non-probability surveys

The nonprobsvy 0.3.0 manual (CRAN, 23 September 2026) documents IPW, mass imputation and DR inference with a probability survey reference. The 09J adapter delegates analytical variance to this engine. Calibration to known totals is descriptive without a genuine probability reference and identification assumptions. See Chen, Li and Wu (2020), https://doi.org/10.1080/01621459.2019.1677241, and Chrostowski, Chlebicki and Beręsewicz (2026), https://doi.org/10.18637/jss.v117.i02. Engine execution remains unvalidated in the current environment.

### Psychometric networks and dimensionality (09L, 2026-12-17)

- Epskamp, Borsboom and Fried (2018). Estimating psychological networks and their accuracy: A tutorial paper. Behavior Research Methods 50, 195–212. https://doi.org/10.3758/s13428-017-0862-1
- Golino et al. (2020). Investigating the performance of exploratory graph analysis and traditional techniques to identify the number of latent factors: A simulation and tutorial. Psychological Methods 25, 292–320. https://doi.org/10.1037/met0000255
- Christensen and Golino (2021). Estimating the Stability of Psychological Dimensions via Bootstrap Exploratory Graph Analysis: A Monte Carlo Simulation and Tutorial. Psych 3, 479–500. https://doi.org/10.3390/psych3030032
- Engine contracts consulted: https://search.r-project.org/CRAN/refmans/qgraph/html/EBICglasso.html ; https://search.r-project.org/CRAN/refmans/bootnet/html/estimateNetwork.html ; https://search.r-project.org/CRAN/refmans/mgm/html/mgm.html ; https://r-ega.net/reference/EGA.html ; https://r-ega.net/reference/bootEGA.html ; https://r-ega.net/reference/UVA.html .

The agriFormFlow 09L wrappers reestimate their explicitly selected engines on complete respondent samples. EGA uses a precomputed explicit correlation matrix, and its native resampling is not a reproduction of bootEGA. Edge percentiles and case-deletion correlations are descriptive; formal CS, UVA, and calibration remain pending. No causal interpretation or automatic deletion is supported.

### Preference experiments and rankings (09M, 2026-12-17)

- Sarrias M, Daziano R (2017). Multinomial Logit Models with Continuous and Discrete Individual Heterogeneity in R: The gmnl Package. *Journal of Statistical Software*, 79(2). https://doi.org/10.18637/jss.v079.i02. Consulted gmnl 1.1-4 reference manual: https://cran.r-project.org/package=gmnl . Mixed logit and latent class logit are optional panel adapters; convergence and identification must be inspected.
- Aizaki H, Fogarty J (2023). R packages and tutorial for case 1 best–worst scaling. *Journal of Choice Modelling*, 46, 100394. https://doi.org/10.1016/j.jocm.2022.100394. The Case 1 paired MaxDiff likelihood expands ordered pairs with utility differences; no independent best/worst assumption.
- Turner HL, van Etten J, Firth D, Kosmidis I (2020). Modelling rankings in R: the PlackettLuce package. *Computational Statistics*. https://doi.org/10.1007/s00180-020-00959-3. Strict pairwise rankings yield Bradley–Terry; partial rankings are complete orderings of an offered subset, not censored top-k lists.
- survival conditional logistic regression manual: https://search.r-project.org/CRAN/refmans/survival/html/clogit.html . With one event per task the stratified Cox likelihood equals the conditional choice likelihood. Sandwich variance clustered by respondent does not address all model misspecification or small-cluster bias.

The 09M implementation supports numeric attribute coding, within-task identification screening, conditional scenario probabilities and WTP delta approximation, BWS object-case scores and paired MaxDiff, and independent rankings. All runtime equivalence checks remain pending. No causal or population-market interpretation follows from stated preference data alone.

## Longitudinal questionnaire workflows (09N)

The geepack marginal GEE route, LMest basic categorical latent Markov route, and stagewise ordinal longitudinal measurement-equivalence syntax (semTools/lavaan) are documented in validation/REPORT_09N.md. Their estimands differ; transitions conditional on observed adjacent pairs are descriptive. No automatic attrition correction or longitudinal complex-survey inference. Runtime validation pending.
