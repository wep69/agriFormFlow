#' Launch the interactive agriFormFlow application
#'
#' @param data Optional initial data frame or `agri_form_data`.
#' @param launch Logical. If `FALSE`, return the Shiny app object without launching.
#' @param launch.browser Passed to `shiny::runApp` when launching.
#' @param ... Additional arguments passed to `shiny::runApp`.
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
    shiny::tabPanel("CA / MCA",shiny::sidebarLayout(shiny::sidebarPanel(shiny::selectInput("dim_method","Analysis",c("CA","MCA adjusted","MCA indicator","MCA JCA","MCA specific","MCA ordered","MCA between-class")),shiny::uiOutput("active_ui"),shiny::selectInput("groupvar","Grouping variable (between-class)",choices=NULL),shiny::textInput("passive","Passive categories (var:level, comma separated)","")),shiny::mainPanel(shiny::verbatimTextOutput("dim_text"),shiny::plotOutput("dim_plot")))),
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
    current_dim<-shiny::reactive({shiny::req(rv());if(input$dim_method=="CA"){shiny::req(input$xvar,input$yvar);ca_fit(rv(),input$xvar,input$yvar)}else{shiny::req(input$active);pass<-trimws(unlist(strsplit(input$passive %||% "",",")));pass<-pass[nzchar(pass)]
      if(input$dim_method=="MCA ordered")return(mca_ordered(rv(),active=input$active,nd=2))
      if(input$dim_method=="MCA between-class"){shiny::req(input$groupvar);return(mca_between(rv(),active=setdiff(input$active,input$groupvar),group=input$groupvar,passive=pass))}
      m<-switch(input$dim_method,"MCA adjusted"="adjusted","MCA indicator"="indicator","MCA JCA"="JCA","MCA specific"="specific");mca_fit(rv(),active=input$active,method=m,passive=pass)}})
    output$dim_text<-shiny::renderPrint({z<-try(current_dim(),silent=TRUE);if(inherits(z,"try-error"))cat(as.character(z))else cat(paste(interpret(z),collapse="\n"))})
    output$dim_plot<-shiny::renderPlot({z<-try(current_dim(),silent=TRUE);if(!inherits(z,"try-error")){if(inherits(z,c("agri_mca_ordered","agri_mca_between"))&&requireNamespace("ggplot2",quietly=TRUE))print(autoplot_form(z))else plot(z)}})
    output$report_note<-shiny::renderPrint({cat("The downloadable report re-runs the selected variables and outcome through the same deterministic package workflow and appends compatible advanced analyses currently selected. PDF additionally requires a working LaTeX installation.")})
    output$download_report<-shiny::downloadHandler(filename=function()paste0("agriFormFlow_report.",input$report_format),content=function(file){shiny::req(rv());base_method<-switch(input$dim_method,"MCA indicator"="indicator","MCA JCA"="JCA","MCA specific"="specific","adjusted");a<-form_analysis(rv(),variables=input$vars %||% names(rv()$data),outcome=if(nzchar(input$outcome %||% ""))input$outcome else NULL,mca_variables=input$active %||% NULL,mca_method=base_method,effect_B=min(input$assoc_B,499));extras<-list();aa<-try(current_assoc(),silent=TRUE);if(!inherits(aa,"try-error")&&!is.null(aa$advanced))extras[["Advanced association"]]<-aa$advanced;dd<-try(current_dim(),silent=TRUE);if(!inherits(dd,"try-error")&&inherits(dd,c("agri_mca_ordered","agri_mca_between")))extras[["Advanced dimensional analysis"]]<-dd;form_report(a,file,format=input$report_format,plots=TRUE,keep_md=FALSE,extras=extras)})
  }
  app<-shiny::shinyApp(ui,server)
  if(!launch)return(app)
  shiny::runApp(app,launch.browser=launch.browser,...)
}
