# agriFormFlow 0.2.0.9033

## Subfase 09P. Simulação e validação metodológica integrada

A versão 0.2.0.9032 foi utilizada como base cumulativa. Todos os arquivos anteriores permanecem byte a byte idênticos, exceto DESCRIPTION (somente versão) e NEWS.md. Nenhum estimador, função pública, dependência ou vinheta-fonte foi alterado.

Foram preparados 13 cenários ADEMP, cada qual com três tamanhos amostrais, para testar CA/MCA sob independência e associação, esparsidade, incerteza das contribuições e autovalores, recuperação de fatores ordinais e classes latentes, regressão logística com redução de viés e predição de alta dimensionalidade. A implementação do estudo reutiliza form_power_simulation(), com estimandos e geradores conhecidos, dados compartilhados entre métodos por réplica, registro de falhas, intervalos de Monte Carlo e denominadores específicos. As comparações de motores preservam a escala do estimando. O protocolo e as configurações estão em PROTOCOL_09P.md. Sete novos blocos testthat incluem comparações com ca, FactoMineR e GDAtools.

### Resultados independentes efetivamente executados

A simulação em Python, NumPy e SciPy utilizou semente 20261217, 400 réplicas externas por combinação de cenário e tamanho, 199 internas quando necessário, nível 95% e limiar de 80% de réplicas internas válidas. Não utilizou o pacote R. Para a tabela multinomial associada, o primeiro autovalor populacional foi 0,605576; a contribuição populacional da linha rara em seu próprio cenário foi 0,036769. Os intervalos percentis apresentaram:

| N | Cobertura do primeiro autovalor | Intervalos válidos/400 | Cobertura da contribuição rara | Intervalos válidos/400 |
|---:|---:|---:|---:|---:|
| 40 | 86,50% | 400 | 75,61% | 82 |
| 120 | 91,75% | 400 | 97,07% | 273 |
| 400 | 94,00% | 400 | 94,24% | 399 |

A cobertura é condicional aos intervalos elegíveis. A cobertura aparentemente elevada em N=120 no cenário raro não implica qualidade global: 127 de 400 amostras não produziram intervalo elegível. Sob independência, a rejeição do teste condicional foi 5,50%, 5,00% e 3,50% nos três N, respectivamente; as taxas de Pearson foram 6,00%, 3,75% e 5,00%. A incerteza de Monte Carlo consta na tabela CSV. A associação forte usada no cenário alternativo não estabelece poder para associações fracas. Os 18 resumos e o código integral estão em REFERENCE_SIMULATION_09P.csv e reference_simulation_09P.py. A política de avisos do runner R é mais conservadora, de modo que não se deve esperar taxas numericamente idênticas às do piloto Python. O piloto sugere cautela com intervalos percentis em N pequeno e categorias raras; não valida sua cobertura para todos os métodos.

### Validação e limites

- 11 verificações matemáticas de referência efetivamente aprovadas, incluindo identidades populacionais MCA/Burt e teste exato de Fisher.
- 12 verificações estáticas aprovadas: manifesto anterior conferido, preservação integral da API e código R, documentação e cenários, dentre outras. A checagem de delimitadores não equivale ao parser R.
- 7 novos blocos testthat escritos, não executados. Os três novos scripts R também não foram executados. R e Rscript não estão disponíveis.
- O piloto Python não executa psicometria, LCA, Firth ou predição do pacote. Os cenários respectivos aguardam execução no PC local. Não são atribuídos resultados a eles.
- A opção smoke usa B=5 apenas para testar a infraestrutura. A opção full utiliza B=2000 e 999 réplicas internas e pode exigir recursos elevados. Os padrões escolhidos são prospectivos e configuráveis pela edição do protocolo, não uma garantia de precisão universal.
- A auditoria de símbolos de 01B não cobre todos os motores acrescentados posteriormente. A validação dos contratos recentes exige os testes por módulo; todos os testes, compilação e R CMD check permanecem pendentes. Nenhuma alegação de liberação CRAN.

### Execução local

Após instalar a versão atual e os motores opcionais necessários, a partir da raiz do pacote:

```sh
R CMD INSTALL .
Rscript tools/run_validation_09P.R --out=validation/local_smoke_09P
Rscript tools/validate_methodology_09P.R --full --scenario=ca_association --out=validation/ca_association_full
```

O runner registra os códigos de saída dos testes, auditoria de motores e simulações. Não instala dependências automaticamente. Os resultados das simulações ficam em diretório novo, com configurações, versões, resumo, registros por réplica e sessão. O protocolo detalha como interpretar códigos de saída, falhas e cobertura. Os scripts e as verificações matemáticas são excluídos do tarball CRAN pela configuração já existente de .Rbuildignore para tools e validation, mas preservados no ZIP de desenvolvimento.

Próxima subfase 10A: aplicações agronômicas reproduzíveis e exemplos integrados, com dados do pacote e simulações identificadas, tabelas, figuras, interpretação e comparação com/sem bootstrap.
