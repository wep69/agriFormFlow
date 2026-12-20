# agriFormFlow 0.2.0.9031 | Subfase 09N

## Escopo

Atualização cumulativa da versão 0.2.0.9030 fornecida na subfase 09M. Acrescenta sete funções públicas para painéis de questionários, sem modificar os núcleos numéricos anteriores.

| Função | Implementação |
|---|---|
| `form_longitudinal_audit()` | Auditoria de registros por onda, retenção da coorte registrada na primeira onda, lacunas intermitentes e ausência de respostas. |
| `form_transitions()` | Contagens e probabilidades condicionais de transição entre ondas consecutivas, por intervalo e agregadas. |
| `form_markov()` | Cenários homogêneos de primeira ordem, condicionados à distribuição inicial declarada. |
| `form_longitudinal_fit()` | GEE binária, gaussiana e Poisson; intercepto aleatório binário, gaussiano, Poisson e ordinal. |
| `form_latent_transition()` | Adaptador básico LMest, estados latentes categóricos e transições homogêneas ou variáveis no tempo. |
| `form_longitudinal_invariance()` | Geração de sintaxe ou ajuste de uma etapa de invariância ordinal longitudinal via semTools/lavaan. |
| `form_plot_longitudinal()` | Gráficos de retenção, mapas de calor de transições, cenários de Markov e coeficientes. |

Integração com form_table(), interpret(), report_text(), form_report() e exportações já existentes. As saídas tabulares são agregadas; objetos ajustados originais podem conter dados, e não são anonimizados automaticamente. As dependências geepack e LMest (>= 4.0.0) são opcionais.

## Decisões e limitações

- A ordem das ondas é declarada explicitamente. Duplicatas e ondas fora do calendário são rejeitadas. Não se conecta uma lacuna por uma transição direta. As ausências semânticas e estruturais são mascaradas sem modificar o formulário original.
- A retenção refere-se aos respondentes registrados na primeira onda, não à população de elegíveis. Sem uma lista de elegibilidade, a ausência de registros não distingue abandono, morte, inelegibilidade ou visitas não registradas. Não há correção de viés de abandono.
- As transições agregadas descrevem pares observados e são dependentes dentro do respondente. Não se calculam intervalos multinomiais ingênuos nem se pressupõe automaticamente homogeneidade. Origens sem pares têm probabilidades NA. A projeção de Markov exige declaração de ondas equidistantes e transições homogêneas de primeira ordem. Não é uma previsão validada e não inclui incerteza.
- GEE com correlação de trabalho independente, permutável ou AR1, variância sandwich e ondas ordenadas; AR1 pressupõe intervalos iguais. Modelos mistos ajustam somente intercepto aleatório por respondente e não uma estrutura residual AR1. GEE fornece estimandos marginais e modelos mistos estimandos condicionais. Casos incompletos exigem autorização expressa, sem corrigir seleção dependente do histórico. Inferência assintótica pode ser inadequada com poucos conglomerados. Modelos gaussianos mistos usam REML. A rota ordinal é exclusivamente mista. Não há GEE ordinal, ponderação complexa, correções de pequena amostra ou integrações diretas com mixedFlowR.
- O modelo de Markov latente utiliza LMest com estados fixados pelo pesquisador, múltiplas inicializações, uma distribuição de mensuração comum às ondas, sem covariáveis e painel completo balanceado. Não se certifica convergência nem se escolhe automaticamente o número de estados. Rótulos dos estados são arbitrários. A normalização das probabilidades e dimensões do retorno é verificada, com erro em caso de incompatibilidade do motor. Não há bootstrap, comparação automática ou estimação de abandono informativo. O script tools/validate_longitudinal_09N.R contém um cenário sintético para validação do motor.
- A invariância longitudinal usa formato largo, um construto repetido, três ou mais categorias observadas por item, mesmas âncoras nas ocasiões e casos completos. Usa identificação Wu-Estabrook e parametrização theta, WLSMV no ajuste. A sintaxe é retornada por padrão, permitindo inspeção. As restrições são cumulativas; nenhuma comparação aninhada automática, decisão de invariância, invariância parcial ou binária é oferecida. Não há invariância longitudinal para delineamento complexo.
- Os mapas de calor apresentam probabilidades condicionais; diagramas Sankey e trajetórias individuais, bootstrap agrupado das transições e modelos de perdas de seguimento ponderados ficam para ampliação posterior.

## Validação realizada

- 8/8 verificações matemáticas independentes em Python (contagens, denominadores, normalização e projeção). Não executam o código R.
- 11/11 verificações estáticas, incluindo preservação dos arquivos anteriores, API, dependências opcionais, registro S3, documentação, delimitadores e 15 vinhetas. Delimitadores balanceados não equivalem a análise sintática R.
- 12 blocos testthat preparados; nenhum executado. Incluem comparação com geepack e lme4, testes de proteção das ausências, geração de sintaxe longitudinal e teste de rejeição de painéis incompletos pelo adaptador LMest. O ajuste LMest com painel balanceado está no script local separado.
- R e Rscript não encontrados no ambiente; não foram executados instalação, R CMD check, motores especializados, renderização gráfica nem compilação de vinhetas. Nenhuma certificação de funcionamento foi emitida.

## Fontes verificadas

- Halekoh, U.; Højsgaard, S.; Yan, J. (2006). The R Package geepack for Generalized Estimating Equations. Journal of Statistical Software, 15(2). https://doi.org/10.18637/jss.v015.i02. Documentação de geeglm: https://rdrr.io/cran/geepack/man/geeglm.html.
- Bartolucci, F.; Pandolfi, S.; Pennoni, F. (2017). LMest: An R Package for Latent Markov Models for Longitudinal Categorical Data. Journal of Statistical Software, 81(4). https://doi.org/10.18637/jss.v081.i04. Manual: https://cran.r-project.org/web/packages/LMest/refman/LMest.html.
- Documentação semTools, measEq.syntax: https://cloud.r-project.org/web/packages/semTools/refman/semTools.html. Identificação de Wu e Estabrook (2016): https://doi.org/10.1007/s11336-016-9506-0.

## Próxima subfase

09O: métodos preditivos, validação cruzada por respondente e grupo, regularização e árvores, prevenção de vazamento de informação e avaliação de calibração fora da amostra.
