# agriFormFlow | Subfase 07B

Versão 0.2.0.9016. Base: ZIP cumulativo 0.2.0.9015, subfase 07A.

## Implementações

`form_plot_mca()` oferece 15 tipos canônicos (mais o alias map): mapas de categorias, indivíduos e variáveis; painéis de pares; scree; contribuição; cos2; cos2_heatmap; eta2; v_test; regiões; incerteza; ranking; arch; compare. São utilizados os diagnósticos já disponíveis, sem alterações ao núcleo de CA/MCA, aos estimadores ou à reamostragem. As figuras são objetos ggplot2, exportáveis pelo `form_export_figure()` existente. Textos bilíngues e separadores decimais são aplicados à apresentação, não aos valores armazenados. `autoplot_form()` passa a encaminhar os objetos MCA atuais, bootstrap nativo de MCA e bootstrap de métricas de MCA ao novo módulo; o despacho legado e os métodos ordenado e entre classes permanecem preservados. A seleção inválida de eixos em objetos atuais agora gera erro explícito, em vez de descartar eixos silenciosamente.

## Decisões e limites

- Espectros indicador, Burt, Benzécri e Greenacre utilizam `mca_inertia()` e só são oferecidos quando seu contrato é satisfeito. JCA não recebe percentuais nem contribuições artificiais. A comparação entre variantes usa os mesmos dados e variáveis ativas, com painéis de percentuais específicos de cada método, não uma escala comum de ajuste.
- Mapas de variáveis usam η², não coordenadas fatoriais. Mapas fatoriais têm escala física igual. Os filtros atuam nos rótulos sem modificar a nuvem. Categorias raras recebem símbolos próprios; passivas sem coordenadas não são desenhadas.
- Grupos de respondentes podem receber elipses de dispersão baseadas na covariância, para pesos iguais. Grupos singulares ou com menos de três pontos são omitidos das elipses e contados na legenda; os pontos permanecem. Essas regiões não são intervalos de confiança. Identificadores originais são opt-in; pseudônimos nos dados gráficos não garantem anonimização de coordenadas nem do objeto R serializado.
- As regiões bootstrap usam as réplicas e alinhamentos armazenados pelo motor nativo; as métricas e frequências de ranking usam as saídas da subfase 05C. Não há promessa de cobertura calibrada. Métodos externos de regiões, pesos complexos e intervalos por respondente não foram estendidos aqui.
- Painéis de dois a seis eixos, com todos os pares, constituem a alternativa estática. O atributo `form_3d_assessment` registra um critério descritivo: MCA indicadora ordinária sem pesos, três eixos retidos e fração da inércia no terceiro eixo maior ou igual a 0,10 (configurável). Não constitui teste nem autorização automática para produzir 3D. O renderizador 3D fica pendente de etapa interativa.
- Não foram produzidas figuras R efetivas nem alteradas as figuras compiladas anteriores. A vinheta foi ampliada com exemplos não executados. As linhas de base vdiffr precisam ser inspecionadas e aprovadas no PC local. A comparação com CAbiplot, herdada da 07A, continua pendente.

## Verificação realizada

7/7 verificações independentes em Python/NumPy (fórmulas de elipses, η², preservação de pares, referências e denominadores). 11/11 verificações estáticas, incluindo arquivos preservados, API, delimitadores (não equivalem a um parser R), dependências e documentação. Foram preparados 12 blocos testthat, incluindo um bloco vdiffr opt-in. Nenhum foi executado: R e Rscript indisponíveis. Não se certifica a instalação, renderização, correção em runtime ou R CMD check. Não houve nova pesquisa bibliográfica nesta subfase: foram reutilizados os contratos e a fundamentação das etapas anteriores.

## Validação local

Instalar a versão candidata em biblioteca isolada e executar `tools/run_full_tests.R`, `tools/validate_visual_mca_07B.R`, `tools/install_and_render_vignettes.R` e `R CMD check`. Inspecionar figuras em PDF/PNG/SVG antes de aprovar os snapshots com `AFF_REVIEW_MCA_SNAPSHOTS=1`. As expectativas específicas encontram-se em `tests/testthat/test-mca-plots-07B.R`.

## Próxima subfase

08A: gráficos interativos HTML, filtros dinâmicos e expansão do aplicativo Shiny; avaliação do renderizador 3D sob critérios objetivos.
