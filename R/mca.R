#' Multiple, adjusted, joint, and specific correspondence analysis
#'
#' @param data A data frame or `agri_form_data`.
#' @param active Active categorical variables.
#' @param supplementary Optional supplementary variables for `ca::mjca`.
#' @param method `adjusted`, `indicator`, `Burt`, `JCA`, or `specific`.
#' @param nd Number of dimensions.
#' @param passive Category labels to exclude/passivate. Labels use `variable:level`.
#' @param row_weights Optional row weights for specific MCA.
#' @return An `agri_mca` object preserving the backend fit.
#' @references Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC Press.
#' @export
#' @examples
#' set.seed(70)
#' d<-data.frame(soil=factor(sample(c("tested","not","DK"),120,TRUE,c(.45,.45,.10))),
#'               irrig=factor(sample(c("drip","sprinkler","rainfed"),120,TRUE)),
#'               advice=factor(sample(c("yes","no"),120,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)) mca_fit(d,method="adjusted",nd=2)
#' if(requireNamespace("ca",quietly=TRUE)) mca_fit(d,method="indicator",nd=1)
#' if(requireNamespace("GDAtools",quietly=TRUE)) mca_fit(d,method="specific",passive="soil:DK",nd=2)
mca_fit <- function(data,active=NULL,supplementary=NULL,method=c("adjusted","indicator","Burt","JCA","specific"),nd=2,passive=NULL,row_weights=NULL) {
  method<-match.arg(method); x<-.aff_form(data); d<-x$data
  active<-active %||% names(d)[vapply(d,function(z).aff_var_type(z)%in%c("nominal","binary","ordinal"),logical(1))]
  active<-intersect(active,names(d));supplementary<-intersect(supplementary %||% character(),names(d));if(length(active)<2).aff_abort("MCA requires at least two active categorical variables.")
  for(j in active) if(!is.factor(d[[j]])) d[[j]]<-factor(d[[j]])
  passive<-unique(c(passive %||% character(),x$passive_categories %||% character()))
  if(method=="specific") {
    .aff_require("GDAtools","specific MCA")
    dd<-d[active]; excl<-if(length(passive)) sub(":",".",passive,fixed=TRUE) else NULL
    fit<-GDAtools::speMCA(dd,excl=excl,ncp=nd,row.w=row_weights)
    catcoord<-fit$var$coord;catctr<-fit$var$contrib/100;catcos<-fit$var$cos2;indcoord<-fit$ind$coord;indcos<-fit$ind$cos2;indctr<-fit$ind$contrib/100
    eig<-fit$eig$eigen; percent<-fit$eig$rate; total<-sum(eig)
    engine<-"GDAtools::speMCA"
  } else {
    .aff_require("ca","multiple/joint correspondence analysis")
    dd<-d[unique(c(active,supplementary))]; supidx<-if(length(supplementary))match(supplementary,names(dd))else NA
    subsetcat<-NA
    if(length(passive)) {
      probe<-ca::mjca(dd,lambda="indicator",nd=1,supcol=supidx,ps=":")
      subsetcat<-setdiff(seq_along(probe$levelnames),match(passive,probe$levelnames,nomatch=0)); if(!length(subsetcat)) .aff_abort("Passive categories removed all active categories.")
    }
    fit<-tryCatch(ca::mjca(dd,nd=nd,lambda=method,supcol=supidx,subsetcat=subsetcat,ps=":",reti=TRUE),error=function(e).aff_abort("MCA fitting failed for method='",method,"': ",conditionMessage(e)," Inspect empty, sparse, perfectly redundant, or degenerate categories; choose another MCA variant only when scientifically justified."))
    catcoord_all<-as.matrix(fit$colpcoord)
    kcoord<-min(nd,ncol(catcoord_all),length(fit$sv))
    catcoord<-catcoord_all[,seq_len(kcoord),drop=FALSE];rownames(catcoord)<-fit$levelnames
    eig<-fit$sv^2
    if(is.matrix(fit$colctr) && ncol(fit$colctr)>=kcoord) {
      catctr<-as.matrix(fit$colctr[,seq_len(kcoord),drop=FALSE])
    } else {
      cm<-fit$colmass
      catctr<-sweep(catcoord^2,1,cm,"*")
      catctr<-sweep(catctr,2,eig[seq_len(kcoord)],"/")
    }
    rownames(catctr)<-fit$levelnames
    if(is.matrix(fit$colcor) && ncol(fit$colcor)>=kcoord) {
      catcos<-as.matrix(fit$colcor[,seq_len(kcoord),drop=FALSE])
    } else {
      catcos<-catcoord^2/pmax(fit$coldist^2,.Machine$double.eps)
    }
    rownames(catcos)<-fit$levelnames
    indcoord_all<-as.matrix(fit$rowpcoord)
    indcoord<-indcoord_all[,seq_len(min(kcoord,ncol(indcoord_all))),drop=FALSE];rownames(indcoord)<-fit$rownames
    indctr<-if(is.matrix(fit$rowctr) && ncol(fit$rowctr)>=ncol(indcoord)) as.matrix(fit$rowctr[,seq_len(ncol(indcoord)),drop=FALSE]) else matrix(NA_real_,nrow(indcoord),ncol(indcoord),dimnames=dimnames(indcoord))
    indcos<-if(is.matrix(fit$rowcor) && ncol(fit$rowcor)>=ncol(indcoord)) as.matrix(fit$rowcor[,seq_len(ncol(indcoord)),drop=FALSE]) else matrix(NA_real_,nrow(indcoord),ncol(indcoord),dimnames=dimnames(indcoord))
    total<-fit$inertia.t
    percent<-if(is.finite(total)&&total>0)100*eig/total else rep(NA_real_,length(eig))
    engine<-"ca::mjca"
  }
  out<-list(call=match.call(),method=method,engine=engine,active=active,supplementary=supplementary,passive=passive,
            data=dd,categories=list(coord=as.matrix(catcoord),contrib=as.matrix(catctr),cos2=as.matrix(catcos)),
            individuals=list(coord=as.matrix(indcoord),contrib=as.matrix(indctr),cos2=as.matrix(indcos)),
            eigen=as.numeric(eig),percent=as.numeric(percent),total_inertia=total,backend_fit=fit)
  class(out)<-"agri_mca";out
}

