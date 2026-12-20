# agriFormFlow 0.2.0.9030 | Subfase 09M

## Escopo e base

Atualização cumulativa da versão 0.2.0.9029, subfase 09L, a partir do ZIP fornecido. A implementação amplia a análise de formulários especificamente concebidos para experimentos de escolha e preferências. Não há conversão automática de perguntas Likert ou múltipla resposta em experimentos de escolha.

## Implementações

| Função | Implementação |
|---|---|
| `form_choice_design()` | Validação de tarefas, identificadores, disponibilidade, escolha única, variação dentro da tarefa, posto e número de condição. |
| `form_choice()` | Logit condicional por `survival::coxph()` estratificado, com uma escolha por tarefa e variância sandwich por respondente. Adaptadores opcionais `gmnl` para logit misto normal e classes latentes com interceptos de classe. |
| `form_choice_predict()` | Probabilidades condicionais de cenários explicitamente fornecidos, sem intervalos. |
| `form_choice_value()` | Razão de coeficientes para disposição a pagar e intervalos delta usando a covariância completa; importância proporcional às amplitudes declaradas de utilidade. |
| `form_bws()` | Contagens melhor-pior ajustadas à exposição e modelo MaxDiff pareado (Case 1) com limite de expansão. |
| `form_rank_preference()` | Ordenações Plackett-Luce e Bradley-Terry estrito como caso particular; peso de pseudo-ordenação explicitamente configurável. |
| `form_plot_preference()` | Figuras editáveis bilíngues; exportação pela infraestrutura gráfica existente. |

As tabelas, a interpretação S3 e o relatório foram integrados. A vinheta de aplicações agronômicas recebeu exemplo sintético. A API anterior e os núcleos numéricos existentes foram preservados. As quatro novas dependências externas ficam somente em Suggests: survival, mlogit, gmnl e PlackettLuce.

## Decisões metodológicas

- Atributos devem ser codificados explicitamente em colunas numéricas finitas. Uma tarefa inválida é rejeitada, não corrigida silenciosamente. Ausências protegidas não são imputadas e nenhuma alternativa é removida automaticamente.
- O modelo condicional assume erros de utilidade com distribuição de valor extremo e independência de alternativas irrelevantes condicionada aos atributos. O agrupamento por respondente modifica a variância, não a estrutura da escolha.
- As rotas heterogêneas exigem os mesmos rótulos de alternativas disponíveis em todas as tarefas. O ajuste usa o motor original, preserva advertências e não certifica a convergência. Não foi implementada busca por múltiplas inicializações, seleção automática de classes ou probabilidade predita de mistura.
- A disposição a pagar está restrita ao logit condicional com coeficiente de custo negativo. O intervalo delta é omitido quando o intervalo Wald do custo alcança zero; a razão pontual ainda pode ser instável. As importâncias são dependentes da faixa de atributos codificados, não comparações gerais entre construtos.
- O BWS pareado é restrito ao tipo objeto (Case 1). Não implementa BWS sequencial ou de perfis. A escala de participação é modelada, não observada.
- Ordenações são independentes entre linhas; zero significa item fora do subconjunto efetivamente ordenado. Não há suporte a rankings top-k censurados ou correlação de ordenações repetidas. Pseudo-ordenações são zero por padrão, devendo-se investigar problemas de conectividade e convergência no motor.
- Não há inferência ponderada para delineamentos complexos, cálculo de D-eficiência, simulação prospectiva específica de poder para DCE, teste IIA ou intervalos de cenários. A simulação de dados para validação está preparada em tools/validate_preference_09M.R, sem resultados executados.

## Validação efetivamente realizada

- 11/11 verificações matemáticas independentes em Python, conforme MATH_CHECKS_09M.txt. São identidades de referência e não executam o código R.
- 11/11 verificações estáticas, conforme STATIC_CHECKS_09M.csv. A checagem de delimitadores não equivale à análise sintática do interpretador R.
- 10 blocos testthat preparados em tests/testthat/test-preferences-09M.R; nenhum executado aqui. Incluem verossimilhança, previsão, WTP, BWS, ranking, contratos e figuras. O roteiro adicional testa os três motores de escolha com dados simulados.
- R e Rscript indisponíveis. Instalação, parse, R CMD check, equivalências executáveis, convergência, validação das dependências, renderização e compilação das vinhetas permanecem pendentes para o PC local.

## Referências verificadas

- Sarrias M, Daziano R (2017). https://doi.org/10.18637/jss.v079.i02
- Aizaki H, Fogarty J (2023). https://doi.org/10.1016/j.jocm.2022.100394
- Turner HL et al. (2020). https://doi.org/10.1007/s00180-020-00959-3
- Manual gmnl: https://cran.rstudio.com/web/packages/gmnl/refman/gmnl.html
- Manual PlackettLuce: https://cran.rstudio.com/web/packages/PlackettLuce/refman/PlackettLuce.html
- Manual survival: https://search.r-project.org/CRAN/refmans/survival/html/clogit.html

## Próxima subfase

09N: questionários longitudinais, transições entre perfis, medidas repetidas, dependência temporal, modelos de transição latente, tratamento das perdas de seguimento e integração com os motores apropriados.
