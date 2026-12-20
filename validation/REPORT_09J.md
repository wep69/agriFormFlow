# agriFormFlow 09J | Amostras não probabilísticas

Versão 0.2.0.9027. A partir do ZIP cumulativo 09I, foram acrescentadas quatro funções: `form_nonprob_poststrat`, `form_nonprob_calibrate`, `form_nonprob` e `form_plot_nonprob`. A primeira utiliza totais positivos conhecidos por célula; a segunda usa `survey::calibrate` com pesos iniciais unitários apenas como mecanismo computacional. Nenhuma dessas duas rotas produz erro-padrão de delineamento. A terceira exige um objeto de referência `survey.design2` real e utiliza `nonprobsvy` >= 0.3.0 para IPW logit, imputação em massa por GLM e estimação duplamente resistente, com variância analítica delegada ao motor e nível de confiança configurável. Não se declara que o motor foi executado.

O módulo retorna estimativas brutas e ajustadas, balanceamento de covariáveis, diagnósticos marginais de suporte, ESS de Kish e sensibilidade descritiva a truncamento dos pesos. O truncamento não é uma nova estimativa DR, não é recalibrado e não substitui os pesos originais. Os resultados são integrados às tabelas e ao relatório; pesos individuais não são exportados por padrão. A figura de balanceamento usa o DP ponderado de referência para padronizar a diferença. Para totais de calibração, os resíduos são registrados na escala dos totais. Não existe prova de representatividade, ausência de viés de seleção ou positividade conjunta.

## Pressupostos e limites

- População-alvo e período comuns, referência externa adequada e mensuração comparável; participação ignorável após condicionamento e positividade para interpretação populacional. A existência do objeto de delineamento não prova a qualidade da referência.
- Variáveis completas, com bloqueio de ausências protegidas no formulário voluntário. Não há imputação ou deleção automática. O desfecho é numérico, inclusive 0/1 para proporção; modelos aditivos com as mesmas covariáveis de seleção e desfecho. A referência exige categorias harmonizadas; o diagnóstico de sobreposição é marginal e não estabelece suporte conjunto.
- A estimação duplamente resistente depende dos pressupostos de identificação e da especificação adequada de pelo menos um modelo auxiliar, não protege contra seleção não ignorável. A variância analítica depende do contrato do motor; não há validação de cobertura local. Referências com pesos replicados, múltiplas pesquisas de referência, bootstrap e análise formal de seleção não ignorável permanecem pendentes.
- `nonprobsvy` opcional em Suggests. R não encontrado no ambiente; não houve instalação, parser R, execução de testthat, renderização, compilação de vinhetas ou R CMD check. Os testes de equivalência e o exemplo de integração precisam ser executados localmente. O exemplo de pós-estratificação é sintético.

## Verificações realizadas

Dez verificações independentes em Python das fórmulas de pós-estratificação, calibração, ESS, sensibilidade e identidade algébrica DR em população construída. Não constituem execução do motor R. Onze verificações estáticas de preservação de arquivos, API, documentação, dependências, delimitadores e registros. Dez blocos testthat preparados. Referência para reproduzir: `python validation/verify_nonprob_09J.py`; `python validation/verify_static_09J.py <ZIP_09I>`; localmente `Rscript tools/run_full_tests.R` e `R CMD check`.

## Referências consultadas

- Chen Y, Li P, Wu C (2020). Doubly Robust Inference With Nonprobability Survey Samples. https://doi.org/10.1080/01621459.2019.1677241
- Chrostowski L, Chlebicki P, Beręsewicz M (2026). nonprobsvy: An R Package for Modern Methods for Non-Probability Surveys. https://doi.org/10.18637/jss.v117.i02
- CRAN nonprobsvy 0.3.0, 23/09/2026. https://cran.r-project.org/web/packages/nonprobsvy/refman/nonprobsvy.html
- survey postStratify documentation. https://r-survey.r-forge.r-project.org/pkgdown/docs/reference/postStratify.html

Próxima subfase 09K: respostas abertas e análise textual.
