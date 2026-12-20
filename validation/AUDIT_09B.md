# Subfase 09B | Qualidade das respostas

Versão 0.2.0.9019, base cumulativa 0.2.0.9018 (09A).

## Implementação

`form_response_quality()` exige blocos de itens com âncoras comuns, ordem original de apresentação e níveis legítimos explicitamente declarados. Calcula o comprimento máximo de uma sequência consecutiva de respostas iguais (Longstring), sua proporção entre itens observados, desvio-padrão amostral intraindividual (IRV), IRV dividido pela amplitude da escala de códigos, proporção de extremos e proporção de concordância bruta, quando as âncoras correspondentes forem declaradas. A ausência interrompe a sequência. A codificação equidistante é descritiva e não supõe que o traço latente seja intervalar. O número mínimo de itens observados é configurável (padrão 3); métricas insuficientes são NA. Piso e teto são registrados por item, com denominador observado e contagens.

O tempo é fornecido em segundos, com limite inferior explícito, sem inferir tempos a partir de carimbos de data. A identificação de duplicidades considera todos os registros completos iguais nas colunas escolhidas, sem usar nomes de respondentes, e inclui todos os membros do grupo duplicado. Não compara registros parcialmente ausentes. Duplicidade de respostas não confirma duplicidade de pessoas. `form_response_style()` reutiliza as métricas descritivas sem sinalização por limiar. Concordância bruta e extremos não identificam aquiescência independente do conteúdo ou do traço latente. Não recodificar itens invertidos antes desses diagnósticos de estilo.

`form_consistency()` aceita regras explícitas que devolvem TRUE para violação, FALSE para não violação e NA para não avaliado. O pesquisador define elegibilidade e saltos condicionais. Erros de regras interrompem a avaliação. O mapa de ausências semânticas e as categorias passivas são respeitados em uma cópia de trabalho. Os dados e metadados originais não são alterados. Os limiares de triagem não possuem valores padrão. O número de sinais não é uma pontuação probabilística e sinais correlacionados não constituem evidências independentes. Os resultados são descritivos da amostra, sem ponderação ou inferência populacional.

`form_quality_sensitivity()` executa um callback para os dados completos e um subconjunto escolhido explicitamente pelo pesquisador, com razão documentada. Preserva mapa de ausências, dicionário atualizado e trilha de auditoria de objetos de formulário, rejeitando delineamentos amostrais anexados. O callback deve controlar sua própria aleatoriedade. Não há exclusão automática nem certificação de validade da amostra após a triagem.

As tabelas e relatórios bilíngues disponibilizam contagens e denominadores agregados; as tabelas por respondente exigem `include_individuals=TRUE`. O objeto R contém posições individuais, portanto deve ser tratado como dado potencialmente identificável. Não há garantia de anonimização. Quatro funções públicas, quatro manuais Rd, duas extensões de interpretação S3, revisão da vinheta v02, do README, NEWS, estado da arte, catálogo pkgdown, tabela e relatório. Sem novas dependências; preservação dos motores anteriores.

## Verificação efetiva

Oito verificações aritméticas independentes em Python aprovadas (MATH_CHECKS_09B.csv). Onze verificações estáticas aprovadas (STATIC_CHECKS_09B.csv), incluindo preservação das 68 exportações anteriores, 15 vinhetas e código numérico anterior. Delimitadores equilibrados não equivalem a parsing R. Dez blocos testthat foram preparados, mas não executados. Não há R disponível neste ambiente. Nenhum skill científico personalizado executável foi utilizado; análise direta e verificação independente. Não foram realizadas simulações de sensibilidade/especificidade nem calibração dos limiares, comparação numérica com careless, person-fit, modelos de estilo latente ou validação em formulários reais. A execução R, testes, R CMD check e renderização ficam para o PC local.

## Referências verificadas

Ward, M. K.; Meade, A. W. (2023). Dealing with careless responding in survey data: prevention, identification, and recommended best practices. Annual Review of Psychology, 74, 577-596. https://doi.org/10.1146/annurev-psych-040422-045007

Careless responding detection revisited: Accuracy of direct and indirect measures (2024). https://pmc.ncbi.nlm.nih.gov/articles/PMC11525390/.

## Próxima subfase

09C: escalas Likert e confiabilidade, correlações policóricas e tetracóricas, ômega, diagnósticos de itens, intervalos e proteção contra interpretações inadequadas de confiabilidade.
