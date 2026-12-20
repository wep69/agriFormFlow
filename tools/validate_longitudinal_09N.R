# Run locally after installing agriFormFlow and optional engines.
library(agriFormFlow)
set.seed(2026)
n <- 250L; T <- 4L
state <- matrix(0L,n,T);state[,1] <- rbinom(n,1,.5)
for(t in 2:T) state[,t] <- rbinom(n,1,ifelse(state[,t-1]==1,.8,.2))
d <- expand.grid(wave=seq_len(T),id=seq_len(n));s<-as.vector(t(state))
for(j in 1:4) d[[paste0('q',j)]] <- factor(rbinom(n*T,1,ifelse(s==1,.85,.15)),levels=0:1)
print(form_longitudinal_audit(d,'id','wave',1:T,'q1')$waves)
print(form_transitions(d,'id','wave',1:T,'q1')$pooled)
if(requireNamespace('geepack',quietly=TRUE)) print(form_longitudinal_fit(d,'id','wave',1:T,q1~wave)$coefficients)
if(requireNamespace('LMest',quietly=TRUE)) {
  a<-form_latent_transition(d,'id','wave',1:T,paste0('q',1:4),k=2,ntry=5)
  print(a$criteria);print(a$transitions);print(a$warnings)
  stopifnot(abs(sum(a$initial$probability)-1)<1e-6)
}
