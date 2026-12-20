#!/usr/bin/env Rscript
# Integrated local runner. Run from source root, with the exact version installed.
# Rscript tools/run_validation_09P.R [--full] [--strict] [--scenario=...] [--out=...]
if(!file.exists('DESCRIPTION')||!file.exists('tools/run_full_tests.R'))stop('Run from source root.')
if(!requireNamespace('agriFormFlow',quietly=TRUE))stop('Install this source version first.')
if(as.character(utils::packageVersion('agriFormFlow'))!=read.dcf('DESCRIPTION',fields='Version')[1,1])stop('Installed version differs from source.')
args<-commandArgs(TRUE); flag<-args[startsWith(args,'--out=')];if(length(flag)>1L)stop('Duplicate output path.')
out<-if(length(flag))sub('^--out=','',flag)else file.path('validation',paste0('integrated_09P_',format(Sys.time(),'%Y%m%d_%H%M%S')))
if(file.exists(out)||dir.exists(out))stop('Output path already exists.')
dir.create(out,recursive=TRUE);if(!dir.exists(out))stop('Cannot create output path.')
args<-args[!startsWith(args,'--out=')]
rscript<-file.path(R.home('bin'),if(.Platform$OS.type=='windows')'Rscript.exe'else'Rscript')
run<-function(file,args,log){tryCatch(as.integer(system2(rscript,c(shQuote(file),shQuote(args)),stdout=log,stderr=log)),error=function(e){writeLines(conditionMessage(e),log);127L})}
steps<-list(testthat=list(file='tools/run_full_tests.R',args=character()),engine_contracts=list(file='tools/audit_engine_contracts.R',args=if('--strict'%in%args)'--strict'else character()),simulation=list(file='tools/validate_methodology_09P.R',args=c(args,paste0('--out=',file.path(out,'simulation')))))
started<-Sys.time()
status<-data.frame(step=names(steps),exit_code=NA_integer_)
for(i in seq_along(steps)){s<-steps[[i]];cat('Running',names(steps)[i],'\n');status$exit_code[i]<-run(s$file,s$args,file.path(out,paste0(names(steps)[i],'.log')));write.csv(status,file.path(out,'run_status.csv'),row.names=FALSE)}
# The old audit inventory is from 01B; later engine contracts are covered by per-module tests.
for(f in c('testthat_results.csv','testthat_session.txt','engine_contracts_local.csv','engine_contracts_session.txt'))if(file.exists(file.path('validation',f))&&file.info(file.path('validation',f))$mtime>=started)file.copy(file.path('validation',f),out,overwrite=FALSE)
print(status);if(any(status$exit_code!=0L|is.na(status$exit_code)))quit(status=1L)
