# Publication tables keep analytical values separate from formatted display.
.aff_table_scalar_notes <- function(x, prefix="") {
  if(is.null(x)) return(paste0(sub("\\.$","",prefix)," = NULL"))
  if(is.list(x)) {
    if(is.null(names(x))) return(character())
    return(unlist(lapply(names(x), function(n) .aff_table_scalar_notes(x[[n]],paste0(prefix,n,"."))),use.names=FALSE))
  }
  if(!is.atomic(x)) return(character())
  if(!length(x)||length(x)>30L) return(paste0(sub("\\.$","",prefix)," = [",length(x)," values; see metadata]"))
  paste0(sub("\\.$","",prefix)," = ",paste(if(is.null(names(x))) as.character(x) else paste0(names(x),"=",as.character(x)),collapse=", "))
}

.aff_table_display <- function(d, digits, decimal_mark) {
  d[] <- lapply(d,function(z) {
    if(!length(z)) return(character())
    if(!is.numeric(z)) return(ifelse(is.na(z),"NA",as.character(z)))
    out <- rep("NA",length(z)); out[is.infinite(z)] <- ifelse(z[is.infinite(z)]>0,"Inf","-Inf")
    ok <- is.finite(z); small <- ok & z!=0 & abs(z)<10^(-digits)
    large <- ok & abs(z)>=1e9; regular <- ok & !small & !large
    out[regular] <- formatC(z[regular],format="f",digits=digits,decimal.mark=decimal_mark)
    out[small|large] <- formatC(z[small|large],format="e",digits=max(1L,digits),decimal.mark=decimal_mark)
    # Counts and dimension/rank indices remain integers when the stored type is integer.
    if(is.integer(z)) out[ok] <- as.character(z[ok])
    out
  })
  d
}

