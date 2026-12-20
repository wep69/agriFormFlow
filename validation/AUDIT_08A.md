# Subfase 08A | Gráficos interativos e Shiny

Versão 0.2.0.9017. Base cumulativa 0.2.0.9016 (07B). Nenhum motor numérico anterior alterado.

## Entregas

- `form_plot_interactive()` usa dados das figuras estáticas de CA e MCA, com mapas plotly e filtros de pontos por contribuição, cos² e raridade. Filtros não alteram ajuste, massas, inércias ou denominadores. Figuras não cartesianas especiais não são prometidas.
- Tooltips dos mapas incluem coordenadas, papéis, contribuição, cos² e sinalização de raridade quando disponíveis. Métricas indefinidas são apresentadas como indisponíveis. Regiões nativas usam caminhos de elipses já calculados. Figuras de incerteza exibem estimativa, limites percentis, contagem válida; rankings exibem frequência Top N e contagens válidas. Os intervalos não são recalculados e não têm cobertura calibrada.
- A vista 3D usa as coordenadas de categorias da MCA indicadora ordinária não ponderada, eixos 1:3 e a avaliação de adequação 07B. O limite padrão de 10% é descritivo e configurável. `interactive=FALSE` disponibiliza pares estáticos, inclusive quando o critério não é atendido. Não há 3D para CA nem outras variantes da MCA.
- `form_export_html()` usa `htmlwidgets::saveWidget(selfcontained=TRUE)` e Pandoc local. Não existe fallback para dependências remotas. O arquivo final é copiado apenas após a geração em diretório temporário. Os dados exibidos são incorporados ao HTML.
- Nova aba Interactive / Bootstrap de `run_form_app()`: escolha de eixos e nuvens, idioma, gráficos pontuais ou de bootstrap, filtros, execução de bootstrap sob demanda, bloqueio de resultados desatualizados e exportação HTML, PNG 600 dpi e tabelas HTML. O ajuste permanece compartilhado com a aba CA / MCA. Shiny continua opcional; sem plotly há modo estático com ggplot2. A execução da reamostragem é síncrona e limitada a 20–1999 réplicas na interface. A API direta mantém seus limites anteriores.
- Adaptação da vinheta v13, duas páginas Rd, catálogo pkgdown, capacidades e NEWS. `htmlwidgets` foi acrescentado em Suggests, sem novas dependências obrigatórias.

## Validação realizada

Onze verificações estáticas aprovadas, registradas em STATIC_CHECKS_08A.csv. Nove novos blocos testthat preparados. O verificador de delimitadores é lexical e não é um parser R. O ambiente não possui R; nenhuma execução R, compilação de vinhetas, renderização plotly, exportação real ou teste de navegador foi realizada. O script `tools/validate_interactive_08A.R` fornece roteiro de verificação local, sem alegar aprovação antecipada.

## Decisões e limites

Os controles dinâmicos de limiares, eixos e seleção de bootstrap ficam no Shiny; o HTML exportado oferece hover, zoom, rotação 3D e legenda, sem refazer o ajuste ou o bootstrap. Para alterar limiares em HTML independente, gerar novo arquivo. Os demais gráficos usam conversão ggplotly, que pode requerer ajustes visuais locais. Idioma dos gráficos e tabelas é configurável; os controles Shiny permanecem predominantemente em inglês. Os IDs originais dos indivíduos são ocultados por padrão nos mapas, mas coordenadas e categorias não garantem anonimização. Diagnósticos individuais interativos exigem autorização explícita; as tabelas do aplicativo excluem linhas individuais. Os limites e contratos anteriores de reamostragem ponderada permanecem. Não há teste de cobertura nesta subfase. A adequação do 3D é descritiva.

## Documentação de motores

- https://cran.r-project.org/web/packages/plotly/refman/plotly.html
- https://rdrr.io/cran/htmlwidgets/man/saveWidget.html

## Próxima subfase

09A: desempenho para questionários extensos, centenas de categorias, matrizes esparsas, análises em lote, blocos temáticos e correção de multiplicidade.
