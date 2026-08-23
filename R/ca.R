#' Correspondence analysis with explicit Greenacre-style diagnostics
#'
#' @param data Two-way table/matrix, an `agri_assoc_table`, or raw data.
#' @param x,y Variable names when raw data are supplied.
#' @param nd Number of dimensions.
#' @param backend `auto`, `ca`, or `native`.
#' @param suprow,supcol Supplementary row/column indices.
#' @param subsetrow,subsetcol Active subset indices for subset CA.
#' @return An `agri_ca` object containing profiles, masses, chi-square geometry,
#' coordinates, contributions, cos-squared values, inertia, and the backend fit.
#' @references Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC Press.
#' Nenadic O, Greenacre M (2007). Journal of Statistical Software 20(3), 1-13.
#' @export
#' @examples
#' tab <- matrix(c(30,10,5,15,20,25), nrow=3, byrow=TRUE,
#'   dimnames=list(c("North","Central","South"), c("Adopt","No")))
#' ca_fit(tab,backend="native")
#' if(requireNamespace("ca",quietly=TRUE)) ca_fit(tab,backend="ca")
#' d <- data.frame(region=rep(c("N","S"), each=20),
#'                 adopt=rep(c("yes","no"),20))
#' ca_fit(d, "region", "adopt")
ca_fit <- function(data, x = NULL, y = NULL, nd = 2, backend = c("auto","ca","native"),
                   suprow = NA, supcol = NA, subsetrow = NA, subsetcol = NA) {
  backend <- match.arg(backend)
  if(inherits(data,"agri_assoc_table")) tab <- data$table
  else if(is.matrix(data)||inherits(data,"table")) tab <- as.matrix(data)
  else { d <- .aff_data(data); if(is.null(x)||is.null(y)) .aff_abort("Supply `x` and `y` for raw data."); tab <- table(d[[x]],d[[y]],useNA="no") }
  tab <- as.matrix(tab); storage.mode(tab)<-"double"
  if(any(tab<0)||sum(tab)<=0||nrow(tab)<2||ncol(tab)<2) .aff_abort("CA requires a nonnegative, nonempty table with at least 2 rows and 2 columns.")
  if(backend=="auto") backend <- if(requireNamespace("ca",quietly=TRUE)) "ca" else "native"
  if(backend=="ca") {
    .aff_require("ca","correspondence analysis")
    fit <- ca::ca(tab,nd=nd,suprow=suprow,supcol=supcol,subsetrow=subsetrow,subsetcol=subsetcol)
    row_standard <- as.matrix(fit$rowcoord); col_standard <- as.matrix(fit$colcoord)
    kret <- min(ncol(row_standard), length(fit$sv))
    row_principal <- sweep(row_standard[,seq_len(kret),drop=FALSE],2,fit$sv[seq_len(kret)],"*")
    col_principal <- sweep(col_standard[,seq_len(kret),drop=FALSE],2,fit$sv[seq_len(kret)],"*")
    row_standard <- row_standard[,seq_len(kret),drop=FALSE]; col_standard <- col_standard[,seq_len(kret),drop=FALSE]
    eig <- fit$sv^2; inertia_total <- sum(eig,na.rm=TRUE)
    rmass <- fit$rowmass; cmass <- fit$colmass; names(rmass)<-fit$rownames; names(cmass)<-fit$colnames
    row_ctr <- sweep(row_principal^2,1,rmass,"*"); row_ctr <- sweep(row_ctr,2,eig[seq_len(kret)],"/")
    col_ctr <- sweep(col_principal^2,1,cmass,"*"); col_ctr <- sweep(col_ctr,2,eig[seq_len(kret)],"/")
    row_cos2 <- row_principal^2/pmax(fit$rowdist^2,.Machine$double.eps)
    col_cos2 <- col_principal^2/pmax(fit$coldist^2,.Machine$double.eps)
    rownames(row_standard)<-rownames(row_principal)<-rownames(row_ctr)<-rownames(row_cos2)<-fit$rownames
    rownames(col_standard)<-rownames(col_principal)<-rownames(col_ctr)<-rownames(col_cos2)<-fit$colnames
  } else {
    fit <- .aff_ca_native(tab,nd=nd)
    row_standard<-fit$row_standard;row_principal<-fit$row_principal;col_standard<-fit$col_standard;col_principal<-fit$col_principal
    row_ctr<-fit$row_ctr;row_cos2<-fit$row_cos2;col_ctr<-fit$col_ctr;col_cos2<-fit$col_cos2;eig<-fit$eigen;inertia_total<-sum(eig);rmass<-fit$rowmass;cmass<-fit$colmass
  }
  n<-sum(tab); exp<-.aff_expected(tab); chisq<-sum((tab-exp)^2/ifelse(exp==0,NA_real_,exp),na.rm=TRUE)
  rp<-sweep(tab,1,pmax(rowSums(tab),1),"/"); cp<-sweep(tab,2,pmax(colSums(tab),1),"/")
  is_subset <- !(all(is.na(subsetrow)) && all(is.na(subsetcol)))
  out<-list(call=match.call(),table=tab,n=n,expected=exp,chisq=chisq,inertia_total=inertia_total,
            inertia_identity=if(is_subset) NA_real_ else chisq/n,eigen=eig,percent=100*eig/sum(eig),row_profiles=rp,col_profiles=cp,
            row=list(mass=rmass,standard=row_standard,principal=row_principal,contrib=row_ctr,cos2=row_cos2),
            col=list(mass=cmass,standard=col_standard,principal=col_principal,contrib=col_ctr,cos2=col_cos2),
            backend=backend,backend_fit=fit,subset=list(rows=subsetrow,cols=subsetcol),supplementary=list(rows=suprow,cols=supcol))
  class(out)<-"agri_ca";out
}

