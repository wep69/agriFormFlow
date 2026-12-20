# Locale selection affects narrative only, not the underlying numerical objects.
.aff_language <- function(language) match.arg(language,c("en","pt-BR"))
.aff_tr <- function(language,en,pt) if(language=="pt-BR") pt else en
.aff_fmt <- function(x,language,digits=3L) {
  if(length(x)!=1L || !is.numeric(x) || !is.finite(x)) return(.aff_tr(language,"unavailable","indispon\u00edvel"))
  formatC(x,format="f",digits=digits,decimal.mark=if(language=="pt-BR") "," else ".")
}
.aff_interp_top <- function(top) {
  if(!is.numeric(top)||length(top)!=1L||!is.finite(top)||top<1||top!=floor(top)||top>.Machine$integer.max) .aff_abort("`top` must be a positive integer.")
  as.integer(top)
}
.aff_interp_rank <- function(d,metric,top) {
  d <- d[is.finite(d[[metric]]),,drop=FALSE]
  utils::head(d[order(-d[[metric]],seq_len(nrow(d))),,drop=FALSE],top)
}
# Interpret only stored diagnostics; no inferential tests or automatic axis names.
.aff_ca_narrative <- function(x,language,top=3L) {
  tr <- function(en,pt) .aff_tr(language,en,pt); f <- function(z,k=3L) .aff_fmt(z,language,k)
  top <- .aff_interp_top(top)
  out <- sprintf(tr("Total inertia: %s.","In\u00e9rcia total: %s."),f(x$total_inertia,4))
  if(isTRUE(x$metadata$is_subset)) out <- c(out,tr("Subset CA uses reference masses; selected and reference inertia have different denominators.","A AC de subconjunto usa massas de refer\u00eancia; as in\u00e9rcias selecionada e de refer\u00eancia t\u00eam denominadores diferentes."))
  else if(is.finite(x$inertia_difference)) out <- c(out,sprintf(tr("Ordinary CA: chi-square/n = %s; numerical inertia difference = %s.","AC ordin\u00e1ria: qui-quadrado/n = %s; diferen\u00e7a num\u00e9rica de in\u00e9rcia = %s."),f(x$chisq_over_n,4),f(x$inertia_difference,8)))
  if(!length(x$metadata$axes)) out <- c(out,tr("No nontrivial CA axis is available for interpretation.","Nenhum eixo n\u00e3o trivial de AC est\u00e1 dispon\u00edvel para interpreta\u00e7\u00e3o."))
  for(a in x$metadata$axes) {
    out <- c(out,sprintf(tr("Dimension %d: %s%% of total inertia.","Dimens\u00e3o %d: %s%% da in\u00e9rcia total."),a,f(x$eigen$percent[match(a,x$eigen$dimension)],1)))
    for(cloud in c("row","col")) {
      z <- x[[paste0(cloud,"_top_axes")]]; z <- z[z$axis==a & z$status=="active",,drop=FALSE]; z <- .aff_interp_rank(z,"contribution",top)
      label <- if(cloud=="row") tr("Rows","Linhas") else tr("Columns","Colunas")
      if(nrow(z)) {
        detail <- vapply(seq_len(nrow(z)),function(i) sprintf("%s (CTR %s%%; cos\u00b2 %s)",z$point[i],f(100*z$contribution[i],1),f(z$cos2[i])),character(1))
        out <- c(out,sprintf(tr("%s, largest contributors: %s.","%s, maiores contribui\u00e7\u00f5es: %s."),label,paste(detail,collapse="; ")))
        if(any(is.finite(z$cos2)&z$cos2<.2)) out <- c(out,sprintf(tr("%s: some listed contributors have cos-squared below 0.20 on this axis; interpret their positions cautiously.","%s: algumas das contribui\u00e7\u00f5es listadas t\u00eam cos\u00b2 inferior a 0,20 neste eixo; interprete suas posi\u00e7\u00f5es com cautela."),label))
        if(any(z$low_mass %in% TRUE)) out <- c(out,sprintf(tr("%s: low-mass contributors require sensitivity analysis.","%s: contribui\u00e7\u00f5es de baixa massa exigem an\u00e1lise de sensibilidade."),label))
      }
    }
  }
  if(any(x$cells$low_expected %in% TRUE)) out <- c(out,sprintf(tr("%d reference cells have expected frequency below %s; this is a descriptive warning, not an inferential test.","%d c\u00e9lulas de refer\u00eancia t\u00eam frequ\u00eancia esperada inferior a %s; este \u00e9 um alerta descritivo, n\u00e3o um teste inferencial."),sum(x$cells$low_expected %in% TRUE),f(x$metadata$expected_cutoff,1)))
  if(identical(x$metadata$frequency_type,"fractional")) out <- c(out,tr("Fractional frequencies do not justify count-based inference.","Frequ\u00eancias fracion\u00e1rias n\u00e3o justificam infer\u00eancia baseada em contagens."))
  if(any(c(x$row_points$status,x$col_points$status)%in%"supplementary")) out <- c(out,tr("Supplementary points are projected and do not define the axes.","Pontos suplementares s\u00e3o projetados e n\u00e3o definem os eixos."))
  c(out,tr("Rankings reflect the stored filters. Contribution measures axis formation; cos-squared measures representation quality. Distances depend on scaling. Axis signs are arbitrary; any substantive axis label is a hypothesis, not a fact.","Os rankings refletem os filtros armazenados. A contribui\u00e7\u00e3o mede a forma\u00e7\u00e3o do eixo; o cos\u00b2 mede a qualidade de representa\u00e7\u00e3o. As dist\u00e2ncias dependem da escala. O sinal dos eixos \u00e9 arbitr\u00e1rio; qualquer denomina\u00e7\u00e3o substantiva \u00e9 uma hip\u00f3tese, n\u00e3o um fato."))
}
.aff_mca_narrative <- function(x,language,top=5L) {
  tr <- function(en,pt) .aff_tr(language,en,pt); f <- function(z,k=3L) .aff_fmt(z,language,k); top <- .aff_interp_top(top)
  out <- sprintf(tr("MCA method: %s.","M\u00e9todo de ACM: %s."),x$method)
  if(x$method=="JCA") out <- c(out,tr("JCA fit is global; ordinary per-axis inertia percentages, contributions and cos-squared are not reported.","O ajuste JCA \u00e9 global; percentuais ordin\u00e1rios de in\u00e9rcia por eixo, contribui\u00e7\u00f5es e cos\u00b2 n\u00e3o s\u00e3o apresentados."))
  for(a in unique(x$categories$dimension)) {
    if(x$method!="JCA") {
      p <- x$inertia$percent[match(a,x$inertia$dimension)]
      if(is.finite(p)) out <- c(out,sprintf(tr("Dimension %d: %s%% of method-specific inertia.","Dimens\u00e3o %d: %s%% da in\u00e9rcia espec\u00edfica do m\u00e9todo."),a,f(p,1)))
    }
    z <- x$rankings$categories; z <- z[z$dimension==a & z$role=="active",,drop=FALSE]; z <- .aff_interp_rank(z,"contribution",top)
    if(nrow(z)) {
      detail <- vapply(seq_len(nrow(z)),function(i) sprintf("%s (CTR %s%%; cos\u00b2 %s)",z$label[i],f(100*z$contribution[i],1),f(z$cos2[i])),character(1))
      out <- c(out,sprintf(tr("Dimension %d, largest active category contributors: %s.","Dimens\u00e3o %d, categorias ativas de maior contribui\u00e7\u00e3o: %s."),a,paste(detail,collapse="; ")))
      if(any(is.finite(z$cos2)&z$cos2<.2)) out <- c(out,sprintf(tr("Dimension %d: some listed contributors have cos-squared below 0.20; interpret positions cautiously.","Dimens\u00e3o %d: algumas contribui\u00e7\u00f5es listadas t\u00eam cos\u00b2 inferior a 0,20; interprete as posi\u00e7\u00f5es com cautela."),a))
      # Contrast poles only if both sides contain a well-represented active contributor.
      keep <- which(is.finite(z$cos2)&z$cos2>=.2&z$above_average%in%TRUE&is.finite(z$coordinate))
      pos <- z$label[keep[z$coordinate[keep]>0]]; neg <- z$label[keep[z$coordinate[keep]<0]]
      if(length(pos)&&length(neg)) out <- c(out,sprintf(tr("Possible descriptive axis contrast (not a confirmed construct): %s versus %s.","Poss\u00edvel contraste descritivo do eixo (n\u00e3o constitui construto confirmado): %s versus %s."),paste(pos,collapse=", "),paste(neg,collapse=", ")))
      if(any(z$sparse %in% TRUE)) out <- c(out,sprintf(tr("Dimension %d: rare categories occur among the largest contributors; inspect sensitivity without automatic deletion.","Dimens\u00e3o %d: categorias raras est\u00e3o entre as maiores contribui\u00e7\u00f5es; avalie a sensibilidade sem exclus\u00e3o autom\u00e1tica."),a))
    }
    vc <- x$rankings$variables; vc <- .aff_interp_rank(vc[vc$dimension==a,,drop=FALSE],"contribution",top)
    if(nrow(vc)) out <- c(out,sprintf(tr("Dimension %d, largest variable contributions: %s.","Dimens\u00e3o %d, maiores contribui\u00e7\u00f5es de vari\u00e1veis: %s."),a,paste(vapply(seq_len(nrow(vc)),function(i) sprintf("%s (CTR %s%%)",vc$variable[i],f(100*vc$contribution[i],1)),character(1)),collapse="; ")))
    vt <- x$rankings$v_test; vt <- vt[vt$dimension==a & is.finite(vt$v_test),,drop=FALSE]; vt <- utils::head(vt[order(-abs(vt$v_test)),,drop=FALSE],top)
    if(nrow(vt)) out <- c(out,sprintf(tr("Dimension %d, largest absolute descriptive v-tests: %s.","Dimens\u00e3o %d, maiores valores-teste descritivos em m\u00f3dulo: %s."),a,paste(vapply(seq_len(nrow(vt)),function(i) sprintf("%s (%s)",vt$label[i],f(vt$v_test[i])),character(1)),collapse="; ")))
    # Report magnitude without exposing respondent identifiers.
    ir <- x$individuals[x$individuals$dimension==a,,drop=FALSE]; ir <- .aff_interp_rank(ir,"contribution",1L)
    if(nrow(ir)) out <- c(out,sprintf(tr("Dimension %d, largest individual contribution share: %s%% (cos-squared %s); descriptive only.","Dimens\u00e3o %d, maior contribui\u00e7\u00e3o individual: %s%% (cos\u00b2 %s); medida descritiva."),a,f(100*ir$contribution[1L],1),f(ir$cos2[1L])))
    v <- x$rankings$eta2; v <- .aff_interp_rank(v[v$dimension==a,,drop=FALSE],"eta2",top)
    if(nrow(v)) out <- c(out,sprintf(tr("Dimension %d, strongest descriptive eta-squared associations: %s.","Dimens\u00e3o %d, maiores associa\u00e7\u00f5es descritivas por eta\u00b2: %s."),a,paste(vapply(seq_len(nrow(v)),function(i) sprintf("%s (\u03b7\u00b2 %s; %s)",v$variable[i],f(v$eta2[i]),if(v$role[i]=="active") tr("active","ativa") else tr("supplementary","suplementar")),character(1)),collapse="; ")))
  }
  if(x$method=="indicator") out <- c(out,tr("Raw indicator inertia may understate cross-variable structure; adjusted inertia uses different denominators.","A in\u00e9rcia indicadora bruta pode subestimar a estrutura entre vari\u00e1veis; a in\u00e9rcia ajustada usa denominadores diferentes."))
  if(x$method=="adjusted") out <- c(out,tr("Adjusted category cos-squared is backend-specific; cumulative quality may be unavailable.","O cos\u00b2 das categorias na ACM ajustada \u00e9 espec\u00edfico do motor; a qualidade acumulada pode estar indispon\u00edvel."))
  if(x$method %in% c("Burt","adjusted")) out <- c(out,tr("Individual contribution refers to the projected score cloud, not corrected inertia.","A contribui\u00e7\u00e3o individual refere-se \u00e0 nuvem de escores projetados, n\u00e3o \u00e0 in\u00e9rcia corrigida."))
  if(!isTRUE(x$metadata$v_test_available)) out <- c(out,tr("Descriptive v-tests are unavailable for this geometry or weighting.","Valores-teste descritivos est\u00e3o indispon\u00edveis para esta geometria ou pondera\u00e7\u00e3o."))
  else out <- c(out,tr("V-tests describe standardized group means; axes were estimated from the data, so these are not confirmatory p-values.","Os valores-teste descrevem m\u00e9dias padronizadas de grupos; os eixos foram estimados nos dados, portanto n\u00e3o constituem valores de p confirmat\u00f3rios."))
  if(identical(x$metadata$weight_type,"descriptive")) out <- c(out,tr("Weights describe the fitted geometry, not design-based inference.","Os pesos descrevem a geometria ajustada, n\u00e3o a infer\u00eancia baseada no delineamento."))
  if(any(x$categories$role=="passive")) out <- c(out,tr("Passive categories do not define the active solution.","Categorias passivas n\u00e3o definem a solu\u00e7\u00e3o ativa."))
  if(any(x$categories$role=="supplementary")) out <- c(out,tr("Supplementary categories do not define the active axes.","Categorias suplementares n\u00e3o definem os eixos ativos."))
  nflag <- length(unique(x$individuals$individual[x$individuals$atypical %in% TRUE]))
  c(out,sprintf(tr("%d respondents were flagged by selected-axis distance; this is descriptive and removes no observations.","%d respondentes foram sinalizados pela dist\u00e2ncia nos eixos selecionados; o diagn\u00f3stico \u00e9 descritivo e n\u00e3o exclui observa\u00e7\u00f5es."),nflag),tr("Rankings reflect the stored filters. Use contribution and cos-squared jointly. Inspect rare categories and possible arch effects; axis names are tentative hypotheses, not confirmed constructs.","Os rankings refletem os filtros armazenados. Use contribui\u00e7\u00e3o e cos\u00b2 conjuntamente. Examine categorias raras e poss\u00edvel efeito de ferradura; nomes dos eixos s\u00e3o hip\u00f3teses provis\u00f3rias, n\u00e3o construtos confirmados."))
}
#' @export
interpret.agri_ca_diagnostics <- function(x,...,language=c("en","pt-BR"),top=3L) .aff_ca_narrative(x,.aff_language(language),top)
#' @export
interpret.agri_mca_diagnostics <- function(x,...,language=c("en","pt-BR"),top=5L) .aff_mca_narrative(x,.aff_language(language),top)
#' @export
interpret.agri_mca_inertia <- function(x,...,language=c("en","pt-BR"),top=5L) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt); f <- function(z) if(length(z)==1L&&is.finite(z)) paste0(.aff_fmt(z,language,2),"%") else .aff_fmt(z,language,2); top <- .aff_interp_top(top)
  t <- utils::head(x$spectrum,top)
  c(sprintf(tr("Full indicator spectrum: %d variables, %d categories; %d axes exceed 1/Q.","Espectro indicador completo: %d vari\u00e1veis, %d categorias; %d eixos excedem 1/Q."),x$Q,x$J,sum(x$spectrum$above_average)),vapply(seq_len(nrow(t)),function(i) sprintf(tr("Dimension %d: indicator %s; Burt %s; Benz\u00e9cri %s; Greenacre %s.","Dimens\u00e3o %d: indicadora %s; Burt %s; Benz\u00e9cri %s; Greenacre %s."),t$dimension[i],f(t$indicator_percent[i]),f(t$Burt_percent[i]),f(t$Benzecri_percent[i]),f(t$Greenacre_percent[i])),character(1)),tr("Benz\u00e9cri and Greenacre share adjusted numerators but use distinct denominators. Greenacre percentages need not sum to 100. Undefined values are not zero. These descriptive criteria neither select a confirmed dimension count nor change the fitted coordinates.","Benz\u00e9cri e Greenacre compartilham os numeradores ajustados, mas usam denominadores distintos. Os percentuais de Greenacre n\u00e3o precisam somar 100. Valores indefinidos n\u00e3o s\u00e3o zeros. Esses crit\u00e9rios descritivos n\u00e3o confirmam o n\u00famero de dimens\u00f5es nem modificam as coordenadas ajustadas."))
}
#' @export
interpret.agri_form_arch <- function(x,...,language=c("en","pt-BR")) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt); f <- function(z) .aff_fmt(z,language)
  c(sprintf(tr("Axes %s: linear R\u00b2 %s, quadratic R\u00b2 %s, increment %s.","Eixos %s: R\u00b2 linear %s, R\u00b2 quadr\u00e1tico %s, incremento %s."),paste(x$axes,collapse=", "),f(x$linear_r2),f(x$quadratic_r2),f(x$delta_r2)),tr("The increment describes possible curvature. Map points are dependent; this is not a significance test, proof of unidimensionality or justification for automatic detrending.","O incremento descreve poss\u00edvel curvatura. Os pontos do mapa s\u00e3o dependentes; isso n\u00e3o constitui teste de signific\u00e2ncia, prova de unidimensionalidade nem justificativa para remo\u00e7\u00e3o autom\u00e1tica da curvatura."))
}
#' @export
interpret.agri_form_catpca <- function(x,...,language=c("en","pt-BR")) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  c(sprintf(tr("CATPCA using %s; %d variables and %d retained dimensions.","CATPCA com %s; %d vari\u00e1veis e %d dimens\u00f5es retidas."),x$engine,length(x$active),ncol(x$individuals$coord)),if(isTRUE(x$iteration_limit_reached)) tr("Iteration limit reached; inspect convergence before interpretation.","Limite de itera\u00e7\u00f5es atingido; examine a converg\u00eancia antes da interpreta\u00e7\u00e3o."),tr("Optimal scaling is not ordered MCA. Interpret transformed variables and scores under their declared measurement scales.","Escalonamento \u00f3timo n\u00e3o equivale \u00e0 ACM ordenada. Interprete vari\u00e1veis transformadas e escores segundo as escalas de mensura\u00e7\u00e3o declaradas."))
}

