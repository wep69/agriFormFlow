# agriFormFlow 0.2.0.9032

## Subfase 09O. Predição binária e aprendizado de máquina

A versão 0.2.0.9031 é a base cumulativa. O novo módulo `R/predictive.R` contém oito funções públicas e cinco métodos S3 de interpretação. As funções anteriores e seus arquivos numéricos foram preservados; somente os adaptadores de tabelas e relatórios foram ampliados. Foram adicionados quatro motores em Suggests: glmnet, ranger, partykit e xgboost. A versão mínima do R permanece 4.2.0.

### Contratos e decisões

| Interface | Escopo |
|---|---|
| form_ml_fit | Logística ML e redução média de viés, Ridge/LASSO/Elastic Net, árvore condicional, floresta probabilística e boosting binário |
| form_ml_predict | Probabilidade da categoria de evento declarada |
| form_ml_validate | Avaliação externa declarada pelo usuário, Brier, log loss, ROC AUC, average precision, sensibilidade, especificidade, acurácia balanceada, calibração |
| form_ml_folds | Partições estratificadas independentes ou agrupadas |
| form_ml_cv | Avaliação fixa ou aninhada com seleção por log loss interno e mesmas partições externas |
| form_ml_importance | Aumento de log loss ao permutar a variável original em dados externos independentes |
| form_ml_shap | SHAP nativo do XGBoost na escala logit, agregado por variável original |
| form_plot_ml | ROC, PR, calibração, scores e importância |

A preparação mascara ausências semânticas e categorias passivas; exige preditores completos e fator binário com evento explícito. Não ajusta imputação global, não aprende níveis a partir da avaliação e rejeita categorias inéditas. Os fatores ordenados recebem codificação nominal. O identificador de grupo não pode ser preditor na CV. Cada grupo permanece inteiro nos níveis externo e interno. Grupos são distribuídos buscando balancear o número de linhas, sem garantia de prevalência balanceada. Partições independentes são estratificadas. A CV aninhada escolhe a configuração de cada motor exclusivamente nas partições internas, minimizando perda logarítmica combinada. Réplicas com falha são registradas, candidatos incompletos não são elegíveis e motores sem todas as predições externas têm desempenho indefinido. A cobertura reportada não é cobertura de intervalo de confiança. A comparação final entre motores é exploratória: selecionar o vencedor exige avaliação independente adicional. Não há ajuste final automático. Pré-processamento externo, variáveis pós-desfecho e identificadores disfarçados não são detectáveis automaticamente.

A ponderação inversa por frequência é aprendida apenas no treino. Ela altera a perda de treinamento (glmnet/xgboost) ou a amostragem de árvores (ranger); não é ponderação amostral e pode descalibrar probabilidades. A avaliação não é ponderada. Log loss usa truncamento numérico em 1e-15; Brier não é truncado. AUC usa postos médios para empates; average precision é área por degraus com empates tratados em conjunto, não área trapezoidal. Os bins de calibração têm largura igual e mostram contagem. Importância por permutação é descritiva e não oferece IC de inferência; o erro-padrão informado quantifica apenas Monte Carlo condicional ao ajuste e aos dados de avaliação. SHAP soma contribuições de colunas codificadas por variável e confere a aditividade do logit; não recalcula um jogo de Shapley por grupos e não implica causalidade.

### Validação

- 10 verificações independentes em Python executadas e aprovadas, com comparação de métricas ao scikit-learn e identidades algébricas. Não executaram código R.
- 11 verificações estáticas executadas e aprovadas, incluindo comparação byte a byte dos arquivos numéricos anteriores, inventário de exports, documentação, delimitação léxica e dependências. A verificação de delimitadores não substitui o parser R.
- 12 blocos testthat preparados, não executados. O roteiro `tools/validate_predictive_09O.R` também está preparado e não executado.
- 15 vinhetas-fonte preservadas; exemplo sintético incluído em v12. Compilação não realizada.
- R e Rscript não estão disponíveis. A compatibilidade real dos motores, a convergência, a reprodutibilidade e a renderização são pendentes. Nenhum resultado preditivo real foi produzido.

### Limitações e pendências

Predição binária exclusivamente. A seleção por penalização é implícita no glmnet; não há seleção de variáveis adicional automatizada, validação temporal, imputação dentro dos folds, inferência com amostragem complexa, reamostragem estratificada de grupos, intervalos de desempenho, calibração pós-ajuste ou comparação confirmatória entre motores. A importância por permutação exige linhas independentes; não serve diretamente para painéis. O SHAP está restrito ao XGBoost binário. Os objetos podem conter dados ou informação individual; tabelas de predição e SHAP por respondente são opt-in, não uma garantia de anonimização. A execução local é necessária antes da disponibilização como versão estável.

### Referências consultadas

Varma, S.; Simon, R. (2006). Bias in error estimation when using cross-validation for model selection. BMC Bioinformatics, 7, 91. https://doi.org/10.1186/1471-2105-7-91

Vabalas et al. (2019). Machine learning algorithm validation with a limited sample size. PLOS ONE. https://doi.org/10.1371/journal.pone.0224365

Documentação dos motores: https://search.r-project.org/CRAN/refmans/glmnet/html/glmnet.html ; https://imbs-hl.github.io/ranger/reference/ranger.html ; https://cran.r-project.org/package=partykit ; https://xgboost.readthedocs.io/en/stable/r_docs/R-package/docs/reference/predict.xgb.Booster.html . A consulta documenta os contratos, não certifica compatibilidade executada.

Próxima subfase 09P: simulação e validação metodológica, com cenários de esparsidade, N reduzido, estabilidade, recuperação de estruturas latentes, cobertura e equivalência entre motores.
