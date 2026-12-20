#!/usr/bin/env Rscript
# Run from source root after installing the matching version of agriFormFlow.
# Rscript tools/validate_methodology_09P.R [--full] [--strict] [--scenario=ca_null] [--out=path]
if(!file.exists('DESCRIPTION')||!file.exists('tools/simulation_scenarios_09P.R'))stop('Run from source root.')
if(!requireNamespace('agriFormFlow',quietly=TRUE))stop('Install this source version first.')
expected<-read.dcf('DESCRIPTION',fields='Version')[1,1]
if(as.character(utils::packageVersion('agriFormFlow'))!=expected)stop('Installed package version does not match source.')
library(agriFormFlow)
source('tools/simulation_scenarios_09P.R')
a<-commandArgs(TRUE); full<-'--full'%in%a; strict<-'--strict'%in%a
getarg<-function(key,default){v<-a[startsWith(a,paste0('--',key,'='))];if(length(v)>1)stop('Duplicated argument.');if(length(v))sub(paste0('^--',key,'='),'',v)else default}
if(any(!a%in%c('--full','--strict')&!grepl('^--(scenario|out)=',a)))stop('Unknown argument.')
out<-getarg('out',file.path('validation',paste0('run_09P_',format(Sys.time(),'%Y%m%d_%H%M%S'))))
if(dir.exists(out)||file.exists(out))stop('Output path already exists; choose a new directory.')
B<-if(full)2000L else 5L; inner<-if(full)999L else 39L; starts<-if(full)30L else 5L
S<-vp_scenarios(inner,starts); selected<-getarg('scenario','all')
if(selected!='all'&&!selected%in%names(S))stop('Unknown scenario.')
dir.create(out,recursive=TRUE); if(!dir.exists(out))stop('Cannot create output directory.')
writeLines(capture.output(sessionInfo()),file.path(out,'session.txt'))
writeLines(c(paste('version',expected),paste('mode',if(full)'full'else'smoke'),paste('B',B),paste('inner',inner),paste('starts',starts),'alpha 0.05','outer seed 20261217 + scenario index','accept_warnings FALSE'),file.path(out,'settings.txt'))
pkgs<-sort(unique(unlist(lapply(S,function(z)unlist(z$deps)))))
write.csv(data.frame(package=pkgs,version=vapply(pkgs,function(p)if(requireNamespace(p,quietly=TRUE))as.character(utils::packageVersion(p))else NA_character_,character(1))),file.path(out,'dependencies.csv'),row.names=FALSE)
status<-list(); summaries<-list()
record<-function(s,m,state,detail=''){status[[length(status)+1L]]<<-data.frame(scenario=s,method=m,status=state,detail=detail);write.csv(do.call(rbind,status),file.path(out,'status.csv'),row.names=FALSE)}
for(s in names(S)) {
 if(selected!='all'&&selected!=s)next
 z<-S[[s]]; available<-vapply(z$deps,function(p)all(vapply(p,requireNamespace,logical(1),quietly=TRUE)),logical(1))
 for(m in names(available)[!available])record(s,m,'SKIPPED_DEPENDENCY',paste(z$deps[[m]],collapse=';'))
 if(!any(available))next
 methods<-z$analyse[names(available)[available]]
 # Inner bootstrap warnings about failed draws are preserved in the outer log.
 # A missing interval is reported via n_interval, not as coverage zero.
 fit<-tryCatch(form_power_simulation(z$n,z$generate,methods,z$truth,B=B,seed=20261217L+match(s,names(S)),accept_warnings=FALSE,keep_draws=TRUE),error=identity)
 if(inherits(fit,'error')){for(m in names(methods))record(s,m,'ERROR',conditionMessage(fit));next}
 saveRDS(fit,file.path(out,paste0(s,'.rds')));write.csv(fit$draws,file.path(out,paste0(s,'_draws.csv')),row.names=FALSE)
 q<-fit$summary; q$scenario<-s;q$truth<-z$truth;q$estimand<-z$estimand;q$scope<-z$scope
 q$type_II_conditional<-if(s%in%c('regression_alternative','ca_power','mca_power'))1-q$rejection_rate else NA_real_
 summaries[[s]]<-q; write.csv(do.call(rbind,summaries),file.path(out,'summary.csv'),row.names=FALSE)
 for(m in names(methods)){d<-q[q$method==m,];record(s,m,if(any(d$n_success==0))'NO_VALID_DRAWS'else if(any(d$low_success))'LOW_SUCCESS'else'EXECUTED',paste(d$n_success,d$B,sep='/',collapse=';'))}
}
writeLines(capture.output(sessionInfo()),file.path(out,'session_final.txt'))
if(!length(status))stop('No methods recorded.')
result<-do.call(rbind,status); print(result)
# Smoke verifies execution, not statistical calibration; low-success conditions are scientifically informative.
if(any(result$status%in%c('ERROR','NO_VALID_DRAWS'))||(strict&&any(result$status!='EXECUTED')))quit(status=1L)