#' Diagnose an MCA solution
#'
#' @param x An `agri_mca` object.
#' @param axes Axes to summarize.
#' @param min_contribution Optional minimum contribution for highlighted categories.
#' @param min_cos2 Optional minimum cos-squared quality.
#' @return List containing inertia and category diagnostics.
#' @export
#' @examples
#' set.seed(71)
#' d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
#'               b=factor(sample(c("m","n"),120,TRUE)),
#'               c=factor(sample(c("u","v","w"),120,TRUE)),
#'               q=factor(sample(c("p","q"),120,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)){z<-mca_fit(d,method="adjusted");mca_diagnostics(z)}
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   z <- mca_fit(d, method="indicator")
#'   mca_diagnostics(z, axes=1)
#' }
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   z <- mca_fit(d, method="adjusted")
#'   mca_diagnostics(z, min_cos2=.2)
#' }
mca_diagnostics <- function(x,axes=1:min(2,ncol(x$categories$coord)),min_contribution=NULL,min_cos2=NULL) {
  if(!inherits(x,"agri_mca")) .aff_abort("`x` must be an agri_mca object.");axes<-axes[axes<=ncol(x$categories$coord)]
  ctr<-x$categories$contrib[,axes,drop=FALSE];cos<-x$categories$cos2[,axes,drop=FALSE]
  if(is.null(min_contribution) && is.null(min_cos2)) keep<-rep(TRUE,nrow(ctr)) else {
    keep<-rep(FALSE,nrow(ctr));if(!is.null(min_contribution))keep<-keep|apply(ctr,1,max,na.rm=TRUE)>=min_contribution;if(!is.null(min_cos2))keep<-keep|apply(cos,1,max,na.rm=TRUE)>=min_cos2
  }
  list(method=x$method,inertia=data.frame(dimension=seq_along(x$eigen),value=x$eigen,percent=x$percent[seq_along(x$eigen)]),
       category_contrib=ctr[keep,,drop=FALSE],category_cos2=cos[keep,,drop=FALSE],passive=x$passive)
}

