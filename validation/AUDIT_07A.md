# agriFormFlow 0.2.0.9015 | Subfase 07A

Base: agriFormFlow 0.2.0.9014 (06A). Escopo: gráficos estáticos de CA para publicação. Não houve alteração do núcleo numérico de CA/MCA nem da reamostragem.

## Implementações

- `form_plot_ca()`: dez tipos de figura, além do alias `map`, com escalas explícitas, eixos selecionáveis, dados em precisão original, rótulos seletivos, paleta azul/laranja e símbolos distintos por nuvem e papel. Mapas de posto um têm linha de base visual, não uma segunda dimensão.
- Mapas simétricos e assimétricos; biplot de contribuição com coordenadas padrão multiplicadas pela raiz da massa. Suplementares sem massa ativa são omitidos apenas na nuvem escalada por contribuição. Distâncias entre nuvens não são distâncias qui-quadrado.
- Scree com espectro completo e inércia acumulada. Rankings por eixo em barras ou pirulitos; referência média descritiva. Mapa de calor de cos² com NA distinguido de zero. Resíduos de Pearson e participação das células com denominador de referência ou bloco selecionado, sem recálculo indevido das expectativas.
- Elipses de dispersão bootstrap nativas calculadas a partir dos eixos selecionados, condicionadas às réplicas bem-sucedidas. Não representam cobertura calibrada.
- `form_export_figure()`: PDF e SVG vetoriais, PNG e TIFF (LZW) com DPI configurável, padrão 600, proteção de sobrescrita. Texto alternativo disponível no objeto ggplot, não embutido no arquivo. Exportação depende de dispositivos gráficos instalados.
- `autoplot_form()` encaminha CA e estabilidade nativa de CA ao novo módulo. Demais classes preservadas. Seleções explicitamente inválidas de eixos agora geram erro; o padrão com um eixo continua disponível.
- Documentação Rd, NEWS, pkgdown, vinheta v06 e script de validação visual local. `svglite` e `vdiffr` em Suggests; ggplot2 mínimo 3.4.0 para a nova interface. Sem nova dependência obrigatória.

## Referência metodológica

Greenacre, M. (2017). Correspondence Analysis in Practice. 3rd ed. CRC Press. Capítulo 10. A escala de contribuição usa a coordenada padrão multiplicada pela raiz da massa; o quadrado é a contribuição por eixo. Consulta: https://ndl.ethernet.edu.et/bitstream/123456789/32492/1/Michael%20Greenacre_2017.pdf#page=119 (trecho indexado).

## Validação realizada

Oito identidades matemáticas verificadas independentemente em NumPy (ver NUMPY_REFERENCE_07A.txt). Dez verificações estáticas aprovadas (ver STATIC_CHECKS_07A.csv), incluindo integridade do núcleo numérico, API, documentação e delimitadores. As verificações estáticas não são análise sintática R. Dez blocos testthat preparados, nenhum executado. R não está disponível no ambiente. Não houve renderização real de gráficos R, comparação visual nem aceitação de baselines vdiffr.

## Validação local pendente

1. Instalar candidato e dependências opcionais para as figuras desejadas; executar os testes completos e R CMD check.
2. Executar `Rscript tools/validate_visual_ca_07A.R` em diretório gravável; revisar tamanho, rótulos, fontes, contraste, legendas, formatos e resolução. Para snapshots, definir `AFF_REVIEW_CA_SNAPSHOTS=1` e executar os testes em ambiente local, revisar os novos SVG antes de aceitá-los.
3. Conferir dispositivos PDF/SVG/PNG/TIFF e cobertura bootstrap por simulação. O comparador CAbiplot, painéis automáticos de pares de eixos e gráficos 3D não foram implementados. Não há garantia de ausência de sobreposição de rótulos; ggrepel é opcional e pode omitir rótulos.
4. A tradução de nomes de categorias é responsabilidade dos metadados; não são traduzidos automaticamente. Figuras de MCA ficam para 07B. Figuras interativas e Shiny ficam para 08A.

## Próxima subfase

07B: figuras estáticas de MCA, inércia bruta e ajustada, categorias e variáveis, indivíduos com consentimento explícito, contribuições, cos², estabilidade e comparações de eixos.
