# agriFormFlow 09K Respostas abertas e mineração textual

Versão de desenvolvimento 0.2.0.9028, base cumulativa 0.2.0.9027.

## Implementações

- `form_text()`: uma coluna textual por corpus, português ou inglês para stopwords opcionais, minúsculas, preservação de acentos, exclusão de pontuação, símbolos e URLs, números mantidos, n-gramas de tamanho explícito e matriz esparsa. Não traduz nem realiza stemming. O mapa de ausências e categorias passivas é respeitado. Mantém posições originais dos documentos retidos e auditoria de exclusões. Dados de entrada não são alterados.
- `form_text_summary()`: contagem de termos, frequência documental, proporção documental, média TF-IDF (TF de contagem e IDF log10), coocorrência por presença no documento e Jaccard. Rede de coocorrência é exploratória, não rede de significado nem associação causal.
- `form_text_ca()`: CA nativa de contagens agregadas grupo-termo, com margens documentais separadas. As contribuições refletem frequências de tokens, e textos maiores podem ter maior influência. Não há teste de independência baseado em tokens no wrapper nem nas suas tabelas padronizadas; o objeto CA interno é geométrico. Grupos precisam estar alinhados à entrada e valores protegidos devem ser mascarados pelo usuário.
- `form_text_cluster()`: distância cosseno em TF-IDF e agrupamento hierárquico average linkage, k explícito. Bloqueia documentos de norma zero e matrizes pareadas acima do limite de memória aproximado.
- `form_text_topics()`: LDA VEM por topicmodels, STM por stm com inicialização aleatória e semente; matriz de contagem não ponderada. STM aceita um grupo categórico na prevalência; LDA fornece médias posteriores descritivas por grupo. Não fornece inferência estimateEffect, seleção automática de k, alinhamento de tópicos entre ajustes nem rótulos automáticos. Objetos do motor preservados. Convergência informada pelo STM quando disponível, nunca presumida; diagnóstico da estabilidade exige ajustes adicionais.
- `form_plot_text()`: frequências, redes de coocorrência, mapas lexicais, tamanhos de grupos de documentos e distribuições de tópicos. Legendas em inglês e português brasileiro, ggplot2 e opção plotly. Exportação pela infraestrutura anterior, sujeita a validação em R.
- Tabelas e relatórios integrados; atribuições e probabilidades individuais omitidas por padrão. Não há garantia de anonimização. O vocabulário, contagens e posições podem identificar indivíduos. Revisão humana de privacidade é necessária também nas saídas agregadas.

## Decisões metodológicas

A remoção de stopwords é opt-in para preservar negações. N-gramas são calculados após remoção de pontuação e podem atravessá-la; não se permite remover tokens e construir n-gramas na mesma operação, para evitar adjacência artificial por essa remoção. O denominador de prevalência lexical é o conjunto de documentos retidos, e a auditoria registra protegidos, ausentes, brancos e vazios após processamento. Não se misturam TF-IDF e matrizes de contagem na modelagem de tópicos. A análise é não ponderada; formulários com delineamento anexado são bloqueados. Os limites de memória são estimativas de armazenamento, não do pico de uso. Não há inferência para amostras complexas, validação automática do número de tópicos, aprendizado supervisionado de textos, análise de sentimentos ou classificação temática confirmatória. Para respostas curtas, a identificação de tópicos pode ser instável. As médias de tópicos por grupo são descritivas.

## Validação efetivamente realizada

- Nove verificações matemáticas de referência em Python com NumPy e SciPy: contagem de tokens, frequência documental, proporção documental, TF-IDF, equivalência da coocorrência esparsa, Jaccard, conservação das contagens por grupo, inércia da CA e geometria da distância cosseno. Todas passaram. Não são testes do código R.
- Onze verificações estáticas aprovadas: exportações preservadas, arquivos preservados, núcleos anteriores inalterados, delimitadores balanceados, 15 vinhetas, 10 testes, Rd e pkgdown, versão, dependências, registros S3 e proteção das tabelas individuais. A checagem de delimitadores não substitui o parser do R.
- Dez blocos testthat preparados; não executados. Validação da sintaxe pelo R, motores opcionais, probabilidades posteriores, renderização, HTML offline, exemplos e compilação de vinhetas pendentes.
- quanteda (>= 4.0.0), topicmodels e stm em Suggests; methods, parte da distribuição base do R, declarado em Imports para coerção S4. Nenhuma nova dependência externa obrigatória.

## Documentação consultada

- quanteda, CRAN: https://cloud.r-project.org/web/packages/quanteda/index.html
- quanteda, dfm_tfidf: https://quanteda.io/reference/dfm_tfidf.html
- quanteda, convert: https://quanteda.io/reference/convert.html
- topicmodels, manual: https://cloud.r-project.org/web/packages/topicmodels/refman/topicmodels.html
- stm, manual: https://cran.r-project.org/web/packages/stm/refman/stm.html

## Próxima subfase

09L Redes psicométricas e dimensionalidade: redes de dependência condicional, modelos adequados a indicadores ordinais e mistos, estabilidade de arestas e centralidade, EGA e bootstrap, com distinção entre redes exploratórias e inferência e cautelas para amostras pequenas.
