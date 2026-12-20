# Validação local da versão candidata agriFormFlow

Versão 0.2.0.9038, subfase 11C. **Não é uma versão certificada.** Nenhum teste R foi executado no ambiente de preparação. O ZIP é uma árvore de código-fonte, não um binário Windows nem um tarball criado por R.

## Windows 11

1. Extraia o ZIP em caminho curto, por exemplo `C:\R\agriFormFlow`. Use uma versão atual do R compatível com os motores. O mínimo declarado do pacote continua 4.2.0, mas os motores opcionais podem exigir R mais recente. Instale Pandoc (por exemplo, via RStudio) e uma distribuição TeX para o manual do check completo. Rtools deve corresponder à versão instalada de R quando forem necessárias dependências compiladas a partir do código-fonte.
2. Abra o terminal na raiz que contém `DESCRIPTION`. Confirme `Rscript --version`. Caso não esteja no PATH, use o caminho completo de `Rscript.exe`. Não é necessário executar como administrador.
3. Faça a inspeção das dependências, sem instalar nada:

```powershell
Rscript --vanilla tools/install_dependencies_11C.R --report-only --all
```

A saída pode indicar falta de pacotes. Para instalar explicitamente as dependências na biblioteca configurada pelo seu R:

```powershell
Rscript --vanilla tools/install_dependencies_11C.R --all
```

O script usa CRAN e rOpenSci R-universe. A disponibilidade de versões e binários depende da plataforma e não foi verificada neste ambiente. Revise `validation/dependency_status_11C.csv` antes de continuar. A opção sem `--all` solicita somente Imports e ferramentas de teste/renderização essenciais.

4. Rode o diagnóstico inicial (opcional) ou a validação completa da candidata:

```powershell
Rscript --vanilla tools/validate_release_11C.R --smoke
Rscript --vanilla tools/validate_release_11C.R
```

Alternativamente, `tools\validate_windows_11C.cmd` chama o mesmo validador a partir da raiz. O modo completo exige todos os Suggests declarados, inclusive os conectores, mas não exige login nem envia dados. Ele constrói o tarball, instala em biblioteca privada do resultado, faz check, testes, verificação de símbolos, simulação curta, estudos de caso, figuras, HTML e site pkgdown local. A simulação curta tem apenas cinco réplicas externas e não demonstra cobertura ou poder. Para a simulação científica de 2.000 réplicas externas e 999 internas quando pertinente, use `--full-simulation` (alto custo). O modo smoke omite a compilação de vinhetas e o manual, os casos avançados, as figuras e o site; não certifica a release. O runner nunca instala dependências automaticamente nem publica o site.

5. Resultados são criados em uma nova pasta irmã da árvore de origem. `--out=C:/R/resultados_11C` permite escolher uma pasta nova cujo diretório pai já existe. A cópia de trabalho, biblioteca, tarball, logs e resultados ficam nessa pasta; a árvore original não é alterada pelo runner. A instalação de dependências, se explicitamente solicitada, é uma etapa separada. Use caminhos curtos e espaço disponível para a cópia, dependências e outputs.

## Critérios de aceitação

- `status.csv` registra OK, FAIL, BLOCKED, NOT_REQUESTED ou REVIEW. Código de saída 1 sinaliza falha ou bloqueio; 2 indica revisão humana necessária, não sucesso certificado.
- Confira `build/agriFormFlow.Rcheck/00check.log` e os logs dos subprocessos. Exija ausência de ERROR/WARNING e avaliação dos NOTE. `Status: OK` não garante validade científica.
- Examine os resultados testthat, inclusive blocos pulados, e os resultados por etapa dos casos sintéticos. Não conte skips como aprovações. Os relatórios de exportações verificam a existência de símbolos, não a compatibilidade de todos os argumentos e retornos.
- Revise os resultados de simulação (viés, RMSE, cobertura, falhas e incerteza de Monte Carlo) à luz do protocolo 09P. A calibração científica exige execução e análise completas.
- Abra os HTML offline e inspecione visualmente figuras, legendas, eixos, equações, exportações e aplicativos Shiny. Execute os fluxos manuais descritos em `results/interactive_validation_08A/MANUAL_CHECKLIST.txt`. Não há aprovação automática de snapshots.
- Confira o site gerado em `work/agriFormFlow/docs/index.html`, a ajuda Rd, a compilação das 15 vinhetas e as eventuais lacunas de referências. Os exemplos `eval=FALSE` não são executados automaticamente pela compilação; os roteiros e testes cobrem parte deles.
- O pacote só poderá ser considerado candidato aprovado após análise dos logs e aprovação explícita. Não enviar ao CRAN com base apenas nesta auditoria estática.

## Comandos manuais equivalentes

Em um diretório de trabalho separado, após instalar dependências e configurar a biblioteca de teste:

```sh
R CMD build agriFormFlow
R CMD check --as-cran agriFormFlow_0.2.0.9038.tar.gz
```

O check sem `--no-manual` exige ambiente TeX funcional. O arquivo `.tar.gz` válido é o produzido pelo R, não o ZIP de distribuição. Veja o manual [Writing R Extensions](https://cran.r-project.org/doc/manuals/R-exts.html) e a [política CRAN](https://cran.r-project.org/web/packages/policies.html).
