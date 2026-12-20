# agriFormFlow 0.2.0.9036 | Subfase 11A

## Escopo

Auditoria documental da versão 0.2.0.9035 (10B), com preservação dos algoritmos, dados, testes e dependências. Foram examinados os 15 arquivos Rmd, os 145 símbolos exportados, as assinaturas públicas, a cobertura da ajuda Rd e os registros bibliográficos. Nenhum resultado novo de ajuste estatístico é apresentado.

## Resultados efetivos

| Indicador | Antes | Depois |
|---|---:|---:|
| Funções com chamada em bloco de código de vinheta | 131 | 145 |
| Funções com seção de exemplos em Rd | 67 | 80 |
| Funções sem exemplo Rd, mas com encaminhamento à vinheta | não auditado | 65 |
| Vinhetas Rmd | 15 | 15 |
| Registros BibTeX | 21 | 38 |

A numeração de títulos principais foi corrigida nas 15 vinhetas, mantendo o conteúdo anterior, exceto ajustes pontuais de documentação. Foram acrescentados exemplos para 14 funções sem chamada em bloco de código de vinheta, 13 exemplos Rd e 78 encaminhamentos a vinhetas na ajuda. Os comentários roxygen correspondentes foram atualizados. O código R não pertencente aos comentários roxygen permaneceu idêntico ao da versão anterior. A verificação lexical encontrou correspondência dos nomes e ordem dos argumentos formais entre as 145 assinaturas públicas e as seções usage Rd; nenhuma chamada identificada nas vinhetas apresentou nome de argumento desconhecido ou excesso de argumentos em relação à assinatura sem reticências. Essa comparação não avalia tipos de objetos, escopo, associação completa entre argumentos, valores default ou comportamento dinâmico.

O inventário registra 12.172 linhas, aproximadamente 53.972 palavras de prosa (contagem por espaços, sem blocos de código), 438 blocos R, 90 explicitamente marcados eval=FALSE e 693 ocorrências de chamadas de funções públicas. A v12 é a mais extensa, com 1.725 linhas e 66 blocos. Foram mantidos os apêndices avançados e inseridos títulos de separação temática. O guia de leitura bilíngue evita a necessidade de ler todas as vinhetas em sequência. Não se afirma que as 15 vinhetas estejam integralmente traduzidas.

## Bibliografia e equações

Foram incorporados 17 registros metodológicos com metadados centrais e DOI conferidos em fontes externas, entre eles MICE, SEM, TRI, LCA, redes, EGA, inferência não probabilística, modelos de escolha, GEE, validação cruzada e simulação. Cinco registros anteriores foram conferidos quanto aos metadados centrais; 16 registros legados foram preservados e ainda requerem conferência externa individual. A atualização da referência GDAtools usa a versão 2.3.1 do CRAN, sem alteração de sua chave histórica. A referência survey segue a citação oficial do pacote. O arquivo `BIBLIOGRAPHY_AUDIT_11A.csv` discrimina fontes, DOI disponíveis e escopo de verificação; não certifica metadados completos de volume, páginas ou edições em todos os registros. As 38 chaves são únicas e usadas no conjunto das vinhetas; não foram identificadas chaves não resolvidas. Não se declara auditoria exaustiva de toda a literatura citada informalmente nos arquivos históricos.

Três equações em delimitadores LaTeX de display foram padronizadas em delimitadores de matemática Markdown, preservando seu conteúdo. Pandoc 3.1.11.1 converteu as 15 fontes em HTML temporário com citeproc e MathML, sem executar R: 22 elementos MathML, 107 ocorrências de entradas bibliográficas nas páginas e zero avisos reportados. Essa conversão não equivale à compilação knitr, nem certifica a apresentação visual das figuras geradas em R.

## Validação e próximos passos

As 14 verificações estáticas registradas em `STATIC_CHECKS_11A.csv` passaram. Uma falha inicial do próprio verificador (função form_capabilities sem argumentos) foi corrigida e os testes foram repetidos. O verificador de nomes e chamadas é lexical, não um parser R. A matriz por função, inventário das vinhetas, registro bibliográfico e resultados Pandoc permitem rastrear a auditoria. Todos os arquivos anteriores foram preservados, salvo revisões de documentação, comentários roxygen, DESCRIPTION e NEWS. Não houve novas dependências nem alteração de NAMESPACE. Os testes e os dados sintéticos anteriores foram preservados byte a byte.

R está indisponível neste ambiente. As skills científicas personalizadas não foram executadas como ferramentas. A revisão foi realizada diretamente. A ajuda Rd, os exemplos, os motores estatísticos e as 15 vinhetas ainda precisam passar por análise sintática e compilação em R. Os PDFs históricos de cheatsheets permanecem inalterados, sem certificação de cobertura da API atualizada.

Para reproduzir a auditoria estática:

```sh
python validation/verify_static_11A.py /caminho/agriFormFlow_0.2.0.9035_10B_source.zip
```

Para validação no PC local:

```sh
Rscript tools/validate_documentation_11A.R
Rscript tools/install_and_render_vignettes.R
```

A próxima subfase sugerida é 11B: atualização dos infográficos e guias rápidos, consolidação documental e preparação de artefatos de distribuição, mantendo a compilação e validação final em R para o PC local.
