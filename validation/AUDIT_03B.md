# Subfase 03B Geometria e contratos da MCA

Versão 0.2.0.9005. Base cumulativa 03A. Escopo estático e matemático independente; R e motores R não foram executados.

## Decisões

- Entrada: nomes de variáveis exclusivos e existentes, pelo menos duas ativas, níveis observados, dados completos, dimensões positivas inteiras. Não se imputam ou colapsam categorias. Valores ausentes e níveis não utilizados exigem decisão explícita.
- Pesos: positivos, finitos, um por respondente. Somente MCA específica e entre classes usam pesos fornecidos; outros motores recusam pesos. Metadados de desenho não são descartados silenciosamente. Geometria ponderada não equivale a inferência por delineamento complexo.
- Categorias: mapa de variável, nível, rótulo original, rótulo GDAtools e papel. Exclusão de passivas por índice no GDAtools; rejeição de rótulos inexistentes ou ambíguos. Suplementares não têm contribuição ativa.
- MCA indicadora e Burt: preservar o espectro do motor e limitar coordenadas retidas ao posto da indicadora centrada e aos eixos positivos. O espectro de Burt é o quadrado do espectro indicador na MCA ordinária.
- Ajustada: preservar inércia e diagnósticos específicos do motor. A geometria ajustada não deve ser interpretada como indicadora; a revisão completa de denominadores, Benzécri e Greenacre é 03E.
- JCA: manter ajuste global retornado por ca e objeto original. Percentual por eixo e métricas padronizadas de contribuição/cos2 ficam NA, pois a inércia descontada não é diretamente comparável. Não inferir resultados por fórmulas da MCA ordinária.
- Subconjuntos passivos de ca: bloqueio explícito temporário. Na fonte pública consultada, a geometria do subconjunto indicador é recalculada sem atualização inequívoca do espectro de referência. Não substituímos o método; o usuário pode solicitar específica quando apropriado. JCA com suplementares e combinações passivas/suplementares também bloqueadas. MCA específica permanece disponível.
- MCA ordenada: preservar ordem, rejeitar ausências, passivas e desenho sem suporte, conferir dimensão das coordenadas; manter restrição para variáveis binárias. Validação completa do mapeamento posicional das categorias e inércia ordenada fica em 03E.
- Reamostragem: proteções contra perda de pesos, passivas, suplementares e troca implícita de método. Correções de semente, alinhamento, IC, replicações por desenho e convergência ficam em 05B/05C. Não se certifica a inferência atual. A descrição nativa de eixos ponderados fica bloqueada até implementação adequada.

## Fontes consultadas

- ca, código de mjca: https://rdrr.io/cran/ca/src/R/mjca.r
- ca, documentação: https://cran.r-universe.dev/ca/doc/manual.html
- GDAtools, speMCA: https://rdrr.io/cran/GDAtools/src/R/speMCA.R
- GDAtools, bcMCA: https://rdrr.io/cran/GDAtools/src/R/bcMCA.R
- MCAvariants, documentação: https://search.r-project.org/CRAN/refmans/MCAvariants/html/MCAvariants.html
- MCAvariants, código: https://rdrr.io/cran/MCAvariants/src/R/MCAvariants.R

Documentação pública pode representar revisões distintas do código instalado no PC. Contratos devem ser confirmados na execução local.

## Validação

- Sete invariantes NumPy em dados sintéticos, ver `NUMPY_REFERENCE_03B.txt`. Não executam código R.
- Dez blocos novos em `tests/testthat/test-mca-contracts-03B.R`: validação de entrada, FactoMineR, Burt, suplementares, específica ponderada, JCA, adaptadores, posto e metadados. Não executados.
- NAMESPACE preservado byte a byte, nenhuma dependência adicionada. Ver manifesto cumulativo.
- Pendentes: teste local completo, R CMD check, equivalências numéricas e compilação de vinhetas. Arquivos PDF antigos não recompilados nesta etapa.

## Próxima subfase

03B0: proteção de ausências estruturais e semânticas antes da imputação (missMDA), conforme matriz 02A. Em seguida, 03C, contribuições CA e cos2.