.aff_ca_native <- function(tab,nd=2) {
  n<-sum(tab); P<-tab/n; r<-rowSums(P); c<-colSums(P)
  keep_r<-r>0; keep_c<-c>0
  P0<-P[keep_r,keep_c,drop=FALSE]; rr<-r[keep_r]; cc<-c[keep_c]
  S<-diag(1/sqrt(rr),length(rr)) %*% (P0-outer(rr,cc)) %*% diag(1/sqrt(cc),length(cc))
  z<-svd(S,nu=min(nrow(S),ncol(S)),nv=min(nrow(S),ncol(S)))
  kmax<-min(length(z$d),nrow(S)-1,ncol(S)-1); k<-min(nd,kmax); if(k<1) .aff_abort("No nontrivial CA dimension is available.")
  sing_all<-z$d[seq_len(kmax)]; sing<-sing_all[seq_len(k)]; U<-z$u[,seq_len(k),drop=FALSE]; V<-z$v[,seq_len(k),drop=FALSE]
  rs<-diag(1/sqrt(rr),length(rr))%*%U; cs<-diag(1/sqrt(cc),length(cc))%*%V
  rp<-sweep(rs,2,sing,"*"); cp<-sweep(cs,2,sing,"*")
  rownames(rs)<-rownames(rp)<-rownames(P0);rownames(cs)<-rownames(cp)<-colnames(P0)
  colnames(rs)<-colnames(rp)<-colnames(cs)<-colnames(cp)<-paste0("Dim",seq_len(k))
  eig_all<-sing_all^2; eig<-eig_all[seq_len(k)]
  rdist2<-rowSums((sweep(P0,1,rr,"/")-matrix(cc,nrow(P0),length(cc),byrow=TRUE))^2/matrix(cc,nrow(P0),length(cc),byrow=TRUE))
  cprof<-sweep(P0,2,cc,"/"); cdist2<-colSums((cprof-matrix(rr,length(rr),ncol(P0),byrow=FALSE))^2/matrix(rr,length(rr),ncol(P0),byrow=FALSE))
  rctr<-sweep(rp^2,1,rr,"*"); rctr<-sweep(rctr,2,eig,"/")
  cctr<-sweep(cp^2,1,cc,"*"); cctr<-sweep(cctr,2,eig,"/")
  rcos<-rp^2/pmax(rdist2,.Machine$double.eps); ccos<-cp^2/pmax(cdist2,.Machine$double.eps)
  list(rowmass=stats::setNames(rr,rownames(P0)),colmass=stats::setNames(cc,colnames(P0)),row_standard=rs,col_standard=cs,row_principal=rp,col_principal=cp,row_ctr=rctr,col_ctr=cctr,row_cos2=rcos,col_cos2=ccos,eigen=eig_all,sv=sing_all)
}

