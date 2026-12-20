# Phase 2 — confirmatory simulation (executed 2026-12-20, Linux)

Script: `tools/simulate_confirmatory_fase2.R` (seed 20261220, runtime
11m47s on this container). Machine-readable results:
`validation/FASE2_SIMULATION.csv`. This complements `PROTOCOL_09P.md`,
whose R runner was never executed; it is not the 09P full mode
(2000 outer x 999 inner) and does not certify the package. All scenarios
run through the public adapters with known generating truth; failures
are counted (none occurred). Coverage denominators are the outer
replicates B; MCSE = Monte Carlo standard error.

| Scenario (n, B) | Estimand | Truth | Bias (MCSE) | RMSE | 95% coverage (MCSE) |
|---|---|---|---|---|---|
| LCA (500, 200) | class proportion | 0.400 | +0.006 (0.005) | 0.069 | — |
| LCA | mean \|item-prob. error\| | 0 | 0.043 (0.001) | — | — |
| LCA | classification accuracy | — | mean 0.846 | — | — |
| MCA (400, 300) | 1st eigenvalue (indicator) | 0.520 | −0.000 (0.001) | 0.020 | — |
| MCA (400, 100×99) | eigenvalue percentile CI | 0.520 | — | — | 0.900 (0.030) |
| CFA ordinal WLSMV (500, 200) | standardized loading | 0.700 | +0.001 (0.001) | 0.016 | 0.943 per loading |
| CFA | factor correlation | 0.300 | −0.000 (0.004) | 0.059 | — |
| GEE binary (120×4, 500) | marginal log-OR | 0.800 | +0.006 (0.013) | 0.282 | 0.954 (0.009) |
| Reliability (300, 500) | alpha standardized | 0.852 | −0.001 (0.001) | 0.014 | — |
| Reliability | omega standardized | 0.852 | −0.001 (0.001) | 0.014 | — |
| Reliability (300, 100×199) | alpha / omega bootstrap CI | 0.852 | — | — | 0.920 / 0.920 (0.027) |
| IRT 2PL (500, 100) | discrimination a | 1.200 | +0.018 (0.008) | 0.079 | — |
| IRT 2PL | difficulty b (mean) | 0.000 | +0.009 (0.007) | 0.069 | — |
| CA (400, 200) | 1st eigenvalue | 0.340 | +0.009 (0.004) | 0.051 | — |
| CA (400, 100×199) | eigenvalue percentile CI | 0.340 | — | — | 0.890 (0.031) |

Generating mechanisms: LCA two classes (π=0.4, item probabilities
0.60–0.80 vs 0.20–0.40, `form_lca` k=2, nrep=5, labels aligned by the
first item); MCA two-class mixture of four binary items (0.8/0.2),
population eigenvalue from the exact joint law via Burt SVD; CFA two
correlated factors (ρ=0.3), latent standardized loadings 0.7, four
categories, WLSMV; GEE marginal logit exact under Gaussian-copula
dependence (ρ=0.5), exchangeable working correlation, Wald CI;
reliability six congeneric items (λ=0.7), population alpha/omega from
the model correlation; IRT 2PL a=1.2, b ∈ [−1, 1]; CA 3×3 multinomial
with population eigenvalue from SVD of the standardized residual
matrix. Percentile CIs for MCA/CA eigenvalues are quantiles of the
`eigen_draws` returned by `mca_stability()`/`ca_stability()`.

## Reading

- Point recovery is good everywhere: every bias is within about two
  MCSE of zero except the CA eigenvalue (+0.009, MCSE 0.004 — the known
  upward finite-sample bias of a leading eigenvalue) and IRT
  discrimination (+0.018, MCSE 0.008).
- Interval coverage is nominal for the GEE Wald CI (0.954) and CFA
  loading CIs (0.943 per loading; all six simultaneously 0.710, as
  expected without multiplicity control).
- Percentile bootstrap CIs undercover at these sizes: MCA eigenvalue
  0.900, CA eigenvalue 0.890, alpha/omega 0.920 (nominal 0.95; MCSE
  ≈0.03, so each is roughly 1–2 MCSE below nominal). This matches the
  package's own declared caveat that bootstrap interval coverage is not
  calibrated, and the 09P Python pilot's percentile undercoverage at
  small n. Users should not treat these percentile intervals as exact
  95% intervals at n≈300–400.

## Limitations

- One configuration per method (single n, single parameter set); no
  sparse/rare-category, misspecification, missing-data or
  survey-weighted scenarios. The 09P protocol's stress scenarios remain
  unexecuted in R.
- Coverage B=100 gives MCSE ≈0.03; distinguishing 0.90 from 0.95
  precisely would need the 09P full scale.
- LCA classification accuracy has no fixed truth (class overlap bounds
  it); 0.846 is descriptive for this separation.
- No failures occurred in any replicate, so failure-mode rates are
  unmeasured here; adapters' error paths are covered by the test suite
  instead.
