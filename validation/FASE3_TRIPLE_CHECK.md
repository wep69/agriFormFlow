# Phase 3 triple check — exports vs Rd vs examples (2026-12-20)

Environment: R 4.6.2, LC_ALL=C.utf8, pandoc 3.7.0.2, all 77 Suggests
installed (Phase 2 libraries). No version bump (still 0.2.0.9039;
consolidation will cut 9040). `NAMESPACE` is byte-identical to the
Phase 2 baseline: zero export changes.

## Counts

| Item | Before (9039) | After (Phase 3) |
|---|---|---|
| Exported functions (`export()`) | 145 | 145 |
| S3 methods (`S3method()`) | 122 | 122 |
| Rd pages | 152 | 152 |
| Rd aliases | 153 | 153 |
| Exports without an Rd alias | 0 | 0 |
| Rd pages with `\examples` | 80 | **152** |
| Rd pages without examples | 72 | **0** |
| Examples inside `\dontrun` | 10 | **0** |
| Examples behind `interactive()` (cabootcrs) | 2 | **0** |
| Rd lines wider than 90 chars | 365 | **0** |
| Vignette chunks | 437 | 437 |
| Vignette chunks `eval=FALSE` | 89 (20.4%) | **51 (11.7%)**, declared in `EVAL_FALSE_AUDIT.md` |
| `inst/CITATION` | absent | dynamic, version from `meta$Version` |

Example-labelling criterion: the 72 completed pages use three
labelled examples (`# Example 1/2/3`) where the function has
meaningful variants (engine, family, plot type, scenario); expensive
sequential fits (`form_invariance`, `form_dif`, bootstrap functions
`form_lca_boot`, `form_network_boot`, `form_ega_boot`), the package
page and the S3 print method carry one or two executed examples,
with small replication counts declared in the example text
("use B >= 199/500 for reporting"). Of the 145 exports, 35 Rd pages
now have at least three labelled examples, 30 have one or two
labelled examples, and 80 keep their pre-existing unlabelled
examples (all executed). S3 methods are documented through their
generic's page (only `print.agri_form_analysis` has its own alias,
now with an executed example); `interpret()`/`print()`/`plot()`
methods are exercised inside the generics' and constructors'
examples.

Roxygen/Rd convention: 61 Rd pages carry the roxygen2 header and 91
are manual, but every function has a roxygen block mirroring its Rd.
Examples were added to both the roxygen block (`@examples` after
`@export`, the existing convention) and the Rd page, in sync;
`roxygen2::roxygenise()` was deliberately not run, to avoid
rewriting all 152 pages and churning `NAMESPACE`.

## Validation numbers

- All 152 Rd example sets executed (`tools::Rd2ex` + eval, fresh
  environment per page): **152 OK, 0 errors, 49 s total**; slowest
  `form_invariance` 7.4 s, `form_dif` 6.1 s. Remaining warnings are
  pre-existing example warnings (dimension retention in
  `form_analysis`/`form_report`, MFA/mixed non-convergence,
  equal-probability survey summary, `timedatectl` environment noise)
  plus the designed overlap warning in the new `form_nonprob`
  example.
- Vignette rebuild: `R CMD build` OK, 15/15 vignettes, 2 min 28 s
  (38 formerly `eval=FALSE` chunks now execute behind
  `requireNamespace` guards).
- Test suite: **PASS 1438 / FAIL 0 / WARN 3 / SKIP 3**, against the
  Phase 2 baseline PASS 1429 / FAIL 0 / WARN 3 / SKIP 3. The +9
  expectations are the new `test-fase3-documentation.R` (dataset
  sizes, dynamic CITATION, GDAtools X1/X2 adapter). The 3 warnings
  and 3 skips are the same as Phase 2 (environment `timedatectl`,
  qgraph density note, STM K=2 note; visual-baseline skips).
- Partial `R CMD check --no-manual --no-tests --no-vignettes
  --no-examples` on the built tarball: Rd files, metadata,
  cross-references, usage, contents, unstated dependencies in
  examples/tests/vignettes all OK; the Rd line-widths NOTE is gone
  (the single remaining NOTE is a dbus/`timedatectl` environment
  artifact in the dependencies check). Full check is left to the
  consolidation phase, as planned.
- pkgdown reference index: all 145 exports present, plus datasets,
  `print.agri_form_analysis` and the 15 articles. Cheatsheet API
  index (`cheatsheets/current/api_index_11B.csv`) re-verified:
  145/145 exports, none missing or extra; guide PDFs not
  regenerated (API unchanged).

## Defects found and fixed

1. `mca_stability(backend = "GDAtools")` aborted with "Unexpected
   GDAtools bootstrap output": GDAtools 2.3.1
   `bootvalid_variables()` returns coordinate columns `X1`/`X2`,
   the adapter expected `x`/`y`. Adapter now accepts both and
   normalizes to `x`/`y`; regression test added.
2. All five dataset Rd pages documented wrong row counts
   (180/160/150/240/120 vs actual 240/220/200/360/180). Fixed in
   `R/data-doc.R` and the Rd pages; regression test added.
3. Vignette chunks v04 `core-structure` and v06 `full-workflow`
   used the non-existent `tab$observed` field (`NULL`; v04 silently
   printed `NULL`, v06 would error). Now `tab$table`.
4. Vignette chunk v06 `caboot` passed a 3x2 table to the cabootcrs
   backend, which requires at least 3x3 with two positive axes;
   now an explicit 4x4 teaching table. Chunk v07 `dimdesc-gda`
   passed an indicator MCA fit to the GDAtools engine, which
   requires a stored specific MCA fit; the chunk now fits specific
   MCA first. Both chunks execute at build time behind guards.

## Declared limitations

- 51 vignette chunks remain `eval=FALSE` for declared reasons
  (credentials/network, file-writing reports, reader placeholders,
  recursive build/check commands, interactive app, or measured
  build time at B=500-999); see `EVAL_FALSE_AUDIT.md`.
- Bootstrap examples use small B for check speed, declared in the
  example text with the reporting-size recommendation.
- `form_nonprob` example emits the designed overlap warning
  (reference values outside voluntary marginal ranges).
- Guide/cheatsheet PDFs were not regenerated; their API index is
  verified current and the statistical API did not change.
- Windows 11 validation remains MANUAL (Phase 2 guide).
