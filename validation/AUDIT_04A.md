# agriFormFlow 0.2.0.9010 | Subfase 04A

## Escopo

Base cumulativa: `agriFormFlow_0.2.0.9009_03E_source.zip`. A subfase 04A implementa interpretação científica determinística em inglês e português brasileiro, com integração aos relatórios. Não altera as estimativas, as coordenadas, o tratamento de ausências, as contribuições ou os cálculos de inércia introduzidos anteriormente.

## Implementações

1. `interpret()` conserva o inglês como padrão e aceita o argumento nomeado `language = "pt-BR"`. `report_text()` encaminha idioma e demais argumentos à interpretação. Os métodos preexistentes recebem uma opção de narrativa em português; identificadores de variáveis, métodos, mensagens de motores e metadados de origem não são traduzidos automaticamente. Os valores apresentados na narrativa em português usam vírgula decimal, sem alteração dos objetos numéricos.
2. As listas retornadas por `ca_diagnostics()`, `mca_diagnostics()`, `mca_inertia()`, `form_arch()` e `form_catpca()` recebem classes S3 adicionais. Os campos e os valores são preservados. São registrados sete métodos S3 novos: cinco para esses diagnósticos e dois para resultados existentes de estabilidade CA/MCA. Não há novos exports. Clientes que comparam exatamente `class(x)` com `"list"` precisarão aceitar as classes específicas; `is.list(x)` permanece verdadeiro.
3. A narrativa da AC separa a contribuição para um eixo, o cos², as frequências esperadas e a inércia de referência. Usa os rankings armazenados, inclusive filtros, sinaliza baixa massa e qualidade de representação, diferencia subconjuntos e elementos suplementares e não atribui significância às frequências fracionárias.
4. A narrativa da ACM separa contribuições de categorias e variáveis, associação descritiva eta², valores-teste, contribuições individuais e distância nos eixos selecionados. Não inclui identificadores individuais em rankings automáticos de relatório. A JCA não recebe percentuais ou contribuições ordinárias; os valores-teste ficam indisponíveis nas geometrias incompatíveis e sob pesos desiguais. A qualidade da ACM ajustada permanece específica do motor. Quando existem contribuições ativas acima da referência média, cos² >= 0,20 e categorias nos dois polos dentre os rankings selecionados, a narrativa apresenta um contraste possível de categorias, sem nomear automaticamente um construto. O limiar é descritivo, não um teste. Para a AC, apenas se recomenda a leitura hipotética dos eixos.
5. O espectro completo ordinário distingue inércias indicadora, Burt, Benzécri e Greenacre. Indefinição não é tratada como zero. O diagnóstico de curvatura apresenta R² linear, quadrático e incremento, sem inferência confirmatória nem correção automática. `form_arch()` deve ser solicitado explicitamente; não é acionado automaticamente no relatório. A CATPCA tem interpretação própria e preserva o alerta do limite de iterações.
6. Para objetos de estabilidade anteriores à etapa 05, o texto registra o motor, número solicitado e número de réplicas bem-sucedidas somente se o objeto os armazenar, além do nível solicitado ou registrado. Não certifica cobertura, alinhamento ou estabilidade. Intervalos por métrica e rankings bootstrap serão tratados em 05C.
7. `form_report()` aceita `language`, `interpretation`, `top_n` e `adjusted_inertia`. Incorpora tabelas de contribuição, eta², valores-teste, espectro completo ordinário quando elegível, critérios descritivos e curvatura quando fornecida em `extras`. A opção `interpretation=FALSE` omite a narrativa automática, mas preserva tabelas e cautelas metodológicas. `adjusted_inertia=FALSE` desativa a SVD adicional para o espectro ordinário. Os diagnósticos previamente calculados conservam os filtros originais. As tabelas mantêm os identificadores técnicos e a formatação anterior; legendas de figuras, tradução integral dos cabeçalhos técnicos e exportações especializadas ficam para as etapas 06 a 08. A ausência de identificadores individuais em rankings automáticos não constitui garantia de anonimização do relatório inteiro.
8. A vinheta existente de relatórios foi ampliada com exemplos bilíngues. A documentação roxygen e Rd foi atualizada manualmente e deverá ser sincronizada com roxygen2 no ambiente local.

## Exemplo de uso

```r
library(agriFormFlow)
data(farmer_adoption)
vars <- c("region", "farm_size", "extension", "adoption", "soil_test", "irrigation")
fit <- mca_fit(farmer_adoption, active = vars, method = "indicator", nd = 2)
diag <- mca_diagnostics(fit, top_n = 5)
interpret(diag, language = "pt-BR")
report_text(mca_inertia(fit), language = "pt-BR", collapse = FALSE)
a <- form_analysis(farmer_adoption, mca_variables = vars, mca_method = "indicator", effect_B = 0)
form_report(a, "relatorio.md", language = "pt-BR", plots = FALSE,
            interpretation = TRUE, top_n = 5, adjusted_inertia = TRUE)
```

Os exemplos são código de uso e não resultados executados neste ambiente.

## Validação e limitações

Onze verificações estáticas efetivamente executadas com aprovação (`STATIC_CHECKS_04A.csv`). A comparação com o ZIP 03E confirma que o código numérico das três unidades modificadas permanece idêntico após a retirada das cinco classes aditivas e da documentação de retorno. As demais alterações estão concentradas em interpretação, relatórios, documentação e testes. A verificação de delimitadores não substitui o parser R. Onze novos blocos `testthat` foram preparados, incluindo casos de AC de posto zero, filtros, JCA, ponderação, inércia indefinida, CATPCA, bootstrap e relatórios Markdown.

R e Rscript não estão disponíveis no ambiente. Nenhum teste R, teste de renderização, `R CMD check`, verificação de idiomas em tempo de execução ou compilação de vinhetas foi realizado. A validação das saídas HTML, DOCX e PDF permanece local, inclusive fontes e Unicode. Não há nova dependência obrigatória. O inglês é mantido como padrão por compatibilidade. A subfase usa as definições científicas registradas nas auditorias 03C a 03E; não houve nova revisão bibliográfica. Os skills científicos personalizados não foram executados e não foram utilizados agentes independentes.

## Próxima subfase

05A: correção do bootstrap e da permutação em CA, com preservação da geometria, parâmetros do ajuste, sementes, alinhamento de eixos, registro das réplicas com falha e contratos de cabootcrs. A expansão de incerteza por contribuição, cos² e ranking fica para 05C.
