# Subfase 10B | Casos agronômicos avançados

Versão 0.2.0.9035, 17/12/2026. Base cumulativa: 0.2.0.9034 (10A).

## Escopo

Foram adicionadas cinco bases analíticas fixas e uma tabela auxiliar de totais, acompanhadas de gerador Python, dicionário bilíngue, carregador R, roteiro com 32 etapas, oito blocos `testthat`, referências numéricas e seis blocos de código na vinheta v12. Os quatro arquivos de dados da 10A permanecem intactos. Os 145 exports, os algoritmos R e as dependências foram preservados.

| Base | Registros | Unidade |
|---|---:|---|
| probability | 360 | propriedade, 18 conglomerados |
| voluntary | 260 | propriedade |
| open_responses | 90 | resposta, 88 não ausentes |
| panel | 372 | propriedade-onda, 100 propriedades |
| choice | 1200 | alternativa-tarefa, 400 tarefas, 100 respondentes |
| population_totals | 3 | totais de estratos |

Os registros não são 2.282 pessoas independentes: há tarefas e medidas repetidas e possível sobreposição entre amostras do mesmo universo artificial. O universo probabilístico é de 720 propriedades; sorteio estratificado de conglomerados sem reposição e censo dentro de cada conglomerado. A correção para população finita usa 12 conglomerados por estrato. As bases não são observações de campo.

## Roteiro local

1. Amostra probabilística: tabela ponderada, Rao-Scott, regressão binária, estimativa da média e erro-padrão do delineamento, ESS de Kish.
2. Participação voluntária: pós-estratificação, raking, DR opcional com `nonprobsvy`. O alvo populacional é conhecido somente por construção. A seleção depende de região e extensão; a pós-estratificação apenas por região não garante remoção do viés residual.
3. Ausências: 41 valores de área mascarados de maneira determinística; diagnóstico, MICE/PMM, Rubin, comparação com casos completos pelo objeto de pooling. Cenários delta opcionais na escala logarítmica, com cenário zero do mesmo modelo normal; não equivale ao PMM. Sem aceite automático de eventos de imputação.
4. Amostras pequenas: triagem e teste exato de Fisher em tabela 2x2 não ponderada.
5. Texto: termos, TF-IDF, coocorrência, CA lexical e LDA; rede interativa opcional.
6. Psicometria: GGM EBICglasso, EGA e bootstrap opcional, com reversão explícita dos dois itens. Não certifica validade ou causalidade.
7. Preferência: delineamento, logit condicional com agrupamento por respondente, WTP e cenário de escolha.
8. Longitudinal: retenção, transições adjacentes, cenário Markov homogêneo, GEE e modelo misto; demonstração de partições por respondente. Sem correção do abandono amostral. Não se interpretam efeitos marginais e condicionais como equivalentes.
9. Predição: logit fixo com avaliação externa, comparação aninhada de logit, Ridge e Random Forest apenas na base de desenvolvimento. Sem seleção de vencedor na amostra externa.

Saídas planejadas: HTML bilíngue, CSV numérico, interpretação textual, PDF vetorial, PNG 600 dpi, índice Markdown e widget opcional. O roteiro evita sobrescrever diretórios, verifica a versão instalada e registra PASS, FAIL, BLOCKED, SKIPPED_DEPENDENCY e NOT_REQUESTED. PASS significa retorno da etapa, não certificação metodológica. Revisar avisos e diagnósticos.

## Referências numéricas efetivamente calculadas

Cálculos independentes com NumPy, SciPy, pandas e scikit-learn nos CSVs fixos. 31 valores em `REFERENCE_AGRONOMY_10B.csv`; 12 verificações em `MATH_CHECKS_10B.txt`.

| Medida | Valor |
|---|---:|
| Média conhecida do universo sintético | 0,41527778 |
| Média ponderada probabilística | 0,44027778 |
| EP do delineamento (variância de totais de conglomerados estratificados com FPC) | 0,02407802 |
| ESS de Kish probabilístico | 332,30769 |
| Média voluntária sem pesos | 0,45000000 |
| Média voluntária pós-estratificada | 0,44536174 |
| Fisher bilateral | 0,01522007 |
| Documentos retidos | 88 |
| Pares longitudinais consecutivos elegíveis | 242 |
| Retenção na quarta onda | 0,93 |
| WTP sintética estimada, BRL/ponto | 84,46764 |
| AUC externa do logit | 0,60587592 |
| Brier binário | 0,24362963 |

A referência para WTP utiliza maximização independente da verossimilhança condicional, não o motor R. O Brier binário difere por um fator de dois da soma dos escores por categoria da rota de regressão 10A. O cálculo do ESS não inclui o efeito integral de estratificação/conglomerados.

## Auditoria e limites

14 verificações estáticas passaram, incluindo regeneração byte a byte dos seis CSVs, integridade do manifesto anterior, nomes de funções públicas, delimitadores e preservação dos arquivos. A verificação de delimitadores não é um parser R. Oito novos blocos de teste R foram preparados, sem execução neste ambiente. R e renderização de vinhetas não estão disponíveis; as saídas gráficas R e o widget não foram gerados. Os exemplos não foram executados com os motores especializados; resultados de raking, DR, MICE, EGA, LDA, GEE, misto e validação aninhada continuam pendentes. A geração é reproduzível com a versão NumPy usada, não se garante identidade entre versões de bibliotecas; os CSVs são os insumos fixos. As skills científicas personalizadas não estavam disponíveis como ferramentas executáveis nesta tarefa; a revisão e auditoria foram efetuadas diretamente.

## Executar localmente

```sh
R CMD INSTALL .
Rscript tools/run_agronomic_10B.R --out=validation/advanced_basic
Rscript tools/run_agronomic_10B.R --bootstrap --sensitivity --interactive --strict --out=validation/advanced_extended
```

Use `--full` para 999 réplicas, `--bootstrap` para 199. O padrão não faz bootstrap. O switch de sensibilidade habilita DR e delta. Dependências opcionais e Pandoc são necessários conforme a etapa. Os testes podem ser executados com `testthat::test_local()` após instalar dependências. Nenhum método novo ou dependência obrigatória foi introduzido.

Próxima etapa sugerida: 11A, consolidação e auditoria pedagógica das vinhetas, referências, documentação de funções e correspondência entre exemplos e API. A validação executável final permanece reservada ao PC local.
