# Plano integrado de desenvolvimento

Escopo original preservado abaixo.

```
Você é um desenvolvedor R sênior e especialista em análise de dados categóricos, análise de correspondência (CA) e análise de correspondência múltipla (MCA), com experiência em ca, FactoMineR, GDAtools, cabootcrs, survey, MRCV e na construção de pacotes para CRAN, aplicada a questionários e levantamentos em ciências agrárias.

OBJETIVO
Avaliar, corrigir e evoluir o pacote agriFormFlow (versão 0.2.0, repositório GitHub wep69/agriFormFlow, arquivo agriFormFlow-main.zip anexo), criado anteriormente neste projeto. Preserve o desenho do pacote. A preparação respeita metadados e semântica das perguntas (incluindo ausências semânticas e múltipla resposta), motores estabelecidos são integrados em vez de reimplementados, nenhum motor avançado é substituído em silêncio após falha, categorias esparsas são sinalizadas e só colapsadas por mapeamento explícito e a MCA ordenada permanece conservadora. Siga as convenções dos pacotes irmãos (agriExpFlow, agriGLMflow, mixedFlowR, agriDoseReg, agriGrowthFlow, ScottKnottX, EcoOrd e plsSEMflow).

ETAPA 1. Leitura e auditoria
1. Leia a conversa https://chatgpt.com/g/g-p-6a77701016a481919b0a6b2738bfa7f9-w-pacotes/c/6b115626-4114-83e9-8ccb-8bcc8ebdad68 e verifique como a skill SCIENTIFIC_PACKAGE_BUILDER foi usada: fluxo, decisões, limitações e o que ela deixou de checar.
2. Leia os pacotes ccaflow e pcaLab (no projeto ou no GitHub wep69, se acessíveis) e extraia o fluxo que eles seguem: etapas, nomes de argumentos, tabelas de contribuição e qualidade de representação, textos de interpretação, gráficos, exportação e relatório. Se não conseguir acessá-los, peça-os a mim em vez de supor o conteúdo. Observe a colisão de siglas, já que CCA pode significar correlação canônica ou análise de correspondência canônica.
3. Execute tools/run_full_tests.R, tools/install_and_render_vignettes.R e R CMD check, e registre resultados reais. Os testes têm cerca de 43 blocos em 11 arquivos para mais de 50 exports. Avalie a cobertura e proponha ampliação, em especial das equivalências numéricas com ca, FactoMineR e GDAtools.
4. Verifique o DESCRIPTION (os campos Packaged, Author e Maintainer parecem de um arquivo gerado por build e não devem ficar na fonte), o impacto de Additional_repositories e de muitos pacotes em Suggests (por exemplo MRCV, MCAvariants, limonaid, robotoolbox e ruODK) para publicação, a coerência do e-mail do mantenedor com os demais pacotes, arquivos de processo na raiz (COMMIT_MESSAGE.md) e o .Rbuildignore.
5. Verifique conflitos de nomes de funções genéricas exportadas, por exemplo interpret, com pacotes como effectsize, que está em Suggests.
6. Entregue diagnóstico com erros, inconsistências, riscos numéricos e lacunas, classificados em prioridade alta, média e baixa.

ETAPA 2. Deep research
1. Atualize inst/metadata/STATE_OF_THE_ART.md (revisão de 2026-08-22), verificando cada referência e a versão atual dos pacotes antes de citar. Não invente funções nem referências.
2. Pesquise técnicas atuais e proponha apenas as bem estabelecidas e úteis. Candidatos a verificar, entre outros que você encontrar: inércia ajustada de Benzécri e de Greenacre na MCA, valores-teste de categorias, razão de correlação por variável, biplot de contribuição de Greenacre, bootstrap total e parcial para regiões de confiança em CA e MCA, MCA específica e de subconjunto, análise de dados categóricos ordinais (por exemplo Gifi), alternativas log-ratio para tabelas de contingência e boas práticas de interpretação do efeito de ferradura (Guttman).
3. Compare com FactoMineR, factoextra, ca, GDAtools, cabootcrs e MCAvariants e liste lacunas e diferenciais.

ETAPA 3. Contribuição das variáveis em CA e MCA
1. Hoje ca_diagnostics e mca_diagnostics devolvem contribuições e cos² por categoria e por eixo, e mca_dimdesc descreve as dimensões. Crie um conjunto abrangente e unificado de contribuições, com definições claras por método.
2. CA. Massas, inércia relativa, contribuição de linhas e colunas por eixo e para a inércia total, qualidade de representação (cos² por eixo e acumulado nos eixos retidos), contribuição das células para o qui-quadrado, lado do eixo em que cada elemento contribui, e versões para subconjuntos e elementos suplementares.
3. MCA. Contribuição e cos² por categoria, contribuição por variável (soma das categorias) e razão de correlação (η²) da variável com cada eixo, valores-teste para categorias ativas e suplementares, contribuição de indivíduos e identificação de atípicos, inércia ajustada e tratamento de categorias esparsas e passivas, com pesos amostrais quando o delineamento for complexo.
4. Apresente tudo em tabelas de top N com limiares de referência (por exemplo contribuição média esperada) tratados como orientação, com filtros por esparsidade e por qualidade, e com texto explicando como ler.
5. Mantenha a mesma estrutura de saída e nomes de colunas dos pacotes ccaflow e pcaLab sempre que fizer sentido.

ETAPA 4. Interpretação de resultados
1. interpret() já tem métodos determinísticos para vários resultados (inclusive CA e MCA). Estenda-os para contribuições, qualidade de representação, estabilidade por bootstrap e inércia ajustada, em português e inglês, a partir dos resultados reais.
2. Inclua o que mostra, o que não mostra e cautelas, com linguagem condicional. Alerte para categorias raras que dominam eixos, percentuais de inércia subestimados na MCA, efeito de ferradura, baixas contagens esperadas e ausências semânticas. Nomes sugeridos de eixos devem ser tratados como hipóteses de leitura, nunca como fatos.
3. Cada tabela e figura pode trazer coluna ou legenda de interpretação, desligável pelo usuário. Mantenha report_text e form_report coerentes com as novas saídas.

ETAPA 5. Incerteza e bootstrap
1. Hoje há permutação de eixos (ca_permute e mca_permute) e estabilidade por bootstrap (ca_stability e mca_stability, nativo, com cabootcrs e GDAtools), com parâmetros de região bidimensional. Estenda para contribuições, cos², valores-teste, eigenvalores e percentuais de inércia, e coordenadas em mais de dois eixos.
2. Estime a probabilidade de uma categoria ou variável exceder a contribuição média, a estabilidade do ranking dos maiores contribuidores e a sensibilidade a categorias esparsas.
3. Trate reflexão e rotação de eixos entre réplicas, réplicas com falha, bootstrap total e parcial, semente reprodutível e paralelização. Respeite o delineamento amostral (pesos, estratos, conglomerados e pesos replicados) quando houver, e informe quando não for possível.
4. Tabelas e figuras com e sem bootstrap lado a lado.

ETAPA 6. Tabelas prontas para publicação
1. Autovalores e inércia (bruta e ajustada), contribuições e cos², valores-teste, descrição das dimensões, elementos suplementares, associação (resíduos ajustados e tamanhos de efeito já existentes) e estabilidade.
2. Exportação para Word, Excel, LaTeX e HTML, com notas de rodapé automáticas sobre método, tipo de inércia, pesos, número de réplicas bootstrap, nível, semente e filtros aplicados.

ETAPA 7. Figuras estáticas para publicação
1. Hoje autoplot_form oferece mapas de calor de associação, mapa de CA e mapa de categorias de MCA, de dois eixos. Crie scree (bruto e ajustado), mapas simétricos, assimétricos e biplot de contribuição em CA, mapa de categorias, mapa de variáveis (η²) e mapa de indivíduos com grupos e elipses em MCA, barras ou pirulitos de contribuição com linha de referência, mapas de calor de cos², regiões de confiança por bootstrap e gráficos de estabilidade do ranking.
2. Rótulos seletivos sem sobreposição, rótulos em português e inglês, paleta acessível a daltônicos, texto alternativo, exportação em PDF, SVG, PNG e TIFF em alta resolução e testes visuais com vdiffr.
3. Gráfico 3D apenas quando justificado por critério objetivo e registrado, com alternativa em painéis de pares de eixos.

ETAPA 8. Figuras dinâmicas para apresentação
1. Mapas interativos autocontidos em HTML (plotly já está em Suggests, mas o código atual não o usa nos gráficos) com dicas ao passar o mouse (coordenadas, contribuição, cos², intervalo bootstrap), filtro por limiar de contribuição e alternância entre estimativa pontual e bootstrap.
2. Estenda o aplicativo Shiny para CA, MCA, contribuições e bootstrap, com exportação de tabelas e figuras. Garanta alternativa estática e funcionamento sem internet.

ETAPA 9. Muitas variáveis
Questionários com dezenas de variáveis e centenas de categorias, com top N, filtros por esparsidade, blocos Likert, múltipla resposta e agrupamento de variáveis (MFA), saídas consolidadas em lote, correção de multiplicidade entre associações com a família de testes definida e desempenho aceitável.

ETAPA 10. Exemplos agronômicos
Exemplos reproduzíveis, com os dados do pacote, de adoção de tecnologia por agricultores, práticas de manejo do solo, extensão rural e tipologias de agricultores, cada um com interpretação, tabelas de contribuição e figuras estáticas e dinâmicas, com e sem bootstrap.

ETAPA 11. Harmonização e qualidade
1. Alinhe argumentos comuns (idioma, paleta, exportação, texto alternativo, relatório) e o fluxo com os pacotes irmãos, sem duplicar métodos.
2. Testes numéricos contra ca, FactoMineR e GDAtools em conjuntos conhecidos, mais simulações para cobertura das regiões bootstrap e recuperação de estrutura.
3. Documentação roxygen2 completa, vignettes em português e inglês (as 15 existentes revisadas), NEWS.md, pkgdown e R CMD check sem erros e sem warnings. Mantenha a API existente. Mudanças incompatíveis exigem aviso de depreciação.
4. Pacotes em Suggests devem gerar mensagem clara quando ausentes.
5. Em textos, mensagens, documentação e vignettes, não use travessões. Títulos de documentos e vignettes não devem usar dois pontos.

SKILLS
Use todos os skills científicos relevantes disponíveis. Se algum não existir, diga isso e faça a tarefa equivalente manualmente.

FORMATO DA ENTREGA
1. Relatório de auditoria com resultados reais de R CMD check e dos testes.
2. Quadro de lacunas, técnicas consideradas e referências verificadas.
3. Plano de implementação priorizado, com estimativa de esforço.
4. Código alterado ou criado (patches ou arquivos completos), testes e documentação.
5. Exemplos reproduzíveis de CA e MCA com interpretação, tabelas de contribuição e figuras estáticas e dinâmicas, com e sem bootstrap.
6. Lista do que foi validado e do que depende da minha conferência.

Se alguma decisão técnica for ambígua, escolha a opção mais defensável, justifique em uma frase e siga em frente, sem parar para pedir confirmação.
```

