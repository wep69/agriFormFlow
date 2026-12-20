# Relatório técnico 02A do agriFormFlow

Data: 16/12/2026. Versão 0.2.0.9003.

## Escopo

Consolidação da revisão narrativa anterior no arquivo oficial `inst/metadata/STATE_OF_THE_ART.md`, com nova consulta dirigida ao CRAN, manuais HTML e registros bibliográficos. Comparação dos motores principais, documentação de contratos matemáticos e planejamento de implementação. Não foram alterados estimadores nem introduzidas dependências.

## Achados

1. `ca`, FactoMineR, GDAtools, factoextra, cabootcrs e MCAvariants permanecem referências complementares. Não tratar factoextra nem CAbiplot como motores independentes de FactoMineR.
2. CAbiplot 0.1.0, soc.ca 0.8.2, CAvariants e Gifi ampliam a comparação. MCAtools 1.0.0 permanece experimental.
3. Categorias raras podem ocupar posições extremas sem dominar a inércia; distinguir massa, contribuição e qualidade de representação (Greenacre, DOI 10.1890/11-1730.1).
4. Corrigir a geometria e os estimandos de reamostragem antes de ampliar interpretação e visualização. Inércia ajustada deve usar espectro completo e convenções específicas de cada método.
5. nonprobsvy 0.3.0 e nonprobsampling 0.2.0 são candidatos distintos para inferência em amostras não probabilísticas. Nenhum elimina automaticamente o viés de seleção.
6. Psicometria, amostras pequenas, classes latentes, respostas abertas, regressão e imputação múltipla seguem no plano com critérios de aceitação explícitos.

## Entregáveis

- `inst/metadata/STATE_OF_THE_ART.md`: revisão consolidada, comparação de 19 pacotes e critérios de validação.
- `validation/IMPLEMENTATION_MATRIX_02A.csv`: 32 subfases operacionais, com dependências, prioridade, esforço qualitativo e critérios de aceitação.
- `validation/ROADMAP.md`: sequenciamento cumulativo.
- `DESCRIPTION`, `NEWS.md`: versão de desenvolvimento e registro documental.

## Limitações

Revisão narrativa dirigida, não sistemática. Referências e versões herdadas que não foram novamente verificadas estão sinalizadas; todos os metadados antigos de `vignettes/references.bib` ainda requerem auditoria individual. Nenhuma instalação, teste R, compilação de vinheta ou R CMD check foi executado, pois R não está disponível. Não se afirma equivalência numérica nem cobertura inferencial. As propostas novas não constituem funcionalidades já implementadas. Não houve commit remoto.

## Próxima subfase

03A: corrigir a geometria de CA, validação de entradas, posto, eixos retidos e tratamento de opções suplementares incompatíveis, com testes de regressão para execução local.