#' Diagnostics and interpretation quantities for correspondence analysis
#'
#' @param x An `agri_ca` object.
#' @param axes Axes to retain in contribution/cos2 tables.
#' @return List of eigenvalues, inertia identity, row and column diagnostics.
#' @export
#' @examples
#' z<-ca_fit(matrix(c(20,10,8,22),2),backend="native")
#' ca_diagnostics(z)
#' ca_diagnostics(z,axes=1)
#' ca_diagnostics(z,axes=c(1,2))
ca_diagnostics <- function(x,axes=seq_along(x$eigen)) {
  if(!inherits(x,"agri_ca")) .aff_abort("`x` must be an agri_ca object.")
  axes<-axes[axes<=length(x$eigen)]
  list(eigen=data.frame(dimension=seq_along(x$eigen),eigenvalue=x$eigen,percent=x$percent,cumulative=cumsum(x$percent)),
       total_inertia=x$inertia_total,chisq_over_n=x$chisq/x$n,inertia_difference=if(is.finite(x$inertia_identity))x$inertia_total-x$chisq/x$n else NA_real_,
       row_contrib=x$row$contrib[,axes,drop=FALSE],row_cos2=x$row$cos2[,axes,drop=FALSE],
       col_contrib=x$col$contrib[,axes,drop=FALSE],col_cos2=x$col$cos2[,axes,drop=FALSE])
}

#' Subset correspondence analysis
#'
#' @param x An `agri_ca` object or a two-way table.
#' @param rows,cols Row and column indices/names retained as the active subset.
#' @param nd Number of dimensions.
#' @return An `agri_ca` subset solution using the `ca` backend.
#' @export
#' @examples
#' tab<-matrix(c(20,10,5,12,25,8,9,7,18),3,dimnames=list(c("A","B","Other"),c("yes","no","DK")))
#' if(requireNamespace("ca",quietly=TRUE)) subset_ca(tab,rows=c("A","B"),cols=c("yes","no"))
#' if(requireNamespace("ca",quietly=TRUE)) subset_ca(tab,rows=1:2,cols=1:2)
#' if(requireNamespace("ca",quietly=TRUE)) subset_ca(ca_fit(tab),rows=1:2,cols=1:2,nd=1)
subset_ca <- function(x,rows=NULL,cols=NULL,nd=2) {
  tab<-if(inherits(x,"agri_ca"))x$table else as.matrix(x)
  to_idx<-function(sel,nms,n){ if(is.null(sel))seq_len(n) else if(is.character(sel))match(sel,nms) else sel }
  ri<-to_idx(rows,rownames(tab),nrow(tab)); ci<-to_idx(cols,colnames(tab),ncol(tab)); if(anyNA(c(ri,ci))) .aff_abort("Unknown subset row/column name.")
  ca_fit(tab,nd=nd,backend="ca",subsetrow=ri,subsetcol=ci)
}

