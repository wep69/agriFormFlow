# Synthetic agricultural teaching fixtures / Bases agronômicas sintéticas

All four CSVs were generated computationally, not collected from farmers. They have no empirical or policy evidentiary value. One row represents one independent hypothetical respondent. No sampling weights, real geographic coordinates, or identifiers are present. The region labels are fictional assignments using regional names, not population estimates. Seeds 10401–10404 and the exact NumPy PCG64 generator are in `tools/generate_agronomic_10A.py` in the source repository. The fixed CSVs are the authoritative inputs; regeneration can depend on NumPy version.

Todas as bases são sintéticas. Cada linha representa um respondente hipotético independente. Os rótulos de região não representam amostras reais nem estimativas populacionais. Os arquivos CSV fixos são os insumos de referência. Não se deve combinar amostras de desenvolvimento e validação ou de exploração e confirmação para ajustar o modelo avaliado.

| File | N | Purpose |
|---|---:|---|
| farm_development.csv | 240 | Association, CA, MCA, LCA, typology, regression development |
| farm_validation.csv | 160 | Independent synthetic predictive assessment only |
| scale_exploration.csv | 320 | Ordinal EFA and reliability |
| scale_confirmation.csv | 320 | Prespecified ordinal CFA |

## Farm questionnaire dictionary / Dicionário

| Variable | Meaning (EN / PT) | Values / unit |
|---|---|---|
| farm_id | Synthetic farm key / chave fictícia | unique text, never a predictor |
| region | Region / região | brejo, agreste, sertao |
| area_ha | Farm area / área | ha, continuous |
| experience_years | Farming experience / experiência | years, continuous |
| extension | Main extension source / fonte de assistência | none, public, private |
| soil_testing | Testing frequency / frequência de análise de solo | never, occasional, regular |
| fertilizer_plan | Fertilizer planning / planejamento da adubação | fixed, soil_based, mixed |
| adoption | Technology adoption / adoção | no, yes (event) |
| advice | Receives advice / recebe orientação | no, yes |
| soil_test | Soil testing indicator / indicador de análise de solo | no, yes |
| nutrient_plan | Nutrient planning / planejamento nutricional | no, yes |
| cover_crop | Cover crops / plantas de cobertura | no, yes |
| erosion_control | Erosion control / controle de erosão | no, yes |

The five last indicators are simulated from a two-class local-independence mechanism. The generated extension, testing frequency and planning variables are related to those indicators; avoid using both the derived variables and their source indicators in the same LCA or MCA. Adoption depends probabilistically on extension, testing frequency, area and experience; the data generator does not establish causal effects in actual farms. Use only the five indicators for the common MCA/LCA comparison; adoption is not used to define the profiles.

## Extension perception instrument / Instrumento de percepção da extensão

All eight items have five ordered categories: 1 strongly disagree / discordo totalmente; 2 disagree / discordo; 3 neutral / neutro; 4 agree / concordo; 5 strongly agree / concordo totalmente. Reverse q4 and q8 exactly once before analysis through the `reverse` argument (do not recode the original CSV). These are hypothetical item wordings, not a validated instrument.

| Item | English | Português |
|---|---|---|
| q1 | Advice is easy to access | A orientação é de fácil acesso |
| q2 | I can contact the service when needed | Consigo contatar o serviço quando necessário |
| q3 | Information arrives in time | A informação chega no momento oportuno |
| q4 | It is difficult to obtain guidance (reverse) | É difícil obter orientação (inverso) |
| q5 | Advice is relevant to my farm | A orientação é pertinente à propriedade |
| q6 | Recommendations are clear | As recomendações são claras |
| q7 | Guidance is applicable | A orientação é aplicável |
| q8 | Recommendations are impractical (reverse) | As recomendações são pouco práticas (inverso) |

The two prespecified correlated factors are Access (q1–q4) and Usefulness (q5–q8). Reliability is evaluated separately by block, not as evidence that a total score is valid. The CFA sample is independent of EFA, and the model structure was specified from the generator. No real-world instrument validation is implied.
