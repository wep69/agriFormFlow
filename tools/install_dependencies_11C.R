#!/usr/bin/env Rscript
# Explicit opt-in dependency installation; run from package root in a fresh R session.
args <- commandArgs(TRUE)
if (any(!args %in% c('--all','--report-only'))) stop('Use --all and/or --report-only.')
if (!file.exists('DESCRIPTION')) stop('Run from the source root.')
d <- read.dcf('DESCRIPTION')[1,]
parse_deps <- function(s) {
  x <- trimws(strsplit(s, ',', fixed=TRUE)[[1]])
  data.frame(package=sub('\\s*\\(.*$', '', x),
             minimum=ifelse(grepl('\\(>=',x),sub('.*\\(>=\\s*([^)]*)\\).*','\\1',x),''),
             stringsAsFactors=FALSE)
}
tab <- rbind(transform(parse_deps(d[['Imports']]),role='Imports'),
             transform(parse_deps(d[['Suggests']]),role='Suggests'))
version_status <- function(p,m) {
  v <- tryCatch(as.character(utils::packageVersion(p)),error=function(e) NA_character_)
  if (is.na(v)) return('MISSING')
  if (nzchar(m) && utils::compareVersion(v,m)<0) return('TOO_OLD')
  'AVAILABLE'
}
tab$requested <- tab$role=='Imports' | '--all' %in% args | tab$package %in% c('testthat','pkgload','knitr','rmarkdown')
status <- function() mapply(version_status,tab$package,tab$minimum,USE.NAMES=FALSE)
tab$status <- status()
if (!('--report-only' %in% args)) {
  needed <- tab$package[tab$requested & tab$status!='AVAILABLE']
  if (length(needed)) {
    repos <- c(CRAN='https://cloud.r-project.org',ropensci='https://ropensci.r-universe.dev')
    # Do not force source builds; platform defaults and installed R determine availability.
    utils::install.packages(needed,repos=repos,dependencies=NA)
  }
  tab$status <- status()
}
tab$installed_version <- vapply(tab$package,function(p)tryCatch(as.character(utils::packageVersion(p)),error=function(e)NA_character_),character(1))
print(tab,row.names=FALSE)
dir.create('validation',showWarnings=FALSE)
utils::write.csv(tab,'validation/dependency_status_11C.csv',row.names=FALSE)
if (any(tab$requested & tab$status!='AVAILABLE')) quit(status=1L)
