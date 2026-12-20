#' Generate an automated reproducible form-analysis report
#'
#' @param x Raw form data or an `agri_form_analysis` object.
#' @param output_file Output file. Extension is added when omitted.
#' @param format `md`, `html`, `docx`, or `pdf`.
#' @param title Report title.
#' @param outcome Optional outcome when `x` is raw data.
#' @param variables Optional variables when `x` is raw data.
#' @param mca_method MCA method when `x` is raw data.
#' @param effect_B Bootstrap replicates when `x` is raw data.
#' @param plots Include compatible plots when `ggplot2` is installed.
#' @param keep_md Retain the intermediate Markdown source for rendered reports.
#' @param extras Optional named list of advanced agriFormFlow result objects to append
#'  to the report.
#' @param language Narrative language, English or Brazilian Portuguese.
#' @param interpretation Include deterministic narrative in addition to numerical tables.
#' @param top_n Maximum rows per axis in contribution rankings.
#' @param adjusted_inertia Include full ordinary MCA spectrum when eligible (requires an
#'  additional SVD).
#' @param metadata Optional `agri_survey_metadata` object from
#'  [form_survey_metadata()], rendered as a survey-metadata (AAPOR-style
#'  disclosure) section via [form_metadata_block()]. When `NULL` (default)
#'  the section is still emitted and declares that survey metadata were not
#'  reported; nothing is guessed.
#' @return Invisibly returns the normalized report path.
#' @export
#' @examples
#' set.seed(21)
#' d <- data.frame(region=factor(sample(c("N","S","C"),50,TRUE)),
#'   adopt=factor(sample(c("yes","no"),50,TRUE)),
#'   soil=factor(sample(c("tested","not"),50,TRUE)), area=rlnorm(50))
#' f1<-tempfile(fileext=".md"); form_report(d,f1,format="md",outcome="adopt",effect_B=9,
#'  plots=FALSE)
#' a <- form_analysis(d, outcome="adopt", mca_method="indicator", effect_B=0)
#' f2 <- tempfile(fileext=".md")
#' form_report(a, f2, format="md", plots=FALSE)
#' f3 <- tempfile(fileext=".md")
#' form_report(d, f3, format="md",
#'   variables=c("region","adopt","soil"),
#'   mca_method="indicator", effect_B=0)
form_report <- function(x, output_file = NULL, format = c("md","html","docx","pdf"),
                        title = "agriFormFlow questionnaire analysis",
                        outcome = NULL, variables = NULL, mca_method = "adjusted",
                        effect_B = 199, plots = TRUE, keep_md = TRUE, extras = list(),
                        language = c("en","pt-BR"), interpretation = TRUE,
                        top_n = 5L, adjusted_inertia = TRUE, metadata = NULL) {
  format<-match.arg(format); language<-.aff_language(language); top_n<-.aff_interp_top(top_n)
  for(flag in list(interpretation,adjusted_inertia)) if(!is.logical(flag)||length(flag)!=1L||is.na(flag)) .aff_abort("Interpretation and adjusted inertia controls must be logical scalars.")
  if(!is.null(metadata)&&!inherits(metadata,"agri_survey_metadata")) .aff_abort("`metadata` must be created by form_survey_metadata() or be NULL.")
  if(missing(title)&&language=="pt-BR") title<-"An\u00e1lise de question\u00e1rios agriFormFlow"
  analysis<-if(inherits(x,"agri_form_analysis"))x else form_analysis(x,variables=variables,outcome=outcome,mca_method=mca_method,effect_B=effect_B)
  ext<-switch(format,md="md",html="html",docx="docx",pdf="pdf")
  if(is.null(output_file))output_file<-file.path(getwd(),paste0("agriFormFlow_report.",ext))
  if(tolower(tools::file_ext(output_file))!=ext)output_file<-paste0(output_file,".",ext)
  output_file<-normalizePath(output_file,winslash="/",mustWork=FALSE);dir.create(dirname(output_file),recursive=TRUE,showWarnings=FALSE)
  md_file<-if(format=="md")output_file else file.path(dirname(output_file),paste0(tools::file_path_sans_ext(basename(output_file)),".md"))
  figdir<-file.path(dirname(md_file),paste0(tools::file_path_sans_ext(basename(md_file)),"_files"));if(plots&&requireNamespace("ggplot2",quietly=TRUE))dir.create(figdir,recursive=TRUE,showWarnings=FALSE)
  body<-.aff_analysis_markdown(analysis,title=title,plots=plots,figdir=figdir,md_dir=dirname(md_file),extras=extras,language=language,interpretation=interpretation,top_n=top_n,adjusted_inertia=adjusted_inertia,metadata=metadata)
  writeLines(enc2utf8(body),md_file,useBytes=TRUE)
  if(format=="md")return(invisible(output_file))
  .aff_require("rmarkdown",paste0(format," report rendering"))
  rmd<-tempfile(fileext=".Rmd",tmpdir=dirname(output_file));yaml<-c("---",paste0('title: "',gsub('"','\\\\"',title),'"'),switch(format,html="output: html_document",docx="output: word_document",pdf="output: pdf_document"),"---","")
  writeLines(enc2utf8(c(yaml,body[-seq_len(min(2,length(body)))])),rmd,useBytes=TRUE)
  fmt<-switch(format,html=rmarkdown::html_document(),docx=rmarkdown::word_document(),pdf=rmarkdown::pdf_document())
  rendered<-tryCatch(rmarkdown::render(rmd,output_format=fmt,output_file=basename(output_file),output_dir=dirname(output_file),quiet=TRUE,envir=new.env(parent=globalenv())),error=function(e).aff_abort("Report rendering failed: ",conditionMessage(e)))
  if(!keep_md&&file.exists(md_file))unlink(md_file)
  invisible(normalizePath(rendered,winslash="/",mustWork=FALSE))
}

