# agriFormFlow | Subfase 03D

Versão 0.2.0.9008. Base cumulativa 0.2.0.9007. Data: 16/12/2026.

## Implementação

- `mca_diagnostics()` mantém os quatro primeiros argumentos e as saídas anteriores (`method`, `inertia`, `category_contrib`, `category_cos2`, `passive`). Acrescenta `categories`, `variables`, `individuals`, `variable_contrib`, `eta2`, `v_test`, `individual_contrib`, `individual_cos2`, `rankings` e `metadata`. Os filtros legados continuam em OR; os filtros do ranking de contribuição por categoria são combinados em AND. As tabelas longas permanecem completas.
- O mapa de categorias associa variável, nível, papel e identificador de coordenadas. Categorias passivas têm frequência e média descritiva do grupo, sem coordenada ativa, contribuição, cos2 ou valor-teste. Categorias suplementares têm caracterização descritiva, mas não contribuição ativa.
- A contribuição de cada categoria ativa é a participação de massa vezes coordenada ao quadrado no total do eixo. A massa é a proporção ponderada da categoria dividida pelo número de variáveis ativas Q. A normalização por eixo independe da escala de coordenadas e não usa autovalores ajustados incompatíveis. A contribuição por variável soma apenas as categorias ativas. A referência 1/Q é a média aritmética das contribuições por variável, não um limiar inferencial; variáveis com mais categorias podem ter maior contribuição esperada por razões estruturais.
- Para MCA indicadora e específica, a qualidade é calculada com a distância da nuvem completa. Para a categoria ativa, d² = 1/p − 1; para o indivíduo, d² = soma das parcelas (z − p)²/(Qp) das categorias ativas. Para categoria suplementar indicadora, a distância usa o perfil condicional das categorias ativas. Pontos com distância nula ou representação inconsistente recebem NA, não 100% artificial.
- Para Burt e ajustada, a qualidade das categorias mantém a definição do motor; a soma da qualidade ajustada fica indisponível, pois ca pode truncar a qualidade. As participações dos indivíduos são frações da variação dos escores projetados, não contribuição para a inércia corrigida de Burt ou Greenacre. O cos2 individual não é atribuído a essas variantes. JCA não recebe contribuições ordinárias nem cos2. Os campos do ajuste bruto `mca_fit()` permanecem inalterados; os diagnósticos revisados estão em `mca_diagnostics()`.
- A razão de correlação eta² usa os escores individuais armazenados: a soma ponderada de (média do grupo − média geral)² dividida pela variância ponderada total. Para variáveis com níveis passivos, todas as categorias observadas integram a caracterização descritiva. Não é inferência pelo delineamento amostral.
- Valores-teste: para pesos iguais e n_g < n, v = (média do grupo − média geral)/SD_pop × sqrt[n_g(n−1)/(n−n_g)]. Trata-se de uma padronização da média sob seleção aleatória de grupo, não teste confirmatório para eixos estimados nos mesmos dados. Pesos desiguais e JCA: NA. Não são imputados p-valores. `mca_dimdesc(engine="native")` usa os mesmos resultados; a coluna legada p_value fica NA. O motor GDAtools explicitamente selecionado (ou auto quando compatível) permanece disponível com cautela sobre sua significância exploratória.
- Esparsidade por proporção ponderada (<1% por padrão) ou frequência observada (<5 por padrão). O ranking pode omitir categorias sinalizadas, sem excluir da análise. Indivíduos atípicos são sinalizados por distância centrada no plano selecionado acima do quantil empírico não ponderado de 97,5%; não é teste de outlier. Empates podem reduzir o número sinalizado. Tamanho efetivo de Kish é diagnóstico de dispersão dos pesos, não tamanho efetivo de delineamento complexo.

## Fontes verificadas

- ca, código de `mjca`: https://rdrr.io/cran/ca/src/R/mjca.r (geometria, valores retornados, limitação da qualidade ajustada).
- FactoMineR, código de `MCA`: https://rdrr.io/cran/FactoMineR/src/R/MCA.R (contribuições, eta² e valores-teste).
- GDAtools, código de `speMCA`: https://rdrr.io/cran/GDAtools/src/R/speMCA.R (ponderação, contribuição e eta²).
- GDAtools, tutorial de análise geométrica: https://nicolas-robette.github.io/GDAtools/articles/english/Tutorial_GDA.html.

## Validação

- Dez verificações independentes das fórmulas em NumPy, com dados sintéticos e enumeração exata de grupos. Ver `verify_mca_diagnostics_03D.py` e `NUMPY_REFERENCE_03D.txt`. Não é execução do código R.
- Nove blocos novos de testes testthat, incluindo referências FactoMineR e GDAtools. Não executados. As comparações dependem das versões instaladas e do alinhamento de eixos; a simulação utiliza semente fixa e compara valores-teste em módulo devido à indeterminação do sinal.
- NAMESPACE e dependências preservados. Arquivos Rd atualizados manualmente em conjunto com as fontes roxygen. Compilação e conferência roxygen pendentes.
- O R e Rscript não estão disponíveis. Não foram executados R CMD check, compilação das vinhetas ou testes de motores. A verificação de delimitadores não equivale a parse de R.
- A matriz de indicadores não é reconstruída para reajustar o modelo. A rotina diagnóstica ainda mantém vetores de pertencimento por categoria em memória; escalabilidade para questionários de alta dimensão requer benchmark na etapa 09A.

## Próxima subfase

03E: inércias bruta e ajustada (Benzécri e Greenacre), denominadores, espectro completo, MCA ordinal e escalonamento ótimo, com regras explícitas por método.
