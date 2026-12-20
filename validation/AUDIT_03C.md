# Subfase 03C Contribuições e qualidade de representação em CA

Versão 0.2.0.9007. Base cumulativa 03B0 (0.2.0.9006). A alteração é localizada em `ca_diagnostics()` e auxiliares internos, sem modificar `ca_fit()` nem os estimadores ou a API exportada.

## Contrato e definições

- `row_points` e `col_points` incluem massa, distância qui-quadrado ao centro ao quadrado, inércia absoluta do ponto (massa multiplicada por distância ao quadrado), proporção da inércia total do ajuste, inércia capturada e cos2 nos eixos retidos e nos eixos solicitados. A inércia total do ponto usa a distância completa mesmo quando o ajuste retém menos eixos. A contribuição conjunta dos eixos selecionados é a soma das inércias do ponto nesses eixos dividida pela soma dos respectivos autovalores; não é a soma simples de contribuições relativas.
- `row_axes` e `col_axes` incluem posição, contribuição, cos2, lado do eixo, referência de contribuição média e indicadores de massa reduzida. `row_top_axes` e `col_top_axes` classificam pontos ativos por eixo; `*_top_total` classifica por inércia total relativa e `*_top_selected` por contribuição conjunta. O limite `top_n` (10 por padrão) é aplicado após os filtros; empate resolvido pela ordem original. `min_mass`, `min_cos2` e `min_contribution` são frações opcionais; não alteram tabelas completas. A referência 1/K é calculada antes dos filtros para cada nuvem, com K pontos ativos. Não é teste de significância. A marca `sparse_mass` (0,01 por padrão) é arbitrária, configurável e apenas descritiva. As coordenadas podem mudar de sinal e eixos empatados podem girar; não comparar sinais entre ajustes sem alinhamento.
- `cells` mantém todas as células da tabela de referência, com observado, esperado, resíduo de Pearson, componente do qui-quadrado, inércia e fração da inércia de referência. `cell_top_reference` e `cell_top_selected` apresentam as células mais contributivas com ranking. O limite configurável de 5 para frequência esperada é uma sinalização, não uma garantia de adequação assintótica. Não há testes de hipótese novos. Frequências fracionárias ou ponderadas são tratadas descritivamente; frequências inteiras não garantem desenho amostral simples.
- Para subconjuntos, massas e esperados permanecem os da tabela de referência; o bloco selecionado tem seu próprio denominador para `selected_share`. Fora do bloco, esta fração é NA. Não se ajusta uma nova tabela renormalizada. Pontos suplementares não têm massa ou contribuição ativa, mas podem ter coordenadas, distância e cos2. Pontos não projetáveis e métricas indefinidas são NA. Margens excluídas estão em `metadata$excluded`. Posto zero não produz contribuições relativas fictícias. Sem eixos selecionados, métricas capturadas/selecionadas são NA e rankings por eixo são vazios; a inércia total continua disponível quando positiva.
- Os oito campos anteriores de `ca_diagnostics()` mantêm nome e ordem. Os novos argumentos são opcionais. Objetos serializados anteriores ao contrato de geometria 03A, sem massas/status de referência, devem ser reajustados; há erro explícito em vez de reconstrução não verificável. Não foram alteradas dependências. O retorno adicional materializa tabelas longas, cujo custo cresce com o tamanho da tabela e o número de eixos; otimização para tabelas muito grandes fica para 09A.

## Referências consultadas

1. Nenadić O, Greenacre M (2007). Correspondence Analysis in R, with Two- and Three-dimensional Graphics: The ca Package. Journal of Statistical Software, 20(3). https://doi.org/10.18637/jss.v020.i03
2. Manual HTML de `ca`, seção `summary.ca`: https://cran.r-project.org/web/packages/ca/refman/ca.html (consulta em 16/12/2026). O resumo do motor usa milésimos; as novas tabelas usam frações.
3. Documentação HTML de `factoextra`, `get_ca`: https://search.r-project.org/CRAN/refmans/factoextra/html/get_ca.html (consulta em 16/12/2026).

## Validação

O script independente `validation/verify_ca_diagnostics_03C.py` executou oito verificações de fórmulas em NumPy, registradas em `NUMPY_REFERENCE_03C.txt`. Inclui inércia, normalização de contribuições por eixo, ponderação conjunta, cos2, componentes de Pearson, frequências fracionárias, subconjuntos e projeção suplementar. Não executa nem valida sintaticamente código R.

Nove blocos testthat foram preparados em `tests/testthat/test-ca-diagnostics-03C.R`, incluindo equivalência com `ca` e `FactoMineR` (dependências opcionais), estabilidade por truncamento, denominadores, filtros e casos degenerados. Nenhum executado: R e Rscript não estão disponíveis no ambiente. A validação lexical de delimitadores não equivale a parse. Ver `STATIC_CHECKS_03C.csv` e `MANIFEST_03C.csv`. Rd e comentários roxygen foram sincronizados manualmente; a vinheta v06 foi atualizada na fonte, não compilada. Materiais históricos em PDF/HTML não foram atualizados ou certificados. Não se alterou a versão mínima de R (4.2.0).

## Próxima subfase

03D: contribuições por categoria, por variável e por indivíduo na MCA, razão de correlação eta2 e valores-teste, com regras por motor e ponderação. Interpretação determinística bilíngue fica para 04A, e incerteza e estabilidade dos rankings para 05C.
