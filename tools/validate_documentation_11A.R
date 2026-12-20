#!/usr/bin/env Rscript
# Run locally from the source root; no scientific model is fitted here.
# This script parses sources, Rd and tangled examples. Full rendering is separate.
if (!file.exists('DESCRIPTION') || !dir.exists('vignettes'))
  stop('Run from the agriFormFlow source root.', call.=FALSE)
if (!requireNamespace('knitr', quietly=TRUE)) stop('Install knitr first.')
root <- normalizePath('.', winslash='/', mustWork=TRUE)
out <- file.path(root,'validation','documentation_local_11A')
dir.create(out, recursive=TRUE, showWarnings=FALSE)
results <- list()
check <- function(kind, path, expr) {
  warns <- character(); err <- ''
  ok <- tryCatch(withCallingHandlers({force(expr); TRUE}, warning=function(w) {
    warns <<- c(warns, conditionMessage(w)); invokeRestart('muffleWarning')
  }), error=function(e) {err <<- conditionMessage(e); FALSE})
  results[[length(results)+1L]] <<- data.frame(kind=kind,file=basename(path),
    status=if(!ok) 'FAIL' else if(length(warns)) 'REVIEW_WARNING' else 'OK',
    error=err,warnings=paste(warns,collapse=' | '),stringsAsFactors=FALSE)
}
for(p in list.files(file.path(root,'R'),pattern='\\.R$',full.names=TRUE))
  check('R_source',p,parse(file=p,keep.source=TRUE))
for(p in list.files(file.path(root,'man'),pattern='\\.Rd$',full.names=TRUE))
  check('Rd',p,tools::parse_Rd(p,encoding='UTF-8'))
for(p in list.files(file.path(root,'vignettes'),pattern='\\.Rmd$',full.names=TRUE)) {
  check('tangled_vignette',p,{
    f <- tempfile(fileext='.R')
    knitr::purl(p,output=f,documentation=0,quiet=TRUE)
    parse(file=f,keep.source=TRUE)
    unlink(f)
  })
}
tab <- do.call(rbind,results)
utils::write.csv(tab,file.path(out,'status.csv'),row.names=FALSE)
writeLines(utils::capture.output(utils::sessionInfo()),file.path(out,'sessionInfo.txt'))
print(table(tab$kind,tab$status))
if(any(tab$status!='OK')) quit(status=1L)
