# agriFormFlow 0.2.0.9023 | Subfase 09F

## Escopo

Análise de classes latentes nominal e regressão concomitante pelo motor opcional `poLCA`. Preserva as 85 funções anteriores, os núcleos numéricos de CA, MCA, psicometria e agrupamento, e as 15 vinhetas. O código novo não foi executado em R neste ambiente (executável ausente).

## Implementações e decisões

- `form_lca()`: recodificação explícita de fatores, caracteres e lógicos em inteiros consecutivos iniciados em 1; mapeamento de categorias; proteção das ausências e categorias passivas via cópia mascarada. Por padrão, incompletude é erro. A alternativa explícita `missing="complete"` define a amostra de casos completos e registra as posições originais. Covariáveis numéricas finitas ou categóricas, sem rank deficiente.
- Cada inicialização utiliza `poLCA(..., nrep=1)` para registrar log-verossimilhança, iterações, reinício interno, advertências e erros. Seleção do maior valor entre as soluções consideradas convergentes pelo critério conservador de número de iterações. Uma solução não convergente com valor superior é sinalizada. Não há prova de máximo global. A rotina interna pode repetir tentativas; o limite de iterações é por tentativa do motor, não um limite de tempo global. Verificar particularmente as regressões com quase separação.
- `form_lca_compare()`: amostra comum e conjunto de covariáveis fixo. A classe única é a referência de independência sem regressão. AIC e BIC do motor; SABIC = -2 log L + p log((n+2)/24). Entropia relativa = 1 + soma(p_ik log p_ik)/(n log K), indefinida para K=1. Não há escolha automática. São registrados tamanhos de classe, frequência do melhor máximo, parâmetros de fronteira e falhas. O número de parâmetros inferior ao tamanho amostral e a contagem de graus de liberdade são salvaguardas, não garantias de identificação.
- `form_lca_diagnostics()`: discrepância de Pearson bivariada baseada em E_ab = n soma_k(pi_k P(a|k) P(b|k)), com pi_k igual à média posterior na amostra. Para regressão, esse cálculo integra sobre a distribuição empírica das covariáveis por meio das proporções médias posteriores, aproximadamente iguais às médias a priori ajustadas na convergência. A discrepância é descritiva, sem p-valor calibrado. Pares acima do orçamento de células são registrados como indisponíveis.
- `form_lca_boot()`: bootstrap independente por respondente, número de classes fixado, sem covariáveis, 2 a 7 classes. O alinhamento minimiza a soma das distâncias quadráticas entre perfis (peso igual por item), com busca exata e registro da diferença entre o melhor e o segundo melhor alinhamento. Intervalos percentis apenas quando pelo menos duas réplicas e a fração configurada de sucessos são atingidas (80% por padrão). Réplicas com categorias ausentes, ausência de convergência, maior verossimilhança não convergente ou probabilidade nula de um padrão original são registradas como falha. Alinhamentos quase empatados são sinalizados e permanecem nos resumos; verificar sensibilidade. ARI compara classificações modais na amostra original, não validação externa. Execução serial.
- `form_lca_typology()`: comparação de partições alinhadas explicitamente às linhas originais, inclusive Ward e k-means em coordenadas MCA. ARI e tabelas cruzadas são descritivos. Não certifica concordância de identidades ou independência da avaliação.
- `form_plot_lca()`: perfis, critérios, proporções, discrepâncias e intervalos. Integração com `form_table()`, `form_report()` e interpretação bilíngue. Saídas individuais por tabela exigem opt-in; os objetos ajustados ainda armazenam dados individuais e não devem ser compartilhados sem avaliação de privacidade. Os rótulos técnicos de tabelas são preservados. Vinheta v10 ampliada com exemplo simulado, não executado.

## Validação efetiva

- 9 verificações independentes de referência em Python, todas aprovadas (`MATH_CHECKS_09F.csv`): probabilidades, marginais, entropia, alinhamento, ARI, independência e SABIC.
- 10 verificações estáticas aprovadas (`STATIC_CHECKS_09F.csv`): retenção de arquivos, API anterior, núcleos numéricos, balanceamento de delimitadores (não um parser R), documentação, versão, dependência opcional e registros S3.
- 10 blocos testthat novos preparados, não executados. Necessários: testes contra poLCA, teste de regressão, equivalência da solução de classe única, bootstrap, preservação de semente, renderização de figuras e compilação da vinheta. A execução local de `R CMD check` permanece pendente.

## Limitações

Não implementados: modelos com pesos amostrais complexos, dependência entre respondentes, modelos de transição latente, ajuste ordinal específico, bootstrap de regressão de classes, BLRT, testes de independência local calibrados e procedimentos de três etapas corrigidos pela incerteza de classificação. O limite de sete classes no bootstrap foi escolhido por custo da busca combinatória. A calibração para amostras pequenas será tratada na 09I. Não há validação empírica de cobertura de intervalos ou seleção do número de classes. O skill científico personalizado não está disponível como recurso executável no ambiente, tendo sido aplicadas as verificações diretamente.

## Referências verificadas

Linzer, D. A.; Lewis, J. B. (2011). poLCA: An R Package for Polytomous Variable Latent Class Analysis. Journal of Statistical Software, 42(10), 1-29. https://doi.org/10.18637/jss.v042.i10

Weller et al. (2020). Latent Class Analysis: A Guide to Best Practice. https://doi.org/10.1177/0095798420930932

Label Switching in Latent Class Analysis: Accuracy of Classification, Parameter Estimates, and Confidence Intervals (2024). https://doi.org/10.1080/10705511.2023.2213842

Contrato do motor: https://cran.r-project.org/web/packages/poLCA/refman/poLCA.html ; fonte consultada: https://rdrr.io/cran/poLCA/src/R/poLCA.R

## Próxima subfase

09G: regressão para respostas de formulários (binária, multinomial e ordinal, chances proporcionais, redução de viés, probabilidades preditas e integração com delineamentos e pacotes irmãos).