.aff_analysis_markdown <- function(a,title,plots=TRUE,figdir=NULL,md_dir=getwd(),extras=list(),language="en",interpretation=TRUE,top_n=5L,adjusted_inertia=TRUE,metadata=NULL) {
  tr<-function(en,pt) .aff_tr(language,en,pt)
  narrative<-function(z,...) if(interpretation) report_text(z,language=language,...) else character()
  diag_tables<-function(z) .aff_report_geometry(z,language,top_n,adjusted_inertia,interpretation)
  lines<-c(paste0("# ",title),"",paste0(tr("Generated: ","Gerado em: "),format(Sys.time(),"%Y-%m-%d %H:%M:%S")),"",
           tr("## Analysis scope","## Escopo da an\u00e1lise"),"",paste0(tr("Selected variables: ","Vari\u00e1veis selecionadas: "),paste(a$variables,collapse=", ")),if(!is.null(a$outcome))paste0(tr("Focal outcome: ","Desfecho focal: "),a$outcome)else tr("No single focal outcome was specified.","N\u00e3o foi especificado um desfecho focal."),"")
  if(language=="pt-BR") lines<-c(lines,"Os identificadores das vari\u00e1veis, as colunas t\u00e9cnicas das tabelas e as mensagens originais dos motores s\u00e3o preservados.","")
  lines<-c(lines,if(is.null(metadata)) c(tr("## Survey metadata","## Metadados da pesquisa"),"",tr("Survey metadata not reported: no `form_survey_metadata()` object was supplied, so target population, frame, mode, field dates, response rate and weighting are not declared in this report.","Metadados da pesquisa n\u00e3o informados: nenhum objeto `form_survey_metadata()` foi fornecido, portanto popula\u00e7\u00e3o-alvo, cadastro/frame, modo, datas de campo, taxa de resposta e pondera\u00e7\u00e3o n\u00e3o s\u00e3o declarados neste relat\u00f3rio."),"") else c(form_metadata_block(metadata,language=language,heading_level=2L),""))
  lines<-c(lines,tr("## Data audit","## Auditoria dos dados"),"",paste0(tr("Rows: ","Linhas: "),a$audit$n,tr("; variables: ","; vari\u00e1veis: "),a$audit$p,tr("; duplicate rows: ","; linhas duplicadas: "),a$audit$duplicate_rows,"."),"",.aff_md_table(a$audit$variables),"")
  if(nrow(a$audit$rare_categories))lines<-c(lines,tr("### Rare categories","### Categorias raras"),"",.aff_md_table(a$audit$rare_categories),"")
  if(nrow(a$audit$semantic_missing))lines<-c(lines,tr("### Semantic nonresponse","### Aus\u00eancias sem\u00e2nticas"),"",.aff_md_table(a$audit$semantic_missing),"")
  lines<-c(lines,tr("## Method plan","## Plano metodol\u00f3gico"),"",.aff_md_table(a$plan$recommendations),"",paste(narrative(a$plan,style="plain",collapse=FALSE),collapse="\n\n"),"")
  if(nrow(a$summary$categorical))lines<-c(lines,tr("## Categorical summaries","## Resumos categ\u00f3ricos"),"",.aff_md_table(a$summary$categorical),"")
  if(nrow(a$summary$quantitative))lines<-c(lines,tr("## Quantitative summaries","## Resumos quantitativos"),"",.aff_md_table(a$summary$quantitative),"")
  if(inherits(a$association_matrix,"agri_assoc_matrix")) {
    lines<-c(lines,tr("## Pairwise association map","## Mapa de associa\u00e7\u00f5es par a par"),"",tr("The matrix reports a type-compatible effect measure for each pair. Measures may differ across cells and are stored separately in the analysis object.","A matriz apresenta uma medida de efeito compat\u00edvel com o tipo de cada par. As medidas podem diferir entre c\u00e9lulas e s\u00e3o armazenadas separadamente no objeto da an\u00e1lise."),"",.aff_md_table(as.data.frame(a$association_matrix$effect)),"")
    if(plots&&requireNamespace("ggplot2",quietly=TRUE)){fn<-file.path(figdir,"association_matrix.png");ggplot2::ggsave(fn,autoplot_form(a$association_matrix),width=7,height=6,dpi=180);rel<-gsub("\\\\","/",file.path(basename(figdir),basename(fn)));lines<-c(lines,paste0("![](",rel,")"),"")}
  }
  if(length(a$focal_associations)){
    lines<-c(lines,tr("## Focal association analyses","## An\u00e1lises de associa\u00e7\u00e3o focal"),"")
    for(nm in names(a$focal_associations)){
      z<-a$focal_associations[[nm]];lines<-c(lines,paste0("### ",gsub("__"," x ",nm,fixed=TRUE)),"")
      if(inherits(z,"agri_analysis_error")){lines<-c(lines,paste0(tr("Analysis not completed: ","An\u00e1lise n\u00e3o conclu\u00edda: "),z$error),"");next}
      lines<-c(lines,tr("Observed frequencies:","Frequ\u00eancias observadas"),"",.aff_md_table(as.data.frame.matrix(z$table$table)),"",narrative(z$test),"",narrative(z$effect),"",tr("Cell diagnostics:","Diagn\u00f3sticos das c\u00e9lulas"),"",.aff_md_table(z$residuals),"")
      if(plots&&requireNamespace("ggplot2",quietly=TRUE)){fn<-file.path(figdir,paste0("association_",gsub("[^A-Za-z0-9]+","_",nm),".png"));ggplot2::ggsave(fn,autoplot_form(z$table),width=6,height=4.5,dpi=180);rel<-gsub("\\\\","/",file.path(basename(figdir),basename(fn)));lines<-c(lines,paste0("![](",rel,")"),"")}
    }
  }
  lines<-c(lines,tr("## Dimensional analysis","## An\u00e1lise dimensional"),"")
  if(is.null(a$dimension))lines<-c(lines,tr("No dimensional analysis was triggered by the selected variable structure.","A estrutura das vari\u00e1veis selecionadas n\u00e3o acionou an\u00e1lise dimensional."),"")
  else if(inherits(a$dimension,"agri_analysis_error"))lines<-c(lines,paste0(tr("Requested dimensional analysis was not completed: ","A an\u00e1lise dimensional solicitada n\u00e3o foi conclu\u00edda: "),a$dimension$error),if(!is.null(a$dimension$suggestion))a$dimension$suggestion else "","")
  else {
    lines<-c(lines,paste(narrative(a$dimension,collapse=FALSE,top=top_n),collapse="\n\n"),"")
    lines<-c(lines,diag_tables(a$dimension))
    if(inherits(a$dimension,"agri_mca")) {
      # Restore the dimension-description section: native coordinate-based
      # description of the retained axes (no extra backend dependency).
      lines<-c(lines,tr("### MCA dimension description","### Descri\u00e7\u00e3o das dimens\u00f5es da ACM"),"")
      dd<-tryCatch(mca_dimdesc(a$dimension,top=top_n,engine="native"),error=function(e)e)
      if(inherits(dd,"error")) lines<-c(lines,paste0(tr("Dimension description not available: ","Descri\u00e7\u00e3o das dimens\u00f5es indispon\u00edvel: "),conditionMessage(dd)),"")
      else {
        if(!is.null(dd$variables)&&nrow(dd$variables))lines<-c(lines,tr("Variables by descriptive eta-squared:","Vari\u00e1veis por eta\u00b2 descritivo:"),"",.aff_md_table(dd$variables),"")
        if(!is.null(dd$categories)&&nrow(dd$categories))lines<-c(lines,tr("Categories by descriptive v-test / mean coordinate:","Categorias por valor-teste descritivo / coordenada m\u00e9dia:"),"",.aff_md_table(dd$categories),"")
        lines<-c(lines,tr("Axes were estimated from the same data; these summaries are descriptive and carry no confirmatory p-values.","Os eixos foram estimados nos mesmos dados; esses resumos s\u00e3o descritivos e n\u00e3o trazem valores de p confirmat\u00f3rios."),"")
      }
    }
    if(plots&&inherits(a$dimension,c("agri_ca","agri_mca"))&&requireNamespace("ggplot2",quietly=TRUE)&&ncol(if(inherits(a$dimension,"agri_ca"))a$dimension$row$principal else a$dimension$categories$coord)>=2){fn<-file.path(figdir,"dimensional_map.png");ggplot2::ggsave(fn,autoplot_form(a$dimension),width=7,height=5.5,dpi=180);rel<-gsub("\\\\","/",file.path(basename(figdir),basename(fn)));lines<-c(lines,paste0("![](",rel,")"),"")}
  }
  if(length(extras)) {
    lines<-c(lines,tr("## Advanced categorical analyses","## An\u00e1lises categ\u00f3ricas avan\u00e7adas"),"")
    nms<-names(extras);if(is.null(nms)||any(!nzchar(nms)))nms<-paste0(tr("Analysis ","An\u00e1lise "),seq_along(extras))
    for(i in seq_along(extras)){z<-extras[[i]]
      if(inherits(z,c("agri_response_quality","agri_form_consistency","agri_form_reliability","agri_composite_reliability","agri_form_efa","agri_form_cfa","agri_form_invariance","agri_form_irt","agri_form_itemfit","agri_form_irt_scores","agri_form_dif","agri_form_lca","agri_form_lca_compare","agri_form_lca_diagnostics","agri_form_lca_boot","agri_form_lca_typology","agri_form_regression","agri_form_prediction","agri_form_marginal","agri_form_reg_validation","agri_missing_diagnostics","agri_form_mi","agri_mi_regression","agri_missing_sensitivity","agri_effective_n","agri_sample_adequacy","agri_small_exact","agri_power_simulation","agri_nonprob","agri_text","agri_text_summary","agri_text_ca","agri_text_cluster","agri_text_topics","agri_form_network","agri_network_boot","agri_form_ega","agri_ega_boot","agri_network_compare","agri_choice_design","agri_choice_fit","agri_choice_prediction","agri_choice_value","agri_form_bws","agri_rank_preference","agri_long_audit","agri_long_transition","agri_markov_scenario","agri_long_fit","agri_latent_transition","agri_long_invariance","agri_ml_fit","agri_ml_validation","agri_ml_cv","agri_ml_importance","agri_ml_shap"))) {lines<-c(lines,paste0("### ",nms[i]),"",if(interpretation) report_text(z,language=language,collapse=FALSE) else character(),"",.aff_report_geometry(form_table(z,language=language),language,top_n,adjusted_inertia,interpretation));next}
      if(inherits(z,"agri_form_tables")) {lines<-c(lines,paste0("### ",nms[i]),"",.aff_report_geometry(z,language,top_n,adjusted_inertia,interpretation));next}
      lines<-c(lines,paste0("### ",nms[i]),"",paste(tryCatch(narrative(z,style="plain",collapse=FALSE,top=top_n),error=function(e)paste0(tr("Could not summarize: ","N\u00e3o foi poss\u00edvel interpretar: "),conditionMessage(e))),collapse="\n\n"),"")
      lines<-c(lines,diag_tables(z))
      if(inherits(z,"agri_assoc_ordinal"))lines<-c(lines,.aff_md_table(z$measures),"")
      if(inherits(z,"agri_assoc_stratified")&&!is.null(z$stratum_odds_ratios))lines<-c(lines,.aff_md_table(z$stratum_odds_ratios),"")
      if(inherits(z,"agri_weight_diagnostics"))lines<-c(lines,.aff_md_table(z$summary),"")
      if(inherits(z,"agri_mca_dimdesc")){lines<-c(lines,tr("#### MCA dimension description","#### Descri\u00e7\u00e3o das dimens\u00f5es da ACM"),"");if(!is.null(z$variables))lines<-c(lines,.aff_md_table(z$variables),"");if(!is.null(z$categories)&&nrow(z$categories))lines<-c(lines,.aff_md_table(z$categories),"")}
    }
  }
  lines<-c(lines,if(interpretation) tr("## Interpretation and limitations","## Interpreta\u00e7\u00e3o e limita\u00e7\u00f5es") else tr("## Methodological limitations","## Limita\u00e7\u00f5es metodol\u00f3gicas"),"",paste(narrative(a,style="plain",collapse=FALSE,top=top_n),collapse="\n\n"),"",
           tr("The report describes statistical associations and exploratory multivariate structure. Population generalization requires a sampling design that supports it, and statistical association does not establish causality.","O relat\u00f3rio descreve associa\u00e7\u00f5es estat\u00edsticas e estrutura multivariada explorat\u00f3ria. A generaliza\u00e7\u00e3o populacional requer delineamento amostral adequado; associa\u00e7\u00e3o estat\u00edstica n\u00e3o estabelece causalidade."),"",
           tr("## Reproducibility","## Reprodutibilidade"),"","```text",paste(utils::capture.output(utils::sessionInfo()),collapse="\n"),"```","")
  lines
}