#' Impute incomplete categorical questionnaire data by regularized MCA
#'
#' @param data Data frame or `agri_form_data`.
#' @param variables Categorical variables to impute.
#' @param ncp Number of MCA dimensions.
#' @param method Passed to `missMDA::imputeMCA`.
#' @return An `agri_form_data` object with imputed active columns and provenance.
#' @export
#' @examples
#' d <- data.frame(a=factor(c("x",NA,"y","x")),
#'   b=factor(c("m","n",NA,"m")), c=factor(c("u","v","u","v")))
#' if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,ncp=1)
#' if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,variables=c("a","b","c"),ncp=1)
#' if (requireNamespace("missMDA", quietly=TRUE))
#'   form_impute_mca(form_data(d), ncp=1, method="Regularized")
form_impute_mca <- function(data,variables=NULL,ncp=2,method="Regularized") {
  .aff_require("missMDA","MCA imputation");x<-.aff_form(data);d<-x$data;vars<-variables%||%names(d)[vapply(d,.aff_is_cat,logical(1))];vars<-intersect(vars,names(d));for(j in vars)if(!is.factor(d[[j]]))d[[j]]<-factor(d[[j]])
  fit<-missMDA::imputeMCA(d[vars],ncp=ncp,method=method);comp<-fit$completeObs;for(j in vars)d[[j]]<-comp[[j]];x$data<-d;x$provenance$imputation<-list(engine="missMDA::imputeMCA",ncp=ncp,method=method,time=Sys.time());x
}

#' Permutation test for MCA association structure
#'
#' @param x An `agri_mca` object or raw data.
#' @param active Active variables for raw data.
#' @param method MCA variant.
#' @param B Permutations.
#' @param seed Random seed.
#' @param nd Number of tested dimensions.
#' @return An `agri_mca_permutation` object.
#' @export
#' @examples
#' set.seed(72)
#' d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
#'               b=factor(sample(c("m","n"),120,TRUE)),
#'               c=factor(sample(c("u","v","w"),120,TRUE)),
#'               q=factor(sample(c("p","q"),120,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)) mca_permute(d,method="indicator",B=19)
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   z <- mca_fit(d, method="indicator")
#'   mca_permute(z, B=19, seed=9)
#' }
#' if(requireNamespace("ca",quietly=TRUE)) mca_permute(d,method="indicator",B=9,nd=1)
mca_permute <- function(x,active=NULL,method="adjusted",B=199,seed=123,nd=2) {
  if(inherits(x,"agri_mca")){d<-x$data;active<-x$active;method<-x$method;ref<-x}else{d<-.aff_data(x);active<-active%||%names(d)[vapply(d,.aff_is_cat,logical(1))];ref<-mca_fit(d,active=active,method=method,nd=nd)}
  k<-min(nd,length(ref$eigen));obs<-ref$eigen[seq_len(k)];sim<-matrix(NA_real_,B,k);set.seed(seed)
  for(b in seq_len(B)){dd<-d;for(j in active)dd[[j]]<-sample(dd[[j]],replace=FALSE);f<-try(mca_fit(dd,active=active,method=method,nd=k),silent=TRUE);if(!inherits(f,"try-error"))sim[b,seq_len(min(k,length(f$eigen)))]<-f$eigen[seq_len(min(k,length(f$eigen)))]}
  pv<-vapply(seq_len(k),function(j)(1+sum(sim[,j]>=obs[j],na.rm=TRUE))/(1+sum(is.finite(sim[,j]))),numeric(1));out<-list(observed=obs,simulated=sim,p_axis=pv,B=B,seed=seed,method=method);class(out)<-"agri_mca_permutation";out
}

