# Integrated methodology validation 09P

## ADEMP and decision rules

Reference: Morris TP, White IR, Crowther MJ (2019). Using simulation studies to evaluate statistical methods. Statistics in Medicine 38:2074–2102. https://doi.org/10.1002/sim.8086.

All data are synthetic. The purpose is to measure performance conditional on explicit mechanisms and identify failures, not certify the package from a single simulation. The 13 scenarios are generated in `tools/simulation_scenarios_09P.R` and executed by `tools/validate_methodology_09P.R`. Each scenario uses three sample sizes, common simulated data for all its methods, separate method substreams, seed 20261217 + scenario index. Outer replicates B=5 (smoke) or 2000 (full). Inner resampling B=39 or 999. LCA initializations=5 or 30. Nominal confidence 95%, test alpha 0.05. No result-based stopping, no fallback. These are defaults chosen for this study, not universal requirements; the full mode is computationally expensive, particularly nested CA/MCA bootstraps and permutations. Run one scenario per invocation when needed.

| Scenario | Generating mechanism and known target | Methods / outcomes |
|---|---|---|
| ca_null | Product of margins (0.2,0.3,0.5) and (0.3,0.3,0.4), total inertia 0 | Conditional permutation vs Pearson; rejection under null |
| ca_power | Multinomial with specified non-independent 3x3 probabilities | Same tests; rejection under alternative |
| ca_association | Same non-independent table; largest population eigenvalue from SVD | Native, ca, FactoMineR; bias/RMSE; native percentile coverage |
| ca_rare | Third row multiplied by 0.03 before normalization; true first-axis contribution of row 3 | Native metric bootstrap; missing margins and conditional coverage |
| mca_null | Four independent binary items with probability 0.5; first eigenvalue 0.25 (tied) | Indicator permutation, null rejection; no CI for individual tied axes |
| mca_power | Two-class mixture of independent binary items; first indicator eigenvalue from exact joint law | Indicator permutation under dependence |
| mca_association | Same mixture; exact indicator eigenvalue from Burt SVD | Indicator, Burt (square root on indicator scale), FactoMineR; indicator percentile CI |
| mca_rare | Fourth item rare (probabilities 0.005,0.035); true category contribution | Indicator metric bootstrap; no category recoding |
| ordinal_factor | Two correlated normal factors (rho=0.3), loadings 0.7, independent errors, four ordinal categories | Polychoric MINRES/Oblimin and WLSMV; mean latent communality 0.49, EFA subspace recovery |
| lca | Two equal-weight classes, five binary items; q1 contrast 0.65 | poLCA wrapper; class profile recovery and best label-swapped classification accuracy |
| regression_null | X Bernoulli(0.25), baseline logit -2, slope 0 | ML vs mean bias reduction (Firth); null rejection and CI |
| regression_alternative | Same, slope log(2) | ML vs Firth; power, conditional type II error and CI |
| predictive_hd | 40 Gaussian predictors, two signals, independent 500 test cases | ML, Ridge and LASSO with fixed lambda 0.05; excess expected Brier risk relative to oracle (target zero), not empirical Brier or tuned model selection |

Sample sizes: 40,120,400 for CA/MCA; 60,150,500 for factors and LCA; 30,60,120 for logistic; 40,100,300 for prediction. The EFA recovery score is the average squared cosine of the principal angles of the estimated and true loading subspaces; it is invariant to rotations, signs and label permutation. LCA classification accuracy is maximized across the two label orders; it is not chance-adjusted, and overlap precludes perfect classification. No confidence interval is fabricated for callbacks without an interval.

Failures include empty margins, unobserved declared categories, inadmissible factor solutions, failed convergence, invalid estimates and warnings. The R runner uses the conservative `accept_warnings=FALSE` policy for all callbacks. In particular, inner bootstrap warnings can invalidate a whole outer fit; the reference Python pilot uses a different policy (point estimates retained when all margins are present; CI retained only if >=80% valid inner fits). Direct rates across these implementations therefore must not be interpreted as equivalent. The outcome log includes warning/error strings. Quantify bias, RMSE, empirical SD, interval width, coverage, rejection, recovery and MC uncertainty. Coverage and rejection denominators are the number of eligible intervals/tests, respectively; failure is not non-rejection, and success-and-reject is not power. Report counts as well as rates. No automatic deletion or recoding. Low success (<80%) is flagged, not considered proof of invalidity or adequacy. Smoke results are only a plumbing test; even full results are scenario-specific. The nominal 95% MC intervals for rates are binomial exact; conditional type II error is 1 minus conditional power only for alternative scenarios. Near tied axes require subspace interpretation; this study does not certify all coordinate regions or inferential methods.

## Local execution

From the unzipped source root in PowerShell or terminal with R >= 4.2.0:

```sh
R CMD INSTALL .
Rscript tools/run_validation_09P.R --out=validation/local_smoke_09P
Rscript tools/validate_methodology_09P.R --full --scenario=ca_association --out=validation/ca_association_full
Rscript tools/validate_methodology_09P.R --full --out=validation/full_09P
```

Install the chosen optional engines and testthat/pkgload locally before testing. No script installs dependencies. `--strict` rejects skipped dependencies and low-success status; the default rejects runner errors and no-valid-draw scenarios but records expected stress-case failures. Do not treat the aggregate exit code as statistical certification. Output directories must be new; preserve session information and logs. The older engine symbol audit covers 01B; use module-specific tests for later engines. The test runner writes to `validation/` and can update its standard logs. Use `tools/benchmark_high_dimensional_09A.R` separately for performance. Run `tools/install_and_render_vignettes.R` and R CMD build/check in the final release gate (11B). R is unavailable in the authoring environment. All R results are pending.

## Independent Python pilot

`python validation/reference_simulation_09P.py` needs NumPy/SciPy. This actually ran with 400 outer and 199 inner draws. It independently calculates CA geometry, conditional fixed-margin Monte Carlo rejection, Pearson rejection, percentile coverage for the leading eigenvalue and rare-row contribution, plus population MCA indicator/Burt identities. It does not run the R code. The sample sizes, mechanisms and estimands match corresponding R scenarios; warning handling and inner draw counts differ. `REFERENCE_SIMULATION_09P.csv` contains 18 scenario-method-size summaries, including exact binomial Monte Carlo intervals. `MATH_CHECKS_09P.txt` records the 11 executed checks. Inference about all CA or MCA implementations from this pilot would be unjustified.
