# Planned numerical regressions and acceptance criteria

Status for every case: NOT_RUN. No R executable is available in the audit environment. Existing known-defect tests must be enabled together with the corresponding fixes, not counted as passes. Compare identical estimands, category ordering, weights, retained ranks and denominators; align signs for distinct eigenvalues and compare projection matrices for tied axes. Tolerances below are initial targets for deterministic, well-conditioned fixtures, not guarantees for ill-conditioned data.

| ID | Scope | Fixture / independent reference | Acceptance |
|---|---|---|---|
| C01 | CA native and ca | positive 4 x 4 table, nd=1,2,3 | chi-square/n equals total inertia; eigenvalues agree 1e-10; contributions per nonzero axis sum to 1; cos2 in [0,1]; default diagnostics only retained axes |
| C02 | CA | zero margins, fractional positive counts, independent table, invalid input | profiles sum to 1 on positive margins; no NaN diagnostic masquerading as valid; reject unsupported inference or rank |
| C03 | CA supplementary/subset | direct ca::ca, active table, named rows/columns | same principal coordinates after sign alignment; active-only mass/inertia; native rejects unsupported options |
| C04 | CA | FactoMineR::CA with same active table | eigenvalues and contributions (percentage / 100) agree 1e-8 |
| M01 | MCA indicator | complete balanced 3-variable fixture; SVD of disjunctive table; ca::mjca and FactoMineR::MCA | raw eigenvalues and individual/category geometry under same normalization; signs/subspace; contributions sum to 1 |
| M02 | MCA adjusted/Burt/JCA | direct ca::mjca separately by lambda | method-specific eigenvalues and denominator; no conflation of adjusted inertia with coordinate geometry |
| M03 | MCA specific | GDAtools::speMCA with passive modalities and row weights | identical eigenvalue, coordinates, contribution units; verify category labels and weights; no silent dropping of supplementary inputs |
| M04 | MCA ordinal | MCAvariants ordered fixtures with 3+ levels | preserve level order and labels; reject unsupported binary/mixed or missing inputs explicitly |
| M05 | MCA supplementary | known active/supplementary factors | passive/supplementary points not counted as active contributors; correct matching |
| B01 | Bootstrap CA/MCA | rank >2, nd=1 and nd=3, fixed seeds | arrays match retained axes; align permutations/reflections; separate tied subspaces; report failure count, no silent engine change |
| B02 | External bootstrap | cabootcrs and GDAtools | verify seed, supported confidence levels, resampling semantics; same estimand or explicit rejection |
| B03 | Survey bootstrap | stratified clusters, replicate weights | unit resampled matches design; compare direct survey reference where supported; reject unsupported design |
| P01 | Permutation | null and associated simulations | use valid replicate denominator with plus-one correction; no p-value from zero valid runs; preserve restrictions and estimand |
| D01 | Metadata | skip logic, nonresponse, unknown columns, unused levels | structural missingness preserved; explicit recoding; audit exclusions and row IDs |
| A01 | Associations | sparse 2x2, paired, ordinal, stratified, multi-response | direct stats/DescTools/MRCV references; correct denominators, directions, multiplicity family |
| S01 | Survey | known weights, strata, clusters, domains | compare survey direct estimates, variance and degrees of freedom; do not treat weighted counts as iid |
| T01 | Typology and scales | known simulated clusters and ordered items | check reproducibility, missingness, explicit orientation; no causal or validity claim from descriptive scores |
| O01 | Output | 1D/2D, missing optional engines, empty filtered result | readable errors, consistent units, table/plot/report parity; test namespace masking in both library orders |

Simulation: record scenario, truth, sample size, sparsity, repetitions, seeds, bias, RMSE, coverage and Monte Carlo SE; assess small samples as a separate scenario, not a universal threshold. Test failure/skip counts separately. Coverage tools may be used locally but lexical mentions are not coverage. Credential-dependent connectors need opt-in integration tests and mock responses without real personal data.