#' Bootstrap MCA category-coordinate stability
#'
#' @param x An `agri_mca` object or raw data.
#' @param active Active variables for raw data.
#' @param method MCA variant.
#' @param B Bootstrap replicates.
#' @param conf_level Percentile interval level.
#' @param seed Random seed.
#' @param backend `native`, `GDAtools`, or `cabootcrs`.
#' @return An `agri_mca_stability` object with aligned coordinate draws or trusted backend output.
#' @export
#' @examples
#' set.seed(73)
#' d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
#'               b=factor(sample(c("m","n"),120,TRUE)),
#'               c=factor(sample(c("u","v","w"),120,TRUE)),
#'               q=factor(sample(c("p","q"),120,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)) mca_stability(d,method="indicator",B=19)
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   z <- mca_fit(d, method="indicator")
#'   mca_stability(z, B=9, conf_level=.90)
#' }
#' if (interactive() && requireNamespace("cabootcrs", quietly=TRUE)) {
#'   mca_stability(d, B=1000, backend="cabootcrs")
#' }
mca_stability <- function(x,active=NULL,method="adjusted",B=199,conf_level=.95,seed=123,backend=c("native","GDAtools","cabootcrs")) {
  backend<-match.arg(backend)
  if(inherits(x,"agri_mca")){d<-x$data;active<-x$active;method<-x$method;ref<-x}else{d<-.aff_data(x);active<-active%||%names(d)[vapply(d,.aff_is_cat,logical(1))];ref<-mca_fit(d,active=active,method=method,nd=2)}
  if(backend=="cabootcrs"){.aff_require("cabootcrs","MCA bootstrap confidence regions");fit<-cabootcrs::cabootcrs(d[active],nboots=B,catype="mca",showresults=FALSE);out<-list(backend="cabootcrs",backend_fit=fit,regions=fit,region_source="cabootcrs confidence regions",B=B,conf_level=conf_level);class(out)<-"agri_mca_stability";return(out)}
  if(backend=="GDAtools"){.aff_require("GDAtools","MCA bootstrap validation");if(!inherits(ref$backend_fit,c("MCA","speMCA","csMCA","wcMCA","bcMCA")))ref<-mca_fit(d,active=active,method="specific",nd=2);draws<-GDAtools::bootvalid_variables(ref$backend_fit,axes=c(1,2),type="total3",K=B);out<-list(backend="GDAtools",draws=draws,B=B,conf_level=conf_level,reference=ref);class(out)<-"agri_mca_stability";return(out)}
  refcoord<-ref$categories$coord[,1:min(2,ncol(ref$categories$coord)),drop=FALSE];arr<-array(NA_real_,c(nrow(refcoord),ncol(refcoord),B),dimnames=list(rownames(refcoord),colnames(refcoord),NULL));set.seed(seed);ok<-logical(B)
  for(b in seq_len(B)){idx<-sample(seq_len(nrow(d)),replace=TRUE);f<-try(mca_fit(d[idx,,drop=FALSE],active=active,method=method,nd=ncol(refcoord),passive=ref$passive),silent=TRUE);if(!inherits(f,"try-error")){bc<-f$categories$coord;common<-intersect(rownames(refcoord),rownames(bc));if(length(common)>=2){bc2<-bc[common,seq_len(ncol(refcoord)),drop=FALSE];rr<-refcoord[common,,drop=FALSE];bc2<-.aff_align_sign(rr,bc2);arr[common,,b]<-bc2;ok[b]<-TRUE}}}
  a<-(1-conf_level)/2;sm<-do.call(rbind,lapply(seq_len(dim(arr)[1]),function(i)do.call(rbind,lapply(seq_len(dim(arr)[2]),function(j){v<-arr[i,j,ok];data.frame(category=dimnames(arr)[[1]][i],dimension=j,mean=mean(v,na.rm=TRUE),se=stats::sd(v,na.rm=TRUE),lower=stats::quantile(v,a,na.rm=TRUE,names=FALSE),upper=stats::quantile(v,1-a,na.rm=TRUE,names=FALSE))}))))
  out<-list(backend="native",reference=ref,summary=sm,draws=arr,regions=.aff_boot_ellipse(arr,ok,conf_level),successful=sum(ok),B=B,conf_level=conf_level,seed=seed);class(out)<-"agri_mca_stability";out
}

#' @export
print.agri_mca <- function(x,...){cat("Multiple correspondence analysis\nMethod:",x$method,"| Engine:",x$engine,"\n");print(data.frame(Dimension=seq_along(x$eigen),Value=x$eigen,Percent=x$percent[seq_along(x$eigen)]));if(length(x$passive))cat("Passive categories:",paste(x$passive,collapse=", "),"\n");invisible(x)}
#' @export
print.agri_mca_permutation <- function(x,...){cat("MCA permutation test\n");print(data.frame(axis=seq_along(x$p_axis),p=x$p_axis));invisible(x)}
#' @export
print.agri_mca_stability <- function(x,...){cat("MCA bootstrap stability\nBackend:",x$backend,"| B:",x$B,"\n");if(!is.null(x$successful))cat("Successful:",x$successful,"\n");invisible(x)}
#' @export
plot.agri_mca <- function(x,...){if(requireNamespace("ggplot2",quietly=TRUE))print(autoplot_form(x,...))else{z<-x$categories$coord[,1:2,drop=FALSE];graphics::plot(z,type="n",xlab="Dim 1",ylab="Dim 2");graphics::text(z,labels=rownames(z))};invisible(x)}
