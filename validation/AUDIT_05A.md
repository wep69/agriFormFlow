# agriFormFlow | Subfase 05A

Versão 0.2.0.9011. Base cumulativa 04A (0.2.0.9010).

## Alterações e critérios

- `ca_permute()` respeita `nd` explícito ou o pedido do ajuste, preserva o motor do ajuste, mantém o espectro de referência completo em `full_observed_eigen`, gera tabelas condicionadas às duas margens e testa autovalores ordenados sob independência global. Correção Monte Carlo (b+1)/(B+1), tolerância numérica para empates, Holm para a família de eixos. Não é teste sequencial de dimensionalidade. Falha de qualquer réplica invalida a publicação dos valores de p; o log permanece disponível.
- `ca_stability()` distingue bootstrap total (novo ajuste) e parcial (perfis reamostrados projetados nos eixos fixos da referência). O parcial omite incerteza de estimação dos eixos; não produz autovalores reamostrados. Quatro esquemas disponíveis: multinomial global, Poisson, multinomial com linhas fixas, multinomial com colunas fixas. Exigem contagens independentes e delineamento compatível.
- Alinhamento por reflexão dos eixos ordenados (padrão) ou Procrustes ortogonal conjunto de linhas e colunas, com massas de referência. Uma matriz ortogonal por réplica é registrada. Procrustes não conserva interpretação por eixo próprio da réplica; os autovalores ordenados ficam separados. Eixos próximos, cruzamentos de autovalores e corte de subespaço exigem cautela; não há emparelhamento ótimo de eixos individuais nesta versão.
- As coordenadas podem ter mais de dois eixos. As elipses nativas representam dispersão aproximada nos dois primeiros; não são regiões com cobertura demonstrada. Os intervalos percentis e demais resumos são condicionais ao sucesso das réplicas. Abaixo de `min_success` (0,8 por decisão conservadora e configurável), os resumos são omitidos, não as réplicas. Margens nulas e posto insuficiente são registrados como falhas. Não há exclusão de categorias na referência além das margens nulas já documentadas.
- Semente fixa preserva estado e tipo de RNG do chamador; `seed=NULL` utiliza o fluxo corrente. A função por réplica foi isolada, mas execução paralela não foi implementada, para ser validada juntamente com a infraestrutura 05C.
- `cabootcrs` recebe `crpercent`, `lastaxis`, `maxrearrange`, `resampledistn` e `multinomialtype`; mantém Poisson como padrão histórico externo e multinomial no nativo. Aceita níveis 90, 95 ou 99% para valores críticos bootstrap. O objeto externo é preservado sem simular contagens de sucesso; `min_success` não se aplica ao motor externo. O alinhamento do motor externo não equivale ao nativo. Consulta à documentação oficial: https://search.r-project.org/CRAN/refmans/cabootcrs/html/cabootcrs.html (16/12/2026).
- Tabelas ponderadas com proveniência `agri_assoc_table` são bloqueadas na reamostragem ordinária inclusive após `ca_fit()`. Matrizes simples não têm proveniência; cabe ao usuário garantir que representem contagens independentes. Ajustes antigos sem metadados devem ser refeitos antes de inferência. CA suplementar e de subconjuntos permanecem bloqueadas para reamostragem. Delineamentos complexos e incerteza das contribuições ficam para 05C.

## Validação

R não localizado no PATH. Foram preparados 10 blocos testthat, ainda não executados. O script NumPy independente verificou nove propriedades matemáticas; não executa o código R. O script estático verifica API, arquivos e delimitação léxica, não substitui o parser de R. A documentação Rd foi sincronizada manualmente; roxygen2, compilação de vinhetas, equivalência e R CMD check ficam para o PC local. Não houve alteração de dependências.

## Próxima subfase

05B: correção do bootstrap e permutação da MCA, preservando motor, variante, categorias ativas/passivas, pesos e contrato de delineamento; alinhamento e registro de falhas; revisão de GDAtools e cabootcrs.
