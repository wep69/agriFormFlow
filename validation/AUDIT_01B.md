# Subfase 01B | Contratos e compatibilidade

16/12/2026. Base 0.2.0.9001; nova versão de desenvolvimento 0.2.0.9002.

## Resultados estáticos

55 funções públicas com assinatura, arquivo, linha, retorno documentado e menções diretas em testes. 15 sem chamada direta identificada nos arquivos de teste (podem ser cobertas indiretamente). 144 pares pacote/símbolo candidatos por inspeção lexical, inclusive três integrações dinâmicas; a lista não equivale a análise semântica ou garantia de exportação. 40 Suggests e 4 Imports após declarar tools, que é usado em form_import e form_report. Nenhum algoritmo, assinatura pública ou teste existente alterado. A matriz de regressões contém 18 cenários planejados.

## Dependências e contratos prioritários

- MRCV, MCAvariants, limonaid e robotoolbox têm páginas ativas no CRAN. ruODK tem distribuição oficial pelo R-universe do rOpenSci (build listado em 14/12/2026, 1.6.4); não foi localizada página CRAN desse pacote. Manter Additional_repositories nesta versão e avaliar perfil de submissão separado, sem eliminar conectores. A CI já instala ruODK explicitamente. Nenhum pacote opcional foi promovido a Imports.
- `interpret` também é exportado por effectsize; não remover o genérico atual. Usar `agriFormFlow::interpret()` na documentação e testar ambos os sentidos de carregamento. effectsize está listado em Suggests e em capabilities, mas não foi encontrada chamada executável `effectsize::` no R; não confundir disponibilidade com funcionalidade implementada. O mesmo cuidado vale para plotly e demais pacotes sem referência lexical.
- `cabootcrs` documenta `crpercent`, com restrições de níveis para valores críticos bootstrap. As rotas atuais não encaminham o nível e nem a semente; não presumir que o nível registrado seja o empregado. Corrigir na etapa de bootstrap, com teste de equivalência e níveis suportados.
- GDAtools documenta coordenadas, massas, contribuições, cos2, v.test e eta2 no ajuste específico. Verificar unidades, posto retido, nomes de categorias, pesos, suplemento e o tipo de bootstrap; o adaptador específico atualmente não encaminha `supplementary`. O adaptador de bootstrap pode trocar método; bloquear antes da expansão inferencial.
- ODK, Kobo e LimeSurvey possuem funções documentadas; a forma de retorno, credenciais, repetições e erros de API precisam de testes locais/mocks. Nunca executar chamadas externas em testes padrão.
- A inspeção lexical não detecta dependências indiretas, funções dinâmicas arbitrárias ou correspondência de argumentos. O script `tools/audit_engine_contracts.R` testa disponibilidade dos exports e registra versões/formais; não instala bibliotecas, não executa APIs nem comprova equivalência numérica. `--strict` exige todos os motores. Sem R, todos os registros são NOT_RUN.

## Fontes consultadas em 16/12/2026

- https://cran.r-project.org/package=MRCV
- https://cran.r-project.org/package=MCAvariants
- https://cran.r-project.org/package=limonaid
- https://cran.r-project.org/package=robotoolbox
- https://docs.ropensci.org/ruODK/
- https://ropensci.r-universe.dev/builds
- https://easystats.github.io/effectsize/reference/interpret.html
- https://cran.r-universe.dev/GDAtools/doc/manual.html
- https://www.rdocumentation.org/packages/cabootcrs/versions/2.1.0/topics/cabootcrs
- https://docs.ropensci.org/ruODK/reference/odata_submission_get.html
- https://search.r-project.org/CRAN/refmans/limonaid/html/limer_get_responses.html
- https://cran.r-project.org/web/packages/robotoolbox/refman/robotoolbox.html

## Execução local

Na raiz da fonte: `Rscript tools/audit_engine_contracts.R`, depois `Rscript tools/run_full_tests.R`. Para uma instalação com todos os motores, adicionar `--strict` ao primeiro comando. Rodar o check e a renderização de vinhetas conforme plano 01A. Nenhum teste R realizado aqui; validar também o próprio script. Próxima etapa 02A: consolidar a revisão bibliográfica, atualizar metadata e priorizar as técnicas, antes de alterar estimadores.
