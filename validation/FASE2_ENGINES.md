# Phase 2 — optional engines executed (2026-12-20, Linux)

Environment: R 4.6.2, LC_ALL=C.utf8, pandoc 3.7.0.2. The 19 Suggests
missing in the 0.2.0.9038 audit were installed as Posit Package Manager
binaries (Ubuntu noble) into a project library; ruODK came from the
rOpenSci R-universe (`Additional_repositories`). All 19 installed:

| Engine | Version | Route executed | Result |
|---|---|---|---|
| ranger | 0.18.0 | `form_ml_fit(engine="ranger")` + predict | PASS |
| xgboost | 3.2.1.1 | `form_ml_fit(engine="xgboost")` + predict + `form_ml_shap` | PASS |
| LMest | 4.0.1 | `form_latent_transition` k=2 (positive fit) | PASS, stay probabilities 0.800 (truth 0.80) |
| PlackettLuce | 0.4.5 | `form_rank_preference` Bradley-Terry | PASS, worths 1/3 each |
| qgraph | 1.10.1 | `form_network(model="glasso")` | PASS |
| bootnet | 1.9.1 | `form_network(model="ising")` | PASS |
| mgm | 1.2.15 | `form_network(model="mgm")` | PASS |
| EGAnet | 2.4.1 | `form_ega` + `form_ega_boot` | PASS |
| quanteda | 4.5.1 | `form_text` + summary + cluster | PASS |
| topicmodels | 0.2.17 | `form_text_topics(engine="lda")` | PASS (see GSL note) |
| stm | 1.3.10 | `form_text_topics(engine="stm", group=)` | PASS; toy corpus flagged non-converged by the adapter metadata, as designed |
| nonprobsvy | 0.3.0 | `form_nonprob` (doubly robust) | PASS, adjusted 2.485 vs truth 2.513, unweighted 3.101 |
| mirt | 1.49 | `form_irt` + `form_itemfit` + `form_irt_scores` + `form_rasch` | PASS |
| qualtRics | 3.3.0.9000 | `form_import_connector("qualtrics")` dispatch | PASS to backend credential check; live fetch MANUAL |
| REDCapR | 1.7.0 | `form_import_connector("redcap")` dispatch | PASS to backend argument check; live fetch MANUAL |
| ruODK | 1.6.4 | `form_import_connector("odk")` dispatch | PASS to backend URL check; live fetch MANUAL |
| robotoolbox | 1.6.2 | `form_import_connector("kobo")` dispatch | PASS to backend asset check; live fetch MANUAL |
| limonaid | 25.5.5 | `form_import_connector("limesurvey")` dispatch | PASS to backend session check; live fetch MANUAL |
| vdiffr | 1.0.9 | `expect_doppelganger` record + compare in temp tree | PASS; baseline acceptance MANUAL |

Reproduce with `Rscript tools/exercise_optional_engines.R` (19/19,
exit 0). Connector routes cannot fetch live data without accounts and
credentials; the script verifies the backend symbol/formals and that
dispatch reaches the backend, which rejects the missing credentials.
That is plumbing evidence, not a live-import validation.

GSL note: the PPM Linux binary of topicmodels links the system library
`libgsl.so.27`, absent in this container (no apt lists, no sudo). GSL
2.7.1 was built from GNU sources into the project `syslib/` and used via
`LD_LIBRARY_PATH`. This is an environment workaround, not a package
change; on a normal Linux install `libgsl0-dev` (PPM sysreq) or the
distro `libgsl27` package provides it, and Windows binaries bundle
their DLLs.

## Defects found by executing the routes (all fixed, with regression tests)

1. `form_itemfit()` Q3 local dependence always `NULL` unless mirt was
   attached: `stats::residuals()` cannot dispatch to mirt's S4 method.
   Adapter now calls `mirt::residuals()`.
2. Same latent defect in `form_cfa()`: residual covariance table always
   `NULL` unless lavaan was attached. Adapter now calls
   `lavaan::residuals()`. (Pre-existing; revealed by auditing the same
   dispatch pattern, not by a failing test.)
3. `form_text()` `rows` inherited quanteda docnames as names, breaking
   identity with cluster assignment rows. Now `unname()`d.
4. `form_rank_preference()` worths carried PlackettLuce
   `const`/`log`/`ref` attributes. Now plain numerics via `as.numeric()`.
5. `form_regression_validate()` warned "longer object length is not a
   multiple of shorter object length" (x3) when external data had a
   different row count: the training-equality check ran `all.equal()` on
   unequal-length factors. Dimension check now precedes `all.equal()`.

Regression tests: `tests/testthat/test-fase2-engines.R` (plus the
pre-existing tests that failed before fixes 1, 3, 4).

## Test suite with all Suggests present

FAIL 0 / PASS 1429 / WARN 3 / SKIP 3 (installed in an isolated library,
`NOT_CRAN=true`, pandoc on PATH), versus the Phase 1 base
FAIL 0 / PASS 1322 / WARN 4 / SKIP 30 (19 Suggests absent). Skips fell
30 -> 3: the PSOCK parallel test (opt-in env var; passes when set) and
the two vdiffr snapshot tests (opt-in human baseline review). Remaining
warnings: `timedatectl` (container), qgraph dense-network advisory, stm
K=2 advisory.
