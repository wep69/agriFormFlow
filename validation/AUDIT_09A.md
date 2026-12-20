# Subfase 09A | Questionários extensos e desempenho

Versão 0.2.0.9018; base cumulativa 0.2.0.9017 (08A).

## Entregas

- `form_indicator()` constrói a matriz disjuntiva em armazenamento denso ou esparso CSC via Matrix, com mapa de categorias, contagens, densidade, estimativa de alocação e tamanho do objeto. Rejeita ausências, níveis não observados, categorias passivas e delineamentos não suportados. As variáveis são preservadas; não há colapso automático.
- `mca_inertia()` dispõe de rotas de espectro completo por SVD densa ou Gram de menor dimensão. Para indicador Z, proporções p, n respondentes e Q variáveis, o Gram de colunas é D^(-1/2) Z'Z D^(-1/2)/(nQ) - sqrt(p)sqrt(p)'/Q, com D=diag(p). O Gram de linhas é Z D^(-1) Z'/(nQ) - 11'/n. Os autovalores positivos coincidem com os quadrados dos valores singulares da matriz centrada e normalizada. As correções de inércia existentes são mantidas. Auto seleciona a rota esparsa quando n*J > 1 milhão e Matrix está disponível. Não há fallback após falha de motor. O ajuste original de MCA não foi convertido em um ajuste esparso.
- `form_assoc_batch()` retorna tabela longa de pares nominais independentes, famílias declaradas (todos, dentro ou entre blocos), n elegível, V de Cramér corrigido, p bruto, p ajustado, motor e status. A família inclui todos os pares planejados, inclusive falhas. Holm por padrão, BY, BH, Bonferroni ou sem ajuste. Células protegidas são omitidas por par e níveis vazios descartados apenas das tabelas temporárias. Semente local e limites de pares/células. As sinalizações de associação elevada não implicam redundância substantiva. Não se devem testar itens de múltipla resposta como se fossem observações independentes empilhadas. A função assume respondentes independentes, não reconhece automaticamente dependência longitudinal e trata ordinais como nominais.
- MFA: valida grupos nomeados e disjuntos, tipos de variáveis, níveis, valores finitos, ausências e desenho. Mantém bloqueio padrão para blocos mistos; allow_mixed=TRUE permite tipo m do FactoMineR. Sem substituição automática. Adiciona tabela block_summary. A rejeição explícita de dados incompletos evita imputação interna não autorizada, sendo uma mudança de comportamento documentada. Mantém a API anterior e os outros motores intactos.
- Dois novos manuais Rd, dois manuais revisados, catálogo pkgdown, capacidades, NEWS e duas vinhetas revisadas. Matrix em Suggests, sem novas dependências obrigatórias. Compatibilidade de versões de Matrix com R 4.2 deve ser conferida localmente; a versão atual do Matrix requer R >= 4.4.

## Verificação efetiva

Nove verificações matemáticas independentes em Python (SciPy/NumPy), registradas em MATH_CHECKS_09A.csv, e onze verificações estáticas registradas em STATIC_CHECKS_09A.csv. Delimitadores equilibrados não equivalem a parsing R. No cenário sintético n=5000, Q=100, J=1000, a matriz contém 500000 não zeros: 40.000.000 bytes de valores densos contra 6.004.004 bytes nos três arrays CSC em Python, fator 6,66. Não inclui metadados, temporários, Gram ou pico de RSS. Não é benchmark de R. Dez blocos testthat preparados, sem execução. O script tools/benchmark_high_dimensional_09A.R compara construção, espectro, tempo e tamanho de objeto localmente, registra sessionInfo e não possui resultados antecipados.

## Limites

O Gram ainda é denso e quadrático na menor dimensão. Os limites de memória são estimativas de alocação, não medição do pico. A rotina batch é sequencial e o número de testes cresce quadraticamente; não inclui bootstrap em lote, inferência ponderada, psicometria ou inferência multirresposta em blocos. A MFA não preserva distância ordinal dentro de blocos categóricos. A validação dos motores, a execução R, os tempos de execução, as vinhetas e R CMD check ficam pendentes no PC local. Não há R neste ambiente. Nenhum skill científico personalizado executável foi utilizado; inspeção direta e verificação independente.

## Referências consultadas

- Matrix: https://cran.r-project.org/package=Matrix e https://cran.r-project.org/web/packages/Matrix/refman/Matrix.html
- FactoMineR MFA: https://cran.csail.mit.edu/web/packages/FactoMineR/refman/FactoMineR.html
- Ajuste de multiplicidade: https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html

## Próxima subfase

09B: qualidade das respostas, longstring, variabilidade intraindividual, inconsistências semânticas, duplicidades e tempo de resposta, sem exclusão automática.
