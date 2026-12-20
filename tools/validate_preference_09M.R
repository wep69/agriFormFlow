# Run on the local R installation after installing the candidate package.
library(agriFormFlow)
stopifnot(requireNamespace('survival',quietly=TRUE),requireNamespace('gmnl',quietly=TRUE),requireNamespace('mlogit',quietly=TRUE))
set.seed(123)
d <- expand.grid(alt=c('A','B','C'),task=1:6,id=1:200)
d$price <- runif(nrow(d),1,9); d$yield <- runif(nrow(d),0,4)
b <- rnorm(200,1,.4);d$choice <- 0L
for(i in split(seq_len(nrow(d)),interaction(d$id,d$task))) {
  u <- -.8*d$price[i]+b[d$id[i]]*d$yield[i]
  d$choice[sample(i,1,prob=exp(u-max(u)))] <- 1L
}
args <- list(data=d,id='id',task='task',alternative='alt',attributes=c('price','yield'),choice='choice')
for(m in c('conditional','mixed','latent_class')) {
  opts <- if(m=='mixed') list(random=c(yield='n'),draws=200L) else list()
  fit <- do.call(form_choice,c(args,list(model=m),opts)); print(summary(fit$engine));print(form_table(fit)$raw)
}
