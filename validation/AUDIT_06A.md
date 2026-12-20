# agriFormFlow | Subfase 06A

Versão 0.2.0.9014. Base cumulativa: 0.2.0.9013 (05C).

## Objetivo e resultados

Foram acrescentadas `form_table()` e `form_export_table()`. A primeira coleta tabelas de objetos CA/MCA, diagnósticos, inércia corrigida, descrição nativa de dimensões, bootstrap nativo de coordenadas, bootstrap de métricas, permutação e associação. O retorno contém `raw`, `display`, `captions`, `notes` e `metadata`. Filtros do diagnóstico armazenado são preservados. É possível selecionar tabelas e colunas. Tabelas de indivíduos MCA exigem permissão explícita. A inércia corrigida somente é solicitada para MCA ordinária elegível; os denominadores são registrados separadamente. As contribuições em frações não são convertidas em porcentagens silenciosamente.

A segunda função exporta HTML autocontido, fragmentos LaTeX UTF-8, DOCX com tabelas editáveis via officer e XLSX via openxlsx. Valores finitos são escritos como números no Excel, sujeitos ao limite de precisão do formato; valores não finitos tornam-se ausentes. A apresentação no Excel segue o separador decimal do aplicativo; o separador configurado afeta as demais apresentações. Valores muito pequenos são exibidos em notação científica, em vez de zero por arredondamento. Os dados não são modificados. Notas ficam em seção ao final ou em uma planilha Notes. A seleção de colunas permite reduzir a largura; não há garantia de ajuste automático em páginas de artigos. O código não compila o fragmento LaTeX. O HTML e o LaTeX escapam caracteres especiais. Exportação recusa sobrescrita sem autorização explícita.

Foi acrescentada compatibilidade de `form_report(extras=...)` com um objeto de tabelas. Relatórios existentes mantêm seu comportamento. Os metadados dos diagnósticos CA/MCA registram o motor, os filtros, os eixos e o tipo de geometria, conforme disponível. O objeto de efeito de associação passou a registrar a semente. Não foi alterado o cálculo de estimadores. O nível do intervalo de razão de chances de Fisher no código anterior é 95% independentemente do nível bootstrap de V de Cramér; a nota distingue os níveis. Valores de p normais por célula são omitidos na nova interface se a tabela for ponderada ou fracionária.

## Verificação

Dez verificações estáticas aprovadas, registradas em STATIC_CHECKS_06A.csv. Dez blocos testthat novos foram escritos, mas não executados. R não está instalado. O balanço de delimitadores não é um parser R. Não houve exportação real em R, inspeção visual de DOCX/XLSX, compilação LaTeX ou renderização de vinhetas. A revisão foi baseada em código e contratos públicos. A API passou de 59 para 61 exports, com 15 vinhetas preservadas. officer e openxlsx foram adicionados somente em Suggests. Os resultados não foram publicados nem enviados ao GitHub.

## Referências técnicas verificadas

- officer, documentação de body_add_table: https://search.r-project.org/CRAN/refmans/officer/html/body_add_table.html
- openxlsx, vinheta Formatting: https://cran.r-project.org/web/packages/openxlsx/vignettes/Formatting.html

## Limitações e decisões

A interface usa títulos e notas gerais bilíngues; identificadores técnicos, conteúdo dos níveis e mensagens originais são preservados. As notas de metadados não constituem tradução integral dos identificadores e textos técnicos. Motores externos que fornecem objetos brutos de regiões ou descrição dimensional sem tabela padronizada não são convertidos automaticamente. O pacote não reestima os intervalos; preserva-os como armazenados. A conversão da inércia exige a geometria ordinária e, quando solicitada, uma SVD adicional. A seleção de ranking não exclui observações do ajuste. Não foi usado agente independente ou skill científico personalizado indisponível.

Próxima subfase: 07A, figuras estáticas de CA, mapas, scree e contribuições; seguir a mesma separação entre dados analíticos e apresentação.