#' Permutation inference for CA inertia
#'
#' @param x An `agri_ca` object or a two-way table.
#' @param B Number of fixed-margin random tables.
#' @param seed Random seed.
#' @param nd Number of dimensions tested.
#' @return An `agri_ca_permutation` object with axis-wise and total-inertia p-values.
#' @export
#' @examples
#' tab<-matrix(c(30,10,12,28),2)
#' ca_permute(tab,B=99)
#' ca_permute(ca_fit(tab,backend="native"),B=49,seed=4)
#' ca_permute(tab,B=19,nd=1)
ca_permute <- function(x,B=999,seed=123,nd=2) {
  tab<-if(inherits(x,"agri_ca"))x$table else as.matrix(x); ref<-ca_fit(tab,nd=nd,backend="native")
  set.seed(seed); sims<-stats::r2dtable(B,rowSums(tab),colSums(tab)); k<-length(ref$eigen)
  eig<-matrix(NA_real_,B,k); tot<-numeric(B)
  for(b in seq_len(B)){ f<-try(ca_fit(sims[[b]],nd=k,backend="native"),silent=TRUE); if(!inherits(f,"try-error")){eig[b,seq_along(f$eigen)]<-f$eigen;tot[b]<-f$inertia_total}else tot[b]<-NA }
  paxis<-vapply(seq_len(k),function(j)(1+sum(eig[,j]>=ref$eigen[j],na.rm=TRUE))/(1+sum(is.finite(eig[,j]))),numeric(1))
  ptotal<-(1+sum(tot>=ref$inertia_total,na.rm=TRUE))/(1+sum(is.finite(tot)))
  out<-list(observed_eigen=ref$eigen,simulated_eigen=eig,observed_total=ref$inertia_total,simulated_total=tot,p_axis=paxis,p_total=ptotal,B=B,seed=seed)
  class(out)<-"agri_ca_permutation";out
}

#' Bootstrap stability of CA coordinates
#'
#' @param x An `agri_ca` object or a two-way table.
#' @param B Bootstrap replicates.
#' @param conf_level Percentile interval level.
#' @param seed Random seed.
#' @param backend `native` or `cabootcrs`. The latter returns the trusted backend object.
#' @return An `agri_ca_stability` object.
#' @export
#' @examples
#' tab<-matrix(c(30,10,12,28),2,dimnames=list(c("A","B"),c("yes","no")))
#' ca_stability(tab,B=49)
#' ca_stability(tab,B=19,conf_level=.90)
#' if (interactive() && requireNamespace("cabootcrs", quietly=TRUE)) {
#'   tab3 <- matrix(c(18,7,5,8,20,6,4,9,23),3,byrow=TRUE)
#'   ca_stability(tab3, B=1000, backend="cabootcrs")
#' }
ca_stability <- function(x,B=999,conf_level=.95,seed=123,backend=c("native","cabootcrs")) {
  backend<-match.arg(backend);tab<-if(inherits(x,"agri_ca"))x$table else as.matrix(x)
  if(backend=="cabootcrs") {
    .aff_require("cabootcrs","bootstrap CA confidence regions")
    if(nrow(tab)<3L || ncol(tab)<3L) .aff_abort("The cabootcrs backend requires a table with at least 3 rows and 3 columns in the currently supported adapter. Use backend='native' for 2 x 2 or one-dimensional CA tables.")
    fit<-cabootcrs::cabootcrs(tab,nboots=B,catype="sca",showresults=FALSE)
    out<-list(backend="cabootcrs",backend_fit=fit,regions=fit,region_source="cabootcrs confidence regions",B=B,conf_level=conf_level);class(out)<-"agri_ca_stability";return(out)
  }
  ref<-ca_fit(tab,nd=min(2,nrow(tab)-1,ncol(tab)-1),backend="native");n<-sum(tab);pr<-as.vector(tab)/n;dims<-dim(tab);dn<-dimnames(tab);set.seed(seed)
  rr<-array(NA_real_,c(nrow(tab),length(ref$eigen),B),dimnames=list(rownames(tab),paste0("Dim",seq_along(ref$eigen)),NULL));cc<-array(NA_real_,c(ncol(tab),length(ref$eigen),B),dimnames=list(colnames(tab),paste0("Dim",seq_along(ref$eigen)),NULL))
  ok<-logical(B)
  for(b in seq_len(B)){
    tb<-matrix(as.numeric(stats::rmultinom(1,n,pr)),dims[1],dims[2],dimnames=dn)
    f<-try(ca_fit(tb,nd=length(ref$eigen),backend="native"),silent=TRUE)
    if(!inherits(f,"try-error")&&all(dim(f$row$principal)==dim(ref$row$principal))){
      r<-f$row$principal; c<-f$col$principal
      for(j in seq_len(ncol(r))){
        cr<-suppressWarnings(stats::cor(ref$row$principal[,j],r[,j],use="pairwise.complete.obs"))
        sgn<-if(is.finite(cr)&&cr<0)-1 else 1
        r[,j]<-r[,j]*sgn; c[,j]<-c[,j]*sgn
      }
      rr[,,b]<-r;cc[,,b]<-c;ok[b]<-TRUE
    }
  }
  alpha<-(1-conf_level)/2
  summarize<-function(a){ do.call(rbind,lapply(seq_len(dim(a)[1]),function(i)do.call(rbind,lapply(seq_len(dim(a)[2]),function(j){v<-a[i,j,ok];data.frame(point=dimnames(a)[[1]][i],dimension=j,mean=mean(v,na.rm=TRUE),se=stats::sd(v,na.rm=TRUE),lower=stats::quantile(v,alpha,na.rm=TRUE,names=FALSE),upper=stats::quantile(v,1-alpha,na.rm=TRUE,names=FALSE))})))) }
  out<-list(backend="native",reference=ref,row=summarize(rr),col=summarize(cc),row_draws=rr,col_draws=cc,row_regions=.aff_boot_ellipse(rr,ok,conf_level),col_regions=.aff_boot_ellipse(cc,ok,conf_level),successful=sum(ok),B=B,conf_level=conf_level,seed=seed)
  class(out)<-"agri_ca_stability";out
}

