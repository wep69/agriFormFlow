# Prospective ADEMP scenarios, sourced by validate_methodology_09P.R.
# No fitting, installation or I/O on source. All datasets are synthetic.
vp_ca_geometry <- function(P) {
  P <- P/sum(P); r <- rowSums(P); c <- colSums(P)
  if(any(r<=0)||any(c<=0)) stop('Empty population margin.')
  S <- (P-outer(r,c))/sqrt(outer(r,c)); s <- svd(S)
  list(eigen=s$d^2, row_ctr=s$u[,1]^2, col_ctr=s$v[,1]^2)
}
vp_mca_population <- function(probs, mix=.5) {
  # Rows are classes; columns are binary items, independent within class.
  Q <- ncol(probs); g <- as.matrix(expand.grid(rep(list(0:1),Q)))
  p <- mix*apply(g,1,function(x)prod(ifelse(x==1,probs[1,],1-probs[1,])))+
    (1-mix)*apply(g,1,function(x)prod(ifelse(x==1,probs[2,],1-probs[2,])))
  Z <- do.call(cbind,lapply(seq_len(Q),function(j)cbind(1-g[,j],g[,j])))
  B <- crossprod(Z,Z*p)/Q^2
  # CA of Burt: singular values of its standardized residual are indicator eigenvalues.
  geo <- vp_ca_geometry(B)
  list(eigen=sqrt(geo$eigen),ctr=geo$row_ctr)
}
vp_boot_interval <- function(f,metric,cloud,point,inner) {
  # Fixed inner replicate count; warnings are retained by outer simulation.
  b <- form_boot_metrics(f,B=inner,nd=1,seed=sample.int(1000000000L,1),workers=1)
  z <- b$summary[b$summary$metric==metric & b$summary$cloud==cloud &
    b$summary$point==point & b$summary$dimension==1,,drop=FALSE]
  if(nrow(z)!=1L||!is.finite(z$estimate)) stop('Target metric unavailable.')
  ans <- list(estimate=z$estimate)
  if(all(is.finite(c(z$lower,z$upper)))) ans <- c(ans,list(lower=z$lower,upper=z$upper))
  ans
}
vp_ca_draw <- function(P) function(n) {
  matrix(rmultinom(1,n,as.vector(P)),nrow(P),dimnames=list(paste0('r',seq_len(nrow(P))),paste0('c',seq_len(ncol(P)))))
}
vp_ca_fit <- function(d,backend='native') {
  if(any(rowSums(d)==0)||any(colSums(d)==0)) stop('Empty observed margin; target changed.')
  ca_fit(d,nd=1,backend=backend)
}
vp_mca_draw <- function(probs) function(n) {
  z <- sample(1:2,n,TRUE); d <- sapply(seq_len(ncol(probs)),function(j)rbinom(n,1,probs[z,j]))
  d <- as.data.frame(d); names(d)<-paste0('q',seq_len(ncol(d))); d[]<-lapply(d,factor,levels=0:1); d
}
vp_factor_draw <- function(n) {
  f <- rnorm(n); g <- .3*f+sqrt(1-.3^2)*rnorm(n)
  d <- as.data.frame(setNames(lapply(1:6,function(j).7*(if(j<=3)f else g)+sqrt(.51)*rnorm(n)),paste0('q',1:6)))
  d[] <- lapply(d,cut,breaks=c(-Inf,-.8,0,.8,Inf),ordered_result=TRUE); d
}
vp_subspace <- function(L,T) {
  if(qr(L)$rank!=ncol(T)||ncol(L)!=ncol(T)) stop('Rank deficient factor recovery.')
  A<-qr.Q(qr(L)); B<-qr.Q(qr(T)); min(1,max(0,sum(crossprod(A,B)^2)/ncol(T)))
}
vp_lca_draw <- function(n) {
  probs <- rbind(c(.15,.20,.25,.20,.25),c(.80,.75,.80,.70,.75))
  z<-sample(1:2,n,TRUE); d<-as.data.frame(sapply(1:5,function(j)rbinom(n,1,probs[z,j])))
  names(d)<-paste0('q',1:5); d[]<-lapply(d,factor,levels=0:1); list(data=d,class=z)
}
vp_logistic_draw <- function(beta) function(n) {
  x<-rbinom(n,1,.25); data.frame(x=x,y=factor(rbinom(n,1,plogis(-2+beta*x)),levels=0:1))
}
vp_regression <- function(engine) function(d) {
  f<-form_regression(d,y~x,family='binary',engine=engine)
  if(!isTRUE(f$audit$converged)||nzchar(f$audit$warning)||(engine=='ML'&&isTRUE(f$audit$boundary))) stop('Unacceptable regression diagnostic.')
  v<-f$coefficients[f$coefficients$term=='x',]; list(estimate=v$estimate,lower=v$lower,upper=v$upper,p_value=v$p_value)
}
vp_prediction_draw <- function(n) {
  make<-function(m){x<-matrix(rnorm(m*40),m,40); p<-plogis(-.6+.8*x[,1]-.8*x[,2]); d<-as.data.frame(x); names(d)<-paste0('x',1:40); d$y<-factor(rbinom(m,1,p),levels=0:1); list(d=d,p=p)}
  list(train=make(n),test=make(500L))
}
vp_prediction <- function(engine,params=list()) function(z) {
  f<-form_ml_fit(z$train$d,'y',paste0('x',1:40),'1',engine=engine,params=params,seed=sample.int(1000000000L,1))
  if(!is.na(f$audit$warning)&&nzchar(f$audit$warning)) stop('Prediction engine warning.')
  p<-form_ml_predict(f,z$test$d)
  list(estimate=mean((p-z$test$p)^2)) # excess expected Brier risk over oracle, truth 0
}
vp_scenarios <- function(inner=199L,starts=10L) {
  P0<-outer(c(.2,.3,.5),c(.3,.3,.4)); P1<-matrix(c(30,3,2,4,15,5,2,8,31),3,byrow=TRUE); P1<-P1/sum(P1)
  Pr<-P1; Pr[3,]<-Pr[3,]*.03; Pr<-Pr/sum(Pr)
  M<-rbind(c(.15,.20,.30,.25),c(.85,.70,.75,.65)); Mr<-M; Mr[,4]<-c(.005,.035)
  fit_mca<-function(d)mca_fit(d,method='indicator',nd=1)
  fm_mca<-function(d){if(any(vapply(d,function(v)any(table(v)==0),logical(1))))stop('Unobserved category.'); list(estimate=FactoMineR::MCA(d,ncp=1,graph=FALSE)$eig[1,1])}
  fm_ca<-function(d){if(any(rowSums(d)==0)||any(colSums(d)==0))stop('Empty margin.');list(estimate=FactoMineR::CA(d,ncp=1,graph=FALSE)$eig[1,1])}
  ca_methods<-list(native=function(d)vp_boot_interval(vp_ca_fit(d),'eigenvalue','spectrum','all',inner),ca=function(d)list(estimate=vp_ca_fit(d,'ca')$eigen[1]),FactoMineR=fm_ca)
  mca_methods<-list(indicator=function(d)vp_boot_interval(fit_mca(d),'eigenvalue','spectrum','all',inner),FactoMineR=fm_mca,Burt=function(d)list(estimate=sqrt(mca_fit(d,method='Burt',nd=1)$eigen[1])))
  # Dependencies per method, not per whole scenario; empty vectors denote base-only paths.
  S<-function(n,gen,methods,truth,deps,estimand,scope)list(n=n,generate=gen,analyse=methods,truth=truth,deps=deps,estimand=estimand,scope=scope)
  ca_deps<-list(native=character(),ca='ca',FactoMineR='FactoMineR')
  mca_deps<-list(indicator='ca',FactoMineR='FactoMineR',Burt='ca')
  T<-cbind(c(rep(.7,3),rep(0,3)),c(rep(0,3),rep(.7,3)))
  list(
    ca_null=S(c(40,120,400),vp_ca_draw(P0),list(permutation=function(d){f<-vp_ca_fit(d);p<-ca_permute(f,B=inner,seed=sample.int(1000000000L,1));list(estimate=f$inertia_total,p_value=p$p_total)},pearson=function(d){f<-vp_ca_fit(d);list(estimate=f$inertia_total,p_value=chisq.test(d,correct=FALSE)$p.value)}),0,list(permutation=character(),pearson=character()),'total inertia','type I error; Pearson warnings counted as failed'),
    ca_power=S(c(40,120,400),vp_ca_draw(P1),list(permutation=function(d){f<-vp_ca_fit(d);p<-ca_permute(f,B=inner,seed=sample.int(1000000000L,1));list(estimate=f$inertia_total,p_value=p$p_total)},pearson=function(d){f<-vp_ca_fit(d);list(estimate=f$inertia_total,p_value=chisq.test(d,correct=FALSE)$p.value)}),sum(vp_ca_geometry(P1)$eigen),list(permutation=character(),pearson=character()),'total inertia','power under association'),
    ca_association=S(c(40,120,400),vp_ca_draw(P1),ca_methods,vp_ca_geometry(P1)$eigen[1],ca_deps,'first eigenvalue','conditional coverage and numerical agreement'),
    ca_rare=S(c(40,120,400),vp_ca_draw(Pr),list(native=function(d)vp_boot_interval(vp_ca_fit(d),'contribution','row','r3',inner)),vp_ca_geometry(Pr)$row_ctr[3],list(native=character()),'first-axis row r3 contribution','rare margin and conditional coverage'),
    mca_null=S(c(40,120,400),vp_mca_draw(matrix(.5,2,4)),list(permutation=function(d){f<-fit_mca(d);p<-mca_permute(f,B=inner,seed=sample.int(1000000000L,1),nd=1);list(estimate=f$eigen[1],p_value=p$p_axis[1])}),.25,list(permutation='ca'),'first indicator eigenvalue','global independence, tied population eigenvalues; no axis CI'),
    mca_power=S(c(40,120,400),vp_mca_draw(M),list(permutation=function(d){f<-fit_mca(d);p<-mca_permute(f,B=inner,seed=sample.int(1000000000L,1),nd=1);list(estimate=f$eigen[1],p_value=p$p_axis[1])}),vp_mca_population(M)$eigen[1],list(permutation='ca'),'first indicator eigenvalue','power under dependence'),
    mca_association=S(c(40,120,400),vp_mca_draw(M),mca_methods,vp_mca_population(M)$eigen[1],mca_deps,'first indicator eigenvalue','conditional coverage, Burt converted to indicator scale'),
    mca_rare=S(c(40,120,400),vp_mca_draw(Mr),list(indicator=function(d){f<-fit_mca(d);pt<-f$category_map$label[f$category_map$variable=='q4'&f$category_map$level=='1'];vp_boot_interval(f,'contribution','category',pt,inner)}),vp_mca_population(Mr)$ctr[8],list(indicator='ca'),'first-axis rare category q4=1 contribution','no silent category dropping'),
    ordinal_factor=S(c(60,150,500),vp_factor_draw,list(EFA=function(d){f<-form_efa(d,names(d),2,rotation='oblimin');if(!isTRUE(f$metadata$admissible))stop('Inadmissible EFA');L<-matrix(f$loadings$loading,ncol=2);list(estimate=mean(f$communality$communality),recovery=vp_subspace(L,T))},CFA=function(d){f<-form_cfa(d,list(F1=paste0('q',1:3),F2=paste0('q',4:6)),validity=FALSE);if(!isTRUE(f$metadata$admissible))stop('Inadmissible CFA');list(estimate=mean(f$loadings$est.std^2))}),.49,list(EFA=c('psych','GPArotation'),CFA='lavaan'),'mean latent-response communality','EFA subspace recovery invariant to rotations'),
    lca=S(c(60,150,500),vp_lca_draw,list(poLCA=function(z){f<-form_lca(z$data,names(z$data),k=2,nrep=starts,seed=sample.int(1000000000L,1));p<-f$profiles$probability[f$profiles$item=='q1'&f$profiles$category=='1'];if(length(p)!=2)stop('Missing class profile');a<-f$classification$class;list(estimate=abs(diff(p)),recovery=max(mean(a==z$class),mean(3-a==z$class)))}),.65,list(poLCA='poLCA'),'absolute class difference in q1 probability','classification agreement after label swap; not adjusted for chance'),
    regression_null=S(c(30,60,120),vp_logistic_draw(0),list(ML=vp_regression('ML'),Firth=vp_regression('bias_reduced')),0,list(ML=character(),Firth='brglm2'),'log odds ratio','type I error, coverage and failure'),
    regression_alternative=S(c(30,60,120),vp_logistic_draw(log(2)),list(ML=vp_regression('ML'),Firth=vp_regression('bias_reduced')),log(2),list(ML=character(),Firth='brglm2'),'log odds ratio','power and type II error among valid tests'),
    predictive_hd=S(c(40,100,300),vp_prediction_draw,list(ML=vp_prediction('glm'),Ridge=vp_prediction('glmnet',list(alpha=0,lambda=.05)),LASSO=vp_prediction('glmnet',list(alpha=1,lambda=.05))),0,list(ML=character(),Ridge='glmnet',LASSO='glmnet'),'excess expected Brier risk','40 predictors; independent test covariates; fixed penalty, not tuned')
  )
}