#' Prepare scientific publication tables from existing results
#' @param x Fitted CA or MCA, their diagnostic objects, MCA inertia, dimension
#'  description, metric or coordinate bootstrap, association table/test/effect, a
#'  permutation result, response quality or consistency diagnostics, reliability, EFA,
#'  CFA, invariance or IRT results.
#' @param tables NULL for all available nonprivate tables, or a character vector of
#'  table identifiers.
#' @param language English or Brazilian Portuguese captions and notes.
#' @param digits Number of decimal places for display, from 0 to 12.
#' @param decimal_mark NULL for locale default, or a period or comma.
#' @param top_n Number of entries in each ranking when diagnostics are constructed from
#'  a fit. Stored diagnostics retain their original filters.
#' @param adjusted_inertia Include adjusted inertia for eligible ordinary MCA fits.
#' @param columns Optional named list of column identifiers to retain in selected tables.
#' @param metadata Optional `agri_survey_metadata` object from
#'  [form_survey_metadata()]. When supplied, a `survey_metadata` field/value
#'  table is appended (raw values language-independent; unreported fields
#'  stay `NA`), the rendered [form_metadata_block()] is stored in
#'  `metadata$survey_metadata_block` for footnote use, and completeness and
#'  consistency flags enter the notes. When `NULL` (default) the notes
#'  declare that survey metadata were not reported. `x` itself may be an
#'  `agri_survey_metadata` object.
#' @param include_individuals Explicitly allow respondent-level tables. These may
#'  disclose identities.
#' @return An `agri_form_tables` object with named raw and display data frames,
#'  captions, methodological notes and metadata.
#' @details Numeric values are not rounded in the raw tables. Technical column
#'  identifiers are preserved in both languages. Empty tables are retained; unavailable
#'  values are not replaced by zero. Thresholds are descriptive. No new inferential
#'  model is fitted. Adjusted inertia may require a new SVD of the active indicator
#'  matrix.
#' @export
#' @examples
#' f <- ca_fit(matrix(c(30,10,12,28),2),backend="native")
#' t <- form_table(f,language="pt-BR",digits=3)
#' t$raw$eigen
form_table <- function(x, tables=NULL, language=c("en","pt-BR"), digits=3L,
                       decimal_mark=NULL, top_n=10L, adjusted_inertia=TRUE,
                       include_individuals=FALSE, columns=NULL, metadata=NULL) {
  language <- .aff_language(language); top_n <- .aff_interp_top(top_n)
  tr <- function(en,pt) .aff_tr(language,en,pt)
  if(!is.numeric(digits)||length(digits)!=1L||!is.finite(digits)||digits<0||digits>12||digits!=floor(digits)) .aff_abort("`digits` must be an integer from 0 to 12.")
  if(is.null(decimal_mark)) decimal_mark <- tr(".",",")
  if(!is.character(decimal_mark)||length(decimal_mark)!=1L||is.na(decimal_mark)||!decimal_mark%in%c(".",",")) .aff_abort("Invalid decimal mark.")
  for(flag in list(adjusted_inertia,include_individuals)) if(!is.logical(flag)||length(flag)!=1L||is.na(flag)) .aff_abort("Table flags must be logical scalars.")
  if(inherits(x,"agri_survey_metadata")&&is.null(metadata)) metadata <- x
  if(!is.null(metadata)&&!inherits(metadata,"agri_survey_metadata")) .aff_abort("`metadata` must be created by form_survey_metadata() or be NULL.")
  raw <- list(); captions <- character(); notes <- character(); metadata_list <- list(source_class=class(x)[1L])
  add <- function(id,z,en,pt) {
    if(is.null(z)) return(invisible(NULL))
    if(!is.data.frame(z)) .aff_abort("Invalid stored table: ",id)
    if(!ncol(z)) return(invisible(NULL))
    if(any(!vapply(z,function(v) is.atomic(v)&&is.null(dim(v)),logical(1)))) .aff_abort("Unsupported table column in ",id)
    raw[[id]] <<- z; captions[id] <<- tr(en,pt)
  }
  note <- function(en,pt) notes <<- c(notes,tr(en,pt))
  fit <- NULL
  if(inherits(x,"agri_ca")) {
    metadata_list <- c(metadata_list,list(method="CA",engine=x$backend,n_reference=x$n,survey_table=x$survey_table))
    x <- ca_diagnostics(x,top_n=top_n)
  }
  if(inherits(x,"agri_mca")) {
    fit <- x; metadata_list <- c(metadata_list,list(engine=x$engine,n=nrow(x$data),inertia_type=x$geometry$inertia_type,design_present=x$geometry$design_present))
    x <- mca_diagnostics(x,axes=seq_len(ncol(x$categories$coord)),top_n=top_n)
  }
  if(inherits(x,"agri_ca_diagnostics")) {
    metadata_list$diagnostics <- x$metadata
    add("eigen",x$eigen,"Eigenvalues and inertia (%)","Autovalores e in\u00e9rcia (%)")
    add("row_points",x$row_points,"Row masses and total contributions","Massas e contribui\u00e7\u00f5es totais das linhas")
    add("column_points",x$col_points,"Column masses and total contributions","Massas e contribui\u00e7\u00f5es totais das colunas")
    add("row_axes",x$row_axes,"Row axis contributions and cos\u00b2","Contribui\u00e7\u00f5es e cos\u00b2 das linhas por eixo")
    add("column_axes",x$col_axes,"Column axis contributions and cos\u00b2","Contribui\u00e7\u00f5es e cos\u00b2 das colunas por eixo")
    add("row_rank",x$row_top_axes,"Ranked row contributions","Ranking de contribui\u00e7\u00f5es das linhas")
    add("column_rank",x$col_top_axes,"Ranked column contributions","Ranking de contribui\u00e7\u00f5es das colunas")
    add("cells",x$cells,"Cell contributions to chi-square","Contribui\u00e7\u00f5es das c\u00e9lulas ao qui-quadrado")
    add("cell_rank",x$cell_top_reference,"Ranked reference cell contributions","Ranking de contribui\u00e7\u00f5es das c\u00e9lulas de refer\u00eancia")
    note("CA contributions and cos2 are fractions; inertia percentages are on the 0-100 scale. Supplementary points do not define axes; subset and reference denominators differ.","Contribui\u00e7\u00f5es e cos\u00b2 da AC s\u00e3o fra\u00e7\u00f5es; percentuais de in\u00e9rcia usam escala de 0 a 100. Pontos suplementares n\u00e3o definem eixos; os denominadores do subconjunto e da refer\u00eancia s\u00e3o distintos.")
  }
  if(inherits(x,"agri_mca_diagnostics")) {
    metadata_list$diagnostics <- x$metadata; metadata_list$method <- x$method
    add("inertia",x$inertia,"Method-specific inertia","In\u00e9rcia espec\u00edfica do m\u00e9todo")
    add("categories",x$categories,"Category contributions and quality","Contribui\u00e7\u00f5es e qualidade das categorias")
    add("variables",x$variables,"Variable contributions and eta-squared","Contribui\u00e7\u00f5es das vari\u00e1veis e eta-quadrado")
    add("category_rank",x$rankings$categories,"Ranked active categories","Ranking de categorias ativas")
    add("variable_rank",x$rankings$variables,"Ranked active variables","Ranking de vari\u00e1veis ativas")
    add("eta2_rank",x$rankings$eta2,"Ranked descriptive eta-squared","Ranking de eta-quadrado descritivo")
    add("v_test_rank",x$rankings$v_test,"Ranked descriptive v-tests","Ranking de valores-teste descritivos")
    if(include_individuals) {add("individuals",x$individuals,"Individual diagnostics","Diagn\u00f3sticos individuais");add("individual_rank",x$rankings$individuals,"Ranked individuals","Ranking de indiv\u00edduos")}
    note("MCA contributions, cos2 and eta2 are fractions; v-tests are descriptive, not confirmatory p-values. Definitions depend on the fitted method and weights.","Contribui\u00e7\u00f5es, cos\u00b2 e eta\u00b2 da ACM s\u00e3o fra\u00e7\u00f5es; valores-teste s\u00e3o descritivos, n\u00e3o valores de p confirmat\u00f3rios. As defini\u00e7\u00f5es dependem do m\u00e9todo ajustado e dos pesos.")
    if(adjusted_inertia&&!is.null(fit)) {
      if(fit$method%in%c("indicator","Burt","adjusted")&&!length(fit$passive)&&is.null(fit$row_weights)) {
        z <- mca_inertia(fit); metadata_list$adjusted <- z[c("Q","J","target","threshold","denominators")]; note("Benz\u00e9cri and Greenacre use different denominators.","Benz\u00e9cri e Greenacre utilizam denominadores distintos."); add("adjusted_spectrum",z$spectrum,"Full raw and adjusted spectrum","Espectro completo bruto e ajustado");add("dimension_criteria",z$criteria,"Descriptive dimension criteria","Crit\u00e9rios descritivos de dimensionalidade")
      } else note("Ordinary adjusted spectrum not applicable to this fit.","Espectro ajustado ordin\u00e1rio n\u00e3o aplic\u00e1vel a este ajuste.")
    }
  }
  if(inherits(x,"agri_mca_inertia")) {
    add("adjusted_spectrum",x$spectrum,"Full raw and adjusted spectrum","Espectro completo bruto e ajustado")
    add("dimension_criteria",x$criteria,"Descriptive dimension criteria","Crit\u00e9rios descritivos de dimensionalidade")
    metadata_list$method <- x$fitted_method; metadata_list$adjusted <- x[c("Q","J","target","threshold","denominators")]
    note("Benz\u00e9cri and Greenacre percentages have different denominators; retention criteria are descriptive.","Os percentuais de Benz\u00e9cri e Greenacre t\u00eam denominadores distintos; os crit\u00e9rios de reten\u00e7\u00e3o s\u00e3o descritivos.")
  }
  if(inherits(x,"agri_mca_dimdesc")) {
    metadata_list$description <- c(list(engine=x$engine,axes=x$axes),x$metadata); add("variables",x$variables,"Dimension description by variable","Descri\u00e7\u00e3o das dimens\u00f5es por vari\u00e1vel")
    add("categories",x$categories,"Dimension description by category","Descri\u00e7\u00e3o das dimens\u00f5es por categoria")
    note("Post-selection dimension descriptions are exploratory.","Descri\u00e7\u00f5es de dimens\u00f5es ap\u00f3s sele\u00e7\u00e3o s\u00e3o explorat\u00f3rias.")
  }
  if(inherits(x,"agri_boot_metrics")) {
    z <- x$summary; if(!include_individuals) z <- z[!z$cloud%in%c("individual","individuals","respondent"),,drop=FALSE]
    for(m in unique(z$metric)) add(paste0("boot_",m),z[z$metric==m,,drop=FALSE],paste("Bootstrap",m),paste("Bootstrap",m))
    add("axis_stability",x$axis_diagnostics,"Axis stability","Estabilidade dos eixos")
    add("rare_risk",x$rare_risk,"Rare-category omission risk","Risco de omiss\u00e3o de categorias raras")
    metadata_list$bootstrap <- x[c("B","successful","failed","adequate","conf_level","seed","workers")]; metadata_list$settings <- x$metadata; metadata_list$method <- if(inherits(x$reference,"agri_ca")) "CA" else x$reference$method; metadata_list$engine <- if(inherits(x$reference,"agri_ca")) x$reference$backend else x$reference$engine
    note("Intervals condition on valid total refits. Rank frequencies are descriptive, not posterior probabilities or p-values. Inspect near-tied axes.","Intervalos condicionados aos reajustes totais v\u00e1lidos. Frequ\u00eancias de ranking s\u00e3o descritivas, n\u00e3o probabilidades posteriores nem valores de p. Examine eixos quase empatados.")
  }
  if(inherits(x,c("agri_ca_stability","agri_mca_stability"))) {
    if(inherits(x,"agri_ca_stability")) {add("row_boot",x$row,"Row coordinate bootstrap","Bootstrap das coordenadas de linhas");add("column_boot",x$col,"Column coordinate bootstrap","Bootstrap das coordenadas de colunas");add("row_regions",x$row_regions,"Approximate row regions","Regi\u00f5es aproximadas das linhas");add("column_regions",x$col_regions,"Approximate column regions","Regi\u00f5es aproximadas das colunas")}
    else {add("category_boot",x$summary,"Category coordinate bootstrap","Bootstrap das coordenadas das categorias");if(is.data.frame(x$regions)) add("category_regions",x$regions,"Approximate category regions","Regi\u00f5es aproximadas das categorias")}
    metadata_list$bootstrap <- x[intersect(names(x),c("backend","B","successful","failed","conf_level","seed","type","alignment","resampling","min_success","adequate","interval_method","region_source","method","fit_backend","conf_level_applied","min_success_applied"))]
    metadata_list$method <- if(inherits(x$reference,"agri_ca")) "CA" else x$reference$method
    note("Coordinate intervals and regions are conditional and not coverage-calibrated; external raw backend regions are not converted automatically.","Intervalos e regi\u00f5es de coordenadas s\u00e3o condicionais e sem calibra\u00e7\u00e3o de cobertura; regi\u00f5es brutas de motores externos n\u00e3o s\u00e3o convertidas automaticamente.")
  }
  if(inherits(x,c("agri_ca_permutation","agri_mca_permutation"))) {
    p <- x$p_axis; add("permutation",data.frame(dimension=seq_along(p),p_value=p,p_holm=if(is.null(x$p_axis_holm)) rep(NA_real_,length(p)) else x$p_axis_holm),"Axis permutation tests","Testes de permuta\u00e7\u00e3o por eixo")
    if(!is.null(x$p_total)) add("permutation_global",data.frame(p_value=x$p_total,observed_inertia=x$observed_total),"Global permutation test","Teste global de permuta\u00e7\u00e3o")
    metadata_list$permutation <- x[intersect(names(x),c("B","seed","successful","failed","method","backend","null","fit_backend"))]
    note("Permutation p-values use the null scheme of the original result; unavailable tests remain NA.","Valores de p da permuta\u00e7\u00e3o usam o esquema nulo do resultado original; testes indispon\u00edveis permanecem NA.")
  }
  if(inherits(x,"agri_assoc_table")) {
    z <- assoc_residuals(x,type="adjusted",p_adjust="BH")
    if(isTRUE(x$survey)||any(x$table!=floor(x$table))) {z$p_value <- z$p_adjusted <- NA_real_;note("Cellwise normal p-values withheld for weighted or fractional tables.","Valores de p normais por c\u00e9lula omitidos em tabelas ponderadas ou fracion\u00e1rias.")}
    add("cells",z,"Observed and expected counts and adjusted residuals","Frequ\u00eancias observadas e esperadas e res\u00edduos ajustados")
    metadata_list$association <- list(n=x$n,survey=x$survey,residual="adjusted",p_adjust="BH",sparsity=x$sparse)
    note("Cellwise normal approximations may be unreliable for sparse counts; adjusted p-values use BH within this table.","Aproxima\u00e7\u00f5es normais por c\u00e9lula podem ser inadequadas com baixas frequ\u00eancias; ajuste BH dentro desta tabela.")
  }
  if(inherits(x,"agri_assoc_test")) {
    add("test",data.frame(method=x$method,p_value=x$p_value),"Association test","Teste de associa\u00e7\u00e3o")
    add("statistic",data.frame(index=seq_along(x$statistic),value=x$statistic),"Test statistics","Estat\u00edsticas do teste")
    add("parameter",data.frame(index=seq_along(x$parameter),value=x$parameter),"Test parameters","Par\u00e2metros do teste")
    metadata_list$association <- list(method=x$method,reason=x$reason,survey=x$table$survey)
  }
  if(inherits(x,"agri_assoc_effect")) {
    add("effects",data.frame(metric=c("cramers_v","phi","tschuprow_t","odds_ratio"),estimate=c(x$cramers_v,x$phi,x$tschuprow_t,x$odds_ratio),lower=c(x$cramers_v_confint[1],NA,NA,x$odds_ratio_confint[1]),upper=c(x$cramers_v_confint[2],NA,NA,x$odds_ratio_confint[2])),"Association effect sizes","Tamanhos de efeito de associa\u00e7\u00e3o")
    metadata_list$association <- x[intersect(names(x),c("n","conf_level","B","seed","bias_correct","survey","ci_method"))]
    note("Intervals are those stored by the original estimator. Odds-ratio bounds use the Fisher default level (95%), not the Cramer V bootstrap level. NA indicates unavailable bounds.","Os intervalos s\u00e3o os armazenados pelo estimador original. Limites da raz\u00e3o de chances usam o n\u00edvel padr\u00e3o de Fisher (95%), n\u00e3o o n\u00edvel bootstrap do V de Cram\u00e9r. NA indica limites indispon\u00edveis.")
  }
  if(inherits(x,"agri_response_quality")) {
    add("quality_overview",x$overview,"Response quality overview","Resumo de qualidade das respostas")
    add("quality_indicators",x$summary,"Review signals and denominators","Sinais de revis\u00e3o e denominadores")
    add("quality_items",x$items,"Item floor and ceiling rates","Propor\u00e7\u00f5es de piso e teto por item")
    add("quality_duration",x$duration,"Duration summary (seconds)","Resumo de dura\u00e7\u00e3o (segundos)")
    if(include_individuals) {add("quality_metrics",x$metrics,"Individual block metrics","M\u00e9tricas individuais por bloco");add("quality_review",x$review,"Individual review signals","Sinais de revis\u00e3o individuais");add("quality_flags",cbind(row_index=seq_len(nrow(x$flags)),x$flags),"Individual flags","Sinaliza\u00e7\u00f5es individuais")}
    metadata_list$quality <- x$settings
    note("Descriptive screening only. No automatic exclusion; thresholds require substantive justification. Missing evaluations are not passes.","Triagem descritiva. Sem exclus\u00e3o autom\u00e1tica; limiares exigem justificativa. Avalia\u00e7\u00f5es ausentes n\u00e3o contam como aprova\u00e7\u00f5es.")
  }
  if(inherits(x,"agri_form_consistency")) {
    add("consistency_summary",x$summary,"Consistency rules summary","Resumo das regras de consist\u00eancia")
    if(include_individuals) add("consistency_flags",cbind(row_index=seq_len(nrow(x$flags)),x$flags),"Individual rule flags","Sinaliza\u00e7\u00f5es individuais por regra")
    note("Rules are supplied by the analyst; NA means not assessed.","Regras fornecidas pelo pesquisador; NA indica n\u00e3o avaliado.")
  }
  if(inherits(x,"agri_form_reliability")) {
    add("reliability",x$coefficients,"Reliability estimates and percentile intervals","Estimativas de confiabilidade e intervalos percentis")
    add("reliability_items",x$item_stats,"Corrected item-total correlations and alpha if dropped","Correla\u00e7\u00f5es item-total corrigidas e alfa ap\u00f3s retirada")
    add("reliability_loadings",x$loadings,"One-factor loadings","Cargas de um fator")
    add("reliability_categories",x$categories,"Complete-case category counts","Frequ\u00eancias de categorias nos casos completos")
    add("reliability_sparse_pairs",x$sparse_pairs,"Sparse ordinal pair tables","Tabelas de pares ordinais esparsos")
    add("reliability_correlation",data.frame(item=rownames(x$correlation),x$correlation,check.names=FALSE),"Analysis correlation matrix","Matriz de correla\u00e7\u00e3o analisada")
    metadata_list$reliability <- x$metadata
    note("Ordinal coefficients concern latent standardized responses. Complete-case independent respondent analysis; no item is removed automatically.","Coeficientes ordinais referem-se a respostas latentes padronizadas. An\u00e1lise de casos completos independentes; nenhum item retirado automaticamente.")
  }
  if(inherits(x,"agri_composite_reliability")) {
    add("composite_reliability",x$coefficients,"CFA composite reliability","Confiabilidade composta da AFC")
    metadata_list$reliability <- x$metadata
    note("Conditional on the supplied CFA model.","Condicionada ao modelo AFC fornecido.")
  }
  if(inherits(x,"agri_form_efa")) {
    add("factor_loadings",x$loadings,"Pattern and structure loadings","Cargas de padr\u00e3o e estrutura")
    add("factor_communality",x$communality,"Communalities and uniqueness","Comunalidades e unicidades")
    add("factor_correlations",.aff_factor_matrix_long(x$factor_correlation),"Factor correlations","Correla\u00e7\u00f5es fatoriais")
    add("factor_parallel",x$parallel,"Permutation parallel analysis (SMC)","An\u00e1lise paralela por permuta\u00e7\u00e3o (SMC)")
    metadata_list$factor <- x$metadata
    note("Exploratory results, no automatic factor retention or item deletion.","Resultados explorat\u00f3rios, sem reten\u00e7\u00e3o autom\u00e1tica de fatores ou retirada de itens.")
  }
  if(inherits(x,"agri_form_cfa")) {
    add("factor_fit",x$fit_indices,"CFA fit index families","Fam\u00edlias de \u00edndices de ajuste da AFC")
    add("factor_parameters",x$parameters,"Standardized model parameters","Par\u00e2metros padronizados do modelo")
    add("factor_ave",x$ave,"Average variance extracted","Vari\u00e2ncia m\u00e9dia extra\u00edda")
    add("factor_htmt2",x$htmt,"HTMT2","HTMT2")
    add("factor_correlations",x$factor_correlations,"Factor correlations","Correla\u00e7\u00f5es fatoriais")
    add("factor_residuals",x$residuals,"Raw covariance residuals","Res\u00edduos brutos de covari\u00e2ncia")
    add("factor_categories",x$category_counts,"Complete-case category counts","Frequ\u00eancias de categorias nos casos completos")
    add("factor_validity_log",x$validity_log,"Validity calculation log","Registro do c\u00e1lculo de validade")
    metadata_list$factor <- x$metadata
    note("Separate conventional, scaled and robust indices; unavailable indices remain NA.","\u00cdndices convencionais, escalonados e corrigidos separados; indispon\u00edveis permanecem NA.")
  }
  if(inherits(x,"agri_form_invariance")) {
    add("invariance_fit",x$fit_indices,"Fit by stage","Ajuste por etapa")
    add("invariance_comparisons",x$comparisons,"Nested comparisons and index changes","Compara\u00e7\u00f5es aninhadas e varia\u00e7\u00e3o dos \u00edndices")
    add("invariance_log",x$stage_log,"Stage diagnostics","Diagn\u00f3sticos por etapa")
    add("invariance_groups",x$group_counts,"Complete cases by group","Casos completos por grupo")
    metadata_list$factor <- x$metadata
    note("No automatic invariance decision; models with no positive degrees-of-freedom change are not tested.","Sem decis\u00e3o autom\u00e1tica de invari\u00e2ncia; modelos sem aumento de graus de liberdade n\u00e3o s\u00e3o testados.")
  }
  if(inherits(x,"agri_form_irt")) {
    add("irt_parameters",x$parameters,"Engine item parameters","Par\u00e2metros dos itens no motor")
    add("irt_latent_parameters",x$latent_parameters,"Latent distribution parameters","Par\u00e2metros da distribui\u00e7\u00e3o latente")
    add("irt_categories",x$categories,"Complete-case category counts","Frequ\u00eancias de categorias nos casos completos")
    add("irt_log",x$diagnostic_log,"Fit log","Registro do ajuste")
    metadata_list$irt <- x$metadata
    note("Convergence and finite parameters are a preliminary screen, not validation.","Converg\u00eancia e par\u00e2metros finitos constituem uma triagem preliminar, n\u00e3o valida\u00e7\u00e3o.")
  }
  if(inherits(x,"agri_form_itemfit")) {
    add("irt_itemfit",x$itemfit,"Item fit and adjusted p values","Ajuste dos itens e valores de p ajustados")
    add("irt_q3",x$local_dependence,"Q3 and centered Q3","Q3 e Q3 centrado")
    add("irt_overall",x$overall,"C2 overall fit","Ajuste global C2")
    add("irt_log",x$diagnostic_log,"Diagnostic log","Registro dos diagn\u00f3sticos")
    metadata_list$irt <- x$metadata
  }
  if(inherits(x,"agri_form_irt_scores")) {
    if(include_individuals) add("irt_scores",x$scores,"Conditional trait scores","Escores condicionais dos tra\u00e7os")
    add("irt_score_count",data.frame(n_complete=nrow(x$scores)),"Number of scored respondents","N\u00famero de respondentes com escores")
    add("irt_log",x$diagnostic_log,"Scoring log","Registro dos escores")
    metadata_list$irt <- x$metadata
    note("Individual scores require explicit authorization. Score uncertainty excludes item calibration uncertainty.","Escores individuais exigem autoriza\u00e7\u00e3o expl\u00edcita. A incerteza dos escores n\u00e3o inclui a calibra\u00e7\u00e3o dos itens.")
  }
  if(inherits(x,"agri_form_dif")) {
    add("irt_dif",x$tests,"Joint DIF likelihood-ratio tests","Testes conjuntos de raz\u00e3o de verossimilhan\u00e7a para DIF")
    add("irt_groups",x$group_counts,"Complete respondents by group","Respondentes completos por grupo")
    add("irt_anchors",data.frame(item=x$metadata$anchors),"Declared anchor items","Itens-\u00e2ncora declarados")
    add("irt_log",x$diagnostic_log,"DIF model comparison log","Registro das compara\u00e7\u00f5es DIF")
    metadata_list$irt <- x$metadata
    note("DIF inference depends on anchors and asymptotic assumptions; no automatic bias classification.","A infer\u00eancia DIF depende das \u00e2ncoras e dos pressupostos assint\u00f3ticos; sem classifica\u00e7\u00e3o autom\u00e1tica de vi\u00e9s.")
  }
  if(inherits(x,"agri_form_lca")) {
    add("lca_criteria",x$criteria,"Fit and classification criteria","Crit\u00e9rios de ajuste e classifica\u00e7\u00e3o")
    add("lca_profiles",x$profiles,"Class-conditional response probabilities","Probabilidades de resposta condicionadas \u00e0 classe")
    add("lca_classes",x$classes,"Class shares and classification uncertainty","Propor\u00e7\u00f5es de classe e incerteza de classifica\u00e7\u00e3o")
    add("lca_covariates",x$coefficients,"Concomitant regression coefficients (class 1 reference)","Coeficientes da regress\u00e3o de classes (refer\u00eancia classe 1)")
    add("lca_categories",x$categories,"Category counts","Frequ\u00eancias das categorias")
    add("lca_starts",x$starts,"Start log","Registro das inicializa\u00e7\u00f5es")
    if(include_individuals) add("lca_posterior",data.frame(x$classification,as.data.frame(x$posterior)),"Respondent posterior probabilities","Probabilidades posteriores por respondente")
  }
  if(inherits(x,"agri_form_lca_compare")) {
    add("lca_criteria",x$criteria,"Candidate models","Modelos candidatos")
    add("lca_starts",x$starts,"Start log","Registro das inicializa\u00e7\u00f5es")
    add("lca_models",x$model_log,"Model log","Registro dos modelos")
  }
  if(inherits(x,"agri_form_lca_diagnostics")) {
    add("lca_dependence",x$pairs,"Descriptive pair discrepancies","Discrep\u00e2ncias descritivas dos pares")
    add("lca_classes",x$classes,"Class shares and classification uncertainty","Propor\u00e7\u00f5es de classe e incerteza de classifica\u00e7\u00e3o")
    add("lca_criteria",x$criteria,"Fit and classification criteria","Crit\u00e9rios de ajuste e classifica\u00e7\u00e3o")
  }
  if(inherits(x,"agri_form_lca_boot")) {
    add("lca_boot_profiles",x$profiles,"Profile bootstrap intervals","Intervalos bootstrap dos perfis")
    add("lca_boot_shares",x$shares,"Class share bootstrap intervals","Intervalos bootstrap das propor\u00e7\u00f5es de classe")
    add("lca_boot_log",x$replicate_log,"Bootstrap and matching log","Registro bootstrap e alinhamento")
  }
  if(inherits(x,"agri_form_lca_typology")) {
    add("lca_agreement",x$agreement,"Partition agreement","Concord\u00e2ncia entre parti\u00e7\u00f5es")
    for(i in seq_along(x$cross_tables)) add(paste0("lca_cross_",i),x$cross_tables[[i]],names(x$cross_tables)[i],names(x$cross_tables)[i])
  }
  if(inherits(x,c("agri_form_lca","agri_form_lca_compare","agri_form_lca_diagnostics","agri_form_lca_boot","agri_form_lca_typology"))) {
    metadata_list$lca <- x$metadata
    note("Independent respondents; no survey inference. Class labels are arbitrary; classification is uncertain. No automatic class selection.","Respondentes independentes; sem infer\u00eancia amostral complexa. Os r\u00f3tulos das classes s\u00e3o arbitr\u00e1rios; a classifica\u00e7\u00e3o \u00e9 incerta. Sem sele\u00e7\u00e3o autom\u00e1tica de classes.")
  }
  if(inherits(x,c("agri_missing_diagnostics","agri_form_mi"))) {
    z<-if(inherits(x,"agri_form_mi")) x$diagnostics else x
    add("missing_counts",z$summary,"Missingness counts","Contagens de aus\u00eancias")
    add("missing_reasons",z$reasons,"Recorded absence reasons","Motivos registrados de aus\u00eancia")
    if(include_individuals) add("missing_patterns",z$patterns,"Missingness patterns (may disclose rare profiles)","Padr\u00f5es de aus\u00eancia (podem revelar perfis raros)")
    note("Observed patterns do not identify the missingness mechanism.","Os padr\u00f5es observados n\u00e3o identificam o mecanismo de aus\u00eancia.")
    if(inherits(x,"agri_form_mi")) {
      add("mi_events",x$events,"Imputation engine events","Eventos do motor de imputa\u00e7\u00e3o")
      add("mi_methods",data.frame(variable=names(x$metadata$methods),method=unname(x$metadata$methods)),"Imputation methods","M\u00e9todos de imputa\u00e7\u00e3o")
      metadata_list$imputation<-x$metadata
      note("Check chain traces and engine events before analysis; no automatic convergence claim.","Examine os tra\u00e7os das cadeias e eventos do motor antes da an\u00e1lise; sem conclus\u00e3o autom\u00e1tica de converg\u00eancia.")
    }
  }
  if(inherits(x,"agri_mi_regression")) {
    add("mi_pooled",x$pooled,"Rubin pooled coefficients","Coeficientes combinados pelas regras de Rubin")
    add("mi_complete_case",x$complete_case,"Complete-case comparator","Compara\u00e7\u00e3o com casos completos")
    metadata_list$imputation<-x$metadata
    note("Inference conditional on imputation and analysis models; complete-case contrast is descriptive.","Infer\u00eancia condicionada aos modelos de imputa\u00e7\u00e3o e an\u00e1lise; compara\u00e7\u00e3o com casos completos descritiva.")
  }
  if(inherits(x,"agri_missing_sensitivity")) {
    add("mi_scenarios",x$summary,"Delta sensitivity scenarios","Cen\u00e1rios de sensibilidade delta")
    add("mi_scenario_log",x$log,"Scenario execution log","Registro de execu\u00e7\u00e3o dos cen\u00e1rios")
    metadata_list$imputation<-x$metadata
    note("Delta is an analyst-specified assumption; zero scenario uses the same normal imputation model.","Delta \u00e9 um pressuposto declarado; o cen\u00e1rio zero usa o mesmo modelo de imputa\u00e7\u00e3o normal.")
  }
  if(inherits(x,"agri_form_regression")) {
    add("reg_coefficients",x$coefficients,"Regression coefficients on engine scale","Coeficientes de regress\u00e3o na escala do motor")
    add("reg_fit",x$fit_statistics,"Likelihood criteria (ML only)","Crit\u00e9rios de verossimilhan\u00e7a (apenas MV)")
    add("reg_counts",x$counts,"Observed response categories","Categorias de resposta observadas")
    add("reg_audit",x$audit,"Regression audit","Auditoria da regress\u00e3o")
    note("Non-survey intervals are asymptotic Wald; survey binary intervals use residual design degrees of freedom when available; survey ordinal reports engine SE. Thresholds are not odds ratios.","Intervalos n\u00e3o amostrais s\u00e3o de Wald assint\u00f3ticos; intervalos bin\u00e1rios amostrais usam graus de liberdade residuais do delineamento quando dispon\u00edveis; modelos ordinais amostrais apresentam erro-padr\u00e3o do motor. Limiares n\u00e3o s\u00e3o raz\u00f5es de chances.")
    metadata_list$regression <- x$metadata
  }
  if(inherits(x,"agri_form_prediction")) {
    add("reg_prediction",x$summary,"Mean predicted probabilities","Probabilidades preditas m\u00e9dias")
    if(include_individuals) add("reg_individual",data.frame(position=seq_len(nrow(x$probabilities)),as.data.frame(x$probabilities,check.names=FALSE)),"Predictions by row","Predi\u00e7\u00f5es por linha")
    metadata_list$regression<-x$metadata
  }
  if(inherits(x,"agri_form_marginal")) {
    add("reg_contrast",x$summary,"Descriptive paired probability contrasts","Contrastes descritivos pareados de probabilidade")
    note("No uncertainty intervals or causal interpretation.","Sem intervalos de incerteza ou interpreta\u00e7\u00e3o causal.")
    metadata_list$regression<-x$metadata
  }
  if(inherits(x,"agri_form_reg_validation")) {
    add("reg_metrics",x$metrics,"Assessment metrics","M\u00e9tricas de avalia\u00e7\u00e3o")
    add("reg_calibration",x$calibration,"Descriptive one-versus-rest calibration","Calibra\u00e7\u00e3o descritiva de uma categoria contra as demais")
    metadata_list$regression<-x$metadata
  }
  if(inherits(x,"agri_effective_n")) {
    add("effective_n",x$summary,"Kish effective sample size","Tamanho amostral efetivo de Kish")
    note("Weight dispersion only; not total design effect.","Apenas dispers\u00e3o dos pesos; n\u00e3o \u00e9 o efeito total do delineamento.")
    metadata_list$sample<-x$metadata
  }
  if(inherits(x,"agri_sample_adequacy")) {
    add("sample_summary",x$summary,"Sample information","Informa\u00e7\u00e3o amostral")
    add("sample_variables",x$variables,"Available observations","Observa\u00e7\u00f5es dispon\u00edveis")
    add("sample_categories",x$categories,"Category counts","Contagens por categoria")
    add("sample_pairs",x$pairs,"Pairwise complete counts","Contagens completas por par")
    add("sample_groups",x$groups,"Group counts","Contagens por grupo")
    add("sample_weights",x$weights,"Complete-block weight dispersion","Dispers\u00e3o dos pesos no bloco completo")
    note("Descriptive screening; no universal minimum N. Review disclosure risk of rare cells.","Triagem descritiva; sem N m\u00ednimo universal. Examine o risco de divulga\u00e7\u00e3o de c\u00e9lulas raras.")
    metadata_list$sample<-x$metadata
  }
  if(inherits(x,"agri_small_exact")) {
    add("exact_test",x$summary,"Conditional Fisher test","Teste condicional de Fisher")
    note("Independent integer counts; Monte Carlo interval describes simulation uncertainty, not sampling uncertainty.","Contagens inteiras independentes; intervalo de Monte Carlo descreve a incerteza da simula\u00e7\u00e3o, n\u00e3o a amostral.")
    metadata_list$sample<-x$metadata
  }
  if(inherits(x,"agri_power_simulation")) {
    add("simulation_performance",x$summary,"Scenario-specific simulation performance","Desempenho por cen\u00e1rio de simula\u00e7\u00e3o")
    note("Conditional performance uses successful fits; inspect failures and denominators. Rejection rate is power only under an alternative.","Desempenho condicional usa ajustes bem-sucedidos; examine falhas e denominadores. Taxa de rejei\u00e7\u00e3o \u00e9 poder apenas sob alternativa.")
    metadata_list$sample<-x$metadata
  }
  if(inherits(x,"agri_nonprob")) {
    add("nonprob_estimates",x$estimates,"Voluntary sample estimates","Estimativas da amostra volunt\u00e1ria")
    add("nonprob_balance",x$balance,"Auxiliary balance","Balanceamento de auxiliares")
    add("nonprob_weights",x$weight_summary,"Weight dispersion and Kish ESS","Dispers\u00e3o de pesos e tamanho efetivo de Kish")
    add("nonprob_propensity",x$propensity_summary,"Estimated participation probabilities","Probabilidades estimadas de participa\u00e7\u00e3o")
    add("nonprob_sensitivity",x$sensitivity,"Descriptive weight cap sensitivity","Sensibilidade descritiva ao truncamento de pesos")
    note("Adjustment cannot prove representativeness; capped weights are not recalibrated or used for DR inference.","O ajuste n\u00e3o comprova representatividade; pesos truncados n\u00e3o s\u00e3o recalibrados nem usados para infer\u00eancia duplamente resistente.")
    metadata_list$nonprob<-x$metadata
  }
  if(inherits(x,"agri_text")) {
    add("text_audit",x$audit,"Document retention audit","Auditoria de reten\u00e7\u00e3o de documentos")
    metadata_list$text<-x$metadata
  }
  if(inherits(x,"agri_text_summary")) {
    add("text_audit",x$audit,"Document retention audit","Auditoria de reten\u00e7\u00e3o de documentos")
    add("text_terms",x$terms,"Term frequencies and TF-IDF","Frequ\u00eancias dos termos e TF-IDF")
    add("text_edges",x$edges,"Document cooccurrence edges","Arestas de coocorr\u00eancia por documento")
    metadata_list$text<-x$metadata
  }
  if(inherits(x,"agri_text_ca")) {
    add("text_groups",x$groups,"Retained documents and token counts","Documentos retidos e contagens de termos")
    d<-ca_diagnostics(x$fit,top_n=top_n)
    add("text_inertia",d$eigen,"Lexical inertia spectrum","Espectro de in\u00e9rcia lexical")
    add("text_row_axes",d$row_axes,"Group axis metrics","M\u00e9tricas dos grupos por eixo")
    add("text_column_axes",d$col_axes,"Term axis metrics","M\u00e9tricas dos termos por eixo")
    metadata_list$text<-x$metadata
  }
  if(inherits(x,"agri_text_cluster")) {
    add("text_clusters",x$sizes,"Document cluster sizes","Tamanhos dos grupos de documentos")
    if(include_individuals) add("text_assignments",x$assignments,"Private document assignments","Atribui\u00e7\u00f5es privadas de documentos")
    metadata_list$text<-x$metadata
  }
  if(inherits(x,"agri_text_topics")) {
    add("text_topic_terms",x$terms,"Top topic terms","Principais termos dos t\u00f3picos")
    add("text_topic_prevalence",x$prevalence,"Mean document topic proportions","Propor\u00e7\u00f5es m\u00e9dias dos t\u00f3picos por documento")
    add("text_topic_groups",x$groups,"Descriptive topic proportions by group","Propor\u00e7\u00f5es descritivas dos t\u00f3picos por grupo")
    if(include_individuals) add("text_topic_individuals",data.frame(row=x$rows,x$theta),"Private topic proportions","Propor\u00e7\u00f5es privadas dos t\u00f3picos")
    metadata_list$text<-x$metadata
  }
  if(inherits(x,c("agri_text","agri_text_summary","agri_text_ca","agri_text_cluster","agri_text_topics")))
    note("Exploratory unweighted text analysis. Tokens are not independent observations. Review terms, group labels and counts for disclosure before sharing.","An\u00e1lise textual explorat\u00f3ria sem pesos. Termos n\u00e3o s\u00e3o observa\u00e7\u00f5es independentes. Revise termos, grupos e contagens quanto \u00e0 privacidade antes de compartilhar.")
  if(inherits(x,"agri_form_network")) {
    add("network_edges",x$edges,"Conditional association edges","Arestas de associa\u00e7\u00e3o condicional")
    add("network_nodes",x$nodes,"Node centrality","Centralidade dos itens")
    add("network_connectivity",x$connectivity,"Connectivity","Conectividade")
    add("network_redundancy",x$redundancy,"Marginal correlation screening","Triagem de correla\u00e7\u00f5es marginais")
    metadata_list$network<-x$metadata
  }
  if(inherits(x,"agri_network_boot")) {
    add("network_intervals",x$edges,"Descriptive edge intervals and selection frequencies","Intervalos descritivos e frequ\u00eancias de sele\u00e7\u00e3o de arestas")
    add("network_case_stability",x$centrality,"Case deletion centrality correlations","Correla\u00e7\u00f5es da centralidade ap\u00f3s exclus\u00e3o de casos")
    add("network_replicates",x$replicate_log,"Replication log","Registro de r\u00e9plicas")
    metadata_list$network<-x$metadata
  }
  if(inherits(x,"agri_form_ega")) {
    add("ega_membership",x$membership,"Exploratory dimension membership","Pertencimento \u00e0s dimens\u00f5es explorat\u00f3rias")
    add("ega_dimensions",data.frame(dimensions=x$n_dimensions),"Number of dimensions","N\u00famero de dimens\u00f5es")
    metadata_list$network<-x$metadata
  }
  if(inherits(x,"agri_ega_boot")) {
    add("ega_frequency",x$dimensions,"Dimension frequencies","Frequ\u00eancias das dimens\u00f5es")
    add("ega_pairs",x$pairs,"Pair co-membership","Coatribui\u00e7\u00e3o de pares")
    add("ega_communities",x$communities,"Exact community recovery","Recupera\u00e7\u00e3o exata de comunidades")
    add("ega_items",x$items,"Item assignment and neighborhood stability","Atribui\u00e7\u00e3o e estabilidade da vizinhan\u00e7a dos itens")
    add("ega_replicates",x$replicate_log,"Replication log","Registro de r\u00e9plicas")
    metadata_list$network<-x$metadata
  }
  if(inherits(x,"agri_network_compare")) {
    add("ega_efa_allocations",x$allocations,"Exploratory item allocations","Aloca\u00e7\u00f5es explorat\u00f3rias dos itens")
    add("ega_efa_agreement",x$comparison,"Descriptive agreement","Concord\u00e2ncia descritiva")
  }
  if(inherits(x,c("agri_form_network","agri_network_boot","agri_form_ega","agri_ega_boot","agri_network_compare")))
    note("Independent complete cases. Networks and communities are exploratory; no causal or automatic deletion decision. Bootstrap summaries condition on successful fits.","Casos completos independentes. Redes e comunidades s\u00e3o explorat\u00f3rias; sem decis\u00e3o causal ou exclus\u00e3o autom\u00e1tica. Resumos bootstrap condicionados aos ajustes bem-sucedidos.")
  if(inherits(x,c("agri_choice_design","agri_choice_fit"))) {
    add("choice_design",x$design,"Choice design audit","Auditoria do delineamento de escolha")
    add("choice_attributes",x$attributes,"Within-task variation","Varia\u00e7\u00e3o dentro das tarefas")
    if(inherits(x,"agri_choice_fit")) {
      add("choice_coefficients",x$coefficients,"Utility coefficients","Coeficientes de utilidade")
      add("choice_diagnostics",x$diagnostics,"In-sample diagnostics","Diagn\u00f3sticos na amostra")
      add("choice_warnings",x$engine_warnings,"Engine warnings","Advert\u00eancias do motor")
    }
    metadata_list$preference<-x$metadata
  }
  if(inherits(x,"agri_choice_prediction")) {
    add("choice_probabilities",x$probabilities,"Specified scenario probabilities","Probabilidades dos cen\u00e1rios especificados")
    metadata_list$preference<-x$metadata
  }
  if(inherits(x,"agri_choice_value")) {
    add("choice_wtp",x$wtp,"Willingness to pay per attribute unit","Disposi\u00e7\u00e3o a pagar por unidade do atributo")
    add("choice_importance",x$importance,"Range-dependent importance","Import\u00e2ncia dependente do intervalo")
    metadata_list$preference<-x$metadata
  }
  if(inherits(x,"agri_form_bws")) {
    add("bws_scores",x$scores,"Best-worst scores and optional utility shares","Escores melhor-pior e participa\u00e7\u00f5es de utilidade opcionais")
    if(!is.null(x$fit)) add("bws_warnings",x$fit$engine_warnings,"Engine warnings","Advert\u00eancias do motor")
    metadata_list$preference<-x$metadata
  }
  if(inherits(x,"agri_rank_preference")) {
    add("ranking_worth",x$worth,"Normalized item worth","Valor relativo normalizado")
    add("ranking_warnings",x$engine_warnings,"Engine warnings","Advert\u00eancias do motor")
    metadata_list$preference<-x$metadata
  }
  if(inherits(x,c("agri_choice_design","agri_choice_fit","agri_choice_prediction","agri_choice_value","agri_form_bws","agri_rank_preference")))
    note("Stated preferences are not actual adoption. No automatic model selection or convergence certification. WTP and scenario predictions are conditional on the specified model.","Prefer\u00eancias declaradas n\u00e3o representam ado\u00e7\u00e3o efetiva. Sem sele\u00e7\u00e3o autom\u00e1tica ou certifica\u00e7\u00e3o da converg\u00eancia. Disposi\u00e7\u00e3o a pagar e probabilidades condicionadas ao modelo especificado.")
  if(inherits(x,"agri_long_audit")) {
    add("panel_summary",x$summary,"Panel audit","Auditoria do painel")
    add("panel_waves",x$waves,"Wave-specific follow-up","Seguimento por onda")
  }
  if(inherits(x,"agri_long_transition")) {
    add("transition_waves",x$transitions,"Adjacent observed transitions","Transi\u00e7\u00f5es consecutivas observadas")
    add("transition_pooled",x$pooled,"Pooled observed pairs","Pares observados reunidos")
    add("transition_coverage",x$coverage,"Pair coverage","Cobertura dos pares")
  }
  if(inherits(x,"agri_markov_scenario")) add("markov_projection",x$projection,"Homogeneous scenario","Cen\u00e1rio homog\u00eaneo")
  if(inherits(x,"agri_long_fit")) {
    add("long_coefficients",x$coefficients,"Longitudinal coefficients","Coeficientes longitudinais")
    add("long_model_audit",x$audit,"Model audit","Auditoria do modelo")
  }
  if(inherits(x,"agri_latent_transition")) {
    add("latent_initial",x$initial,"Initial state probabilities","Probabilidades iniciais dos estados")
    add("latent_transitions",x$transitions,"Latent transition probabilities","Probabilidades de transi\u00e7\u00e3o latente")
    add("latent_criteria",x$criteria,"Model fit criteria","Crit\u00e9rios de ajuste")
    add("latent_warnings",x$warnings,"Engine warnings","Advert\u00eancias do motor")
  }
  if(inherits(x,"agri_long_invariance")) {
    add("long_invariance_audit",x$audit,"Invariance stage audit","Auditoria da etapa de invari\u00e2ncia")
    add("long_invariance_fit",x$fit_indices,"Fit indices","\u00cdndices de ajuste")
    add("long_invariance_items",x$items,"Indicator mapping","Mapeamento dos indicadores")
  }
  if(inherits(x,c("agri_long_audit","agri_long_transition","agri_markov_scenario","agri_long_fit","agri_latent_transition","agri_long_invariance"))) {
    metadata_list$longitudinal <- x$metadata
    note("Repeated observations are not independent. No automatic dropout or invariance decision; inspect missingness and engine diagnostics.","Observa\u00e7\u00f5es repetidas n\u00e3o s\u00e3o independentes. Sem decis\u00e3o autom\u00e1tica de abandono ou invari\u00e2ncia; examine aus\u00eancias e diagn\u00f3sticos do motor.")
  }
  if(inherits(x,"agri_ml_fit")) {
    add("ml_audit",x$audit,"Training audit","Auditoria do treinamento")
    add("ml_features",x$features,"Encoded features","Preditores codificados")
  }
  if(inherits(x,c("agri_ml_validation","agri_ml_cv"))) {
    add("ml_metrics",x$metrics,"Predictive metrics","M\u00e9tricas preditivas")
    add("ml_calibration",x$calibration,"Calibration bins","Classes de calibra\u00e7\u00e3o")
    add("ml_curves",x$curve,"Threshold curves","Curvas por limiar")
    if(include_individuals) add("ml_predictions",x$predictions,"Row-level predictions","Predi\u00e7\u00f5es por linha")
  }
  if(inherits(x,"agri_ml_cv")) {
    add("ml_selection",x$selection,"Outer-fold selections","Sele\u00e7\u00f5es por parti\u00e7\u00e3o externa")
    add("ml_tuning",x$tuning,"Inner-fold tuning scores","M\u00e9tricas de ajuste interno")
    add("ml_log",x$log,"Resampling log","Registro de reamostragem")
  }
  if(inherits(x,"agri_ml_importance")) add("ml_importance",x$importance,"Permutation importance","Import\u00e2ncia por permuta\u00e7\u00e3o")
  if(inherits(x,"agri_ml_shap")) {
    add("ml_shap",x$summary,"Aggregate SHAP","SHAP agregado")
    if(include_individuals) add("ml_shap_individual",x$individual,"Individual SHAP","SHAP individual")
  }
  if(inherits(x,c("agri_ml_fit","agri_ml_validation","agri_ml_cv","agri_ml_importance","agri_ml_shap"))) {
    metadata_list$prediction <- x$metadata
    note("No causal claims. Assess calibration and independence; model selection requires independent assessment.","Sem alega\u00e7\u00f5es causais. Examine calibra\u00e7\u00e3o e independ\u00eancia; a sele\u00e7\u00e3o de modelos exige avalia\u00e7\u00e3o independente.")
  }
  if(!is.null(metadata)) {
    f <- metadata$fields
    show <- function(v) if(is.null(v)||(length(v)==1L&&isTRUE(is.na(v)))) NA_character_ else as.character(v)
    subgroups <- if(is.null(f$n_by_subgroup)) NA_character_ else paste(sprintf("%s: %d",f$n_by_subgroup$subgroup,f$n_by_subgroup$n),collapse="; ")
    add("survey_metadata",data.frame(
      field=c("target_population","frame","design_type","mode","field_start","field_end","n_invited","n_respondents","n_by_subgroup","response_rate","response_rate_definition","weighting","margin_source","ai_use","coders","sponsor","questionnaire","deff","n_eff"),
      value=c(show(f$target_population),show(f$frame),show(f$design_type),show(f$mode),show(f$field_start),show(f$field_end),show(f$n_invited),show(f$n_respondents),subgroups,show(f$response_rate),show(f$response_rate_definition),show(f$weighting),show(f$margin_source),show(f$ai_use),show(f$coders),show(f$sponsor),show(f$questionnaire),show(f$deff),show(f$n_eff)),
      stringsAsFactors=FALSE),
      "Survey metadata (AAPOR-style disclosure)","Metadados da pesquisa (divulga\u00e7\u00e3o estilo AAPOR)")
    metadata_list$survey_metadata <- list(completeness=metadata$completeness,core_fields_reported=length(metadata$diagnostics$core_fields)-length(metadata$missing_fields),core_fields_total=length(metadata$diagnostics$core_fields))
    survey_metadata_block <- form_metadata_block(metadata,language=language,heading_level=0L)
    note(sprintf("Survey metadata declared by the analyst (core-field completeness %.0f%%); NA means not reported, never guessed.",100*metadata$completeness),
         sprintf("Metadados da pesquisa declarados pelo pesquisador (completude dos campos centrais %.0f%%); NA significa n\u00e3o informado, nunca estimado.",100*metadata$completeness))
    for(fl in metadata$diagnostics$consistency_flags) note(paste0("Survey-metadata consistency note: ",fl),paste0("Nota de consist\u00eancia dos metadados: ",fl))
  } else {
    note("Survey metadata not reported: no form_survey_metadata() object was supplied, so target population, frame, mode, response rate and weighting are not declared for these tables.",
         "Metadados da pesquisa n\u00e3o informados: nenhum objeto form_survey_metadata() foi fornecido, portanto popula\u00e7\u00e3o-alvo, cadastro/frame, modo, taxa de resposta e pondera\u00e7\u00e3o n\u00e3o s\u00e3o declarados para estas tabelas.")
  }
  if(!length(raw)) .aff_abort("No standardized tables available for this object/backend.")
  if(!is.null(tables)) {
    if(!is.character(tables)||!length(tables)||anyNA(tables)||anyDuplicated(tables)||!all(tables%in%names(raw))) .aff_abort("Unknown, duplicate or unavailable table identifier. Available: ",paste(names(raw),collapse=", "))
    raw <- raw[tables]; captions <- captions[tables]
  }
  if(!is.null(columns)) {
    if(!is.list(columns)||is.null(names(columns))||anyDuplicated(names(columns))||!all(names(columns)%in%names(raw))) .aff_abort("`columns` must be a named list for selected tables.")
    for(n in names(columns)) {v<-columns[[n]];if(!is.character(v)||!length(v)||anyNA(v)||anyDuplicated(v)||!all(v%in%names(raw[[n]]))) .aff_abort("Invalid column selection for ",n);raw[[n]]<-raw[[n]][v]}
    metadata_list$columns <- columns
  }
  metadata_list$presentation <- list(language=language,digits=digits,decimal_mark=decimal_mark,include_individuals=include_individuals)
  notes <- c(notes,tr("Technical identifiers are preserved; NA means unavailable. Display rounding does not change the raw result.","Identificadores t\u00e9cnicos preservados; NA indica indisponibilidade. O arredondamento de exibi\u00e7\u00e3o n\u00e3o altera o resultado bruto."),.aff_table_scalar_notes(metadata_list))
  if(exists("survey_metadata_block",inherits=FALSE)) metadata_list$survey_metadata_block <- survey_metadata_block
  structure(list(raw=raw,display=lapply(raw,.aff_table_display,digits=digits,decimal_mark=decimal_mark),captions=captions,notes=unique(notes),metadata=metadata_list),class="agri_form_tables")
}