# Localized narrative for pre-existing result classes. Engine identifiers, user
# labels and original backend messages are deliberately kept verbatim.
.aff_interpret_pt <- function(x,top=4L) {
  f <- function(z,k=3L) .aff_fmt(z,"pt-BR",k)
  p <- function(z) if(length(z)==1L&&is.finite(z)) format.pval(z,digits=3,eps=1e-12,decimal.mark=",") else "indispon\u00edvel"
  switch(class(x)[1L],
    agri_form_plan={
      goal <- switch(x$goal,explore="explora\u00e7\u00e3o",association="associa\u00e7\u00e3o",dimension="dimensionalidade",typology="tipologia",x$goal)
      rec <- x$recommendations; reason <- c(quality="Auditar aus\u00eancias, duplicidades, categorias raras e consist\u00eancia antes da infer\u00eancia.",association="Selecionar testes conforme o delineamento, as contagens esperadas, a ordem e a depend\u00eancia das respostas.",dimension="Escolher o m\u00e9todo segundo os tipos de vari\u00e1veis e a geometria pertinente.",typology="Construir grupos explorat\u00f3rios e examinar sua estabilidade.")
      c(sprintf("Objetivo da an\u00e1lise: %s.",goal),vapply(seq_len(nrow(rec)),function(i) sprintf("M\u00e9todo recomendado: %s. %s",rec$method[i],if(rec$stage[i]%in%names(reason)) unname(reason[rec$stage[i]]) else "Consultar o plano armazenado."),character(1)),if(length(x$audit$passive_categories)) "Categorias sem\u00e2nticas passivas foram registradas; considere a ACM espec\u00edfica.",if(nrow(x$audit$semantic_missing)) "As aus\u00eancias sem\u00e2nticas exigem tratamento distinto de aus\u00eancias comuns.",if(length(x$warnings)) "Consulte tamb\u00e9m os alertas originais do plano; o delineamento deve orientar a infer\u00eancia.")
    },
    agri_assoc_test=c(sprintf("M\u00e9todo: %s; p = %s.",x$method,p(x$p_value)),if(length(x$p_value)==1L&&is.finite(x$p_value)) if(x$p_value<.05) "H\u00e1 evid\u00eancia contra a hip\u00f3tese nula ao n\u00edvel de 0,05." else "N\u00e3o h\u00e1 evid\u00eancia suficiente contra a hip\u00f3tese nula ao n\u00edvel de 0,05.","Associa\u00e7\u00e3o estat\u00edstica n\u00e3o estabelece causalidade."),
    agri_assoc_effect=c(sprintf("V de Cram\u00e9r%s: %s.",if(isTRUE(x$bias_correct)) " corrigido" else "",f(x$cramers_v)),if(length(x$cramers_v_confint)==2L&&all(is.finite(x$cramers_v_confint))) sprintf("Intervalo de %s%%: %s a %s (%s).",f(100*x$conf_level,1),f(x$cramers_v_confint[1]),f(x$cramers_v_confint[2]),x$ci_method),if(length(x$odds_ratio)==1L&&is.finite(x$odds_ratio)) sprintf("Raz\u00e3o de chances: %s; interpretar segundo a codifica\u00e7\u00e3o de refer\u00eancia.",f(x$odds_ratio)),if(!is.null(x$ordinal_measures)&&nrow(x$ordinal_measures)) "As medidas ordinais est\u00e3o dispon\u00edveis na tabela do resultado.",if(!is.null(x$directional_measures)&&nrow(x$directional_measures)) "As medidas direcionais dependem da vari\u00e1vel-alvo."),
    agri_assoc_table={r<-assoc_residuals(x);r<-utils::head(r[order(abs(r$residual),decreasing=TRUE),,drop=FALSE],.aff_interp_top(top));c(sprintf("Total da tabela: %s; menor frequ\u00eancia esperada: %s; %s%% das c\u00e9lulas abaixo de 5.",f(x$n,2),f(x$sparse$min_expected,2),f(100*x$sparse$prop_below_5,1)),vapply(seq_len(nrow(r)),function(i) sprintf("C\u00e9lula %s x %s: observada %s; esperada %s; res\u00edduo ajustado %s.",r$row[i],r$column[i],f(r$observed[i],2),f(r$expected[i],2),f(r$residual[i],2)),character(1)),"A leitura dos res\u00edduos \u00e9 explorat\u00f3ria e depende da adequa\u00e7\u00e3o do teste e do delineamento.")},
    agri_typology=c(sprintf("Tipologia explorat\u00f3ria com %d grupos, m\u00e9todo %s, dimens\u00f5es %s.",x$k,x$method,paste(x$dims,collapse=", ")),"Os grupos n\u00e3o demonstram popula\u00e7\u00f5es naturais nem classes causais."),
    agri_mixed=c(sprintf("An\u00e1lise de dados mistos com %s: %d vari\u00e1veis quantitativas e %d categ\u00f3ricas.",x$engine,length(x$quantitative),length(x$categorical)),"Interpretar as dimens\u00f5es pelas contribui\u00e7\u00f5es e pela qualidade de representa\u00e7\u00e3o."),
    agri_assoc_stratified={g<-if(!is.null(x$overall)&&"general"%in%rownames(x$overall))x$overall["general",]else NULL;c(if(!is.null(g))sprintf("CMH geral: estat\u00edstica %s; gl %s; p = %s.",f(as.numeric(g$Chisq)),f(as.numeric(g$Df),0),p(as.numeric(g$Prob)))else sprintf("Associa\u00e7\u00e3o avaliada em %d estratos.",dim(x$table)[3]),if(!is.null(x$mantel_haenszel))sprintf("Raz\u00e3o de chances comum de Mantel-Haenszel: %s.",f(unname(x$mantel_haenszel$estimate))),if(!is.null(x$breslow_day))sprintf("Teste de Breslow-Day: p = %s; examine a heterogeneidade antes de interpretar uma raz\u00e3o comum.",p(x$breslow_day$p.value)))},
    agri_assoc_paired=c(sprintf("Respostas pareadas analisadas com %s; p = %s.",x$result$method,p(x$p_value)),"Testes para amostras independentes n\u00e3o preservam a depend\u00eancia das respostas."),
    agri_assoc_ordinal=c(vapply(seq_len(nrow(x$measures)),function(i)sprintf("%s: %s (intervalo %s a %s).",x$measures$measure[i],f(x$measures$estimate[i]),f(x$measures$conf_low[i]),f(x$measures$conf_high[i])),character(1)),if(!is.null(x$trend_test))sprintf("Teste linear por linear: p = %s.",p(coin::pvalue(x$trend_test)))),
    agri_multiselect_assoc=c(sprintf("Infer\u00eancia de m\u00faltipla resposta pelo motor MRCV (%s), preservando a depend\u00eancia intrarrespondente.",x$mode),if(length(x$p_value)==1L&&is.finite(x$p_value))sprintf("Rao-Scott de segunda ordem: qui-quadrado %s; gl %s; p = %s.",f(x$statistic),f(x$df,2),p(x$p_value))else "Consulte os componentes do teste armazenados pelo motor."),
    agri_weight_diagnostics={s<-x$summary;c(sprintf("Tamanho amostral bruto: %d; tamanho efetivo de Kish: %s (%s%%).",s$raw_n,f(s$kish_ess,1),f(100*s$ess_ratio,1)),sprintf("CV dos pesos: %s; efeito de delineamento de Kish devido apenas aos pesos: %s.",f(s$cv_weights),f(s$kish_design_effect)),if(!is.null(x$trimming_sensitivity))"O truncamento \u00e9 apenas diagn\u00f3stico de sensibilidade; os pesos n\u00e3o foram modificados.")},
    agri_mca_ordered=c(sprintf("ACM ordenada com %s, %d vari\u00e1veis.",x$engine,length(x$active)),sprintf("Primeira dimens\u00e3o: %s%% da in\u00e9rcia ajustada espec\u00edfica do motor.",f(x$inertia$percent[1],1)),"A ordem das categorias foi preservada; n\u00e3o houve substitui\u00e7\u00e3o por ACM nominal."),
    agri_mca_between=c(sprintf("ACM entre classes com %s; agrupamento %s.",x$engine,x$group),sprintf("Estrutura entre classes: %s%% da in\u00e9rcia total.",f(100*x$between_ratio,2)),"A separa\u00e7\u00e3o dos grupos \u00e9 descritiva sem delineamento inferencial espec\u00edfico."),
    agri_sparse_categories=c(sprintf("%d categorias sinalizadas pelos limiares de frequ\u00eancia ou propor\u00e7\u00e3o.",nrow(x$flagged)),if(x$action=="collapse")sprintf("%d recodifica\u00e7\u00f5es expl\u00edcitas foram registradas.",nrow(x$mapping))else "Nenhuma categoria foi agrupada automaticamente."),
    agri_schema_diff=c(sprintf("Compara\u00e7\u00e3o de esquemas: %d vari\u00e1veis acrescentadas, %d removidas.",length(x$added_variables),length(x$removed_variables)),sprintf("Altera\u00e7\u00f5es: %d de tipo, %d de n\u00edveis e %d de metadados.",nrow(x$type_changes),nrow(x$level_changes),nrow(x$metadata_changes))),
    .aff_abort("No Portuguese interpretation is registered for this class."))
}

