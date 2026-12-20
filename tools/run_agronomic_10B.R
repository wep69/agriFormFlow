#!/usr/bin/env Rscript
# Run from the package source root after installing this exact source version.
# Rscript tools/run_agronomic_10B.R [--bootstrap|--full] [--interactive] [--sensitivity] [--strict] [--out=...]
if(!file.exists('DESCRIPTION')) stop('Run from the package source root.')
if(!requireNamespace('agriFormFlow',quietly=TRUE)) stop('Install agriFormFlow first.')
if(as.character(utils::packageVersion('agriFormFlow'))!=read.dcf('DESCRIPTION',fields='Version')[1,1]) stop('Installed version differs from source.')
library(agriFormFlow)
options(contrasts=c("contr.treatment","contr.poly"))
source(system.file('examples','agronomy','load_cases.R',package='agriFormFlow',mustWork=TRUE),local=TRUE)
source(system.file('examples','agronomy','advanced','load_advanced.R',package='agriFormFlow',mustWork=TRUE),local=TRUE)
args<-commandArgs(TRUE); paths<-args[startsWith(args,'--out=')]
if(length(paths)>1L||any(!args[!startsWith(args,'--out=')] %in% c('--bootstrap','--full','--interactive','--strict','--sensitivity'))) stop('Unknown or duplicate output argument.')
B<-if('--full'%in%args)999L else if('--bootstrap'%in%args)199L else 0L
out<-if(length(paths))sub('^--out=','',paths)else file.path('validation',paste0('agronomy_10B_',format(Sys.time(),'%Y%m%d_%H%M%S')))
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
# Each stage exports aggregate results only. Data are entirely synthetic.
prob<-advanced_data('probability'); vol<-advanced_data('voluntary'); pop<-advanced_data('population_totals')
prob$psu_total<-12L; popN<-stats::setNames(pop$N,as.character(pop$region))
train<-case_data('farm_development'); test<-case_data('farm_validation'); scale<-case_data('scale_exploration')
stopifnot(!length(intersect(train$farm_id,test$farm_id)))
train$farm_id<-test$farm_id<-scale$respondent_id<-NULL
miss<-advanced_missing(train); vars<-c('adoption','extension','area_ha','experience_years'); fm<-adoption~extension+area_ha+experience_years
panel<-advanced_data('panel'); choice<-advanced_data('choice'); txt<-advanced_data('open_responses')
write_utf8(c('SYNTHETIC TEACHING DATA / DADOS SINTETICOS DE ENSINO',paste('Bootstrap B =',B),'No real respondents. No empirical or causal inference.'),file.path(out,'README.txt'))
survey_case<-stage('01_survey',function(d){
  z<-form_design(prob,weights='weight',strata='region',cluster='psu',fpc='psu_total')
  tab<-assoc_table(z,'region','adoption');a<-assoc_test(tab,method='rao_scott')
  f<-form_regression(z,adoption~extension+area_ha,family='binary',engine='survey')
  publish(tab,d,'weighted_cells',FALSE);publish(a,d,'rao_scott');publish(f,d,'survey_regression');publish(form_effective_n(prob$weight),d,'kish')
  m<-survey::svymean(~adoption01,z$survey_design); utils::write.csv(data.frame(estimate=as.numeric(stats::coef(m)),se=as.numeric(survey::SE(m)),synthetic_population_truth=sum(pop$adopters)/sum(pop$N)),file.path(d,'design_mean.csv'),row.names=FALSE)
  z
},packages='survey')
ps<-stage('02_poststratification',function(d){
  f<-form_nonprob_poststrat(vol,'adoption01','region',popN,caps=c(.9,.95));publish(f,d,'poststratification')
  utils::write.csv(data.frame(synthetic_population_truth=sum(pop$adopters)/sum(pop$N)),file.path(d,'truth.csv'),row.names=FALSE);f
})
cal<-stage('03_calibration',function(d){
  totals<-c('(Intercept)'=sum(pop$N),regionagreste=popN[['agreste']],regionsertao=popN[['sertao']],extension=sum(pop$extension_total))
  f<-form_nonprob_calibrate(vol,'adoption01',~region+extension,totals,method='raking');publish(f,d,'raking');f
},packages='survey')
stage('04_nonprob_dr',function(d){
  # Reference survey and voluntary selection were generated independently conditional on the finite frame.
  # Restrict auxiliary variables to region and extension, which govern participation.
  f<-form_nonprob(vol,survey_case,'adoption01',c('region','extension'),method='dr',family='binomial',seed=10502L);publish(f,d,'dr');f
},packages=c('survey','nonprobsvy'),needs='01_survey',enabled='--sensitivity'%in%args)
diag<-stage('05_missingness',function(d){f<-form_missing_diagnostics(miss,vars);publish(f,d,'missingness');f})
mi<-stage('06_multiple_imputation',function(d){
  f<-form_impute_multiple(miss,vars,m=20L,maxit=20L,seed=10503L,bounds=list(area_ha=c(0,Inf)));publish(f,d,'mi');f
},packages='mice')
stage('07_pooling',function(d){f<-form_mi_regression(mi,fm,family='binary');publish(f,d,'pooled');f},needs='06_multiple_imputation')
stage('08_delta_sensitivity',function(d){
  # Normal imputation for log area avoids impossible negative area on the original scale.
  z<-miss;z$log_area<-log(z$area_ha);v<-c('adoption','extension','log_area','experience_years')
  f<-form_missing_sensitivity(z,v,adoption~extension+log_area+experience_years,deltas=list(lower=c(log_area=-.3),zero=c(log_area=0),upper=c(log_area=.3)),m=20L,maxit=20L,seed=10504L)
  publish(f,d,'delta');if(!all(f$log$success))stop('Review failed delta scenarios.');f
},packages='mice',enabled='--sensitivity'%in%args)
small<-stage('09_small_sample',function(d){
  a<-advanced_small();f<-form_small_exact(a);publish(f,d,'fisher');z<-as.data.frame(as.table(a));z<-z[rep(seq_len(nrow(z)),z$Freq),1:2,drop=FALSE];publish(form_sample_adequacy(z,names(z),method='CA'),d,'adequacy');f
})
corpus<-stage('10_text_summary',function(d){
  f<-form_text(txt,'response',language='pt',stopwords=FALSE);s<-form_text_summary(f,top_n=30L);publish(f,d,'audit');publish(s,d,'lexical');list(corpus=f,summary=s)
},packages=c('quanteda','Matrix'))
lex<-stage('11_text_ca',function(d){f<-form_text_ca(corpus$corpus,txt$region);publish(f,d,'lexical_ca');f},needs='10_text_summary')
lda<-stage('12_text_topics',function(d){f<-form_text_topics(corpus$corpus,k=3L,engine='lda',group=txt$region,seed=10505L);publish(f,d,'topics');f},packages='topicmodels',needs='10_text_summary')
items<-unlist(case_constructs,use.names=FALSE)
net<-stage('13_network',function(d){f<-form_network(scale,items,model='glasso',correlation='polychoric',reverse=c('q4','q8'),seed=10506L);publish(f,d,'network');f},packages=c('qgraph','psych'))
ega<-stage('14_ega',function(d){f<-form_ega(scale,items,reverse=c('q4','q8'),seed=10507L);publish(f,d,'ega');f},packages=c('EGAnet','psych'))
stage('15_network_boot',function(d){f<-form_network_boot(net,B=B,seed=10508L);publish(f,d,'stability');f},needs='13_network',enabled=B>0L)
stage('16_ega_boot',function(d){f<-form_ega_boot(ega,B=B,seed=10509L);publish(f,d,'stability');f},needs='14_ega',enabled=B>0L)
dce<-stage('17_choice',function(d){
  a<-form_choice_design(choice,'id','task','alternative',c('cost_brl','benefit'),'chosen');publish(a,d,'design')
  f<-form_choice(choice,'id','task','alternative',c('cost_brl','benefit'),'chosen',model='conditional');publish(f,d,'conditional');f
},packages='survival')
wtp<-stage('18_choice_value',function(d){
  f<-form_choice_value(dce,'cost_brl',ranges=c(cost_brl=300,benefit=3));publish(f,d,'wtp')
  scenario<-data.frame(id='scenario',task=1L,alternative=c('A','B','C'),cost_brl=c(100,200,300),benefit=c(1,2,4));p<-form_choice_predict(dce,scenario,'id','task','alternative');publish(p,d,'scenario');stopifnot(abs(sum(p$probabilities$probability)-1)<1e-8);f
},needs='17_choice')
long<-stage('19_panel',function(d){a<-form_longitudinal_audit(panel,'id','wave',1:4,'adoption');f<-form_transitions(panel,'id','wave',1:4,'adoption');publish(a,d,'followup');publish(f,d,'transitions');z<-panel[!is.na(panel$adoption),];fold<-form_ml_folds(z$adoption,k=5L,groups=z$id,seed=10511L);stopifnot(all(vapply(split(fold,z$id),function(x)length(unique(x))==1L,logical(1))));utils::write.csv(as.data.frame(table(fold)),file.path(d,'grouped_fold_sizes.csv'),row.names=FALSE);list(audit=a,trans=f)})
markov<-stage('20_markov',function(d){p<-prop.table(table(panel$adoption[panel$wave==1]));f<-form_markov(long$trans,stats::setNames(as.numeric(p),names(p)),steps=3L,homogeneous=TRUE);publish(f,d,'markov_scenario');f},needs='19_panel')
stage('21_gee',function(d){f<-form_longitudinal_fit(panel,'id','wave',1:4,adoption~wave+extension,engine='gee',corstr='exchangeable',missing='complete');publish(f,d,'gee');f},packages='geepack')
stage('22_mixed',function(d){f<-form_longitudinal_fit(panel,'id','wave',1:4,adoption~wave+extension,engine='mixed',missing='complete');publish(f,d,'mixed');f},packages='lme4')
pred<-c('extension','soil_testing','area_ha','experience_years')
ml<-stage('23_ml_external',function(d){f<-form_ml_fit(train,'adoption',pred,'yes',engine='glm');v<-form_ml_validate(f,test,bins=5L);publish(f,d,'fit');publish(v,d,'external');v},packages=character())
cv<-stage('24_ml_nested',function(d){f<-form_ml_cv(train,'adoption',pred,'yes',candidates=list(logistic=list(engine='glm'),ridge1=list(engine='glmnet',params=list(alpha=0,lambda=.01)),ridge2=list(engine='glmnet',params=list(alpha=0,lambda=.1)),forest=list(engine='ranger',params=list(num.trees=100L))),k=5L,inner_k=3L,seed=10510L);publish(f,d,'nested_cv');if(any(!is.finite(f$metrics$log_loss))||anyNA(f$predictions[,setdiff(names(f$predictions),c('row','fold','observed')),drop=FALSE]))stop('Incomplete outer predictions.');f},packages=c('glmnet','ranger'))
stage('25_nonprob_figures',function(d)figure(d,'balance',function(l)form_plot_nonprob(ps,'balance',language=l)),packages='ggplot2',needs='02_poststratification')
stage('26_imputation_figures',function(d)figure(d,'chains',function(l)form_plot_missing(mi,language=l)),packages='ggplot2',needs='06_multiple_imputation')
stage('27_text_figures',function(d){figure(d,'frequency',function(l)form_plot_text(corpus$summary,'frequency',language=l));figure(d,'cooccurrence',function(l)form_plot_text(corpus$summary,'network',language=l))},packages='ggplot2',needs='10_text_summary')
stage('28_network_figures',function(d)figure(d,'network',function(l)form_plot_network(net,language=l)),packages='ggplot2',needs='13_network')
stage('29_choice_figures',function(d)figure(d,'wtp',function(l)form_plot_preference(wtp,language=l)),packages='ggplot2',needs='18_choice_value')
stage('30_panel_figures',function(d){figure(d,'retention',function(l)form_plot_longitudinal(long$audit,language=l));figure(d,'transitions',function(l)form_plot_longitudinal(long$trans,language=l))},packages='ggplot2',needs='19_panel')
stage('31_ml_figures',function(d)for(t in c('roc','pr','calibration'))figure(d,t,function(l)form_plot_ml(ml,t,language=l)),packages='ggplot2',needs='23_ml_external')
stage('32_text_interactive',function(d){if(!rmarkdown::pandoc_available())stop('Pandoc required.');for(l in langs)form_export_html(form_plot_text(corpus$summary,'network',language=l,interactive=TRUE),file.path(d,paste0('network_',l,'.html')))},packages=c('ggplot2','plotly','htmlwidgets','rmarkdown'),needs='10_text_summary',enabled='--interactive'%in%args)
# Index only actual outputs, including partial diagnostics from failed stages.
files<-list.files(out,recursive=TRUE);files<-files[grepl('\\.(html|txt|png|pdf|csv|md)$',files)]
for(l in langs){pt<-l=='pt-BR';heading<-if(pt)'# Estudos agron\u00f4micos sint\u00e9ticos'else'# Advanced synthetic agronomic case studies';intro<-if(pt)'Dados exclusivamente sint\u00e9ticos. Sem infer\u00eancia populacional ou causal. Consulte o estado de cada etapa antes de usar qualquer sa\u00edda.'else'Synthetic data only. No population or causal inference. Review stage status before using any output.'
  write_utf8(c(heading,'',intro,'',paste('B =',B),'','[run_status.csv](run_status.csv)','',paste0('- [',files,'](',files,')')),file.path(out,paste0('index_',l,'.md')))
}
write_utf8(utils::capture.output(utils::sessionInfo()),file.path(out,'sessionInfo.txt'))
if(any(status$status=='FAIL')||('--strict'%in%args&&any(status$status%in%c('SKIPPED_DEPENDENCY','BLOCKED'))))quit(status=1L)
