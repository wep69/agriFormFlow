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
#' @param extras Optional named list of advanced agriFormFlow result objects to append to the report.
#' @return Invisibly returns the normalized report path.
#' @export
#' @examples
#' set.seed(21)
#' d <- data.frame(region=factor(sample(c("N","S","C"),50,TRUE)),
#'   adopt=factor(sample(c("yes","no"),50,TRUE)),
#'   soil=factor(sample(c("tested","not"),50,TRUE)), area=rlnorm(50))
#' f1<-tempfile(fileext=".md"); form_report(d,f1,format="md",outcome="adopt",effect_B=9,plots=FALSE)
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
                        effect_B = 199, plots = TRUE, keep_md = TRUE, extras = list()) {
  format<-match.arg(format)
  analysis<-if(inherits(x,"agri_form_analysis"))x else form_analysis(x,variables=variables,outcome=outcome,mca_method=mca_method,effect_B=effect_B)
  ext<-switch(format,md="md",html="html",docx="docx",pdf="pdf")
  if(is.null(output_file))output_file<-file.path(getwd(),paste0("agriFormFlow_report.",ext))
  if(tolower(tools::file_ext(output_file))!=ext)output_file<-paste0(output_file,".",ext)
  output_file<-normalizePath(output_file,winslash="/",mustWork=FALSE);dir.create(dirname(output_file),recursive=TRUE,showWarnings=FALSE)
  md_file<-if(format=="md")output_file else file.path(dirname(output_file),paste0(tools::file_path_sans_ext(basename(output_file)),".md"))
  figdir<-file.path(dirname(md_file),paste0(tools::file_path_sans_ext(basename(md_file)),"_files"));if(plots&&requireNamespace("ggplot2",quietly=TRUE))dir.create(figdir,recursive=TRUE,showWarnings=FALSE)
  body<-.aff_analysis_markdown(analysis,title=title,plots=plots,figdir=figdir,md_dir=dirname(md_file),extras=extras)
  writeLines(body,md_file,useBytes=TRUE)
  if(format=="md")return(invisible(output_file))
  .aff_require("rmarkdown",paste0(format," report rendering"))
  rmd<-tempfile(fileext=".Rmd",tmpdir=dirname(output_file));yaml<-c("---",paste0('title: "',gsub('"','\\\\"',title),'"'),switch(format,html="output: html_document",docx="output: word_document",pdf="output: pdf_document"),"---","")
  writeLines(c(yaml,body[-seq_len(min(2,length(body)))]),rmd,useBytes=TRUE)
  fmt<-switch(format,html=rmarkdown::html_document(),docx=rmarkdown::word_document(),pdf=rmarkdown::pdf_document())
  rendered<-tryCatch(rmarkdown::render(rmd,output_format=fmt,output_file=basename(output_file),output_dir=dirname(output_file),quiet=TRUE,envir=new.env(parent=globalenv())),error=function(e).aff_abort("Report rendering failed: ",conditionMessage(e)))
  if(!keep_md&&file.exists(md_file))unlink(md_file)
  invisible(normalizePath(rendered,winslash="/",mustWork=FALSE))
}

