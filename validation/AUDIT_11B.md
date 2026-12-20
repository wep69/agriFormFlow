# agriFormFlow 0.2.0.9037 | Subfase 11B

## Objetivo e entregas

Atualização dos guias de referência rápida e infográficos para a API de desenvolvimento consolidada em 11A. O índice foi derivado dos 145 exports do NAMESPACE, dos títulos Rd e do inventário de exemplos de 11A. Os títulos em inglês preservam a finalidade descrita na ajuda; as descrições em português foram revisadas para consulta rápida. As famílias foram reorganizadas em 19 grupos, com uma página inicial para seleção de métodos e preparação dos exemplos.

| Material | Quantidade |
|---|---:|
| Guias PDF vetoriais (A4, inglês e português) | 2 × 20 páginas |
| Guias HTML offline, responsivos, com navegação | 2 |
| Infográficos SVG de páginas completas | 40 |
| Infográficos PNG de páginas completas a 300 dpi | 40 |
| Páginas de seleção em PNG a 600 dpi | 2 |
| Famílias metodológicas com fluxo, exemplo e alerta | 19 |
| Expressões matemáticas distintas, renderizadas nos dois idiomas | 10 |
| Funções no índice bilíngue | 145 |
| Chamadas à API em exemplos de famílias | 53 |

## Decisões editoriais e metodológicas

- Cada família inclui finalidades, fluxo de análise, um exemplo baseado nas interfaces existentes, nota de interpretação e referência às vinhetas. A página 1 contém o código de preparação de dados sintéticos do pacote. Não há resultados de pesquisas de campo.
- Fórmulas: qui-quadrado de Pearson, inércia da AC ordinária, ESS de Kish, variância total de Rubin, TF-IDF, correlação parcial gaussiana, probabilidade logística, disposição a pagar, cenário de Markov e escore de Brier. As expressões foram compostas com MathText, incorporadas como vetores no PDF e SVG, com legenda para os símbolos principais. As definições e limites acompanham o conteúdo; não foram calculadas novas estimativas estatísticas.
- PDF pesquisável, com marcadores por família; HTML sem dependência de serviços externos; SVG com contornos vetoriais para preservação tipográfica; PNG para uso em materiais didáticos. O CSV fornece o índice por função e a vinheta com exemplo. Os arquivos atuais estão em `cheatsheets/current/`.
- Os dois PDFs históricos de 10 páginas foram mantidos byte a byte, no local original, e identificados como históricos no novo README. Não devem ser usados como referência completa da API atual.
- A geração utiliza Python, ReportLab, Matplotlib, svglib, PyMuPDF e fontes DejaVu instaladas localmente. O conteúdo JSON e o script de regeneração estão incluídos. As fontes não são distribuídas separadamente. Nenhuma dependência R foi introduzida.

## Validação efetivamente executada

As 15 verificações estáticas de `verify_static_11B.py` passaram. Foi verificada a integridade do manifesto anterior, a preservação de todos os arquivos anteriores, a correspondência dos 145 nomes do índice ao NAMESPACE, as referências às 15 vinhetas, as 53 chamadas de exemplo quanto aos argumentos identificados lexicalmente, o número de páginas, marcadores e texto extraível dos PDFs, limites de texto, ausência de imagens raster incorporadas aos PDFs, a validade XML dos SVG, dimensões/resolução PNG e links locais dos HTML. A inspeção visual das montagens das 40 páginas renderizadas e de páginas detalhadas confirmou a estrutura legível e sem cortes aparentes. A auditoria visual não equivale a uma revisão tipográfica exaustiva de todos os caracteres em todos os arquivos. O primeiro teste de geração identificou a necessidade de chaves na expressão de Rubin em MathText; a sintaxe foi corrigida e ambas as versões foram regeneradas.

Nenhum arquivo R, Rd, vinheta, teste, base sintética ou PDF histórico anterior foi modificado. Entre os arquivos preexistentes, somente DESCRIPTION (versão), NEWS e README mudaram. Não foram executados exemplos R, motores opcionais, testes testthat ou R CMD check, pois R e Rscript não estão disponíveis neste ambiente. Os guias não substituem a ajuda das funções, a fundamentação das vinhetas ou a revisão científica. As skills personalizadas de estatística, equações e documentação não estavam disponíveis como ferramentas executáveis; foram utilizados os recursos locais de geração e auditoria.

## Próxima subfase proposta: 11C

Consolidação da documentação de distribuição e da rotina de validação local: inventário dos artefatos, compilação e verificação das vinhetas em HTML/PDF no PC local, integração com pkgdown, verificação de links e saídas, roteiro unificado de testes e R CMD check, e preparação da versão candidata. A validação dinâmica permanece explicitamente pendente.
