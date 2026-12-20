#!/usr/bin/env Rscript
# Run from the package source root after installing this exact source version.
# Rscript tools/run_agronomic_10A.R [--bootstrap|--full] [--interactive] [--strict] [--out=...]
if(!file.exists('DESCRIPTION')) stop('Run from the package source root.')
if(!requireNamespace('agriFormFlow',quietly=TRUE)) stop('Install agriFormFlow first.')
if(as.character(utils::packageVersion('agriFormFlow'))!=read.dcf('DESCRIPTION',fields='Version')[1,1]) stop('Installed version differs from source.')
library(agriFormFlow)
source(system.file('examples','agronomy','load_cases.R',package='agriFormFlow',mustWork=TRUE),local=TRUE)
args<-commandArgs(TRUE); paths<-args[startsWith(args,'--out=')]
if(length(paths)>1L||any(!args[!startsWith(args,'--out=')] %in% c('--bootstrap','--full','--interactive','--strict'))) stop('Unknown or duplicate output argument.')
B<-if('--full'%in%args)999L else if('--bootstrap'%in%args)199L else 0L
out<-if(length(paths))sub('^--out=','',paths)else file.path('validation',paste0('agronomy_10A_',format(Sys.time(),'%Y%m%d_%H%M%S')))
if(!nzchar(out)||file.exists(out)||dir.exists(out))stop('Choose a new output directory.')
dir.create(out,recursive=TRUE);stopifnot(dir.exists(out))
out<-normalizePath(out,winslash='/')
status<-data.frame(stage=character(),status=character(),detail=character(),warnings=character())
record<-function(name,state,detail='',warnings=character()) {
  status<<-rbind(status,data.frame(stage=name,status=state,detail=detail,warnings=paste(unique(warnings),collapse=' | ')))
  utils::write.csv(status,file.path(out,'run_status.csv'),row.names=FALSE,fileEncoding='UTF-8')
  cat(name,': ',state,' ',detail,'\n',sep='')
}
stage<-function(name,fun,packages=character(),needs=character(),enabled=TRUE) {
  if(!enabled){record(name,'NOT_REQUESTED');return(NULL)}
  bad<-setdiff(needs,status$stage[status$status=='PASS'])
  if(length(bad)){record(name,'BLOCKED',paste(bad,collapse=', '));return(NULL)}
  missing<-packages[!vapply(packages,requireNamespace,logical(1),quietly=TRUE)]
  if(length(missing)){record(name,'SKIPPED_DEPENDENCY',paste(missing,collapse=', '));return(NULL)}
  d<-file.path(out,name);dir.create(d);w<-character();failure<-NULL
  result<-tryCatch(withCallingHandlers(fun(d),warning=function(e){w<<-c(w,conditionMessage(e));invokeRestart('muffleWarning')}),error=function(e){failure<<-conditionMessage(e);NULL})
  if(!is.null(failure))record(name,'FAIL',failure,w)else record(name,'PASS','',w)
  result
}
langs<-c('en','pt-BR')
write_utf8<-function(x,f)writeLines(enc2utf8(x),f,useBytes=TRUE)
publish<-function(x,d,name,interpretation=TRUE) {
  # Save raw numeric tables and bilingual presentation without individual rows.
  for(l in langs) {
    t<-form_table(x,language=l,include_individuals=FALSE)
    form_export_table(t,file.path(d,paste0(name,'_',l,'.html')),format='html')
    if(l=='en')for(n in names(t$raw))utils::write.csv(t$raw[[n]],file.path(d,paste0(name,'_',n,'.csv')),row.names=FALSE,na='',fileEncoding='UTF-8')
    if(interpretation)write_utf8(interpret(x,language=l),file.path(d,paste0(name,'_',l,'.txt')))
  }
  invisible(x)
}
figure<-function(d,name,fun) {
  for(l in langs) {
    p<-fun(l)
    form_export_figure(p,file.path(d,paste0(name,'_',l,'.png')),width=8,height=6,dpi=600)
    form_export_figure(p,file.path(d,paste0(name,'_',l,'.pdf')),width=8,height=6)
  }
}
train<-case_data('farm_development'); test<-case_data('farm_validation')
efa_data<-case_data('scale_exploration');cfa_data<-case_data('scale_confirmation')
stopifnot(!length(intersect(train$farm_id,test$farm_id)),!length(intersect(efa_data$respondent_id,cfa_data$respondent_id)))
# Exclude synthetic IDs from every analysis object.
train$farm_id<-test$farm_id<-NULL;efa_data$respondent_id<-cfa_data$respondent_id<-NULL
write_utf8(c('SYNTHETIC TEACHING DATA / DADOS SINTETICOS DE ENSINO',paste('Bootstrap B =',B),'Fixed CSV inputs; no real survey, no population or causal inference.'),file.path(out,'README.txt'))
soil<-stage('01_soil',function(d){
  for(n in c('train','test','efa_data','cfa_data')){a<-form_audit(get(n));utils::write.csv(a$variables,file.path(d,paste0('audit_',n,'.csv')),row.names=FALSE)}
  tab<-assoc_table(train,'soil_testing','fertilizer_plan');a<-assoc_test(tab,method='chisq');e<-assoc_effect(tab,B=B,seed=10411L,include_directional=FALSE)
  fit<-ca_fit(tab,nd=2,backend='native')
  publish(tab,d,'cells',FALSE);publish(a,d,'test');publish(e,d,'effect');publish(fit,d,'ca')
  list(tab=tab,fit=fit)
})
reg<-stage('02_adoption',function(d){
  fit<-form_regression(train,adoption~extension+soil_testing+area_ha+experience_years,family='binary',engine='ML')
  publish(fit,d,'regression');stopifnot(isTRUE(fit$audit$converged))
  val<-form_regression_validate(fit,test,assessment='external',bins=5L);publish(val,d,'external')
  a<-test;b<-test;a$extension[]<-'none';b$extension[]<-'public'
  contrast<-form_marginal_effects(fit,a,b);publish(contrast,d,'scenario')
  list(fit=fit,val=val,contrast=contrast)
})
mca<-stage('03_mca_typology',function(d){
  fit<-mca_fit(train,active=case_items,method='indicator',nd=3L)
  publish(fit,d,'mca');cl<-form_typology(fit,dims=1:2,k=2L,k_range=2:4,method='ward')
  utils::write.csv(cl$profiles,file.path(d,'profiles.csv'),row.names=FALSE)
  utils::write.csv(cl$diagnostics,file.path(d,'candidate_k.csv'),row.names=FALSE)
  for(l in langs)write_utf8(interpret(cl,language=l),file.path(d,paste0('typology_',l,'.txt')))
  list(fit=fit,typology=cl)
},packages='ca')
lca<-stage('04_lca',function(d){
  fit<-form_lca(train,items=case_items,k=2L,nrep=30L,seed=10412L)
  publish(fit,d,'lca');diagnostics<-form_lca_diagnostics(fit);publish(diagnostics,d,'local_dependence')
  if(isTRUE(fit$criteria$higher_unconverged))stop('Higher unconverged likelihood; review starts.')
  fit
},packages='poLCA')
stage('05_compare_typologies',function(d){
  a<-form_lca_typology(lca,list(MCA_Ward=mca$typology$cluster));publish(a,d,'agreement');a
},needs=c('03_mca_typology','04_lca'))
efa<-stage('06_efa',function(d){
  fit<-form_efa(efa_data,items=unlist(case_constructs,use.names=FALSE),nfactors=2L,reverse=c('q4','q8'),correlation='polychoric',rotation='oblimin',parallel_B=B,npd='error',seed=10413L)
  publish(fit,d,'efa');if(!isTRUE(fit$metadata$admissible))stop('Inspect inadmissible EFA before interpretation.');fit
},packages=c('psych','GPArotation'))
cfa<-stage('07_cfa',function(d){
  fit<-form_cfa(cfa_data,constructs=case_constructs,reverse=c('q4','q8'),estimator='WLSMV',validity=FALSE)
  publish(fit,d,'cfa');if(!isTRUE(fit$metadata$admissible))stop('Inspect inadmissible CFA before interpretation.');fit
},packages='lavaan')
rel<-stage('08_reliability',function(d){
  fits<-lapply(names(case_constructs),function(n){f<-form_reliability(efa_data,items=case_constructs[[n]],reverse=if(n=='Access')'q4'else'q8',correlation='polychoric',omega=TRUE,B=B,seed=10414L+match(n,names(case_constructs)));publish(f,d,n);f})
  stats::setNames(fits,names(case_constructs))
},packages='psych')
ca_boot<-stage('09_ca_bootstrap',function(d){b<-ca_stability(soil$fit,B=B,seed=10416L,backend='native',alignment='procrustes');publish(b,d,'stability');if(!isTRUE(b$adequate))stop('Insufficient successful CA bootstrap replicates.');b},needs='01_soil',enabled=B>0L)
mca_boot<-stage('10_mca_bootstrap',function(d){b<-mca_stability(mca$fit,B=B,seed=10417L,backend='native',alignment='procrustes');publish(b,d,'stability');if(!isTRUE(b$adequate))stop('Insufficient successful MCA bootstrap replicates.');b},needs='03_mca_typology',enabled=B>0L)
stage('11_lca_bootstrap',function(d){b<-form_lca_boot(lca,B=B,nrep=10L,seed=10418L);publish(b,d,'stability');if(b$metadata$successful/B<b$metadata$min_success)stop('Insufficient successful LCA bootstrap replicates.');b},needs='04_lca',enabled=B>0L)
stage('12_ca_figures',function(d){figure(d,'ca_map',function(l)form_plot_ca(soil$fit,type='symmetric',language=l));figure(d,'ca_contribution',function(l)form_plot_ca(soil$fit,type='contribution',language=l))},packages='ggplot2',needs='01_soil')
stage('13_regression_figures',function(d){figure(d,'calibration',function(l)form_plot_regression(reg$val,language=l));figure(d,'scenario',function(l)form_plot_regression(reg$contrast,language=l))},packages='ggplot2',needs='02_adoption')
stage('14_mca_figures',function(d){figure(d,'mca_map',function(l)form_plot_mca(mca$fit,type='categories',language=l));figure(d,'mca_contribution',function(l)form_plot_mca(mca$fit,type='contribution',language=l))},packages='ggplot2',needs='03_mca_typology')
stage('15_lca_figures',function(d)figure(d,'class_profiles',function(l)form_plot_lca(lca,type='profiles',language=l)),packages='ggplot2',needs='04_lca')
stage('16_efa_figures',function(d)figure(d,'efa_loadings',function(l)form_plot_factor(efa,type='loadings',language=l)),packages='ggplot2',needs='06_efa')
stage('17_cfa_figures',function(d)figure(d,'cfa_loadings',function(l)form_plot_factor(cfa,type='loadings',language=l)),packages='ggplot2',needs='07_cfa')
stage('18_reliability_figures',function(d)for(n in names(rel))figure(d,n,function(l)form_plot_reliability(rel[[n]],language=l)),packages='ggplot2',needs='08_reliability')
stage('19_ca_regions',function(d)figure(d,'ca_regions',function(l)form_plot_ca(ca_boot,type='regions',language=l)),packages='ggplot2',needs='09_ca_bootstrap',enabled=B>0L)
stage('20_mca_regions',function(d)figure(d,'mca_regions',function(l)form_plot_mca(mca_boot,type='regions',language=l)),packages='ggplot2',needs='10_mca_bootstrap',enabled=B>0L)
stage('21_interactive',function(d){
  if(!rmarkdown::pandoc_available())stop('Pandoc required for standalone widgets.')
  for(l in langs){form_export_html(form_plot_interactive(soil$fit,language=l),file.path(d,paste0('ca_',l,'.html')));form_export_html(form_plot_interactive(mca$fit,language=l),file.path(d,paste0('mca_',l,'.html')))}
},packages=c('ggplot2','plotly','htmlwidgets','rmarkdown'),needs=c('01_soil','03_mca_typology'),enabled='--interactive'%in%args)
stage('22_native_report',function(d){
  # Additional integrated report, with no unrequested factor methods.
  v<-c('soil_testing','fertilizer_plan');a<-form_analysis(train[v],variables=v,outcome='fertilizer_plan',effect_B=B,seed=10419L)
  if(inherits(a$association_matrix,'agri_analysis_error')||any(vapply(a$focal_associations,inherits,logical(1),'agri_analysis_error')))stop('Integrated analysis contains a failed component; inspect independently.')
  for(l in langs)form_report(a,output_file=file.path(d,paste0('report_',l,'.md')),format='md',plots=FALSE,language=l)
},needs='01_soil')
# Index only actual outputs, including partial diagnostics from failed stages.
files<-list.files(out,recursive=TRUE);files<-files[grepl('\\.(html|txt|png|pdf|csv|md)$',files)]
for(l in langs){pt<-l=='pt-BR';heading<-if(pt)'# Estudos agron\u00f4micos sint\u00e9ticos'else'# Synthetic agronomic case studies';intro<-if(pt)'Dados exclusivamente sint\u00e9ticos. Sem infer\u00eancia populacional ou causal. Consulte o estado de cada etapa antes de usar qualquer sa\u00edda.'else'Synthetic data only. No population or causal inference. Review stage status before using any output.'
  write_utf8(c(heading,'',intro,'',paste('B =',B),'','[run_status.csv](run_status.csv)','',paste0('- [',files,'](',files,')')),file.path(out,paste0('index_',l,'.md')))
}
write_utf8(utils::capture.output(utils::sessionInfo()),file.path(out,'sessionInfo.txt'))
if(any(status$status=='FAIL')||('--strict'%in%args&&any(status$status%in%c('SKIPPED_DEPENDENCY','BLOCKED'))))quit(status=1L)
