# Fixed synthetic inputs; no implicit model fit.
advanced_data <- function(name) {
  stopifnot(length(name)==1L,name%in%c('probability','voluntary','population_totals','open_responses','panel','choice'))
  f<-system.file('examples','agronomy','advanced',paste0(name,'.csv'),package='agriFormFlow',mustWork=TRUE)
  d<-utils::read.csv(f,stringsAsFactors=FALSE,na.strings='',check.names=FALSE)
  if('region'%in%names(d))d$region<-factor(d$region,levels=c('brejo','agreste','sertao'))
  if('adoption01'%in%names(d))d$adoption<-factor(ifelse(d$adoption01==1,'yes','no'),levels=c('no','yes'))
  if(name=='panel')d$adoption<-factor(d$adoption,levels=c('no','yes'))
  d
}
# Deterministic masking from a fully observed synthetic fixture. Missingness depends
# on observed extension and row positions; not evidence of MAR in actual surveys.
advanced_missing <- function(d) {
  eligible<-which(d$extension=='none'); hit<-eligible[seq.int(1L,length(eligible),by=3L)]
  d$area_ha[hit]<-NA_real_;d
}
advanced_small <- function() matrix(c(8L,2L,1L,7L),2L,byrow=TRUE,dimnames=list(extension=c('no','yes'),adoption=c('no','yes')))
