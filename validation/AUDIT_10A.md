# agriFormFlow 0.2.0.9034 | Subfase 10A

Data: 17/12/2026. Base: 0.2.0.9033 (09P). Escopo: exemplos agronômicos integrados, sem alteração dos algoritmos estatísticos ou da API pública.

## Entregas

Quatro CSVs fixos, exclusivamente sintéticos, com 1.040 registros: 240 agricultores de desenvolvimento, 160 de avaliação independente sob o mesmo mecanismo gerador, 320 respondentes para exploração psicométrica e 320 para confirmação. Os identificadores fictícios são distintos entre bases e removidos antes do ajuste. Dicionário bilíngue, gerador NumPy com sementes explícitas e leitor R que verifica códigos e níveis estão incluídos.

O script `tools/run_agronomic_10A.R` tem 22 etapas nomeadas com registro de dependências indisponíveis, bloqueios, avisos e falhas. Os exemplos abrangem associação entre análise de solo e planejamento da adubação, CA, regressão de adoção, avaliação preditiva e calibração, contrastes descritivos de cenários, MCA, tipologia Ward, LCA e concordância ARI, AFE ordinal, AFC WLSMV e confiabilidade por bloco. A comparação MCA/LCA utiliza os mesmos cinco indicadores, sem duplicar variáveis derivadas ou usar adoção para definir as classes. A estrutura de dois fatores da AFC é pré-especificada e não escolhida com os dados confirmatórios. As duas questões invertidas são recodificadas uma única vez pelos argumentos das funções, sem alterar os CSVs.

O roteiro solicita tabelas HTML e CSVs numéricos, interpretação EN/PT-BR, figuras PNG de 600 dpi e PDF vetorial, relatórios Markdown e, mediante opção, mapas interativos HTML autocontidos. As saídas individuais são desativadas nas tabelas. Os campos técnicos e rótulos dos dados permanecem nos códigos originais. São previstos modos sem bootstrap, 199 e 999 réplicas; no modo completo, a LCA tem custo computacional potencialmente alto. Os relatórios e índices de arquivos são gerados no PC local; não foram pré-renderizados por R aqui. A vinheta v12 recebeu apêndice 10A de cinco blocos não avaliados e manteve o conteúdo prévio integral.

## Verificação independente executada

`tools/reference_agronomic_10A.py` executado com NumPy 2.3.5, SciPy 1.17.0 e statsmodels 0.14.6. Os 35 valores de referência estão em `REFERENCE_AGRONOMY_10A.csv`. Dez asserções foram aprovadas, incluindo dimensões das bases, independência dos identificadores, margens e posto da CA, identidade inércia = qui-quadrado/N, inércia indicadora total, posto e convergência da regressão de referência, limites das probabilidades e presença das categorias declaradas.

| Referência Python, dados sintéticos | Valor |
|---|---:|
| CA: qui-quadrado (4 gl) | 18,051386 |
| CA: p | 0,00120588 |
| CA: frequência esperada mínima | 8,225 |
| CA: inércia total | 0,0752141 |
| V de Cramér corrigido | 0,171714 |
| MCA: primeiro autovalor indicador | 0,478429 |
| Regressão: Brier (soma sobre ambas as categorias) | 0,487259 |
| Regressão: perda logarítmica de avaliação | 0,680935 |
| Regressão: acurácia de avaliação | 0,58125 |
| Diferença média de probabilidade: público versus sem assistência | 0,134485 |
| Alfa bruto, bloco acesso (amostra exploratória) | 0,795800 |
| Alfa bruto, bloco utilidade (amostra exploratória) | 0,761251 |

A acurácia de 58,125% é apenas descritiva e não comprova capacidade preditiva em novas populações. A diferença de probabilidade é uma comparação de cenários, não efeito causal. Os coeficientes de alfa bruto não são alfa policórico nem omega. A figura `REFERENCE_CA_10A.svg` e a versão PNG (3775 x 3430 px, 600 dpi) foram efetivamente geradas em Python e verificadas visualmente; são referências independentes, não resultados de `form_plot_ca()` em R. Os sinais dos eixos de CA são arbitrários. A posição de pontos de nuvens distintas não constitui um coeficiente de associação.

## Validação estática e pendências

13 verificações estáticas aprovadas (incluindo regeneração byte a byte dos quatro CSVs). Seis blocos de testes R foram escritos para conferir a estrutura das bases, a CA, a MCA, a regressão, a confiabilidade e a apresentação bilíngue contra referências independentes. Todos os 145 exports e 15 arquivos de vinhetas foram preservados; somente `DESCRIPTION`, `NEWS.md` e `vignettes/v12-agronomic-case-studies.Rmd` mudaram entre os arquivos anteriores. Nenhuma dependência nova do pacote. R e Rscript não foram encontrados; os delimitadores não substituem o parser R, e nenhum teste R, ajuste R, renderização de vinheta ou exportação R foi executado. AFE/AFC/LCA e bootstrap precisam de confirmação local. A rota básica AFC não solicita os índices opcionais de validade de `semTools`. A escala é hipotética, não validada em campo. A análise não contempla desenho probabilístico, imputação, seleção voluntária ou efeitos causais; os casos prévios da vinheta mantêm seus exemplos próprios. As skills científicas personalizadas solicitadas não constaram da lista de skills acessíveis; foram aplicados diretamente os procedimentos de auditoria, programação, revisão e documentação, sem simular agentes independentes.

## Execução local

Na raiz da fonte extraída, instalar a versão correspondente e executar em terminal:

```sh
R CMD INSTALL .
Rscript tools/run_agronomic_10A.R --out=validation/cases_no_boot
Rscript tools/run_agronomic_10A.R --bootstrap --interactive --out=validation/cases_boot
```

Dependências opcionais são checadas por etapa. `--strict` transforma etapas bloqueadas ou dependências ausentes em erro de execução; `--full` usa 999 réplicas. Não reutilizar diretórios de saída. Consulte `run_status.csv`, `sessionInfo.txt`, `index_en.md` e `index_pt-BR.md` antes de utilizar os resultados. O validador integrado 09P e todos os testes prévios permanecem na fonte.

Próxima subfase proposta: 10B, ampliar os estudos integrados para levantamentos complexos, ausências, respostas abertas e seguimento, com roteiros complementares e revisão didática das vinhetas. A sequência exata deve seguir o plano original se especificar outra divisão.