# Existing stability objects may not store successful draws or applied levels.
# Report only the recorded values; calibration and alignment belong to stage 05.
.aff_stability_narrative <- function(x,language) {
  tr <- function(en,pt) .aff_tr(language,en,pt)
  out <- sprintf(tr("Bootstrap engine: %s.","Motor de bootstrap: %s."),x$backend)
  if(length(x$B)==1L&&is.finite(x$B)) out <- c(out,sprintf(tr("Requested replicates: %s.","R\u00e9plicas solicitadas: %s."),.aff_fmt(x$B,language,0)))
  if(length(x$successful)==1L&&is.finite(x$successful)) out <- c(out,sprintf(tr("Recorded successful replicates: %s.","R\u00e9plicas bem-sucedidas registradas: %s."),.aff_fmt(x$successful,language,0)))
  else out <- c(out,tr("The number of successful replicates is not recorded.","O n\u00famero de r\u00e9plicas bem-sucedidas n\u00e3o est\u00e1 registrado."))
  if(length(x$conf_level)==1L&&is.finite(x$conf_level)) out <- c(out,sprintf(tr("Confidence level requested or recorded: %s%%; verify the backend's actual interval or region contract.","N\u00edvel de confian\u00e7a solicitado ou registrado: %s%%; verifique o contrato efetivo dos intervalos ou regi\u00f5es do motor."),.aff_fmt(100*x$conf_level,language,1)))
  c(out,tr("Resampling summaries do not establish population coverage, axis stability or significance by themselves. Inspect alignment, failures, sampling design and interval method.","Resumos de reamostragem n\u00e3o estabelecem por si s\u00f3s cobertura populacional, estabilidade dos eixos ou signific\u00e2ncia. Examine alinhamento, falhas, delineamento e m\u00e9todo dos intervalos."))
}
#' @export
interpret.agri_ca_stability <- function(x,...,language=c("en","pt-BR")) .aff_stability_narrative(x,.aff_language(language))
#' @export
interpret.agri_mca_stability <- function(x,...,language=c("en","pt-BR")) .aff_stability_narrative(x,.aff_language(language))

