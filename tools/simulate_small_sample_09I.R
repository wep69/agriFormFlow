# Prospective illustrative binary logistic scenario. Run locally after installing the package.
# Known log-odds coefficient: log(2). Vary sample size, prevalence and covariate imbalance in separate runs.
library(agriFormFlow)
if (!requireNamespace('brglm2', quietly=TRUE)) stop('Install brglm2 first.')
generate <- function(n) {
  x <- rbinom(n,1,.25)
  y <- rbinom(n,1,plogis(-2+log(2)*x))
  data.frame(y=factor(y,levels=0:1),x=x)
}
fit_method <- function(engine) function(d) {
  f <- form_regression(d,y~x,family='binary',engine=engine)
  if (!isTRUE(f$audit$converged) || nzchar(f$audit$warning) ||
      (engine=='ML' && isTRUE(f$audit$boundary))) stop('Unacceptable engine diagnostic.')
  v <- f$coefficients[f$coefficients$term=='x',]
  list(estimate=v$estimate,lower=v$lower,upper=v$upper,p_value=v$p_value)
}
# Example study; no empirical results are supplied until executed.
sim <- form_power_simulation(c(30,60,120),generate,
  list(ML=fit_method('ML'),Firth=fit_method('bias_reduced')),
  truth=log(2),B=2000,seed=20261217,keep_draws=TRUE)
print(sim$summary)
saveRDS(sim,'small_sample_logistic_09I.rds')
form_export_table(form_table(sim),'small_sample_logistic_09I.xlsx')
