# agriFormFlow 09D | Análise fatorial ordinal e invariância

Versão de desenvolvimento 0.2.0.9021, sobre a fonte cumulativa 0.2.0.9020 (09C).

## Entregas

- `form_efa()`: análise fatorial MINRES e ULS via psych, rotação oblimin (GPArotation), varimax ou nenhuma; matriz de padrão, estrutura, Phi, comunalidades e unicidades. Reaproveita codificação, ausências e correlações de 09C. Comunalidade de item i: diagonal de L Phi L'; estrutura L Phi. Sinal e ordem de fatores são convencionais. A matriz original permanece disponível após suavização explicitamente autorizada.
- Análise paralela por permutação de colunas, utilizando autovalores da matriz reduzida com correlações múltiplas quadráticas na diagonal (SMC = 1 - 1/diag(inv(R))). Não é uma reprodução de psych::fa.parallel. Mantém a frequência marginal de cada categoria, registra falhas, quantis nulos e número de dimensões consecutivas que excedem o quantil. Não altera automaticamente o número de fatores solicitado. A cobertura e a recuperação da dimensionalidade ainda não foram simuladas em R.
- `form_cfa()`: modelos ordinais de estrutura simples e fatores correlacionados, com WLSMV ou DWLS via lavaan, parametrização theta. Índices convencionais, escalonados e corrigidos são separados, com NA quando ausentes. Parâmetros padronizados, frequências, diagnóstico de convergência e admissibilidade, correlações fatoriais e resíduos brutos quando disponíveis. AVE e HTMT2 via semTools, condicionados ao ajuste admissível; ausência de cálculo não implica zero ou aprovação.
- `form_invariance()`: identificação ordinal de Wu e Estabrook através de semTools::measEq.syntax. Etapas configural, limiares, cargas, interceptos e opcionalmente resíduos, com WLSMV e parametrização theta. Compara modelos aninhados mediante lavaan::lavTestLRT quando há aumento de graus de liberdade. Diferenças de CFI e RMSEA escalonados e SRMR não constituem critérios universais. Interrompe a sequência quando há falha ou inadmissibilidade. Não compara médias latentes nem seleciona restrições parciais automaticamente.
- `form_plot_factor()`: cargas, análise paralela e diagrama simplificado de AFC. O diagrama não inclui limiares, resíduos ou covariâncias entre fatores. Tabelas, exportação e interpretação bilíngue integradas às interfaces anteriores. A vinheta v11 recebeu exemplo simulado, não executado, em português e inglês.

## Decisões e limitações

Casos completos e respondentes independentes, sem inferência de amostragem complexa. A EFA policórica exige mesmo número de categorias declaradas por item, devido ao contrato da correlação global herdado de 09C. A AFC aceita indicadores binários ou ordinais; a sequência de invariância exige pelo menos três categorias presentes por item em cada grupo, não permite cargas cruzadas ou estrutura de segunda ordem. O mínimo computacional de mais respondentes completos que itens não é garantia de precisão, identificação, convergência ou poder. Não há validação automática de construtos, nem eliminação automática de itens. Os diagnósticos de validade não substituem avaliação de conteúdo, evidências externas e confirmação em amostra independente. Os objetos nativos dos motores podem conter dados de respondentes; as tabelas padronizadas não incluem observações individuais. GPArotation é opcional; grid é componente padrão do R declarado em Imports. Nenhuma nova dependência externa obrigatória. A integração dos motores permanece sem execução neste ambiente.

## Fontes consultadas

- lavaan, tutorial sobre indicadores categóricos: https://www.lavaan.ugent.be/tutorial/cat.html
- lavaan, estimadores: https://www.lavaan.ugent.be/tutorial/est.html
- psych, documentação de fa: https://rdrr.io/cran/psych/man/fa.html
- psych, análise paralela: https://personality-project.github.io/psych/reference/fa.parallel.html
- semTools, identificação ordinal: https://rdrr.io/cran/semTools/man/measEq.syntax.html
- semTools, AVE: https://rdrr.io/cran/semTools/man/AVE.html
- semTools, HTMT: https://rdrr.io/cran/semTools/man/htmt.html
- Wu H, Estabrook R (2016). Identification of confirmatory factor analysis models of different levels of invariance for ordered categorical outcomes. https://doi.org/10.1007/s11336-016-9506-0

## Verificações realizadas

- 9/9 verificações algébricas independentes em Python (`verify_factor_09D.py`). Avaliam as identidades matemáticas, não a execução R.
- 11/11 verificações estáticas (`verify_static_09D.py`), incluindo API, delimitadores (não parser R), arquivos, documentação e preservação de núcleos numéricos.
- Dez blocos testthat preparados, incluindo equivalência com psych, lavaan e semTools, proteção semântica, margens e reprodutibilidade, agrupamento após NA e exportação/visualização.
- R não está disponível. Não executados: parse em R, testes, R CMD check, compilação das vinhetas, renderização de figuras, cobertura e recuperação por simulação. Não há validação de funcionamento declarada.

## Próxima subfase

09E: teoria de resposta ao item, modelos Rasch, GRM, PCM/GPCM, funcionamento diferencial dos itens e diagnósticos, com motores opcionais e salvaguardas para amostras pequenas.
