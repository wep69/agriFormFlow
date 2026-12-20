# agriFormFlow | Subfase 09I

Versão 0.2.0.9026. Base cumulativa: 0.2.0.9025 (09H).

## Escopo e decisões

Cinco novas funções públicas, sem novas dependências. `form_effective_n()` calcula o tamanho efetivo de Kish após reescalonar os pesos para evitar overflow, mantém zeros no denominador de referência e não estima o efeito total do delineamento. `form_sample_adequacy()` faz triagem descritiva de um bloco declarado, com contagens totais e completas, níveis ausentes, categorias abaixo de um limiar configurável, disponibilidade por par, grupos, pesos e orientações específicas por método. O mapa de ausências é protegido em cópia. Não há aprovação automática de N, nem remoção de casos ou categorias. Os diagnósticos de posto, separação e convergência são responsabilidades dos ajustes especializados; a função de triagem não os estima. A matriz de contagens por par é densa; para blocos muito grandes, selecionar subconjuntos substantivos.

`form_small_exact()` utiliza Fisher condicional exato ou Monte Carlo de margens fixas, sem fallback. O teste pressupõe unidades independentes e contagens inteiras não ponderadas, sem zeros estruturais impostos. A hipótese e a natureza do delineamento devem ser conferidas pelo analista. Para 2 x 2, usa o procedimento exato; para tabelas maiores, Monte Carlo é opção explícita. O intervalo binomial do Monte Carlo é para a probabilidade de excedência e não para a incerteza amostral da associação. O odds ratio exato é a estimativa condicional do motor, não necessariamente o produto cruzado.

`form_power_simulation()` implementa o núcleo serial de uma simulação prospectiva com métodos pareados no mesmo conjunto simulado. O pesquisador declara o gerador, o estimando verdadeiro e as funções de análise. Os fluxos L'Ecuyer-CMRG e subfluxos isolam réplicas e métodos. Os erros e advertências são registrados; advertências impedem o uso da réplica por padrão. O gerador deve entregar dados independentes em cada réplica e os métodos devem fornecer o mesmo estimando. A validade de cada callback é de responsabilidade do usuário. O resultado registra viés, desvio empírico, REQM, cobertura, amplitude média, rejeição, sucesso e recuperação (quando fornecida), com denominadores específicos. Rejeição significa poder sob alternativa, ou erro tipo I sob nula. A medida sucesso-e-rejeição utiliza todas as réplicas, mas fica indisponível se nenhum teste válido existir. Não é estimativa usual de poder. O limiar de sucesso é informativo, não exclui resumos. Taxas recebem intervalos binomiais de 95% referentes à simulação; médias recebem erro Monte Carlo quando estimável. `form_plot_sample()` apresenta esses resultados em gráficos bilíngues. `form_table()` e `form_report()` integram as novas classes; logs individuais de réplicas não entram nas tabelas por padrão. Contagens raras podem revelar informações, portanto requerem revisão antes da divulgação.

## Validação realmente realizada

- Dez verificações matemáticas de referência independentes em Python/NumPy/SciPy, 10 aprovadas (arquivo MATH_CHECKS_09I.txt). Não executam código R.
- Onze verificações estáticas, 11 aprovadas (STATIC_CHECKS_09I.csv), incluindo comparação byte a byte dos núcleos anteriores, API, documentação e delimitadores. A conferência lexical não equivale à análise sintática pelo R.
- Dez blocos `testthat` escritos, não executados. R e Rscript não disponíveis neste ambiente.
- 102 exports anteriores preservados, 107 após esta subfase. 15 vinhetas existentes mantidas, uma atualizada.

## Pendências de validação local e limites

Executar testes, R CMD check, renderização e vinhetas no R local. O script `tools/simulate_small_sample_09I.R` é um cenário ilustrativo de regressão binária, não um estudo concluído. As simulações de recuperação dimensional, TRI, AFC e perfis de classes latentes podem utilizar a interface genérica, porém os geradores e estimandos específicos e a calibração empírica desses motores continuam pendentes. A redução de viés existente é reutilizada, sem novo motor de regularização; inferência bayesiana e seleção penalizada não foram implementadas nesta subfase. O ESS não contempla dependência, estratos, seleção voluntária nem representatividade. Não há inferência para delineamentos complexos no módulo de teste exato. Nenhum mínimo universal de N foi estabelecido. Não foram utilizados agentes independentes nem skills científicos personalizados executáveis; a verificação foi feita com ferramentas disponíveis.

## Referências verificadas

- Morris TP, White IR, Crowther MJ (2019). Using simulation studies to evaluate statistical methods. Statistics in Medicine 38(11), 2074–2102. https://doi.org/10.1002/sim.8086
- R Core Team. Fisher's Exact Test for Count Data. https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html
- AAPOR. Common methods of estimating precision, relatório de grupo de trabalho, seção sobre efeito de ponderação desigual. https://aapor.org/wp-content/uploads/2023/02/Task-Force-Report-FINAL.pdf

## Próxima subfase

09J: inferência em amostras não probabilísticas, incluindo distinção entre adesão voluntária e amostra probabilística, calibração e pós-estratificação, sobreposição, ponderação por propensão com dados de referência, diagnósticos de pesos e análises de sensibilidade. Sem prometer representatividade por simples ponderação.
