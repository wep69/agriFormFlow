# Helpers for the installed synthetic examples. No fitting, no hidden recoding.
case_data <- function(name) {
  allowed <- c('farm_development','farm_validation','scale_exploration','scale_confirmation')
  stopifnot(length(name)==1L, name %in% allowed)
  f <- system.file('examples','agronomy',paste0(name,'.csv'),package='agriFormFlow',mustWork=TRUE)
  d <- utils::read.csv(f,stringsAsFactors=FALSE,check.names=FALSE)
  if(startsWith(name,'farm_')) {
    lev <- list(region=c('brejo','agreste','sertao'),extension=c('none','public','private'),
      soil_testing=c('never','occasional','regular'),fertilizer_plan=c('fixed','soil_based','mixed'))
    for(j in c('adoption','advice','soil_test','nutrient_plan','cover_crop','erosion_control'))lev[[j]]<-c('no','yes')
    for(j in names(lev)) {stopifnot(all(d[[j]] %in% lev[[j]]));d[[j]]<-factor(d[[j]],levels=lev[[j]])}
    stopifnot(!anyDuplicated(d$farm_id),all(is.finite(d$area_ha)),all(d$area_ha>0),all(is.finite(d$experience_years)))
  } else {
    for(j in paste0('q',1:8)){stopifnot(all(d[[j]] %in% 1:5));d[[j]]<-ordered(d[[j]],levels=1:5)}
    stopifnot(!anyDuplicated(d$respondent_id))
  }
  stopifnot(!anyNA(d));d
}
case_items <- c('advice','soil_test','nutrient_plan','cover_crop','erosion_control')
case_constructs <- list(Access=paste0('q',1:4),Usefulness=paste0('q',5:8))
