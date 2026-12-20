# Subfase 09C | Confiabilidade psicométrica

Versão 0.2.0.9020, derivada do ZIP cumulativo 0.2.0.9019 (09B).

## Entrega

- `form_reliability()`: codificação explícita, inversão somente por chaves declaradas, proteção de ausências semânticas, análise de casos completos, alfa bruto e padronizado, alfa ordinal latente, ômega padronizado de um fator MINRES, correlação item-total corrigida e alfa após retirada. Diagnóstico de frequências e esparsidade de tabelas ordinais, autovalor mínimo e magnitude de eventual suavização. Correlações policóricas e tetracóricas por `psych`. Suavização desligada por padrão. Nenhum item é retirado automaticamente.
- Bootstrap percentil dos coeficientes, por respondentes completos independentes. Registro de falhas e advertências, semente local, proporção mínima configurável de sucesso (80% por padrão). Réplicas ordinais sem categoria declarada são consideradas falhas; não há fusão de categorias. Sem intervalo quando não houver número suficiente de réplicas finitas. A cobertura não foi calibrada.
- `form_composite_reliability()`: adaptador de `semTools::compRelSEM` para modelos AFC `lavaan` convergentes e admissíveis, de um grupo e um nível, sem regressões estruturais. Escala ordinal observada (padrão) ou latente explicitada. Não ajusta modelos AFC, que serão tratados na 09D. Não certifica ajuste nem validade.
- `form_plot_reliability()`: estimativas e intervalos disponíveis, correlação item-total corrigida, legendas bilíngues e atributos compatíveis com exportação gráfica existente. Integração com `interpret`, `form_table` e relatórios de resultados adicionais. Atualização de v11, ajuda Rd e pkgdown.
- API anterior e `form_scale()` mantidas sem alteração numérica. A nova interface é recomendada para escalas ordinais e semântica explícita. `form_likert()` permanece inalterada nesta subfase.

## Definições e limitações

Alfa bruto: k/(k-1) * [1 - tr(S)/sum(S)]. Alfa padronizado: mesma expressão aplicada à matriz de Pearson. Alfa ordinal: expressão aplicada à matriz policórica ou tetracórica; refere-se à resposta latente padronizada. Ômega padronizado unifatorial: (sum(lambda))^2 / [(sum(lambda))^2 + sum(theta)], sob modelo congenericamente unifatorial com erros não correlacionados. Não é ômega hierárquico nem coeficiente de confiabilidade da soma bruta quando os itens possuem variâncias distintas. O motor MINRES fornece cargas e unicidades, com rejeição de soluções inadmissíveis detectadas. A adequação do modelo requer avaliação própria. A correlação item-total e o alfa após retirada referem-se à escala observada, com a mesma amostra de casos completos. A ausência de respostas ou categorias pode reduzir fortemente a precisão. O alerta n <= 5k é apenas descritivo, não um critério de adequação amostral. A opção de suavização exige análise de sensibilidade; a matriz original é preservada. Não são suportados pesos, amostragem complexa, modelos multinível, múltiplos grupos ou imputação nesta interface. Não há intervalo de confiança da confiabilidade composta nesta subfase.

## Verificação

- 9/9 verificações algébricas independentes em Python (`verify_reliability_09C.py`). Não executam código R.
- 11/11 verificações estáticas (`verify_static_09C.py`), incluindo preservação de arquivos, API anterior, documentação, versões e delimitadores. Delimitadores não substituem parser R.
- 10 blocos `testthat` preparados, sem execução. Comparações com `psych`, `semTools`, proteção de ausências, reprodutibilidade, matrizes e tabelas.
- R e Rscript não disponíveis. R CMD check, execução dos motores, compilação de vinhetas e renderização gráfica pendentes. Skills científicos personalizados não disponibilizados; procedimentos aplicados diretamente, sem agentes independentes.

## Referências verificadas

- Gadermann, Guhn e Zumbo (2012). Estimating Ordinal Reliability for Likert-Type and Ordinal Item Response Data. https://eric.ed.gov/?id=EJ977577
- Chalmers. On Misconceptions and the Limited Usefulness of Ordinal Alpha. https://doi.org/10.1177/0013164417727036
- `psych`, documentação de correlações ordinais: https://search.r-project.org/CRAN/refmans/psych/html/tetrachor.html
- `psych`, MINRES: https://search.r-project.org/CRAN/refmans/psych/help/fa.html
- `psych`, suavização: https://search.r-project.org/CRAN/refmans/psych/html/cor.smooth.html
- `semTools`, confiabilidade composta: https://search.r-project.org/CRAN/refmans/semTools/html/compRelSEM.html

## Próxima subfase 09D

Análise fatorial exploratória e confirmatória ordinal, análise paralela, dimensionalidade, identificação, ajuste, invariância de mensuração, validade convergente e discriminante; avaliação apropriada a amostras reduzidas e soluções inadmissíveis.
