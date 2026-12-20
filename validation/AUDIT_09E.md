# agriFormFlow 0.2.0.9022 | Subfase 09E

## Escopo

TRI por adaptadores opcionais do mirt: Rasch e PCM (identificação pela inclinação fixa e variância latente livre), 1PL, 2PL, 3PL, GRM e GPCM. A TRI multidimensional exploratória admite 2PL, GRM e GPCM. EM para até duas dimensões e QMCEM explicitamente selecionável; não há substituição de motor. A codificação ordinal exige fatores ordenados ou níveis declarados, com reversão explícita. As ausências semânticas são mascaradas antes da seleção dos casos completos. Não há imputação ou exclusão automática de itens.

## Diagnósticos e apresentação

- Parâmetros do motor, distribuição latente, contagens de categorias, convergência e registro de advertências. A triagem de convergência e finitude não certifica admissibilidade; SE opcional permanece no objeto do motor.
- S-X2 com ajuste na família planejada; Q3 e Q3 centrado entre pares únicos, sem limiar universal; ajuste global C2 quando calculável. Falhas de cada diagnóstico são registradas.
- EAP/MAP condicionais à calibração, com medida de incerteza do motor. A posição completa não é o identificador original. As tabelas individuais exigem autorização; os objetos ajustados não são anonimizados.
- Curvas de probabilidade de categorias, informação de item e do instrumento em uma dimensão; exportação pela função gráfica existente. Sem bandas de confiança.
- DIF conjunto para 2PL e GRM, por razão de verossimilhança entre modelo com âncoras e cada modelo que também restringe um candidato. Grupo de referência e âncoras explícitos, médias e variâncias focais livres, família de testes planejada. Não distingue DIF uniforme/não uniforme; não há purificação automática, avaliação de magnitude ou prova de viés.
- Integração bilíngue com interpret, form_table e form_report, documentação Rd e vinheta v11. mirt é a única nova dependência opcional.

## Validação real

10 verificações estáticas aprovadas (incluindo balanceamento de delimitadores, não análise sintática R); sete verificações algébricas independentes em Python aprovadas. Dez blocos testthat foram escritos, mas não executados. A verificação algébrica não testa os adaptadores nem a cobertura. R não encontrado no PATH. R CMD check, equivalência numérica, simulação de recuperação, calibração da inferência, renderização e compilação de vinhetas são pendências locais.

## Decisões e limites

Casos completos e respondentes independentes. Não há delineamento complexo, modelo multigrupo multidimensional, curvas multidimensionais, avaliação de ajuste individual por person-fit nem calibração para amostras pequenas. A exigência computacional de mais casos completos que itens não é recomendação de tamanho amostral. 3PL e soluções multidimensionais podem exigir grande informação amostral. Incerteza dos escores é condicional, sem propagação da calibração dos itens. Interpretação de DIF depende da adequação das âncoras e regularidade da inferência assintótica. O exemplo é simulado e marcado como não executado.

## Fontes consultadas

Chalmers RP (2012). mirt: A Multidimensional Item Response Theory Package for the R Environment. JSS 48(6). https://doi.org/10.18637/jss.v048.i06

Documentação pública do motor: https://philchalmers.github.io/mirt/reference/mirt.html ; https://philchalmers.github.io/mirt/reference/itemfit.html ; https://philchalmers.github.io/mirt/reference/fscores.html ; https://philchalmers.github.io/mirt/reference/extract.mirt.html ; https://philchalmers.github.io/mirt/articles/tutorial-04-dif.html .

Próxima subfase: 09F, classes latentes e tipologias probabilísticas.
