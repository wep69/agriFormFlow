# Subfase 03B0 Proteção das ausências estruturais e semânticas

Versão 0.2.0.9006. Base cumulativa 03B. Inspeção estática; nenhum teste R executado.

## Implementações e decisões

- `form_missing()` acumula razões por célula e permite declarar saltos já representados por NA mediante o argumento opcional `structural`, uma lista nomeada de máscaras lógicas completas. Máscaras conflitantes com respostas observadas, nomes desconhecidos ou códigos sobrepostos são rejeitados. Razões anteriores não são apagadas por chamadas subsequentes; uma declaração explícita de salto prevalece sobre um motivo anterior para a mesma célula. A estratégia `missing` agora mantém uma marca genérica para códigos semânticos não estruturais e o motivo original de códigos estruturais reconhecidos; não equivale a autorização para imputar. Esta mudança deliberada de comportamento é documentada no NEWS e na ajuda.
- A preparação conserva colunas adicionais do dicionário e atualiza tipo e número de níveis. Recodificação e colapso não podem alterar células protegidas, eliminar ou introduzir categorias passivas implicitamente. Recodificações que alterem dados com objeto amostral materializado são bloqueadas para evitar divergência entre dados e desenho.
- Mapas novos possuem nomes de linhas e colunas; dimensões e nomes são validados. Mapas antigos sem nomes de linhas são aceitos por posição; não é possível detectar reordenação antiga nem alteração externa que reutilize os mesmos identificadores. Não inferir saltos a partir de NA sem metadados. Regras condicionais devem ser fornecidas pelo pesquisador.
- `form_impute_mca()` verifica bloco, níveis observados, dimensionalidade, linhas inteiramente ausentes e desenho. Rejeita qualquer bloco com células protegidas ou categorias passivas antes do ajuste. Não basta apagar predições estruturais após o ajuste, porque elas já teriam influenciado a geometria. Para dados com saltos, selecione bloco elegível ou delimite a população aplicável explicitamente. Desenhos anexados não são descartados. Não se alteram respostas observadas; apenas NA elegíveis podem ser preenchidos. Mantêm-se classes originais, níveis, mapa e dicionário; registram-se motor, versão, parâmetros, células e histórico. Imputação única não incorpora incerteza inferencial. A escolha conservadora de ncp exige valor menor que o limite superior de posto quando há células a imputar; 0 é suportado pelo motor. Não se implementou ajuste separado por padrão de elegibilidade nem imputação múltipla, previstos em 09H.
- `form_audit()` distingue células protegidas e NA sem motivo registrado; contabiliza apenas combinações observadas de variável e motivo. Células passivas podem ser protegidas sem serem NA. O número de NA não equivale ao número de ausências estruturais.
- `form_multiselect()` trata ausência como desconhecida, não como ausência de seleção. String vazia explicitamente observada representa nenhuma seleção. Caixas de seleção exigem codificação 0/1 ou lógica (mudança documentada; recodifique outros rótulos de forma explícita). Frequências por opção, proporções e coocorrência usam denominadores observados, com `n_observed`, `n_answered` e `pair_n`. Jaccard indefinido permanece NA. A proporção de seleções usa o total observado de seleções, não total de respondentes. MRCV mascara as células protegidas nas variáveis selecionadas antes da seleção de casos completos. Nenhuma alegação de que casos completos eliminem viés de não resposta.

## Referências e compatibilidade

- Manual HTML de missMDA: https://search.r-project.org/CRAN/refmans/missMDA/html/imputeMCA.html
- Fonte pública de imputeMCA: https://rdrr.io/cran/missMDA/src/R/imputeMCA.R
- Josse e Husson (2016), missMDA: https://doi.org/10.18637/jss.v070.i01
- CRAN missMDA: https://cran.r-project.org/package=missMDA (consulta em 16/12/2026; versão 1.23 declara R >= 4.4). O pacote mantém seu requisito R >= 4.2.0 e missMDA opcional; usuários de R mais antigo precisam de versões compatíveis do motor e de suas dependências. Não há instalação automática.

## Validação e pendências

Nove blocos testthat adicionados em `tests/testthat/test-missing-protection-03B0.R`, incluindo testes que não requerem missMDA e testes opcionais para missMDA e survey. Não foram executados. A inspeção de delimitadores é apenas lexical, não equivale a parse em R. NAMESPACE preservado. Ver manifesto SHA-256 e verificações estáticas anexas. Documentação roxygen e Rd sincronizada manualmente; duas vinhetas fonte atualizadas, sem compilação. PDFs e HTML históricos preservados, sem certificação de atualização. As verificações de dependências, funções e R CMD check permanecem para o PC local.

## Próxima subfase

03C: contribuições, massas, inércia e cos² da análise de correspondência simples, incluindo elementos suplementares, contribuições de células e qualidade acumulada nos eixos retidos.