#' @export
print.agri_ca <- function(x,...) {cat("Correspondence analysis\nBackend:",x$backend,"| n:",x$n,"\n");print(data.frame(Dimension=seq_along(x$eigen),Eigenvalue=x$eigen,Percent=x$percent));cat(sprintf("Total inertia %.6f | chi-square/n %.6f\n",x$inertia_total,x$chisq/x$n));invisible(x)}
#' @export
print.agri_ca_permutation <- function(x,...){cat("CA permutation test\nTotal inertia p =",format.pval(x$p_total),"\n");print(data.frame(axis=seq_along(x$p_axis),p=x$p_axis));invisible(x)}
#' @export
print.agri_ca_stability <- function(x,...){cat("CA bootstrap stability\nBackend:",x$backend,"| B:",x$B,"\n");if(!is.null(x$successful))cat("Successful:",x$successful,"\n");invisible(x)}
#' @export
plot.agri_ca <- function(x,...){
  if(ncol(x$row$principal)<2){r<-cbind(x$row$principal[,1],0);c<-cbind(x$col$principal[,1],0);rownames(r)<-rownames(x$row$principal);rownames(c)<-rownames(x$col$principal);graphics::plot(r,type="n",xlab="Dim 1",ylab="",yaxt="n");graphics::text(r,labels=rownames(r));graphics::text(c,labels=rownames(c),pos=3);return(invisible(x))}
  if(requireNamespace("ggplot2",quietly=TRUE))print(autoplot_form(x,...))else{r<-x$row$principal[,1:2,drop=FALSE];c<-x$col$principal[,1:2,drop=FALSE];graphics::plot(r,type="n",xlab="Dim 1",ylab="Dim 2");graphics::text(r,labels=rownames(r));graphics::text(c,labels=rownames(c),pch=2)};invisible(x)}