.aff_table_html_escape <- function(x) {
  x <- gsub("&","&amp;",x,fixed=TRUE);x <- gsub("<","&lt;",x,fixed=TRUE);x <- gsub(">","&gt;",x,fixed=TRUE);x <- gsub('"',"&quot;",x,fixed=TRUE);x
}
.aff_table_tex_escape <- function(x) {
  map <- c("\\"="\\textbackslash{}","{"="\\{","}"="\\}","%"="\\%","&"="\\&","#"="\\#","_"="\\_","$"="\\$","^"="\\textasciicircum{}","~"="\\textasciitilde{}","\n"=" ","\r"=" ")
  vapply(strsplit(x,"",fixed=TRUE),function(z) {i<-match(z,names(map));z[!is.na(i)]<-unname(map[i[!is.na(i)]]);paste0(z,collapse="")},character(1),USE.NAMES=FALSE)
}

#' Export standardized scientific tables
#' @param x Object returned by `form_table()`.
#' @param file Output path, with the matching extension.
#' @param format Export format. `tex` is a LaTeX fragment for use in a manuscript.
#' @param overwrite Whether an existing file can be replaced.
#' @return Invisibly, the normalized path of the exported file.
#' @details HTML is standalone. DOCX uses officer; XLSX uses openxlsx and preserves
#'  finite numeric cells (Excel precision limits apply), with numeric display
#'  controlled by the spreadsheet locale. Nonfinite numeric values are stored as
#'  missing in XLSX. Notes are appended in HTML, Word and LaTeX and in a separate XLSX
#'  worksheet. Wide tables may require selection of fewer columns or landscape layout
#'  before publication.
#' @export
#' @examples
#' t <- form_table(ca_fit(matrix(c(30,10,12,28),2),backend="native"),tables="eigen")
#' form_export_table(t,tempfile(fileext=".html"))
form_export_table <- function(x,file,format=c("html","docx","xlsx","tex"),overwrite=FALSE) {
  if(!inherits(x,"agri_form_tables")) .aff_abort("`x` must be created by form_table().")
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)) .aff_abort("Invalid output path.")
  if(!is.logical(overwrite)||length(overwrite)!=1L||is.na(overwrite)) .aff_abort("Invalid overwrite control.")
  if(missing(format)&&nzchar(tools::file_ext(file))) format <- tolower(tools::file_ext(file))
  format <- match.arg(format,c("html","docx","xlsx","tex"))
  if(!nzchar(tools::file_ext(file))) file <- paste0(file,".",format)
  if(tolower(tools::file_ext(file))!=format) .aff_abort("File extension and format do not match.")
  if(file.exists(file)&&!overwrite) .aff_abort("Output file exists; set overwrite=TRUE to replace it.")
  if(!dir.exists(dirname(file))) .aff_abort("Output directory does not exist.")
  tmp <- tempfile(tmpdir=dirname(file),fileext=paste0(".",format));on.exit(unlink(tmp),add=TRUE)
  tr <- function(en,pt) .aff_tr(x$metadata$presentation$language,en,pt)
  title <- tr("Scientific tables","Tabelas cient\u00edficas"); notes_title <- tr("Methodological notes","Notas metodol\u00f3gicas")
  if(format=="html") {
    esc <- .aff_table_html_escape; lines <- c("<!doctype html>",paste0('<html lang="',if(x$metadata$presentation$language=="pt-BR")"pt-BR" else "en",'"><meta charset="utf-8"><title>',esc(title),"</title>"),"<style>body{font:16px system-ui,sans-serif;max-width:1200px;margin:2rem auto;padding:0 1rem;color:#17212b}table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}th,td{padding:.4rem .6rem;text-align:left;border-bottom:1px solid #bbb}thead{background:#eef2f5}caption{text-align:left;font-weight:bold;margin:1.5rem 0 .5rem}.scroll{overflow-x:auto}</style>","<body>",paste0("<h1>",esc(title),"</h1>"))
    for(n in names(x$display)) {d<-x$display[[n]];lines<-c(lines,"<div class=\"scroll\"><table>",paste0("<caption>",esc(x$captions[[n]]),"</caption><thead><tr>",paste0('<th scope="col">',esc(names(d)),"</th>",collapse=""),"</tr></thead><tbody>"),vapply(seq_len(nrow(d)),function(i)paste0("<tr>",paste0("<td>",esc(as.character(unlist(d[i,,drop=FALSE],use.names=FALSE))),"</td>",collapse=""),"</tr>"),character(1)),"</tbody></table></div>")}
    lines <- c(lines,paste0("<h2>",esc(notes_title),"</h2><ul>"),paste0("<li>",esc(x$notes),"</li>"),"</ul></body></html>");writeLines(enc2utf8(lines),tmp,useBytes=TRUE)
  } else if(format=="tex") {
    esc <- .aff_table_tex_escape; lines <- c("% UTF-8 LaTeX fragment; use a Unicode-capable LaTeX engine.")
    for(n in names(x$display)) {d<-x$display[[n]];row<-function(z)paste0(paste(esc(z),collapse=" & ")," \\\\");lines<-c(lines,"\\begin{table}[htbp]","\\centering",paste0("\\caption{",esc(x$captions[[n]]),"}"),paste0("\\begin{tabular}{",paste(ifelse(vapply(x$raw[[n]],is.numeric,logical(1)),"r","l"),collapse=""),"}"),"\\hline",row(names(d)),"\\hline",vapply(seq_len(nrow(d)),function(i)row(as.character(unlist(d[i,,drop=FALSE],use.names=FALSE))),character(1)),"\\hline","\\end{tabular}","\\end{table}","")}
    lines<-c(lines,paste0("\\paragraph{",esc(notes_title),"}"),"\\begin{itemize}",paste0("\\item ",esc(x$notes)),"\\end{itemize}");writeLines(enc2utf8(lines),tmp,useBytes=TRUE)
  } else if(format=="docx") {
    .aff_require("officer","editable Word tables");doc<-officer::read_docx();doc<-officer::body_add_par(doc,title,style="heading 1")
    for(n in names(x$display)) {doc<-officer::body_add_par(doc,x$captions[[n]],style="heading 2");d<-x$display[[n]];if(nrow(d)) doc<-officer::body_add_table(doc,d) else doc<-officer::body_add_par(doc,tr("No rows.","Sem linhas."))}
    doc<-officer::body_add_par(doc,notes_title,style="heading 2");for(z in x$notes) doc<-officer::body_add_par(doc,z);print(doc,target=tmp)
  } else {
    .aff_require("openxlsx","numeric Excel tables");wb<-openxlsx::createWorkbook();digits<-x$metadata$presentation$digits
    fmt<-if(digits==0L)"0" else paste0("0.",paste(rep("0",digits),collapse=""));style<-openxlsx::createStyle(numFmt=fmt);sci<-openxlsx::createStyle(numFmt=paste0(if(digits==0L)"0" else fmt,"E+00"));headstyle<-openxlsx::createStyle(textDecoration="bold",fgFill="#E7EDF2",wrapText=TRUE)
    for(i in seq_along(x$raw)) {
      n<-names(x$raw)[i];sheet<-sprintf("T%02d",i);d<-x$raw[[n]];numeric_cols<-which(vapply(d,is.numeric,logical(1)))
      if(nrow(d)>1048573L||ncol(d)>16384L) .aff_abort("Table exceeds Excel worksheet limits: ",n)
      d[]<-lapply(d,function(z)if(is.numeric(z)){z[!is.finite(z)]<-NA;as.numeric(z)}else as.character(z))
      openxlsx::addWorksheet(wb,sheet);openxlsx::writeData(wb,sheet,x$captions[[n]],startRow=1);openxlsx::writeData(wb,sheet,d,startRow=3,keepNA=TRUE,na.string="NA",headerStyle=headstyle)
      if(nrow(d)) for(j in numeric_cols) {z<-d[[j]];integer_col<-is.integer(x$raw[[n]][[j]]);if(!integer_col) openxlsx::addStyle(wb,sheet,style,rows=seq_len(nrow(d))+3L,cols=j,gridExpand=TRUE,stack=TRUE);ix<-which(is.finite(z)&z!=0&(abs(z)<10^(-digits)|abs(z)>=1e9));if(length(ix)&&!integer_col) openxlsx::addStyle(wb,sheet,sci,rows=ix+3L,cols=j,gridExpand=TRUE,stack=TRUE)}
      openxlsx::freezePane(wb,sheet,firstActiveRow=4);openxlsx::setColWidths(wb,sheet,cols=seq_len(ncol(d)),widths=18)
    }
    openxlsx::addWorksheet(wb,"Notes");openxlsx::writeData(wb,"Notes",data.frame(sheet=sprintf("T%02d",seq_along(x$raw)),identifier=names(x$raw),caption=unname(x$captions)));r<-length(x$raw)+4L;openxlsx::writeData(wb,"Notes",data.frame(note=c(x$notes,tr("Excel uses its local decimal mark and numeric precision limits; nonfinite values become NA.","Excel utiliza seu separador decimal local e seus limites de precis\u00e3o; valores n\u00e3o finitos tornam-se NA."))),startRow=r);openxlsx::setColWidths(wb,"Notes",cols=1:3,widths=c(65,30,60));openxlsx::saveWorkbook(wb,tmp,overwrite=TRUE)
  }
  if(!file.exists(tmp)||file.info(tmp)$size<=0) .aff_abort("Export produced no file.")
  if(!file.copy(tmp,file,overwrite=overwrite)) .aff_abort("Could not write output file.")
  invisible(normalizePath(file,winslash="/",mustWork=TRUE))
}