# Report tables use the stored diagnostics. Respondent identifiers are not
# included in automatic rankings; analysts can inspect them explicitly.
.aff_report_geometry <- function(x,language,top_n,adjusted_inertia,interpretation) {
  tr<-function(en,pt) .aff_tr(language,en,pt)
  section<-function(title,table) c(paste0("### ",title),"",.aff_md_table(table),"")
  note<-function(z) if(interpretation) c(report_text(z,language=language,collapse=FALSE,top=top_n),"") else character()
  lines<-character()
  if(inherits(x,"agri_form_tables")) {
    for(n in names(x$display)) lines<-c(lines,section(x$captions[[n]],x$display[[n]]))
    return(c(lines,tr("### Methodological notes","### Notas metodol\u00f3gicas"),"",paste0("- ",x$notes),""))
  }
  if(inherits(x,"agri_ca")) x<-ca_diagnostics(x,axes=seq_len(min(2,ncol(x$row$principal))),top_n=top_n)
  fit<-NULL
  if(inherits(x,"agri_mca")) {fit<-x; x<-mca_diagnostics(x,top_n=top_n)}
  if(inherits(x,"agri_ca_diagnostics")) {
    lines<-c(section(tr("Eigenvalues and inertia","Autovalores e in\u00e9rcia"),x$eigen),
      section(tr("Row contributions","Contribui\u00e7\u00f5es das linhas"),x$row_top_axes),
      section(tr("Column contributions","Contribui\u00e7\u00f5es das colunas"),x$col_top_axes),
      section(tr("Cell contributions to reference chi-square","Contribui\u00e7\u00f5es das c\u00e9lulas ao qui-quadrado de refer\u00eancia"),x$cell_top_reference))
  }
  if(inherits(x,"agri_mca_diagnostics")) {
    lines<-c(section(tr("Method-specific inertia","In\u00e9rcia espec\u00edfica do m\u00e9todo"),x$inertia),
      section(tr("Active category contributions","Contribui\u00e7\u00f5es das categorias ativas"),x$rankings$categories),
      section(tr("Active variable contributions","Contribui\u00e7\u00f5es das vari\u00e1veis ativas"),x$rankings$variables),
      section(tr("Descriptive eta-squared","Eta\u00b2 descritivo"),x$rankings$eta2),
      section(tr("Descriptive v-tests","Valores-teste descritivos"),x$rankings$v_test))
    if(adjusted_inertia && !is.null(fit) && fit$method%in%c("indicator","Burt","adjusted") && !length(fit$passive) && is.null(fit$row_weights)) {
      z<-tryCatch(mca_inertia(fit),error=function(e)e)
      if(inherits(z,"error")) lines<-c(lines,paste0(tr("Adjusted spectrum not available: ","Espectro ajustado indispon\u00edvel: "),conditionMessage(z)),"")
      else lines<-c(lines,section(tr("Full ordinary MCA spectrum","Espectro completo da ACM ordin\u00e1ria"),z$spectrum),section(tr("Descriptive dimension criteria","Crit\u00e9rios descritivos de dimensionalidade"),z$criteria),note(z))
    }
  }
  if(inherits(x,"agri_mca_inertia")) lines<-c(section(tr("Full ordinary MCA spectrum","Espectro completo da ACM ordin\u00e1ria"),x$spectrum),section(tr("Descriptive dimension criteria","Crit\u00e9rios descritivos de dimensionalidade"),x$criteria))
  if(inherits(x,"agri_boot_metrics")) {
    z <- x$summary
    keep <- z$metric=="contribution" & is.finite(z$rank_point) & z$rank_point<=top_n
    lines<-c(section(tr("Bootstrap contribution rankings","Rankings bootstrap de contribui\u00e7\u00e3o"),z[keep,,drop=FALSE]),
      section(tr("Bootstrap inertia","In\u00e9rcia bootstrap"),z[z$cloud=="spectrum",c("dimension","metric","estimate","lower","upper","n_valid"),drop=FALSE]),
      section(tr("Axis stability","Estabilidade dos eixos"),x$axis_diagnostics),
      section(tr("Rare category omission risks","Risco de omiss\u00e3o de categorias raras"),x$rare_risk[x$rare_risk$sparse,,drop=FALSE]),
      section(tr("Bootstrap settings","Configura\u00e7\u00f5es do bootstrap"),data.frame(B=x$B,successful=x$successful,conf_level=x$conf_level,scheme=x$metadata$scheme)))
  }
  if(inherits(x,"agri_form_arch")) lines<-section(tr("Descriptive curvature","Curvatura descritiva"),data.frame(linear_r2=x$linear_r2,quadratic_r2=x$quadratic_r2,delta_r2=x$delta_r2))
  lines
}
