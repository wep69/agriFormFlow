# agriFormFlow 0.2.0.9009 | Subfase 03E

## Escopo

Base cumulativa: ZIP 0.2.0.9008 da subfase 03D. Inércias ajustadas, dimensionalidade, escalonamento ordinal e curvatura. Não foram alterados os estimadores de CA ou MCA ordinária. Foram acrescentadas três funções públicas.

## Implementação e decisões

- `mca_inertia(x, target=80)`: calcula o espectro completo da matriz indicadora ativa por SVD dos resíduos padronizados. A inércia indicadora é (J-Q)/Q; a inércia de Burt é a soma dos quadrados dos autovalores indicadores. O numerador ajustado é [Q/(Q-1)*(lambda-1/Q)]² para lambda > 1/Q. Benzécri divide pela soma dos numeradores e Greenacre divide pela inércia média dos blocos fora da diagonal de Burt, Q/(Q-1)*(sum(lambda²)-(J-Q)/Q²). O limite numérico absoluto de 1e-12 trata denominadores quase nulos como indefinidos. Não se renormalizam os percentuais de Greenacre. Não são modificadas as coordenadas do ajuste original. A tabela compara os eixos retidos com todos os eixos possíveis, incluindo zeros numéricos. O alvo acumulado é descritivo e configurável, não uma regra universal. Se não alcançável, retorna NA.
- As correções ordinárias são restritas a MCA indicadora, Burt e ajustada, sem pesos nem categorias passivas. Variáveis suplementares ficam fora da matriz ativa. JCA, MCA específica e MCA ordenada são excluídas explicitamente. A SVD adicional é uma operação diagnóstica, não outro motor de ajuste. Ela usa matriz indicadora densa; custo de memória será tratado na subfase 09A.
- `form_arch()`: regressão ponderada descritiva do segundo eixo escolhido no primeiro, comparando R² linear e quadrático. Pesos são massas ativas ou pesos descritivos dos respondentes. Exclui suplementares, não produz valores de p, não prova unidimensionalidade e não realiza detrending. Exige pelo menos cinco valores distintos no primeiro eixo. JCA e CA de subconjunto estão bloqueadas. Os eixos podem sofrer reflexão; interpretar R² e não o sinal isolado do coeficiente.
- `form_catpca()`: adaptador opcional `Gifi::princals`, com nível ordinal para fatores ordenados, nominal para fatores sem ordem e métrico para variáveis numéricas explicitamente selecionadas. Retém quantificações, escores, autovalores da correlação transformada, medidas de discriminação e diagnóstico do limite de iterações. Não equivale à MCA ordenada. Rejeita valores ausentes, blocos semanticamente protegidos, categorias passivas, constantes e delineamentos amostrais. Não substitui o motor em caso de erro. A convergência e a compatibilidade de saída serão verificadas localmente. Gifi entra apenas em Suggests.
- `mca_ordered()` mantém a restrição a fatores ordenados com pelo menos três níveis; conserva o mapa de categorias, metadados do motor e dimensionalidade, e verifica a forma da tabela de inércia devolvida pelo motor. Não converte inércia ordenada em inércia indicadora ordinária.

## Fontes metodológicas consultadas

- SAS/STAT CORRESP, seção MCA Adjusted Inertias: https://support.sas.com/documentation/onlinedoc/statug/66103/HTML/default/statug_corresp_details13.htm
- Greenacre, M. (2017). Correspondence Analysis in Practice, 3rd ed. CRC Press.
- Gifi, manual PRINCALS: https://rdrr.io/cran/Gifi/man/princals.html e código https://rdrr.io/cran/Gifi/src/R/princals.R
- MCAvariants, documentação: https://cran.r-project.org/web/packages/MCAvariants/refman/MCAvariants.html
- Discussão sobre efeito de arco em dados unidimensionais: https://www.sciencedirect.com/science/article/abs/pii/S0167947308004441

## Validação

Nove verificações independentes das fórmulas em Python foram executadas, com aprovação. O script e a saída constam em validation. Oito blocos testthat foram preparados, incluindo casos exatos, equivalência com FactoMineR, invariância ao número de dimensões retidas e contrato Gifi. R não está instalado neste ambiente; nenhum teste R, R CMD check ou compilação de vinheta foi executado. As verificações estáticas não certificam execução nem compatibilidade numérica do código R. Não foram iniciados agentes independentes; a revisão foi conduzida diretamente.

## Próxima subfase

04A: interpretação científica determinística, bilíngue, de contribuições, qualidade de representação, inércias ajustadas, esparsidade e efeito de ferradura. Integrar `interpret()`, `report_text()` e `form_report()` sem confundir geometria com inferência confirmatória. A integração automática dos novos diagnósticos aos relatórios fica para 04A e a visualização scree para a etapa 07.
