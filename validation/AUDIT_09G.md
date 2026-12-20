# Subfase 09G | Regressão categórica

Versão 0.2.0.9024. Base: arquivo cumulativo 09F, versão 0.2.0.9023. Data: 17/12/2026.

## Alterações

- `form_regression`: logística binária (stats), multinomial (nnet), ordinal cumulativa (ordinal), chances proporcionais parciais via nominal, redução de viés média binária (brglm2), detecção opcional da separação (detectseparation), intercepto aleatório binário (lme4) ou ordinal (ordinal), regressão amostral binária e ordinal (survey). A fórmula é explícita, restrita a colunas e operadores de composição. Não há troca automática de motores. Resposta deve ser fator com níveis declarados; ordinal requer fator ordenado. Casos incompletos exigem autorização. Para survey, design materializado e previamente preparado, variáveis completas e pesos de amostragem positivos. Registra contagens, convergência, avisos, singularidade binária, probabilidades extremas e coeficientes.
- `form_predict`: probabilidades por categoria e médias. Confere níveis e normalização; predição binária mista condicional a grupos conhecidos ou com efeito aleatório zero (não marginal integrada). Predição ordinal mista bloqueada.
- `form_marginal_effects`: diferenças médias de probabilidades entre cenários explicitamente pareados, com pesos de alvo opcionais; obrigatórios para ajustes survey. Sem variâncias, testes ou interpretação causal.
- `form_regression_validate`: escore de Brier multiclasse, log loss, acurácia modal e calibração descritiva uma categoria contra as demais. Avaliação aparente por padrão; externa requer amostra independente declarada. Não aceita design complexo. Brier é a soma sobre classes (duas vezes o escore binário usual). Log loss infinito quando a probabilidade observada é zero, sem truncamento silencioso.
- `form_plot_regression`: gráficos das probabilidades, contrastes e calibração com legendas bilíngues, reutilizando exportação existente. `form_table` e `form_report` integram resultados; dados individuais opt-in nas tabelas.
- O objeto nativo `backend_fit` é preservado como ponto de interoperabilidade. Não foi implementado ou testado adaptador direto para agriGLMflow e mixedFlowR.

## Validação realizada

8 verificações algébricas independentes (Python, NumPy, SciPy), registradas em RESULTS_math_09G.txt. 11 verificações estáticas de integridade, registradas em STATIC_CHECKS_09G.csv; delimitadores balanceados não constituem parser R. Foram preparados 12 blocos testthat, não executados. O arquivo base contém 91 exports, a nova versão contém 96. As 15 vinhetas foram preservadas, com exemplo adicional em v12. Imports inalterado; nnet, ordinal, lme4, brglm2 e detectseparation são opcionais em Suggests. Núcleos numéricos das etapas anteriores inalterados. R não foi localizado no ambiente (`command -v R`). Nenhuma instalação, R CMD check, ajuste dos motores, renderização ou compilação de vinheta foi executada.

## Limitações

A inferência em pequenas amostras necessita calibração (09I). Redução de viés multinomial/ordinal, multinomial amostral, predição ordinal mista, inferência de efeitos marginais e variância de probabilidades, teste automatizado da hipótese de chances proporcionais, validação cruzada agrupada e comparação integrada com pacotes irmãos ficam pendentes. Regressão amostral ordinal apresenta erros-padrão do motor; a versão binária apresenta intervalos com graus de liberdade residuais quando disponíveis. Coeficientes ordinais permanecem na escala do motor, com limiares separados; não são todos razões de chances. Intervalos Wald podem ser inadequados em amostras pequenas. Não há exclusão automática, tratamento automático de separação ou pressuposto de causalidade. Predições são estimativas pontuais. Para efeitos aleatórios, não se deve interpretar o nível zero como média populacional integrada. Modelos mistos contemplam um único intercepto aleatório. A avaliação externa requer verificação de independência e ausência de vazamento pelo analista. Nenhum resultado de dados reais é alegado.

## Referências de contratos

- ordinal: https://cran.r-project.org/package=ordinal ; https://rdrr.io/cran/ordinal/src/R/clm.predict.R
- brglm2: https://search.r-project.org/CRAN/refmans/brglm2/html/brglmFit.html
- survey: https://r-survey.r-forge.r-project.org/pkgdown/docs/reference/svyolr.html ; https://rdrr.io/cran/survey/src/R/olr.R
- lme4: https://lme4.github.io/lme4/reference/predict.merMod.html
- marginaleffects: https://cran.r-project.org/package=marginaleffects (candidato a extensão inferencial, não implementado)

## Próxima subfase

09H: imputação múltipla, mecanismos de ausência, modelos para variáveis categóricas e ordinais, regras de Rubin, diagnósticos, sensibilidade MNAR e proteção das ausências estruturais.
