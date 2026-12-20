#' Launch the interactive agriFormFlow application
#'
#' @param data Optional initial data frame or `agri_form_data`.
#' @param launch Logical. If `FALSE`, return the Shiny app object without launching.
#' @param launch.browser Passed to `shiny::runApp` when launching.
#' @param ... Additional arguments passed to `shiny::runApp`.
#' @details The Interactive / Bootstrap tab provides display filters, axis selection,
#' explicit bootstrap execution and HTML, PNG and table downloads. HTML export
#' requires optional plotly, htmlwidgets and local Pandoc. Static plots require ggplot2.
#' @return A Shiny app object when `launch=FALSE`; otherwise launches the app.
#' @export
#' @examples
#' if (requireNamespace("shiny", quietly=TRUE)) {
#'   d <- data.frame(a=factor(c("x","y")), b=factor(c("m","n")))
#'   app <- run_form_app(d, launch=FALSE)
#'   inherits(app, "shiny.appobj")
#' }
#' if (requireNamespace("shiny", quietly=TRUE)) {
#'   app <- run_form_app(launch=FALSE)
#'   inherits(app, "shiny.appobj")
#' }
#' if (interactive() && requireNamespace("shiny", quietly=TRUE)) {
#'   d <- data.frame(a=factor(rep(c("x","y"),10)),
#'                   b=factor(rep(c("m","n"),10)),
#'                   c=factor(rep(c("u","v"),10)))
#'   run_form_app(d)
#' }
run_form_app <- function(data = NULL, launch = TRUE, launch.browser = interactive(), ...) {
  .aff_require("shiny","interactive application")
  initial<-if(is.null(data))NULL else .aff_form(data)
  ui<-shiny::navbarPage("agriFormFlow",
    shiny::tabPanel("Data",
      shiny::sidebarLayout(shiny::sidebarPanel(shiny::fileInput("file","Upload CSV, TSV, XLSX, SAV, or RDS"),shiny::checkboxInput("header","CSV header",TRUE),shiny::actionButton("use_initial","Use supplied data")),
                           shiny::mainPanel(shiny::verbatimTextOutput("data_status"),shiny::tableOutput("preview")))),
    shiny::tabPanel("Audit and plan",shiny::sidebarLayout(shiny::sidebarPanel(shiny::selectInput("goal","Goal",c("explore","association","dimension","typology")),shiny::selectInput("outcome","Focal outcome",choices=NULL),shiny::uiOutput("variables_ui")),shiny::mainPanel(shiny::verbatimTextOutput("plan"),shiny::tableOutput("audit")))),
    shiny::tabPanel("Association",shiny::sidebarLayout(shiny::sidebarPanel(shiny::selectInput("xvar","Row variable",choices=NULL),shiny::selectInput("yvar","Column variable",choices=NULL),shiny::selectInput("stratavar","Stratifier (for CMH)",choices=NULL),shiny::selectInput("assoc_method","Method",c("auto","chisq","fisher","montecarlo","ordinal","paired","stratified")),shiny::numericInput("assoc_B","Monte Carlo / bootstrap B",499,min=19,max=9999)),shiny::mainPanel(shiny::verbatimTextOutput("assoc_text"),shiny::plotOutput("assoc_plot"),shiny::tableOutput("residuals")))),
    shiny::tabPanel("CA / MCA",shiny::sidebarLayout(shiny::sidebarPanel(shiny::selectInput("dim_method","Analysis",c("CA","MCA adjusted","MCA indicator","MCA Burt","MCA JCA","MCA specific","MCA ordered","MCA between-class")),shiny::uiOutput("active_ui"),shiny::numericInput("dim_nd","Retained dimensions",2,min=1,max=10,step=1),shiny::selectInput("groupvar","Grouping variable (between-class)",choices=NULL),shiny::textInput("passive","Passive categories (var:level, comma separated)","")),shiny::mainPanel(shiny::verbatimTextOutput("dim_text"),shiny::plotOutput("dim_plot")))),
    shiny::tabPanel("Interactive / Bootstrap",shiny::sidebarLayout(
      shiny::sidebarPanel(
        shiny::selectInput("ip_language","Language / Idioma",c("English"="en","Portugu\u00eas"="pt-BR")),
        shiny::uiOutput("ip_type_ui"),shiny::uiOutput("ip_axes_ui"),shiny::uiOutput("ip_cloud_ui"),
        shiny::selectInput("ip_inertia","MCA scree basis",c("fitted","indicator","Burt","Benzecri","Greenacre","all")),
        shiny::numericInput("ip_top","Top N (labels or diagnostics)",10,min=1,max=100,step=1),
        shiny::sliderInput("ip_cos","Minimum cos2 (map points)",0,1,0,step=.05),
        shiny::sliderInput("ip_ctr","Minimum contribution (map points)",0,1,0,step=.01),
        shiny::checkboxInput("ip_rare","Hide flagged rare map points",FALSE),
        shiny::checkboxInput("ip_interactive","Interactive plot (plotly)",TRUE),
        shiny::selectInput("ip_boot_type","Bootstrap output",c("Metric intervals"="metrics","Map regions"="regions")),
        shiny::selectInput("ip_metric","Metric interval",c("contribution","cos2","eta2","v_test","eigenvalue","percent")),
        shiny::numericInput("ip_B","Bootstrap replicates",199,min=20,max=1999,step=1),
        shiny::numericInput("ip_seed","Seed",123,min=0,max=2147483647,step=1),
        shiny::actionButton("ip_run_boot","Run bootstrap"),
        shiny::downloadButton("ip_html","Download standalone HTML"),
        shiny::downloadButton("ip_png","Download static PNG"),
        shiny::downloadButton("ip_table","Download tables (HTML)")),
      shiny::mainPanel(shiny::verbatimTextOutput("ip_note"),shiny::uiOutput("ip_plot_ui"),shiny::uiOutput("ip_table_ui"),shiny::tableOutput("ip_results")))),
    shiny::tabPanel("Report",shiny::sidebarLayout(shiny::sidebarPanel(shiny::selectInput("report_format","Format",c("Markdown"="md","HTML"="html","Word"="docx","PDF"="pdf")),shiny::downloadButton("download_report","Generate report")),shiny::mainPanel(shiny::verbatimTextOutput("report_note"))))
  )
  server<-function(input,output,session){
    rv<-shiny::reactiveVal(initial)
    observe_file<-shiny::observeEvent(input$file,{req<-shiny::req;req(input$file$datapath);ext<-tolower(tools::file_ext(input$file$name));tmp<-input$file$datapath;tmp2<-paste0(tmp,".",ext);file.copy(tmp,tmp2,overwrite=TRUE);rv(tryCatch(form_import(tmp2),error=function(e){shiny::showNotification(conditionMessage(e),type="error");NULL}))})
    shiny::observeEvent(input$use_initial,{if(!is.null(initial))rv(initial)})
    dat<-shiny::reactive({shiny::req(rv());rv()})
    shiny::observe({if(!is.null(rv())){nm<-names(rv()$data);shiny::updateSelectInput(session,"outcome",choices=stats::setNames(c("",nm),c("(none)",nm)));shiny::updateSelectInput(session,"xvar",choices=nm,selected=nm[1]);shiny::updateSelectInput(session,"yvar",choices=nm,selected=nm[min(2,length(nm))]);shiny::updateSelectInput(session,"stratavar",choices=nm,selected=nm[min(3,length(nm))]);shiny::updateSelectInput(session,"groupvar",choices=nm,selected=nm[1])}})
    output$variables_ui<-shiny::renderUI({shiny::req(rv());shiny::checkboxGroupInput("vars","Variables",choices=names(rv()$data),selected=names(rv()$data))})
    output$active_ui<-shiny::renderUI({shiny::req(rv());d<-rv()$data;cats<-names(d)[vapply(d,function(z).aff_var_type(z)%in%c("nominal","binary","ordinal"),logical(1))];shiny::checkboxGroupInput("active","Active categorical variables",choices=cats,selected=cats)})
    output$data_status<-shiny::renderPrint({if(is.null(rv()))cat("Upload data or supply `data=` when launching the app.")else{cat(nrow(rv()$data),"rows x",ncol(rv()$data),"variables\n");print(form_capabilities())}})
    output$preview<-shiny::renderTable({shiny::req(rv());utils::head(rv()$data,10)})
    current_plan<-shiny::reactive({shiny::req(rv());form_plan(rv(),variables=input$vars %||% names(rv()$data),outcome=if(nzchar(input$outcome %||% ""))input$outcome else NULL,goal=input$goal)})
    output$plan<-shiny::renderPrint({print(current_plan())})
    output$audit<-shiny::renderTable({current_plan()$audit$variables})
    current_assoc<-shiny::reactive({shiny::req(rv(),input$xvar,input$yvar);tb<-assoc_table(rv(),input$xvar,input$yvar);m<-input$assoc_method
      if(m=="ordinal")return(list(table=tb,advanced=assoc_ordinal(rv(),input$xvar,input$yvar),residuals=data.frame()))
      if(m=="paired")return(list(table=tb,advanced=assoc_paired(rv()$data,input$xvar,input$yvar),residuals=data.frame()))
      if(m=="stratified"){shiny::req(input$stratavar);return(list(table=tb,advanced=assoc_stratified(rv(),input$xvar,input$yvar,input$stratavar),residuals=data.frame()))}
      list(table=tb,test=assoc_test(tb,method=m,B=input$assoc_B),effect=assoc_effect(tb,B=min(input$assoc_B,999)),residuals=assoc_residuals(tb))})
    output$assoc_text<-shiny::renderPrint({z<-try(current_assoc(),silent=TRUE);if(inherits(z,"try-error"))cat(as.character(z))else if(!is.null(z$advanced))cat(paste(report_text(z$advanced,collapse=FALSE),collapse="\n"))else cat(report_text(z$test),"\n",report_text(z$effect),"\n")})
    output$residuals<-shiny::renderTable({z<-try(current_assoc(),silent=TRUE);if(inherits(z,"try-error"))return(NULL);z$residuals})
    output$assoc_plot<-shiny::renderPlot({z<-try(current_assoc(),silent=TRUE);if(!inherits(z,"try-error"))plot(z$table)})
    current_dim<-shiny::reactive({shiny::req(rv());if(input$dim_method=="CA"){shiny::req(input$xvar,input$yvar);ca_fit(rv(),input$xvar,input$yvar,nd=input$dim_nd %||% 2L)}else{shiny::req(input$active);pass<-trimws(unlist(strsplit(input$passive %||% "",",")));pass<-pass[nzchar(pass)]
      if(input$dim_method=="MCA ordered")return(mca_ordered(rv(),active=input$active,nd=input$dim_nd %||% 2L))
      if(input$dim_method=="MCA between-class"){shiny::req(input$groupvar);return(mca_between(rv(),active=setdiff(input$active,input$groupvar),group=input$groupvar,passive=pass))}
      m<-switch(input$dim_method,"MCA adjusted"="adjusted","MCA indicator"="indicator","MCA Burt"="Burt","MCA JCA"="JCA","MCA specific"="specific");mca_fit(rv(),active=input$active,method=m,passive=pass,nd=input$dim_nd %||% 2L)}})
    output$dim_text<-shiny::renderPrint({z<-try(current_dim(),silent=TRUE);if(inherits(z,"try-error"))cat(as.character(z))else cat(paste(interpret(z),collapse="\n"))})
    output$dim_plot<-shiny::renderPlot({z<-try(current_dim(),silent=TRUE);if(!inherits(z,"try-error")){if(inherits(z,c("agri_mca_ordered","agri_mca_between"))&&requireNamespace("ggplot2",quietly=TRUE))print(autoplot_form(z))else plot(z)}})
    # Interactive tab uses the same fitted object. Expensive resampling is
    # triggered only by a button; changed fit/settings invalidate old results.
    ip_fit <- shiny::reactive({
      f <- current_dim()
      shiny::validate(shiny::need(inherits(f,"agri_ca")||(inherits(f,"agri_mca")&&!is.null(f$category_map)),"Current CA or MCA geometry required; use the existing tab for ordered/between-class variants."))
      f
    })
    output$ip_type_ui <- shiny::renderUI({
      f <- ip_fit(); ca <- inherits(f,"agri_ca")
      kinds <- if(ca) c("map","rowprincipal","colprincipal","contribution_biplot","scree","contribution","cos2","cos2_heatmap","residual","cell_contribution") else c("map","variables","individuals","scree","contribution","cos2","cos2_heatmap","eta2","v_test","arch","3d")
      shiny::selectInput("ip_type","Plot type",c(kinds,"regions","uncertainty","ranking"))
    })
    output$ip_axes_ui <- shiny::renderUI({
      f <- ip_fit(); k <- if(inherits(f,"agri_ca")) ncol(f$row$principal) else ncol(f$categories$coord)
      shiny::validate(shiny::need(k>0L,"No positive dimensions."))
      shiny::selectInput("ip_axes","Axes (ordered)",choices=seq_len(k),selected=seq_len(min(k,2L)),multiple=TRUE)
    })
    output$ip_cloud_ui <- shiny::renderUI({
      f <- ip_fit(); shiny::selectInput("ip_cloud","Cloud",if(inherits(f,"agri_ca")) c("both","rows","columns") else c("categories","variables","individuals"))
    })
    ip_spec <- shiny::reactive({list(fit=ip_fit(),kind=input$ip_boot_type,B=input$ip_B,seed=input$ip_seed)})
    ip_boot <- shiny::eventReactive(input$ip_run_boot,{
      spec <- ip_spec(); f <- spec$fit
      shiny::validate(shiny::need(is.finite(spec$B)&&spec$B>=20&&spec$B<=1999&&spec$B==floor(spec$B),"Use 20 to 1999 replicates."))
      shiny::withProgress(message="Running bootstrap",value=0.1,{
        b <- if(spec$kind=="metrics") form_boot_metrics(f,B=spec$B,seed=spec$seed,workers=1L) else if(inherits(f,"agri_ca")) ca_stability(f,B=spec$B,seed=spec$seed) else mca_stability(f,B=spec$B,seed=spec$seed)
        shiny::setProgress(1); list(spec=spec,result=b)
      })
    },ignoreNULL=TRUE)
    ip_source <- shiny::reactive({
      f <- ip_fit(); shiny::req(input$ip_type)
      if(!input$ip_type%in%c("regions","uncertainty","ranking")) return(f)
      shiny::validate(shiny::need(input$ip_run_boot>0,"Run the requested bootstrap first."))
      b <- ip_boot(); spec <- ip_spec()
      shiny::validate(shiny::need(identical(b$spec,spec),"Fit or bootstrap settings changed. Run bootstrap again."))
      shiny::validate(shiny::need(identical(spec$kind,if(input$ip_type=="regions") "regions" else "metrics"),"Select and run the matching bootstrap output."))
      b$result
    })
    ip_make <- function(interactive) {
      x <- ip_source(); shiny::req(input$ip_type,input$ip_axes,input$ip_cloud)
      t <- input$ip_type; map <- t%in%c("map","rowprincipal","colprincipal","contribution_biplot","regions","individuals")
      form_plot_interactive(x,t,axes=as.integer(input$ip_axes),cloud=input$ip_cloud,
        language=input$ip_language,top_n=input$ip_top,inertia=input$ip_inertia,metric=input$ip_metric,
        min_cos2=if(map&&input$ip_cos>0) input$ip_cos else NULL,
        min_contribution=if(map&&input$ip_ctr>0) input$ip_ctr else NULL,
        exclude_sparse=map&&isTRUE(input$ip_rare),interactive=interactive)
    }
    ip_has_plotly <- requireNamespace("plotly",quietly=TRUE)
    output$ip_plot_ui <- shiny::renderUI({
      if(isTRUE(input$ip_interactive)&&ip_has_plotly) plotly::plotlyOutput("ip_widget",height="650px") else shiny::plotOutput("ip_static",height="650px")
    })
    if(ip_has_plotly) output$ip_widget <- plotly::renderPlotly({ip_make(TRUE)})
    output$ip_static <- shiny::renderPlot({print(ip_make(FALSE))})
    output$ip_note <- shiny::renderPrint({
      cat("Map filters hide points; they never refit the analysis. Bootstrap runs only on request.\n",
          "3D requires axes 1:3, category cloud and the documented third-axis criterion. Static pairs remain available.\n",
          "HTML files embed displayed values, which may be sensitive. Share only with authorization.\n")
      if(!ip_has_plotly) cat("plotly unavailable: static view only; HTML widget export unavailable.\n")
      if(isTRUE(input$ip_type%in%c("regions","uncertainty","ranking"))) {b <- ip_source(); cat(paste(interpret(b,language=input$ip_language),collapse="\n"))}
    })
    ip_tables <- shiny::reactive({form_table(ip_source(),language=input$ip_language,top_n=input$ip_top,include_individuals=FALSE)})
    output$ip_table_ui <- shiny::renderUI({z <- ip_tables(); shiny::selectInput("ip_table_choice","Preview table",choices=names(z$display))})
    output$ip_results <- shiny::renderTable({z <- ip_tables(); shiny::req(input$ip_table_choice %in% names(z$display)); utils::head(z$display[[input$ip_table_choice]],20L)})
    output$ip_html <- shiny::downloadHandler(filename=function() "agriFormFlow_interactive.html",content=function(file) {
      # Shiny temporary names can lack the required extension.
      target <- tempfile(fileext=".html"); on.exit(unlink(target),add=TRUE)
      form_export_html(ip_make(TRUE),target); if(!file.copy(target,file,overwrite=TRUE)) .aff_abort("Download failed.")
    })
    output$ip_png <- shiny::downloadHandler(filename=function() "agriFormFlow_figure.png",content=function(file) {
      target <- tempfile(fileext=".png"); on.exit(unlink(target),add=TRUE)
      form_export_figure(ip_make(FALSE),target,dpi=600); if(!file.copy(target,file,overwrite=TRUE)) .aff_abort("Download failed.")
    })
    output$ip_table <- shiny::downloadHandler(filename=function() "agriFormFlow_tables.html",content=function(file) {
      target <- tempfile(fileext=".html"); on.exit(unlink(target),add=TRUE)
      form_export_table(ip_tables(),target,format="html"); if(!file.copy(target,file,overwrite=TRUE)) .aff_abort("Download failed.")
    })
    output$report_note<-shiny::renderPrint({cat("The downloadable report re-runs the selected variables and outcome through the same deterministic package workflow and appends compatible advanced analyses currently selected. PDF additionally requires a working LaTeX installation.")})
    output$download_report<-shiny::downloadHandler(filename=function()paste0("agriFormFlow_report.",input$report_format),content=function(file){shiny::req(rv());base_method<-switch(input$dim_method,"MCA indicator"="indicator","MCA Burt"="Burt","MCA JCA"="JCA","MCA specific"="specific","adjusted");a<-form_analysis(rv(),variables=input$vars %||% names(rv()$data),outcome=if(nzchar(input$outcome %||% ""))input$outcome else NULL,mca_variables=input$active %||% NULL,mca_method=base_method,effect_B=min(input$assoc_B,499));extras<-list();aa<-try(current_assoc(),silent=TRUE);if(!inherits(aa,"try-error")&&!is.null(aa$advanced))extras[["Advanced association"]]<-aa$advanced;dd<-try(current_dim(),silent=TRUE);if(!inherits(dd,"try-error")&&inherits(dd,c("agri_mca_ordered","agri_mca_between")))extras[["Advanced dimensional analysis"]]<-dd;form_report(a,file,format=input$report_format,plots=TRUE,keep_md=FALSE,extras=extras)})
  }
  app<-shiny::shinyApp(ui,server)
  if(!launch)return(app)
  shiny::runApp(app,launch.browser=launch.browser,...)
}
