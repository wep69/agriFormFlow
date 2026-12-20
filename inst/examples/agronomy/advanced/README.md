# Advanced synthetic agronomic cases / Casos agronômicos avançados

All values are generated, not observed. Regional names are illustrative. No inference about actual farmers, regions, policy, or willingness to pay is warranted. The fixed CSVs are the authoritative inputs. Generation: `tools/generate_agronomic_10B.py`, NumPy PCG64 seed 10501. The earlier four 10A bases are reused without changes.

## Design and dictionary / Delineamento e dicionário

| File | Unit / Unidade | Rows | Meaning / Significado |
|---|---|---:|---|
| probability.csv | farm / propriedade | 360 | Stratified one-stage cluster sample / amostragem estratificada de conglomerados |
| voluntary.csv | farm / propriedade | 260 | Synthetic voluntary participation / participação voluntária |
| population_totals.csv | stratum / estrato | 3 | Exact finite-frame totals / totais populacionais sintéticos |
| open_responses.csv | respondent / respondente | 90 | Artificial short answers / respostas abertas artificiais |
| panel.csv | farm-wave / propriedade-onda | 372 | 100 hypothetical farms, four scheduled waves / quatro ondas |
| choice.csv | alternative-task / alternativa-tarefa | 1200 | 100 respondents, 4 tasks, 3 alternatives / escolhas declaradas |

Population: 3 strata, 12 clusters per stratum, 20 farms per cluster; 720 farms. Select 4, 6, 8 clusters respectively without replacement; all 20 farms in selected clusters observed. `weight=12/h`, where h is the sampled PSU count. Supply `psu_total=12` as the one-stage finite population correction. Participation in the nonprobability sample depends on region and extension; the probability sample and participation draws are independent conditional on the synthetic frame, so overlapping IDs are possible. No claim of independent individual draws in the cluster sample. DR is optional and requires review of model specification and overlapping samples; estimates are not certified by static checks.

| Column | Meaning / Significado | Values or units |
|---|---|---|
| farm_id, id | synthetic identifier / chave fictícia | text; never a predictor |
| region | hypothetical stratum / estrato | brejo, agreste, sertao |
| psu | primary sampling unit / conglomerado | text |
| weight | inverse inclusion probability / inverso da inclusão | positive number |
| extension | access to extension / acesso à assistência | 0/1 in 10B; factor in 10A |
| area_ha | farm area / área | hectares |
| adoption01 | adoption / adoção | 0/1 |
| N, adopters, extension_total | finite population counts / totais | counts |
| response | short artificial answer / resposta curta | Portuguese tokens, two absent |
| wave | scheduled annual visit / visita anual | 1–4 |
| adoption | panel state / estado | no, yes, missing |
| task, alternative | choice task and alternative / tarefa e alternativa | 1–4; A–C |
| cost_brl | stated cost / custo declarado | BRL per hypothetical service |
| benefit | hypothetical benefit score / benefício | 1–4 points |
| chosen | choice indicator / escolha | exactly one 1 per task |

Panel: first wave complete, later visits and some outcomes missing. Do not bridge gaps. Markov projection assumes homogeneous equally spaced first-order transitions as a hypothetical scenario, not a forecast. GEE and mixed coefficients are different estimands. Choice generator uses utility `-0.007*cost_brl + 0.65*benefit`; implied true ratio is 92.86 BRL per point in this synthetic model only. Survey inference requires the declared design, not Fisher on weighted counts. Poststratification does not remove within-stratum selection related to extension. Delta sensitivity uses log area and a zero normal-imputation scenario, not PMM as its comparator. The 10A independent assessment data remain untouched by nested CV.

## Local execution / Execução local

Install the matching source version. From the package root:

```sh
R CMD INSTALL .
Rscript tools/run_agronomic_10B.R --out=validation/advanced_basic
Rscript tools/run_agronomic_10B.R --bootstrap --sensitivity --interactive --strict --out=validation/advanced_full
```

The second run requests 199 bootstrap replicates; use `--full` for 999. The optional sensitivity switch enables DR and MNAR delta scenarios. Check the stage log, warnings, failed and blocked stages, and session information before using any output. Stage PASS means code returned, not statistical adequacy. No individual tables by default. The scripts have not been executed in R here. Independent reference calculations are in `validation/REFERENCE_AGRONOMY_10B.csv`; 8 R test blocks are prepared. The publication runner generates bilingual HTML tables, raw CSV, text interpretations, PNG 600 dpi and vector PDF figures; interactive text network only when requested.
