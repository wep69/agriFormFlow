#!/usr/bin/env Rscript
# Execute from the source root. No automatic install of dependencies, deployment or release approval.
# Default: full build/check, tests, smoke simulation, cases, visuals and site; --smoke omits heavyweight stages.
args <- commandArgs(TRUE)
if(any(!args %in% c('--smoke','--full-simulation') & !startsWith(args,'--out=')) || sum(startsWith(args,'--out='))>1L) stop('Unknown or duplicate option.')
smoke <- '--smoke' %in% args
if(smoke && '--full-simulation' %in% args) stop('Choose smoke or full simulation.')
if(!file.exists('DESCRIPTION') || !file.exists('tools/install_dependencies_11C.R')) stop('Run from source root.')
root <- normalizePath('.',winslash='/',mustWork=TRUE)
desc <- read.dcf('DESCRIPTION')[1,]; version <- unname(desc[['Version']]); pkg <- unname(desc[['Package']])
if(getRversion() < '4.2.0') stop('R >= 4.2.0 is required.')
opts <- args[startsWith(args,'--out=')]
out <- if(length(opts)) sub('^--out=','',opts) else file.path(dirname(root),paste0('agriFormFlow_validation_',format(Sys.time(),'%Y%m%d_%H%M%S')))
if(!nzchar(out) || file.exists(out) || dir.exists(out)) stop('Output must be a new directory.')
# Resolve existing parent before creating anything. Output must be outside the source tree.
parent <- normalizePath(dirname(out),winslash='/',mustWork=TRUE)
out <- file.path(parent,basename(out)); norm <- function(x) if(.Platform$OS.type=='windows') tolower(x) else x
if(norm(out)==norm(root) || startsWith(norm(out),paste0(norm(root),'/'))) stop('Output must be outside source tree.')
dir.create(out); stopifnot(dir.exists(out)); out <- normalizePath(out,winslash='/')
for(n in c('logs','work','build','library','results')) dir.create(file.path(out,n))
logdir <- file.path(out,'logs'); work <- file.path(out,'work'); lib <- file.path(out,'library'); results <- file.path(out,'results')
if(!file.copy(root,work,recursive=TRUE,copy.mode=TRUE)) stop('Cannot stage source copy.')
stage <- file.path(work,basename(root)); stopifnot(file.exists(file.path(stage,'DESCRIPTION')))
setwd(stage)
# Remove stale local artifacts from the staged copy only; never count a previous run.
for(f in c('dependency_status_11C.csv','testthat_results.csv','testthat_session.txt','engine_contracts_11C_local.csv','engine_contracts_11C_session.txt','documentation_local_11A')) unlink(file.path(stage,'validation',f),recursive=TRUE)
unlink(file.path(stage,'docs'),recursive=TRUE)
writeLines(c(paste('Package',pkg,version),paste('Mode',if(smoke)'smoke'else'release candidate'),paste('Source',root),paste('Start',Sys.time()),capture.output(sessionInfo())),file.path(out,'environment.txt'))
# Each child sees the isolated candidate library before existing dependency libraries.
Sys.setenv(R_LIBS=paste(unique(c(lib,.libPaths())),collapse=.Platform$path.sep))
.libPaths(c(lib,.libPaths()))
rbin <- file.path(R.home('bin'),if(.Platform$OS.type=='windows')'R.exe'else'R')
rs <- file.path(R.home('bin'),if(.Platform$OS.type=='windows')'Rscript.exe'else'Rscript')
status <- data.frame(step=character(),state=character(),exit_code=integer(),detail=character())
record <- function(n,s,code=NA_integer_,detail='') {
  status <<- rbind(status,data.frame(step=n,state=s,exit_code=code,detail=detail))
  utils::write.csv(status,file.path(out,'status.csv'),row.names=FALSE)
  cat(n,': ',s,' ',detail,'\n',sep='')
}
run <- function(n,exe,a,wd=stage,enabled=TRUE,needs=character()) {
  if(!enabled){record(n,'NOT_REQUESTED');return(FALSE)}
  if(length(setdiff(needs,status$step[status$state=='OK']))){record(n,'BLOCKED',detail=paste(needs,collapse=', '));return(FALSE)}
  old <- getwd(); on.exit(setwd(old),add=TRUE); setwd(wd)
  log <- file.path(logdir,paste0(n,'.log'))
  rc <- tryCatch(suppressWarnings(as.integer(system2(exe,shQuote(a),stdout=log,stderr=log))),error=function(e){writeLines(conditionMessage(e),log);127L})
  if(length(rc)!=1L || is.na(rc)) rc <- 127L
  record(n,if(rc==0L)'OK'else'FAIL',rc)
  rc==0L
}
script <- function(n,f,a=character(),...) run(n,rs,c('--vanilla',file.path(stage,'tools',f),a),...)
# Dependency report does not install packages. Full profile requests all declared Suggests.
script('dependencies','install_dependencies_11C.R',c('--report-only',if(!smoke)'--all'))
script('parse_documentation','validate_documentation_11A.R',needs='dependencies')
# Build from staged source, not the user tree. In smoke mode vignettes and manual are explicitly omitted.
run('build',rbin,c('CMD','build',if(smoke)'--no-build-vignettes',stage),wd=file.path(out,'build'),needs='dependencies')
tar <- file.path(out,'build',paste0(pkg,'_',version,'.tar.gz'))
if(!file.exists(tar)) record('tarball','FAIL',detail='Expected tarball missing') else {
  record('tarball','OK')
  members <- tryCatch(utils::untar(tar,list=TRUE),error=function(e) character())
  html <- grep(paste0('^',pkg,'/inst/doc/v[0-9]+.*\\.html$'),members,value=TRUE)
  writeLines(members,file.path(results,'tarball_members.txt'))
  record('vignette_artifacts',if(smoke)'NOT_REQUESTED'else if(length(html)==15L)'OK'else'FAIL',detail=paste('Compiled HTML:',length(html)))
}
run('install',rbin,c('CMD','INSTALL',paste0('--library=',lib),tar),needs=c('build','tarball'))
# Check actual loaded version and location, not merely a package already installed on the PC.
verify <- file.path(out,'verify_install.R')
writeLines(c('a <- commandArgs(TRUE)', 'stopifnot(as.character(utils::packageVersion(a[1],lib.loc=a[3]))==a[2])', 'library(a[1],character.only=TRUE,lib.loc=a[3])', 'stopifnot(normalizePath(find.package(a[1]),winslash="/")==normalizePath(file.path(a[3],a[1]),winslash="/"))'),verify)
run('verify_install',rs,c('--vanilla',verify,pkg,version,lib),needs='install')
# Optional packages may be skipped in smoke mode; this must never be treated as a full check.
Sys.setenv(`_R_CHECK_FORCE_SUGGESTS_`=if(smoke)'false'else'true')
run('check',rbin,c('CMD','check',if(smoke)c('--no-manual','--no-vignettes')else'--as-cran',tar),wd=file.path(out,'build'),needs='verify_install')
checklog <- file.path(out,'build',paste0(pkg,'.Rcheck'),'00check.log')
if(file.exists(checklog)) {
  z <- readLines(checklog,warn=FALSE); s <- grep('^Status:',z,value=TRUE)
  file.copy(checklog,file.path(results,'00check.log'))
  record('check_summary',if(length(s)==1L&&identical(trimws(s),'Status: OK'))'OK'else if(any(grepl('ERROR|WARNING',s)))'FAIL'else'REVIEW',detail=paste(s,collapse=' | '))
} else record('check_summary','BLOCKED',detail='No 00check.log')
script('unit_tests','run_full_tests.R',needs='verify_install')
script('engine_exports','audit_engine_contracts_11C.R',if(!smoke)'--strict'else character(),needs='verify_install')
script('simulation','validate_methodology_09P.R',c(if(!smoke)'--strict',if('--full-simulation'%in%args)'--full',paste0('--out=',file.path(results,'simulation'))),needs='verify_install')
script('benchmark_09A','benchmark_high_dimensional_09A.R',wd=results,enabled=!smoke,needs='verify_install')
script('small_sample_09I','simulate_small_sample_09I.R',wd=results,enabled='--full-simulation'%in%args,needs='verify_install')
script('agronomy_10A','run_agronomic_10A.R',c('--strict','--bootstrap','--interactive',paste0('--out=',file.path(results,'agronomy_10A'))),enabled=!smoke,needs='verify_install')
script('agronomy_10B','run_agronomic_10B.R',c('--strict','--bootstrap','--interactive','--sensitivity',paste0('--out=',file.path(results,'agronomy_10B'))),enabled=!smoke,needs='verify_install')
for(f in c('visual_ca_07A','visual_mca_07B','interactive_08A','longitudinal_09N','preference_09M','predictive_09O')) script(f,paste0('validate_',f,'.R'),wd=results,enabled=!smoke,needs='verify_install')
# Build the site locally; do not publish. Copy the existing guides into the website output.
site_script <- file.path(out,'site.R')
writeLines(c('a <- commandArgs(TRUE)','pkgdown::build_site(pkg=a[1],new_process=FALSE,install=FALSE)','stopifnot(file.exists(file.path(a[1],"docs","index.html")))','for (n in c("cheatsheets","release")) stopifnot(file.copy(file.path(a[1],n),file.path(a[1],"docs"),recursive=TRUE,overwrite=TRUE))'),site_script)
run('pkgdown',rs,c('--vanilla',site_script,stage),enabled=!smoke,needs='verify_install')
# Keep all logs and the staged tree, which contains the detailed test and documentation outputs.
for(f in c('dependency_status_11C.csv','testthat_results.csv','testthat_session.txt','engine_contracts_11C_local.csv','engine_contracts_11C_session.txt')) if(file.exists(file.path(stage,'validation',f))) file.copy(file.path(stage,'validation',f),results)
unit <- file.path(results,'testthat_results.csv')
if(file.exists(unit)) {
  t <- utils::read.csv(unit); if('skipped'%in%names(t)&&nrow(t)>0L&&!anyNA(t$skipped)) record('test_skips',if(any(t$skipped))'REVIEW'else'OK',detail=paste('Skipped blocks:',sum(t$skipped)))
  else record('test_skips','REVIEW',detail='Skip count unavailable')
} else record('test_skips','BLOCKED')
for(f in c('agronomy_10A','agronomy_10B')) {
  p <- file.path(results,f,'run_status.csv')
  if(file.exists(p)) { t<-utils::read.csv(p); w<-sum(nzchar(t$warnings),na.rm=TRUE); record(paste0(f,'_warnings'),if(w)'REVIEW'else'OK',detail=paste('Stages with warnings:',w)) }
}
record('manual_review','REVIEW',detail='Inspect figures, offline HTML, Shiny, check NOTES, simulation coverage and skipped tests. No automatic release approval.')
writeLines(c('Candidate validation only. No automatic approval.',if(smoke)'SMOKE: no complete release gate.'else'Full check requested; scientific simulation calibration and manual review are separate.',paste('See',file.path(out,'status.csv'))),file.path(out,'READ_FIRST.txt'))
print(status)
if(any(status$state%in%c('FAIL','BLOCKED'))) quit(status=1L)
# 2 means review remains, not an approved release.
quit(status=2L)
