# agriFormFlow 0.2.0.9036 | Guia de leitura / Reading guide

## Percursos de estudo / Study paths

| Objetivo / Goal | Leitura inicial / Start here | Aprofundamento / Next |
|---|---|---|
| Preparar formulários / Prepare forms | v00, v01 | v02, v11 |
| Associação e inferência categórica / Categorical inference | v03, v04 | v05, v06 |
| Geometria categórica / Categorical geometry | v06, v07 | v08, v09 |
| Tipologias / Farmer profiles | v07, v09 | v10, v12 |
| Confiabilidade, psicometria e texto / Measurement and text | v11 | v12, v14 |
| Amostragem probabilística e voluntária / Survey sampling | v05 | v12, v14 |
| Preferências, painel e predição / Choice, panel and prediction | v12 (advanced extensions) | v14 |
| Relatórios e interface / Reporting | v13 | v12, v14 |

Use `vignette("v00-overview", package="agriFormFlow")` after building and installing the vignettes. For other topics, use the full file stem in `VIGNETTE_INVENTORY_11A.csv`. The function matrix lists exact chunk labels; read prerequisites and earlier chunks before executing. Code tagged `eval=FALSE` is illustrative or optional, not an executed result.

Após escolher o método, consulte a matriz `FUNCTION_DOCUMENTATION_11A.csv` para localizar a ajuda Rd e a vinheta com uso em código. Não confunda a presença de um exemplo com a confirmação de sua execução. As bases de ensino são sintéticas; não devem fundamentar inferências agronômicas empíricas. O documento mais longo, v12, foi mantido como referência integrada, com extensões avançadas separadas por títulos de primeiro nível. Não foi reduzido artificialmente para cumprir uma extensão uniforme. As vinhetas são predominantemente em inglês, com sínteses em português nos módulos adicionados; não constituem tradução integral.

## Verificação local / Local validation

From the source root with R and optional packages installed:

```sh
Rscript tools/validate_documentation_11A.R
Rscript tools/install_and_render_vignettes.R
```

Inspect `validation/documentation_local_11A/status.csv` and `validation/vignette_results.csv`. Review every warning, optional-engine skip and failure. A successful static Pandoc conversion checks prose, citations, and math markup only, not R-generated tables, figures, or computed values. The local check uses the R parser and Rd parser, then tangles vignette code with knitr; full rendering must still be run. For mathematical and scientific tests use the integrated validation scripts prepared in 09P and the agronomic runners from 10A and 10B. Do not treat the 11A audit as R CMD check or runtime certification.

The bibliography ledger separates externally checked core metadata from retained legacy records. DOI formatting and internal citation coverage are not equivalent to verifying every publication's full metadata, nor do references validate the statistical implementation. The old PDF cheat sheets remain unchanged and are not asserted to cover the expanded API. Their modernization and final consolidated documentation are reserved for the next phase.
