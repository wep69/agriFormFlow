# agriFormFlow | Subfase 09H

Versão 0.2.0.9025. Base cumulativa 0.2.0.9024 (09G).

## Escopo e decisões

- `form_missing_diagnostics()`: contagens observadas, ausências sem motivo registrado, ausências protegidas, razões e padrões agregados. O denominador da proporção de ausência sem motivo exclui células protegidas. Os padrões não identificam MCAR, MAR ou MNAR. Padrões raros são omitidos das tabelas padrão por privacidade.
- `form_impute_multiple()`: FCS com `mice` opcional, PMM para números, logreg para fatores binários, polyreg para fatores nominais e polr para fatores ordinais. Exige nomes sintáticos, fatores explícitos, variáveis não constantes, categorias observadas, bloco sem células protegidas e matriz de preditores binária. Não substitui a imputação por MCA existente. Não permite amostragem complexa ou multilevel. O pesquisador precisa declarar a população aplicável e escolher preditores compatíveis com o modelo substantivo. Não há seleção automática de variáveis nem classificação de mecanismo de ausência. Eventos e advertências são conservados; a utilização para pooling requer aceite explícito quando presentes. Alterações do método/matriz pelo motor são bloqueadas. A identificação de fallback ordinal depende dos eventos informados pelo motor e deve ser validada localmente.
- `form_mi_complete()`: restitui o formulário integral com metadados e histórico; verifica alinhamento, valores observados, níveis, limites e proteção. Limites opcionais são verificados, sem truncamento. A classe numérica pode mudar de inteiro para real. Objetos de imputação e ajustes retêm dados individuais; não compartilhar sem revisão.
- `form_mi_regression()`: utiliza regressões ML independentes da subfase 09G para respostas binárias, multinomiais e ordinais. Pooling escalar por Rubin via `mice::pool.scalar` e graus de liberdade Barnard-Rubin, usando n-k como graus de liberdade completos aproximados. Exige ajustes convergentes, coeficientes alinhados e variâncias positivas e finitas. Não combina verossimilhanças, probabilidades, contrastes marginais ou p-valores. A comparação com casos completos, quando admissível, é descritiva. Não implementa redução de viés, regressão mista ou ponderada no pooling. A ausência de advertências não garante adequação do modelo.
- `form_missing_sensitivity()`: cenários contínuos delta NARFCS por `mnar.norm`, incluindo cenário zero com os mesmos alvos e modelo normal, não PMM. Ajustes ocorrem dentro de cada iteração. Os deltas são pressupostos em unidades originais, não estimativas de MNAR. Falhas de cenários são registradas. Ajuste delta categórico, covariáveis de offset, análise de não resposta ponderada e compatibilidade substantiva formal permanecem pendentes.
- `form_plot_missing()`: contagens de ausência, traços das médias das cadeias (códigos para fatores) e coeficientes por cenário. Não fornece diagnóstico automático de convergência. Integração bilíngue com `interpret()`, `form_table()` e extras de `form_report()`.

## Fundamentos

Para m imputações, Qbar = média(Q), Ubar = média(U), B = var(Q), T = Ubar + (1 + 1/m) B. A inferência depende da adequação de ambos os modelos e da qualidade da amostra. Pequenas amostras e esparsidade requerem verificação específica. A análise de sensibilidade não torna a hipótese MNAR identificável.

## Referências verificadas

- mice, documentação do motor FCS: https://amices.org/mice/reference/mice.html
- mice, pooling escalar: https://amices.org/mice/reference/pool.scalar.html
- mice, NARFCS: https://amices.org/mice/reference/mice.impute.mnar.html
- mice, combinação de estimativas: https://amices.org/mice/reference/pool.html
- mice, diagnósticos de convergência: https://amices.org/mice/reference/convergence.html
- van Buuren, S.; Groothuis-Oudshoorn, K. (2011). mice: Multivariate Imputation by Chained Equations in R. Journal of Statistical Software, 45(3). https://doi.org/10.18637/jss.v045.i03

## Validação real

8 verificações aritméticas independentes em Python aprovadas (não são execução do R). 11 verificações estáticas aprovadas, inclusive preservação de todos os arquivos R numéricos anteriores e das 96 exportações anteriores. 6 exportações novas, total de 102. 15 vinhetas existentes preservadas, com extensão de v11. 10 blocos testthat preparados e não executados. Não há R nem Rscript no ambiente; sintaxe R não foi validada por parser, motores, gráficos, R CMD check, convergência, cobertura e vinhetas permanecem pendentes. A versão mínima do R continua 4.2.0. mice >= 3.16.0 foi declarado como sugestão; compatibilidade entre versões precisa ser verificada localmente. Nenhuma dependência obrigatória nova. Os skills científicos personalizados não estão disponíveis como executáveis neste ambiente; trabalho realizado diretamente.

## Validação local

Instalar o pacote cumulativo e as dependências opcionais, executar `tools/run_full_tests.R`, `tools/install_and_render_vignettes.R` e `R CMD check --as-cran` sobre a fonte construída. Priorizar a execução de `test-mi-09H.R`, inclusive eventos polr, NARFCS com delta zero, índices/níveis e pooling, e inspecionar a renderização dos traços. Conduzir estudos de cobertura e sensibilidade antes de certificar aplicação confirmatória em amostras pequenas.

## Próxima subfase

09I. Métodos para amostras pequenas, diagnóstico de adequação amostral, tamanho efetivo e planejamento por simulação. Evitar regras universais de N; verificar esparsidade, precisão, separação, dimensionalidade e recuperação de parâmetros.
