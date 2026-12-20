# Run after installing the development package and optional engines locally.
library(agriFormFlow)
set.seed(902)
n <- 240L
d <- data.frame(id=rep(seq_len(n/2L),each=2),area=runif(n,1,50),experience=rnorm(n,15,5))
d$adoption <- factor(ifelse(runif(n)<plogis(-2+.06*d$area+.04*d$experience),'yes','no'),levels=c('no','yes'))
candidates <- list(logistic=list(engine='glm'),bias=list(engine='bias_reduced'),
  ridge=list(engine='glmnet',params=list(alpha=0,lambda=.05)),
  elastic=list(engine='glmnet',params=list(alpha=.5,lambda=.05)),
  lasso=list(engine='glmnet',params=list(alpha=1,lambda=.05)),
  tree=list(engine='ctree'),forest=list(engine='ranger',params=list(num.trees=200L)),
  boost=list(engine='xgboost',params=list(nrounds=50L)))
cv <- form_ml_cv(d,'adoption',c('area','experience'),'yes',candidates,k=4,inner_k=3,group='id',seed=902)
print(cv$metrics);print(cv$tuning);print(cv$log)
stopifnot(all(cv$metrics$coverage==1))
form_export_table(form_table(cv,language='pt-BR'),'prediction_09O.html',overwrite=TRUE)
for (type in c('roc','pr','calibration','scores')) {
  p <- form_plot_ml(cv,type,language='pt-BR')
  form_export_figure(p,paste0('prediction_',type,'.png'),dpi=600,overwrite=TRUE)
}