#' @export
interpret.agri_boot_metrics <- function(x,...,language=c("en","pt-BR")) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  c(sprintf(tr("%d of %d total refits succeeded (scheme: %s).","%d de %d reajustes totais foram conclu\u00eddos (esquema: %s)."),x$successful,x$B,x$metadata$scheme),
    sprintf(tr("%d metric rows have reported percentile intervals.","%d linhas de m\u00e9tricas apresentam intervalos percentis."),sum(is.finite(x$summary$lower))),
    if(any(x$axis_diagnostics$reference_near_tie)) tr("Some reference eigenaxes have near ties; axis-specific interpretation is unstable.","H\u00e1 eixos de refer\u00eancia com autovalores pr\u00f3ximos; a interpreta\u00e7\u00e3o por eixo \u00e9 inst\u00e1vel."),
    tr("Intervals condition on valid replicates. Ranking frequencies are descriptive, not posterior probabilities or significance tests.","Os intervalos s\u00e3o condicionais \u00e0s r\u00e9plicas v\u00e1lidas. As frequ\u00eancias dos rankings s\u00e3o descritivas, n\u00e3o probabilidades posteriores ou testes de signific\u00e2ncia."),
    tr("The rare-category ranking filter does not refit the geometry. Survey-weight inference is not implemented.","O filtro de categorias raras nos rankings n\u00e3o reajusta a geometria. A infer\u00eancia com pesos amostrais n\u00e3o est\u00e1 implementada."))
}