.aff_analysis_markdown <- function(a,title,plots=TRUE,figdir=NULL,md_dir=getwd(),extras=list()) {
  lines<-c(paste0("# ",title),"",paste0("Generated: ",format(Sys.time(),"%Y-%m-%d %H:%M:%S")),"",
           "## Analysis scope","",paste0("Selected variables: ",paste(a$variables,collapse=", ")),if(!is.null(a$outcome))paste0("Focal outcome: ",a$outcome)else "No single focal outcome was specified.","")
  lines<-c(lines,"## Data audit","",paste0("Rows: ",a$audit$n,"; variables: ",a$audit$p,"; duplicate rows: ",a$audit$duplicate_rows,"."),"",.aff_md_table(a$audit$variables),"")
  if(nrow(a$audit$rare_categories))lines<-c(lines,"### Rare categories","",.aff_md_table(a$audit$rare_categories),"")
  if(nrow(a$audit$semantic_missing))lines<-c(lines,"### Semantic nonresponse","",.aff_md_table(a$audit$semantic_missing),"")
  lines<-c(lines,"## Method plan","",.aff_md_table(a$plan$recommendations),"",paste(report_text(a$plan,style="plain",collapse=FALSE),collapse="\n\n"),"")
  if(nrow(a$summary$categorical))lines<-c(lines,"## Categorical summaries","",.aff_md_table(a$summary$categorical),"")
  if(nrow(a$summary$quantitative))lines<-c(lines,"## Quantitative summaries","",.aff_md_table(a$summary$quantitative),"")
  if(inherits(a$association_matrix,"agri_assoc_matrix")) {
    lines<-c(lines,"## Pairwise association map","","The matrix reports a type-compatible effect measure for each pair. Measures may differ across cells and are stored separately in the analysis object.","",.aff_md_table(as.data.frame(a$association_matrix$effect)),"")
    if(plots&&requireNamespace("ggplot2",quietly=TRUE)){fn<-file.path(figdir,"association_matrix.png");ggplot2::ggsave(fn,autoplot_form(a$association_matrix),width=7,height=6,dpi=180);rel<-gsub("\\\\","/",file.path(basename(figdir),basename(fn)));lines<-c(lines,paste0("![](",rel,")"),"")}
  }
  if(length(a$focal_associations)){
    lines<-c(lines,"## Focal association analyses","")
    for(nm in names(a$focal_associations)){
      z<-a$focal_associations[[nm]];lines<-c(lines,paste0("### ",gsub("__"," x ",nm,fixed=TRUE)),"")
      if(inherits(z,"agri_analysis_error")){lines<-c(lines,paste0("Analysis not completed: ",z$error),"");next}
      lines<-c(lines,"Observed frequencies:","",.aff_md_table(as.data.frame.matrix(z$table$table)),"",report_text(z$test),"",report_text(z$effect),"","Cell diagnostics:","",.aff_md_table(z$residuals),"")
      if(plots&&requireNamespace("ggplot2",quietly=TRUE)){fn<-file.path(figdir,paste0("association_",gsub("[^A-Za-z0-9]+","_",nm),".png"));ggplot2::ggsave(fn,autoplot_form(z$table),width=6,height=4.5,dpi=180);rel<-gsub("\\\\","/",file.path(basename(figdir),basename(fn)));lines<-c(lines,paste0("![](",rel,")"),"")}
    }
  }
  lines<-c(lines,"## Dimensional analysis","")
  if(is.null(a$dimension))lines<-c(lines,"No dimensional analysis was triggered by the selected variable structure.","")
  else if(inherits(a$dimension,"agri_analysis_error"))lines<-c(lines,paste0("Requested dimensional analysis was not completed: ",a$dimension$error),if(!is.null(a$dimension$suggestion))a$dimension$suggestion else "","")
  else {
    lines<-c(lines,paste(report_text(a$dimension,collapse=FALSE),collapse="\n\n"),"")
    if(inherits(a$dimension,"agri_ca"))lines<-c(lines,.aff_md_table(ca_diagnostics(a$dimension)$eigen),"")
    if(inherits(a$dimension,"agri_mca")){lines<-c(lines,.aff_md_table(mca_diagnostics(a$dimension)$inertia),"");dd<-tryCatch(mca_dimdesc(a$dimension,engine="native"),error=function(e)NULL);if(!is.null(dd)){lines<-c(lines,"### MCA dimension description","",.aff_md_table(dd$variables),"",.aff_md_table(dd$categories),"")}}
    if(plots&&inherits(a$dimension,c("agri_ca","agri_mca"))&&requireNamespace("ggplot2",quietly=TRUE)&&ncol(if(inherits(a$dimension,"agri_ca"))a$dimension$row$principal else a$dimension$categories$coord)>=2){fn<-file.path(figdir,"dimensional_map.png");ggplot2::ggsave(fn,autoplot_form(a$dimension),width=7,height=5.5,dpi=180);rel<-gsub("\\\\","/",file.path(basename(figdir),basename(fn)));lines<-c(lines,paste0("![](",rel,")"),"")}
  }
  if(length(extras)) {
    lines<-c(lines,"## Advanced categorical analyses","")
    nms<-names(extras);if(is.null(nms)||any(!nzchar(nms)))nms<-paste0("Analysis ",seq_along(extras))
    for(i in seq_along(extras)){z<-extras[[i]];lines<-c(lines,paste0("### ",nms[i]),"",paste(tryCatch(report_text(z,style="plain",collapse=FALSE),error=function(e)paste0("Could not summarize: ",conditionMessage(e))),collapse="\n\n"),"")
      if(inherits(z,"agri_assoc_ordinal"))lines<-c(lines,.aff_md_table(z$measures),"")
      if(inherits(z,"agri_assoc_stratified")&&!is.null(z$stratum_odds_ratios))lines<-c(lines,.aff_md_table(z$stratum_odds_ratios),"")
      if(inherits(z,"agri_weight_diagnostics"))lines<-c(lines,.aff_md_table(z$summary),"")
      if(inherits(z,"agri_mca_dimdesc")&&!is.null(z$variables))lines<-c(lines,.aff_md_table(z$variables),"")
    }
  }
  lines<-c(lines,"## Interpretation and limitations","",paste(report_text(a,style="plain",collapse=FALSE),collapse="\n\n"),"",
           "The report describes statistical associations and exploratory multivariate structure. Population generalization requires a sampling design that supports it, and statistical association does not establish causality.","",
           "## Reproducibility","","```text",paste(utils::capture.output(utils::sessionInfo()),collapse="\n"),"```","")
  lines
}