## Extensões acordadas na revisão de dezembro

| Subfase | Escopo |
|---|---|
| 09A | CA/MCA moderna e muitas variáveis |
| 09B | Qualidade das respostas |
| 09C | Escalas Likert e confiabilidade |
| 09D | Análise fatorial ordinal e invariância |
| 09E | TRI, Rasch e DIF |
| 09F | Classes latentes |
| 09G | Regressão para respostas e integração com pacotes irmãos |
| 09H | Imputação múltipla e não resposta |
| 09I | Amostras pequenas e esparsidade |
| 09J | Amostras não probabilísticas |
| 09K | Respostas abertas |
| 09L | Redes e dimensionalidade |
| 09M | Preferências e escolhas |
| 09N | Questionários longitudinais |
| 09O | Predição e validação sem vazamento |
| 09P | Simulação e equivalência |

Não substituir estimandos silenciosamente. Motores novos opcionais, testes e documentação obrigatórios; sem afirmar validação dinâmica até execução local.


## Sequenciamento consolidado 02A

A matriz `IMPLEMENTATION_MATRIX_02A.csv` é a especificação operacional das etapas 03 a 11. A sequência original 09A a 09P foi mantida, com salvaguardas de CA/MCA antecipadas às etapas 03 e 05 e proteção da ausência estrutural antecipada à 03B0. As tarefas de validação acompanham cada implementação; 09P é a síntese de simulações, não a primeira validação. Prioridades e esforço são estimativas qualitativas, não horas contratadas. Nenhuma dependência nova obrigatória nesta fase. Métodos experimentais de divergência phi ficam fora do escopo obrigatório da próxima versão estável até evidência de utilidade e equivalência. Próxima subfase 03A.
