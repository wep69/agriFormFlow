# Auditoria da subfase 11C

**Candidata:** agriFormFlow 0.2.0.9038. Base: ZIP 11B, versão 0.2.0.9037.

## Entregas e verificações reais

- 20/20 verificações estáticas aprovadas (`STATIC_CHECKS_11C.csv`). O ZIP anterior e os hashes de seu manifesto foram verificados. Todos os arquivos anteriores continuam presentes. Os arquivos de código estatístico em `R/`, os dados, os testes, os Rd, o NAMESPACE, `inst/` e os guias anteriores permanecem idênticos byte a byte.
- 145 funções públicas, 19 famílias metodológicas no pkgdown, além de um grupo para método S3 documentado e outro para cinco bases de exemplo. O YAML das configurações e workflows foi analisado localmente com PyYAML. Não houve build do site pkgdown nem execução de CI.
- 7 Imports (pacotes distribuídos com R), 77 Suggests e R >= 4.2.0. `pkgload` foi acrescentado como dependência opcional por ser usado pelo validador de testes. A disponibilidade das versões e a instalação em R 4.2.0 não foram demonstradas; alguns motores podem exigir R posterior. A instalação explícita de dependências é separada do runner.
- 314 pares pacote/símbolo identificados por busca lexical de chamadas `::` em código R, distribuídos em 66 pacotes. Nenhum pacote identificado nessa busca ficou sem declaração. A presença de símbolos, assinaturas e contratos exige execução do validador local; a busca não captura chamadas dinâmicas ou todos os usos indiretos.
- 353 ocorrências de `test_that()` em 43 arquivos de teste. São contagens estáticas, não testes aprovados. O runner integra os testes e os scripts anteriores, incluindo 13 cenários de simulação, exemplos agronômicos, testes visuais, HTML e site. O perfil padrão usa simulação curta; `--full-simulation` aciona a calibração mais extensa. O runner nunca aprova automaticamente a release.
- 15 fontes Rmd, 15 prévias estáticas HTML e 22 elementos MathML gerados com Pandoc sem avisos. Essas prévias são identificadas como não executadas, não constituindo a saída de knitr. As alterações nos Rmd são editoriais, com atualização das instruções de validação na v14; seis títulos perderam os dois pontos. As referências antigas não conferidas na 11A continuam pendentes.
- Guias PDF bilíngues de 20 páginas cada, dois guias HTML, 40 SVG, 40 PNG de 300 dpi e dois fluxogramas de 600 dpi preservados. Os PDFs históricos também foram mantidos. A versão inscrita nos guias é a revisão 11B, cuja API permanece igual à candidata.
- O `.Rbuildignore` foi ampliado para excluir materiais de desenvolvimento, saída de site e arquivos de check; os diretórios essenciais foram preservados. O tarball CRAN ainda precisa ser criado e inspecionado pelo R.

## Execução local

Veja `release/VALIDACAO_LOCAL_11C.md`. O runner prepara uma cópia de trabalho, biblioteca isolada, logs, tarball e resultados fora da árvore original. `--smoke` é uma triagem reduzida; o modo padrão solicita check completo e todos os Suggests. A simulação científica completa tem opção separada. Os códigos de saída distinguem bloqueio/falha (1) e revisão humana ainda necessária (2). O `.cmd` é um launcher para Windows que exige Rscript no PATH; não foi executado neste ambiente. A instalação automática de dependências não faz parte do runner.

## Limitações e decisões

R e Rscript não estão instalados neste ambiente. Não houve `R CMD build`, `R CMD check`, execução dos 353 blocos, validação dos novos scripts pelo interpretador R, compilação knitr, execução nativa no Windows, build pkgdown, validação de navegador ou aprovação científica. Os scripts foram revisados e submetidos somente à análise estática de delimitadores e arquivos. O conjunto é uma candidata de código-fonte, não um binário nem tarball CRAN. As skills científicas personalizadas não foram utilizadas como ferramentas executáveis, conforme indisponibilidade já estabelecida nas subfases anteriores. As pendências metodológicas das subfases anteriores, inclusive integração direta com pacotes irmãos e tradução integral das vinhetas, não foram declaradas concluídas. Consulte `release/PENDENCIAS_11C.csv` e os relatórios históricos.

## Referências operacionais consultadas

- R Core Team. Writing R Extensions. https://cran.r-project.org/doc/manuals/R-exts.html
- CRAN Repository Policy. https://cran.r-project.org/web/packages/policies.html
- pkgdown. Build articles section. https://pkgdown.r-lib.org/reference/build_articles.html

A próxima subfase proposta é 11D, execução local e revisão dos logs, com correções específicas caso sejam identificadas falhas. A aprovação final exige resultados reais.
