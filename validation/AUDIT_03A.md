# Subfase 03A Geometria da análise de correspondência

Versão 0.2.0.9004. Base: ZIP cumulativo 02A, versão 0.2.0.9003.

## Implementação

- Validação de tabelas finitas, não negativas e numéricas, rótulos e dimensões solicitadas. Margens ativas nulas são sinalizadas e registradas em `excluded`. Tabelas com menos de duas margens positivas em cada sentido são recusadas.
- `reference_table` é a tabela ativa sem margens nulas ou suplementares; `n`, `expected` e `chisq` referem-se a essa tabela. `table` preserva as frequências originais (com rótulos gerados quando necessário); `original_n` preserva a soma original. `frequency_type` diferencia frequências inteiras e fracionárias, sem inferir o delineamento amostral.
- A normalização de perfis usa os totais reais, inclusive abaixo de uma unidade. A decomposição usa S = D_r^(-1/2) (P - r c^T) D_c^(-1/2). Os autovalores são os quadrados dos valores singulares. O espectro completo até o limite dimensional teórico é separado de `rank`, `nd_retained` e `nd_requested`. Valores singulares abaixo da tolerância numérica são tratados como zero; não se inventam eixos para tabelas independentes. Percentuais com inércia total zero e cos2 com distância zero são indefinidos (NA).
- No motor `ca`, as coordenadas provêm efetivamente do motor externo, com checagem independente do espectro e das relações singulares e de ortonormalidade ponderada; falhas não acionam substituição automática. A geometria nativa utiliza SVD. `backend_fit` do motor ca representa o ajuste ativo (as projeções suplementares estão nas saídas padronizadas).
- Subset CA utiliza um bloco da matriz de resíduos padronizados da referência original ativa, sem renormalizar as massas selecionadas. A inércia do subconjunto é distinta do qui-quadrado/n da referência. A API `subset_ca()` permanece. A combinação de subset e suplementares fica explicitamente bloqueada até validação de um contrato geométrico comum. O motor nativo não substitui silenciosamente subset CA por CA ordinária. O adaptador exige ao menos duas margens selecionadas em cada sentido.
- Projeções suplementares são calculadas por perfis centrados multiplicados pelas coordenadas padrão do conjunto oposto; a interseção entre linhas e colunas suplementares não influencia o ajuste. Massas ativas e contribuições suplementares são NA; pontos sem massa positiva no suporte ativo são identificados como `unprojectable`.
- `ca_diagnostics()` usa os eixos efetivamente retidos por padrão, preservando a tabela de autovalores completa. Solicitações de eixos indisponíveis são sinalizadas. A interpretação e o gráfico base tratam explicitamente posto zero.
- Correções defensivas de interfaces de reamostragem: restringir a CA ordinária de contagens inteiras, evitar que uma solução subset/suplementar seja substituída silenciosamente, alocar dimensões de bootstrap pelas coordenadas retidas e verificar rótulos e dimensões de ambos os conjuntos. Esta etapa não certifica bootstrap ou permutação; alinhamento de subespaços, sementes do motor externo, nível de confiança, falhas de réplicas, inferência com pesos e demais melhorias ficam para a etapa 05.

## Validação realizada

Oito verificações independentes de fórmulas matemáticas executadas em NumPy, todas aprovadas (arquivo `NUMPY_REFERENCE_03A.txt`; script `verify_ca_geometry_03A.py`). São verificações do modelo matemático, não testes executados sobre o código R. Incluem valor analítico 2 x 2, invariância de escala, identidade da inércia, reconstrução e contribuições, cos2, projeções, subset e posto zero.

Nove novos blocos testthat incluídos em `tests/testthat/test-ca-geometry.R`, inclusive comparação com `ca` e `FactoMineR`. Testes de motores opcionais usam `skip_if_not_installed`. A cobertura efetiva permanece a aferir. O equilíbrio de delimitadores do código alterado foi inspecionado por scanner léxico; não equivale à análise sintática R. R e Rscript não estão disponíveis no ambiente; não foram executados `testthat`, exemplos, renderização de vinhetas ou R CMD check.

## Referências técnicas consultadas

- Código-fonte de ca, função ca.matrix: https://rdrr.io/cran/ca/src/R/ca.r (sem assumir equivalência de todas as versões instaladas).
- Documentação de FactoMineR::CA: https://rdrr.io/cran/FactoMineR/man/CA.html (coordenadas, contribuições, cos2, elementos suplementares).

## Decisões e limites

Não foram adicionadas dependências obrigatórias ou exports. Requisito R >= 4.2.0 mantido. O comportamento anterior incorreto em combinações não suportadas foi substituído por erro explícito; a mudança está em NEWS e manuais. Valores fracionários e pesos não autorizam testes de contagens ou conclusões representativas; delineamento amostral deve ser declarado em módulo apropriado. O resultado `chisq` é uma quantidade geométrica, não um teste validado automaticamente. O estado das subfases anteriores e as 15 vinhetas foram preservados, com atualização textual da vinheta de CA, não recompilada.

## Próxima subfase

03B: geometria e contratos de motores MCA, incluindo pesos, métodos ativos/passivos, variantes ordenadas e tratamento explícito de indisponibilidade de motores. A proteção de ausências estruturais (03B0) deve anteceder novas rotinas de imputação. 03C aprofundará as tabelas de contribuições e cos2 de CA.
