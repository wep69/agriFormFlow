# agriFormFlow 09L

Version 0.2.0.9029. Base: verified cumulative 09K source archive (0.2.0.9028). New module `R/psychometric-network.R`. No previous numeric R code changed. Four optional dependencies: qgraph, bootnet, mgm, EGAnet. R >= 4.2 remains unchanged; optional engines may require a newer R version.

## Implementação

- `form_network`: GGM partial correlations and EBICglasso, Ising via `bootnet::estimateNetwork(default="IsingFit")`, pairwise MGM via `mgm::mgm`. Pearson or explicitly scored polychoric/tetrachoric correlation for GGM. Protected/passive responses masked and complete respondents only. All declared categories must occur in applicable ordinal, Ising and MGM categorical draws. The MGM uses unsigned aggregate magnitudes, not comparable with partial correlations; signed expected influence is unavailable. Marginal correlation screening is not UVA. Centrality is strength, degree, and (signed models only) one-step expected influence; density counts nonzero edges.
- `form_network_boot`: respondent bootstrap, descriptive percentile edge bounds, nonzero frequency, and case deletion correlations of strength/influence. Successful-fit conditional summaries, explicit failed/undefined draws, seeded locally. No formal correlation stability coefficient or selective inference. Case-deletion plots use requested deletion fractions (actual integer samples round down retained size).
- `form_ega`: EGAnet glasso or TMFG, walktrap or louvain, leading-eigenvector unidimensional check. A positive-definite explicit correlation matrix is supplied. NA membership represents disconnected items. No automatic factor or item selection.
- `form_ega_boot`: independent case resampling, same estimation pipeline, frequencies of dimension counts, pair co-membership conditional on both assigned, exact community recovery and item-level neighborhood Jaccard (disconnected draw = 0, disconnected reference = NA). This is not a direct call to bootEGA or itemStability.
- `form_ega_compare`: descriptive ARI between EGA and largest absolute EFA pattern loadings, with ties unassigned. Same item set, correlation type, and complete-case count are checked; identical rows and scoring cannot be guaranteed by this comparison, so the analyst must confirm.
- `form_plot_network`: circular map, strength, interval, stability, dimensionality and co-membership plots. Figures use existing export mechanism. Tables and interpretations bilingual; no private scored cases exported by default. Stored fit objects may reveal responses; review before sharing.

## Validação realizada

9 independent algebraic checks executed in Python (see `MATH_CHECKS_09L.txt`) for partial correlations, adjacency/centrality identities and label-invariant partition metrics. 11 static checks (see `STATIC_CHECKS_09L.csv`) compare the exact previous archive and current files, confirm preserved exports and existing numerical R sources, new Rd/pkgdown entries, dependency placement, balanced delimiters and privacy of new table branches. These are not a substitute for R parsing, tests or empirical calibration. 10 `testthat` blocks prepared, not executed. Vignettes count remains 15; section added to v11, not compiled.

## Limitações e decisões

Independent complete-case only; weighted, clustered and longitudinal networks are blocked or outside scope. No imputation, item removal or automatic reverse scoring. Explicit ordinal levels required; polychoric route currently requires equal numbers of declared categories. NPD matrices rejected by default; smoothing only if authorized, tracked. No universal N threshold. GGM pcor needs nonsingular correlation. EGA and MGM engine diagnostics and convergence require local scrutiny; finite adjacency is only a computational check. Serial bootstrap; no formal CS, UVA, direct bootEGA, calibration, or comparisons across incompatible edge scales. R is not installed; all R execution, optional engine compatibility, graphics and vignette compilation are pending. No independent agents executed; tools used directly.

## Referências verificadas

See appended 09L entry in `inst/metadata/STATE_OF_THE_ART.md` for DOI and manuals. Epskamp et al. (2018), Golino et al. (2020), Christensen and Golino (2021).

## Próxima subfase

09M: experimentos de preferência, escolha discreta e Best-Worst Scaling, com delineamento explícito e motores especializados. Preserve distinction between ranking tasks, repeated choices, and ordinary survey ratings.
