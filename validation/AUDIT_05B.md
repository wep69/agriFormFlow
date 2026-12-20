# agriFormFlow | Subfase 05B

Versão 0.2.0.9012. Base cumulativa 05A (0.2.0.9011).

## Alterações

- `mca_stability()` aceita `nd`, `type`, `alignment` e `min_success`, sem remover argumentos anteriores. O padrão nativo permanece total com reflexão; o padrão de GDAtools permanece total3. A dimensão padrão para objetos ajustados passa a ser a dimensão retida. Solicitações de eixos além do ajuste são recusadas, evitando reajuste silencioso.
- Bootstrap nativo total reamostra linhas inteiras e reajusta o mesmo motor, método, variáveis ativas e suplementares e categorias passivas. Os níveis originais são mantidos. Qualquer nível ausente, posto insuficiente ou incompatibilidade de metadados é uma falha registrada. Não há substituição de método, fusão de categorias ou descarte silencioso de réplicas. As saídas incluem coordenadas, matrizes de rotação, autovalores ordenados e inércia total do reajuste. Não são oferecidos intervalos por indivíduo, pois indivíduos reamostrados não têm identidade fixa por posição.
- Alinhamento nativo por sinal ou Procrustes ortogonal sobre as coordenadas das categorias, ponderado por frequências ativas de referência (não pesos de survey). Categorias suplementares são transformadas pela mesma matriz, mas não determinam o alinhamento. A rotação pode misturar eixos próprios; os autovalores de cada reajuste permanecem ordenados e separados da geometria alinhada. Não há emparelhamento ótimo de eixos individuais nesta versão.
- Bootstrap parcial nativo restrito à MCA indicadora: média dos escores individuais padronizados da referência entre os respondentes reamostrados de cada categoria. A identidade de centróides é verificada no ajuste de referência antes de iniciar. A estratégia exclui a incerteza na estimação dos eixos; não gera autovalores novos. O contrato deve ser confirmado em R, sobretudo para categorias suplementares.
- `mca_permute()` permuta separadamente as variáveis ativas, preservando suas margens e os parâmetros do ajuste. Testa os autovalores ordenados sob independência global, não hipóteses sequenciais. Valores de p corrigidos por Monte Carlo e Holm; qualquer réplica malsucedida impede publicar os valores de p. JCA está bloqueada para permutação; bootstrap total JCA continua dependente da convergência e das definições do motor. Não se deve interpretar os autovalores JCA como contribuições ordinárias.
- Semente fixa preserva o fluxo aleatório do chamador durante a reamostragem; NULL usa o fluxo corrente. Resumos nativos condicionais ao sucesso, com limiar configurável de 80% e pelo menos duas réplicas. Elipses aproximadas somente nos primeiros dois eixos e sem cobertura calibrada. A perda frequente de níveis pode induzir viés condicional mesmo com o limiar atingido.
- `mca_fit()` registra a presença de delineamento em `geometry$design_present`. Reamostragem ordinária recusa pesos explícitos, delineamentos complexos e ajustes antigos sem proveniência, inclusive quando todos os pesos são iguais. Ajustes antigos precisam ser refeitos. Métodos de MCA ordenada e entre classes usam contratos distintos e não são aceitos por estes wrappers. Não há reamostragem complexa nesta etapa.

## Motores externos

- `cabootcrs` tem matriz de Burt e correções de inércia/coordenadas como padrão. O adaptador antigo aceitava indicador, mas não explicitava a geometria, criando uma incompatibilidade. Agora exige Burt ou ajustada, sem categorias passivas/suplementares, com pelo menos duas dimensões; o nível solicitado é encaminhado (90, 95 ou 99%). A metodologia experimental de indicador, descrita para categorias ordenadas, não é exposta. Trata-se de uma restrição de comportamento intencional, não remoção de função. O objeto externo e seu contrato são preservados; não se declara equivalência numérica com os intervalos nativos. O limiar de sucesso nativo não é aplicado externamente.
- `GDAtools::bootvalid_variables()` é utilizado somente com ajuste específico armazenado e dois eixos. Suporta partial, total1 e total3. O adaptador verifica as colunas retornadas, rótulos e completude por réplica quando o motor retorna uma tabela. Erros globais do motor são propagados, sem reconstruir réplicas. Retorna coordenadas brutas, não intervalos ou regiões; o nível solicitado é registrado, mas não utilizado para fabricar intervalos.
- Fontes consultadas: https://cran.r-project.org/web/packages/cabootcrs/refman/cabootcrs.html ; https://rdrr.io/cran/GDAtools/src/R/bootvalid_variables.R ; https://search.r-project.org/CRAN/refmans/ca/html/mjca.html (16/12/2026).

## Validação e limitações

R não localizado no PATH. Oito verificações NumPy independentes aprovadas (fórmulas, não execução de R); dez verificações estáticas aprovadas, inclusive delimitação léxica (não equivale ao parser R). Nove blocos novos testthat e um teste histórico de suplementares atualizado, não executados. NAMESPACE idêntico, 58 exports, 15 vinhetas, sem novas dependências. Documentação Rd sincronizada manualmente. Não foram executados roxygen2, testes de integração dos motores, compilação das vinhetas ou R CMD check. A paralelização, incerteza de contribuições, calibração de cobertura e desenhos complexos continuam pendentes.

## Próxima subfase

05C: infraestrutura de reamostragem reprodutível e paralela, incerteza de métricas e estabilidade de rankings, respeitando os contratos de CA/MCA e delineamento.
