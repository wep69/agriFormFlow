# Internal input contracts shared by MCA adapters.
.aff_mca_names <- function(data, vars, label) {
  if (!is.character(vars) || anyNA(vars) || anyDuplicated(vars) ||
      any(!vars %in% names(data))) .aff_abort("Invalid or unknown ", label, " variables.")
  vars
}

.aff_mca_nd <- function(nd) {
  if (!is.numeric(nd) || length(nd)!=1L || !is.finite(nd) || nd<1 || nd!=floor(nd) || nd>.Machine$integer.max)
    .aff_abort("`nd` must be a positive integer.")
  as.integer(nd)
}

.aff_mca_weights <- function(w, n) {
  if (is.null(w)) return(NULL)
  if (!is.numeric(w) || length(w)!=n || any(!is.finite(w)) || any(w<=0) || !is.finite(sum(w)))
    .aff_abort("`row_weights` must contain one finite, strictly positive weight per row.")
  as.numeric(w)
}

.aff_mca_data <- function(d, vars) {
  if (nrow(d)<2L || anyDuplicated(names(d))) .aff_abort("MCA requires at least two rows and unique column names.")
  dd <- d[vars]
  for (v in vars) {
    if (!.aff_is_cat(dd[[v]])) .aff_abort("MCA requires categorical variables; explicitly encode '",v,"' as a factor.")
    if (anyNA(dd[[v]])) .aff_abort("Missing MCA values in '",v,"'; resolve missingness explicitly before fitting.")
    if (!is.factor(dd[[v]])) dd[[v]] <- factor(dd[[v]])
    if (any(table(dd[[v]])==0L)) .aff_abort("Unused levels in '",v,"'; explicitly drop unused levels before fitting.")
    if (nlevels(dd[[v]])<2L) .aff_abort("MCA requires at least two observed levels in '",v,"'.")
  }
  dd
}

.aff_mca_category_map <- function(dd, active, passive, metadata_passive=character()) {
  v <- rep(names(dd), lengths(lapply(dd, levels)))
  lev <- unlist(lapply(dd, levels), use.names=FALSE)
  lab <- paste(v,lev,sep=":")
  if (anyDuplicated(lab)) .aff_abort("Ambiguous variable:level category labels; rename conflicting variables or levels.")
  if (!is.null(passive) && (!is.character(passive) || anyNA(passive))) .aff_abort("Invalid passive category labels.")
  if (any(!passive %in% lab[v %in% active])) .aff_abort("Unknown or non-active passive category labels.")
  related <- metadata_passive[vapply(metadata_passive,function(z) any(startsWith(z,paste0(active,":"))),logical(1))]
  if (any(!related %in% lab[v %in% active])) .aff_abort("Unknown active passive category labels in metadata.")
  p <- unique(c(passive,related))
  role <- ifelse(v %in% active,ifelse(lab %in% p,"passive","active"),"supplementary")
  if (any(!active %in% v[role=="active"])) .aff_abort("Passive categories removed all active levels of a variable.")
  data.frame(variable=v,level=lev,label=lab,backend_label=paste(v,lev,sep="."),role=role,stringsAsFactors=FALSE)
}

.aff_mca_design_guard <- function(x,w=NULL) {
  if (is.null(x$design)) return(invisible(NULL))
  if (is.null(w)) .aff_abort("Form design metadata is present; provide explicit row_weights for descriptive weighted MCA or explicitly use the raw data for unweighted geometry.")
  .aff_warn("MCA uses row weights for descriptive geometry only; strata, clusters and replicate-weight inference are not implemented here.")
}

.aff_mca_matrix <- function(z, nr, axes, rn, cn) {
  if (is.null(z)) z <- matrix(NA_real_,nr,length(axes))
  if (is.null(dim(z))) {
    if (length(z)==nr && length(axes)==1L && axes==1L) z <- matrix(z,ncol=1L)
    else z <- matrix(NA_real_,nr,length(axes))
  }
  if (nrow(z)!=nr || ncol(z)<max(axes)) z <- matrix(NA_real_,nr,length(axes))
  else z <- as.matrix(z)[,axes,drop=FALSE]
  z[!is.finite(z)] <- NA_real_
  dimnames(z) <- list(rn,cn)
  z
}

#' Multiple, adjusted, joint, and specific correspondence analysis
#'
#' @param data A data frame or `agri_form_data`.
#' @param active Active categorical variables.
#' @param supplementary Optional supplementary variables for `ca::mjca`.
#' @param method `adjusted`, `indicator`, `Burt`, `JCA`, or `specific`.
#' @param nd Number of dimensions.
#' @param passive Category labels to exclude/passivate. Labels use `variable:level`.
#' @param row_weights Optional strictly positive finite row weights for specific MCA.
#' @details Missing values, unused levels and unvalidated combinations are rejected
#' explicitly. Weighted geometry is descriptive, not design-based inference.
#' JCA reports a global fit fraction; ordinary per-axis contributions and cos2
#' are unavailable in the standardized output. See `category_map` and `geometry`.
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
#' if(requireNamespace("GDAtools",quietly=TRUE)) mca_fit(d,method="specific",
#'  passive="soil:DK",nd=2)
mca_fit <- function(data,active=NULL,supplementary=NULL,method=c("adjusted","indicator","Burt","JCA","specific"),nd=2,passive=NULL,row_weights=NULL) {
  method <- match.arg(method); nd <- .aff_mca_nd(nd)
  x <- .aff_form(data); d <- x$data
  default_active <- is.null(active)
  active <- active %||% names(d)[vapply(d,.aff_is_cat,logical(1))]
  supplementary <- .aff_mca_names(d,supplementary %||% character(),"supplementary")
  if (default_active) active <- setdiff(active,supplementary)
  active <- .aff_mca_names(d,active,"active")
  if (length(active)<2L || length(intersect(active,supplementary))) .aff_abort("MCA requires at least two active variables disjoint from supplementary variables.")
  dd <- .aff_mca_data(d,c(active,supplementary))
  cmap <- .aff_mca_category_map(dd,active,passive,x$passive_categories %||% character())
  passive <- cmap$label[cmap$role=="passive"]
  w <- .aff_mca_weights(row_weights,nrow(dd)); .aff_mca_design_guard(x,w)
  if (!is.null(w) && method!="specific") .aff_abort("row_weights are supported only for method='specific'; no unweighted fallback is used.")
  if (method=="specific" && length(supplementary)) .aff_abort("Supplementary variables are not supported by the specific MCA adapter.")
  if (length(passive) && length(supplementary)) .aff_abort("Combined passive and supplementary categories are not validated; fit separately.")
  if (length(passive) && method!="specific") .aff_abort("Passive subsets are not validated for the ca adapter; explicitly select specific MCA if appropriate.")
  if (method=="JCA" && length(supplementary)) .aff_abort("JCA with supplementary variables is not validated.")
  # Rank diagnostic only; established engines perform all model fitting.
  Z <- do.call(cbind,lapply(dd[active],function(f) outer(as.integer(f),seq_len(nlevels(f)),`==`)*1))
  Z <- Z[,cmap$role[cmap$variable %in% active]=="active",drop=FALSE]
  rank <- qr(sweep(Z,2,colMeans(Z),"-"),tol=1e-10)$rank
  if (rank<1L) .aff_abort("No nontrivial MCA dimensions are available.")
  nd_engine <- min(nd,rank)
  if (method=="specific") {
    .aff_require("GDAtools","specific MCA")
    if (anyDuplicated(cmap$backend_label)) .aff_abort("Ambiguous GDAtools category labels.")
    excl <- if(length(passive)) which(cmap$role=="passive") else NULL
    fit <- tryCatch(GDAtools::speMCA(dd,excl=excl,ncp=max(nd_engine,min(2L,rank)),row.w=w),error=function(e) .aff_abort("Specific MCA failed: ",conditionMessage(e),". No fallback was used."))
    cat_all <- as.matrix(fit$var$coord); ind_all <- as.matrix(fit$ind$coord)
    eig <- as.numeric(fit$eig$eigen); percent <- as.numeric(fit$eig$rate); total <- sum(eig)
    cr <- fit$var$contrib/100; cc <- fit$var$cos2; ir <- fit$ind$contrib/100; ic <- fit$ind$cos2
    labels <- cmap$backend_label[cmap$role=="active"]
    if (!identical(rownames(cat_all),labels)) .aff_abort("Unexpected GDAtools category order; no relabelling was attempted.")
    engine <- "GDAtools::speMCA"; inertia_type <- "specific"; global_fit <- NA_real_
  } else {
    .aff_require("ca","multiple/joint correspondence analysis")
    supidx <- if(length(supplementary)) match(supplementary,names(dd)) else NA
    subsetcat <- NA
    fit <- tryCatch(ca::mjca(dd,nd=nd_engine,lambda=method,supcol=supidx,subsetcat=subsetcat,ps=":",reti=length(passive)==0L),error=function(e) .aff_abort("MCA fitting failed for method='",method,"': ",conditionMessage(e),". No fallback was used."))
    cat_all <- as.matrix(fit$colpcoord); ind_all <- as.matrix(fit$rowpcoord)
    eig <- as.numeric(fit$sv)^2; total <- fit$inertia.t
    percent <- if(method=="JCA") rep(NA_real_,length(eig)) else if(is.finite(total)&&total>0) 100*eig/total else rep(NA_real_,length(eig))
    global_fit <- if(method=="JCA") as.numeric(fit$inertia.et) else NA_real_
    cr <- fit$colctr; cc <- fit$colcor; ir <- fit$rowctr; ic <- fit$rowcor
    labels <- cmap$label[cmap$role!="passive"]
    if (!identical(as.character(fit$levelnames),labels)) .aff_abort("Unexpected ca category order; no relabelling was attempted.")
    engine <- "ca::mjca"; inertia_type <- method
  }
  if (nrow(cat_all)!=length(labels) || nrow(ind_all)!=nrow(dd)) .aff_abort("MCA backend returned incompatible coordinate dimensions.")
  maxk <- min(nd_engine,ncol(cat_all),ncol(ind_all),length(eig))
  if (maxk<1L || !any(is.finite(eig)&eig>0)) .aff_abort("No nontrivial MCA dimensions returned by the selected backend.")
  tol <- max(eig[is.finite(eig)])*1e-12
  axes <- which(is.finite(eig[seq_len(maxk)]) & eig[seq_len(maxk)]>tol)
  if (!length(axes) || !identical(axes,seq_len(length(axes)))) .aff_abort("MCA backend has no contiguous positive retained axes.")
  k <- length(axes); cn <- colnames(cat_all)[axes] %||% paste0("Dim",axes)
  catcoord <- cat_all[,axes,drop=FALSE]; indcoord <- ind_all[,axes,drop=FALSE]
  if (any(!is.finite(catcoord)) || any(!is.finite(indcoord))) .aff_abort("MCA backend returned nonfinite retained coordinates.")
  dimnames(catcoord) <- list(labels,cn); dimnames(indcoord) <- list(rownames(dd),cn)
  catctr <- .aff_mca_matrix(cr,nrow(catcoord),axes,labels,cn)
  catcos <- .aff_mca_matrix(cc,nrow(catcoord),axes,labels,cn)
  indctr <- .aff_mca_matrix(ir,nrow(indcoord),axes,rownames(dd),cn)
  indcos <- .aff_mca_matrix(ic,nrow(indcoord),axes,rownames(dd),cn)
  catctr[cmap$role[cmap$role!="passive"]=="supplementary",] <- NA_real_
  # JCA contributions and quality are backend-specific, not ordinary per-axis cos2/CTR.
  if (method=="JCA") {catctr[,] <- NA_real_; catcos[,] <- NA_real_; indctr[,] <- NA_real_; indcos[,] <- NA_real_}
  if (k<nd) .aff_warn("Requested ",nd," dimensions; retained ",k," positive dimensions.")
  if (any(!is.finite(eig))) .aff_warn("Backend returned nonfinite eigenvalues outside retained axes.")
  cmap$coordinate_label <- ifelse(cmap$role=="passive",NA_character_,if(method=="specific") cmap$backend_label else cmap$label)
  out <- list(call=match.call(),method=method,engine=engine,active=active,supplementary=supplementary,passive=passive,
    data=dd,categories=list(coord=catcoord,contrib=catctr,cos2=catcos),individuals=list(coord=indcoord,contrib=indctr,cos2=indcos),
    eigen=eig,percent=percent,total_inertia=total,backend_fit=fit,category_map=cmap,row_weights=w,
    geometry=list(requested_nd=nd,retained_nd=k,indicator_rank=rank,axes=axes,inertia_type=inertia_type,
      global_explained_fraction=global_fit,weight_type=if(is.null(w)) "equal" else "descriptive",design_inference=FALSE,design_present=!is.null(x$design)))
  class(out) <- "agri_mca"; out
}

# Descriptive diagnostics on the fitted geometry; no refitting or engine fallback.
.aff_mca_metrics <- function(x, axes, sparse_prop, sparse_n, outlier_prob) {
  map <- x$category_map; d <- x$data; n <- nrow(d); Q <- length(x$active)
  if (is.null(map) || is.null(x$geometry) || !identical(rownames(d),rownames(x$individuals$coord)))
    .aff_abort("Refit MCA using the current category-map contract before requesting detailed diagnostics.")
  w <- x$row_weights %||% rep(1,n); w <- w/sum(w)
  k <- length(axes); C <- x$categories$coord[,axes,drop=FALSE]; F <- x$individuals$coord[,axes,drop=FALSE]
  a <- map$role=="active"; projected <- map$role!="passive"
  idx <- match(map$coordinate_label,rownames(C)); idx[!projected] <- NA_integer_
  if (anyNA(idx[projected]) || anyDuplicated(idx[projected])) .aff_abort("MCA category map does not match coordinates.")
  hits <- lapply(seq_len(nrow(map)),function(i) d[[map$variable[i]]]==map$level[i])
  counts <- vapply(hits,sum,numeric(1)); freq <- vapply(hits,function(h)sum(w[h]),numeric(1))
  if (any(!is.finite(freq)|freq<=0)) .aff_abort("Invalid category frequencies in stored MCA data.")
  mass <- ifelse(a,freq/Q,NA_real_)
  ccoord <- C[idx,,drop=FALSE]; rownames(ccoord) <- map$label
  rawcos <- x$categories$cos2[idx,axes,drop=FALSE]
  ctr <- matrix(NA_real_,nrow(map),k,dimnames=dimnames(ccoord)); cos <- rawcos
  ordinary <- x$method %in% c("indicator","specific")
  # Mass times squared coordinates, normalized separately for each axis.
  # This recovers the category eigenvector shares, including adjusted and Burt
  # scaling, and does not use a possibly incompatible corrected eigenvalue.
  if (x$method!="JCA") {
    z <- ccoord[a,,drop=FALSE]^2 * mass[a]
    den <- colSums(z)
    ctr[,] <- NA_real_
    good <- is.finite(den)&den>0
    ctr[a,good] <- sweep(z[,good,drop=FALSE],2,den[good],"/")
  } else {ctr[,] <- NA_real_; cos[,] <- NA_real_}
  # Distances of the full indicator/specific cloud, not of the retained plane.
  id2 <- rep(0,n)
  for (i in which(a)) id2 <- id2 + (as.numeric(hits[[i]])-freq[i])^2/(Q*freq[i])
  cd2 <- rep(NA_real_,nrow(map)); cd2[a] <- 1/freq[a]-1
  if (x$method=="indicator") {
    # Supplementary categories are conditional profiles of active indicators;
    # ca's supplementary coordinates use this profile scaling.
    for (i in which(map$role=="supplementary")) {
      conditional <- vapply(hits[a],function(h)sum(w[h & hits[[i]]])/freq[i],numeric(1))
      cd2[i] <- sum((conditional-freq[a])^2/(Q*freq[a]))
    }
  }
  ratio <- function(M,den) {
    res <- M^2/ifelse(is.finite(den)&den>1e-14,den,NA_real_)
    # An inconsistent projection must not be reported as valid cos2.
    invalid <- !is.finite(res)|res>1+1e-7|res<0
    res[invalid] <- NA_real_; res[!is.na(res)] <- pmin(1,res[!is.na(res)])
    bad <- which(rowSums(res,na.rm=TRUE)>1+1e-7); if(length(bad)) res[bad,] <- NA_real_
    res
  }
  if (ordinary) cos <- ratio(ccoord,cd2)
  dimnames(cos) <- dimnames(ccoord)
  cos[!projected,] <- NA_real_
  cos[!is.finite(cos)|cos<0|cos>1+1e-7] <- NA_real_
  # Individual shares are of the actual score cloud; they are ordinary MCA
  # contributions only for indicator/specific MCA, not corrected Burt inertia.
  meanF <- colSums(F*w); Fc <- sweep(F,2,meanF,"-")
  variance <- colSums(Fc^2*w)
  ictr <- sweep(Fc^2*w,2,ifelse(variance>0,variance,NA_real_),"/")
  if (x$method=="JCA") ictr[,] <- NA_real_
  icos <- if(ordinary) ratio(F,id2) else matrix(NA_real_,n,k,dimnames=dimnames(F))
  dimnames(ictr) <- dimnames(F); dimnames(icos) <- dimnames(F)
  # Weighted between-group / total score variation. All observed levels,
  # including passive levels, enter this descriptive characterization.
  means <- matrix(NA_real_,nrow(map),k,dimnames=list(map$label,colnames(F)))
  for(i in seq_len(nrow(map))) means[i,] <- colSums(F[hits[[i]],,drop=FALSE]*w[hits[[i]]])/freq[i]
  delta <- sweep(means,2,meanF,"-")
  vtest <- matrix(NA_real_,nrow(map),k,dimnames=dimnames(means))
  vars <- unique(map$variable)
  vctr <- veta <- matrix(NA_real_,length(vars),k,dimnames=list(vars,colnames(F)))
  for(i in seq_along(vars)) {
    h <- map$variable==vars[i]; hactive <- h&a
    veta[i,] <- colSums(delta[h,,drop=FALSE]^2*freq[h])/ifelse(variance>0,variance,NA_real_)
    if(any(hactive)) vctr[i,] <- colSums(ctr[hactive,,drop=FALSE])
  }
  veta[is.finite(veta)] <- pmax(0,pmin(1,veta[is.finite(veta)]))
  # Finite-population random-group standardization, using population SD.
  # Not a calibrated inferential p-value for axes selected on the same data.
  equal <- is.null(x$row_weights) || all(abs(w-1/n)<1e-12/n)
  if(equal && x$method!="JCA") {
    factorN <- sqrt(ifelse(counts<n,counts*(n-1)/(n-counts),NA_real_))
    vtest <- sweep(delta,2,sqrt(ifelse(variance>0,variance,NA_real_)),"/")*factorN
    vtest[!projected,] <- NA_real_
  }
  sumcos <- function(m) ifelse(rowSums(is.finite(m))==ncol(m),rowSums(m),NA_real_)
  cq <- if(x$method=="adjusted") rep(NA_real_,nrow(map)) else sumcos(cos)
  cq[is.finite(cq)&cq>1+1e-7] <- NA_real_
  rare <- freq<sparse_prop | counts<sparse_n
  cats <- do.call(rbind,lapply(seq_along(axes),function(j) data.frame(
    dimension=axes[j],variable=map$variable,category=map$level,label=map$label,role=map$role,
    n=counts,proportion=freq,mass=mass,coordinate=ccoord[,j],contribution=ctr[,j],
    cos2=cos[,j],cos2_selected=cq,distance2_full=if(ordinary) cd2 else rep(NA_real_,nrow(map)),
    mean_coordinate=means[,j],v_test=vtest[,j],
    sparse=rare,above_average=ctr[,j]>=1/sum(a),stringsAsFactors=FALSE,row.names=NULL)))
  variables <- do.call(rbind,lapply(seq_along(axes),function(j) data.frame(
    dimension=axes[j],variable=vars,role=ifelse(vars%in%x$active,"active","supplementary"),
    active_categories=vapply(vars,function(v)sum(a&map$variable==v),integer(1)),
    contribution=vctr[,j],eta2=veta[,j],
    category_count_reference=vapply(vars,function(v) if(v%in%x$active) sum(a&map$variable==v)/sum(a) else NA_real_,numeric(1)),
    above_average=vctr[,j]>=1/Q,stringsAsFactors=FALSE,row.names=NULL)))
  # Selected-plane radial distance flags are descriptive, not formal outlier tests.
  dist <- sqrt(rowSums(Fc^2)); cutoff <- as.numeric(stats::quantile(dist,outlier_prob,names=FALSE))
  individuals <- do.call(rbind,lapply(seq_along(axes),function(j) data.frame(
    dimension=axes[j],individual=rownames(F),mass=w,coordinate=F[,j],
    contribution=ictr[,j],cos2=icos[,j],cos2_selected=sumcos(icos),
    above_average=ictr[,j]>=1/n,distance2_full=if(ordinary) id2 else rep(NA_real_,n),
    distance_selected=dist,atypical=dist>cutoff,
    stringsAsFactors=FALSE,row.names=NULL)))
  list(categories=cats,variables=variables,individuals=individuals,
       category_contrib=ctr,category_cos2=cos,individual_contrib=ictr,individual_cos2=icos,
       variable_contrib=vctr,eta2=veta,v_test=vtest,
       metadata=list(method=x$method,weight_type=x$geometry$weight_type,design_inference=FALSE,
         effective_n=1/sum(w^2),v_test_available=equal&&x$method!="JCA",
         v_test_definition="descriptive random-group standardized mean, not a calibrated p-value",
         category_cos2=if(ordinary) "full indicator/specific cloud" else if(x$method=="JCA") "unavailable" else "backend method-specific quality; adjusted may be clipped by ca",
         individual_contribution=if(ordinary) "ordinary MCA" else if(x$method=="JCA") "unavailable" else "projected score-cloud share, not adjusted/Burt inertia contribution",
         eta2="weighted score variance explained by all levels, including passive levels",
         sparse_prop=sparse_prop,sparse_n=sparse_n,outlier_prob=outlier_prob,outlier_cutoff=cutoff,
         outlier_definition="unweighted empirical quantile of centered selected-axis distances; no automatic exclusion"))
}

.aff_mca_top <- function(tab, metric, top, absolute=FALSE) {
  tab <- tab[is.finite(tab[[metric]]),,drop=FALSE]
  if(!nrow(tab)) return(tab)
  z <- if(absolute) abs(tab[[metric]]) else tab[[metric]]
  tab <- tab[order(tab$dimension,-z,seq_len(nrow(tab))),,drop=FALSE]
  out <- do.call(rbind,lapply(split(tab,tab$dimension),utils::head,top))
  rownames(out) <- NULL; out
}

#' Diagnose an MCA solution
#'
#' @param x An `agri_mca` object.
#' @param axes Axes to summarize.
#' @param min_contribution Optional minimum contribution for highlighted categories.
#' @param min_cos2 Optional minimum cos-squared quality.
#' @param top_n Maximum number of entries per axis and ranking.
#' @param sparse_prop Flag categories below this weighted proportion.
#' @param sparse_n Flag categories below this observed count.
#' @param exclude_sparse Exclude flagged categories from contribution rankings only.
#' @param outlier_prob Empirical selected-plane distance quantile for descriptive flags.
#' @details Legacy matrix filters use OR; detailed category rankings combine supplied
#'   thresholds with AND. All detailed tables remain unfiltered. Contributions are
#'   fractions, not percentages. Weighted eta2 is descriptive; unequal weights
#'   suppress v-tests. Adjusted category quality is backend-specific; JCA has no
#'   ordinary contributions. Individual shares in Burt/adjusted refer to projected
#'   scores rather than corrected inertia. No flagged observation is removed.
#' @return A list with class `agri_mca_diagnostics`, compatible with `interpret()`. List
#'  containing inertia, category, variable and individual diagnostics,
#'   rankings and method-specific metadata.
#' @export
#' @examples
#' set.seed(71)
#' d<-data.frame(a=factor(sample(letters[1:3],120,TRUE)),
#'               b=factor(sample(c("m","n"),120,TRUE)),
#'               c=factor(sample(c("u","v","w"),120,TRUE)),
#'               q=factor(sample(c("p","q"),120,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)){z<-mca_fit(d,
#'  method="adjusted");mca_diagnostics(z)}
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   z <- mca_fit(d, method="indicator")
#'   mca_diagnostics(z, axes=1)
#' }
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   z <- mca_fit(d, method="adjusted")
#'   mca_diagnostics(z, min_cos2=.2)
#' }
mca_diagnostics <- function(x,axes=seq_len(min(2,ncol(x$categories$coord))),min_contribution=NULL,min_cos2=NULL,
                            top_n=10,sparse_prop=.01,sparse_n=5,exclude_sparse=FALSE,outlier_prob=.975) {
  if(!inherits(x,"agri_mca")) .aff_abort("`x` must be an agri_mca object.")
  if (!is.numeric(axes) || !length(axes) || anyNA(axes) || any(!axes %in% seq_len(ncol(x$categories$coord))) || anyDuplicated(axes)) .aff_abort("Requested MCA axes are unavailable or duplicated.")
  scalar <- function(z,lo,hi) is.numeric(z)&&length(z)==1L&&is.finite(z)&&z>=lo&&z<=hi
  for(z in list(min_contribution,min_cos2)) if(!is.null(z)&&!scalar(z,0,1)) .aff_abort("Thresholds must be in [0,1].")
  if(!scalar(top_n,1,.Machine$integer.max)||top_n!=floor(top_n)||!scalar(sparse_n,0,.Machine$integer.max)||sparse_n!=floor(sparse_n)||
     !scalar(sparse_prop,0,1)||!scalar(outlier_prob,0,1)||outlier_prob<=0||outlier_prob>=1||
     !is.logical(exclude_sparse)||length(exclude_sparse)!=1L||is.na(exclude_sparse)) .aff_abort("Invalid MCA diagnostic controls.")
  m <- .aff_mca_metrics(x,axes,sparse_prop,sparse_n,outlier_prob)
  # Keep legacy matrix fields (including original coordinate labels and OR filters).
  map <- x$category_map; hit <- match(rownames(x$categories$coord),map$coordinate_label)
  ctr <- m$category_contrib[hit,,drop=FALSE]; cos <- m$category_cos2[hit,,drop=FALSE]
  rownames(ctr) <- rownames(cos) <- rownames(x$categories$coord)
  if(is.null(min_contribution) && is.null(min_cos2)) keep<-rep(TRUE,nrow(ctr)) else {
    keep<-rep(FALSE,nrow(ctr));if(!is.null(min_contribution))keep<-keep|apply(ctr,1,function(z) any(is.finite(z) & z>=min_contribution));if(!is.null(min_cos2))keep<-keep|apply(cos,1,function(z) any(is.finite(z) & z>=min_cos2))
  }
  selected <- m$categories[m$categories$role=="active",,drop=FALSE]
  if(exclude_sparse) selected <- selected[!selected$sparse,,drop=FALSE]
  if(!is.null(min_contribution)) selected <- selected[is.finite(selected$contribution)&selected$contribution>=min_contribution,,drop=FALSE]
  if(!is.null(min_cos2)) selected <- selected[is.finite(selected$cos2)&selected$cos2>=min_cos2,,drop=FALSE]
  structure(list(method=x$method,inertia=data.frame(dimension=seq_along(x$eigen),value=x$eigen,percent=x$percent[seq_along(x$eigen)]),
       category_contrib=ctr[keep,,drop=FALSE],category_cos2=cos[keep,,drop=FALSE],passive=x$passive,
       categories=m$categories,variables=m$variables,individuals=m$individuals,
       variable_contrib=m$variable_contrib,eta2=m$eta2,v_test=m$v_test,
       individual_contrib=m$individual_contrib,individual_cos2=m$individual_cos2,
       rankings=list(categories=.aff_mca_top(selected,"contribution",top_n),
         variables=.aff_mca_top(m$variables[m$variables$role=="active",,drop=FALSE],"contribution",top_n),
         eta2=.aff_mca_top(m$variables,"eta2",top_n),
         v_test=.aff_mca_top(m$categories[m$categories$role!="passive",,drop=FALSE],"v_test",top_n,TRUE),
         individuals=.aff_mca_top(m$individuals,"contribution",top_n)),metadata=c(m$metadata,list(engine=x$engine,axes=axes,top_n=top_n,min_contribution=min_contribution,min_cos2=min_cos2,exclude_sparse=exclude_sparse,design_present=x$geometry$design_present,inertia_type=x$geometry$inertia_type))),class=c("agri_mca_diagnostics","list"))
}

#' Impute incomplete categorical questionnaire data by regularized MCA
#'
#' @param data Data frame or `agri_form_data`.
#' @param variables Categorical variables to impute.
#' @param ncp Number of MCA dimensions.
#' @param method Passed to `missMDA::imputeMCA`.
#' @details Only unlabelled missing cells in substantive categorical blocks
#'   are eligible. Blocks containing protected reasons or passive categories,
#'   entirely missing rows, and attached survey designs are rejected. This is
#'   single reconstruction, not multiple imputation or design-aware inference.
#' @return An `agri_form_data` object with imputed active columns and provenance.
#' @export
#' @examples
#' d <- data.frame(a=factor(c("x",NA,"y","x")),
#'   b=factor(c("m","n",NA,"m")), c=factor(c("u","v","u","v")))
#' if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,ncp=1)
#' if(requireNamespace("missMDA",quietly=TRUE)) form_impute_mca(d,variables=c("a","b",
#'  "c"),ncp=1)
#' if (requireNamespace("missMDA", quietly=TRUE))
#'   form_impute_mca(form_data(d), ncp=1, method="Regularized")
form_impute_mca <- function(data,variables=NULL,ncp=2,method="Regularized") {
  x <- .aff_form(data); d <- x$data; m <- .aff_missing_map(x)
  vars <- .aff_mca_names(d,variables %||% names(d)[vapply(d,.aff_is_cat,logical(1))],"imputation")
  if (length(vars)<2L || nrow(d)<2L) .aff_abort("MCA imputation requires at least two categorical variables and two rows.")
  if (any(!vapply(d[vars],.aff_is_cat,logical(1)))) .aff_abort("MCA imputation requires categorical variables.")
  protected <- vars[vapply(vars,function(v) any(!is.na(m[,v])) ||
    any(startsWith(x$passive_categories %||% character(),paste0(v,":"))),logical(1))]
  if (length(protected)) .aff_abort("MCA imputation block contains protected structural/semantic missingness or passive categories: ",
    paste(protected,collapse=", "),". Select a substantive block without protected cells.")
  if (!is.null(x$design)) .aff_abort("MCA imputation with attached survey design is not supported; use a design-aware method.")
  method <- match.arg(method,c("Regularized","EM"))
  if (!is.numeric(ncp) || length(ncp)!=1L || !is.finite(ncp) || ncp<0 || ncp!=floor(ncp))
    .aff_abort("`ncp` must be a nonnegative integer.")
  dd <- as.data.frame(lapply(d[vars],function(z) droplevels(as.factor(z))),check.names=FALSE)
  rownames(dd) <- rownames(d)
  if (any(vapply(dd,nlevels,integer(1))<2L)) .aff_abort("Each imputation variable must have at least two observed levels.")
  targets <- is.na(dd)
  if (!any(targets)) return(x)
  if (any(rowSums(!targets)==0L)) .aff_abort("An entirely missing response block cannot be reconstructed from individual responses.")
  max_ncp <- min(nrow(dd)-1L,sum(vapply(dd,nlevels,integer(1))-1L))
  if (ncp>=max_ncp) .aff_abort("`ncp` must be smaller than the maximum MCA rank for imputation (",max_ncp,").")
  .aff_require("missMDA","MCA imputation")
  fit <- missMDA::imputeMCA(dd,ncp=ncp,method=method)
  comp <- fit$completeObs
  if (!is.data.frame(comp) && !is.matrix(comp)) .aff_abort("Invalid imputation backend result.")
  if (!identical(dim(comp),dim(dd)) || !identical(colnames(comp),vars)) .aff_abort("Imputation backend changed the data shape or variable order.")
  # Check the backend before updating only original NA positions, preserving classes and levels.
  for (v in vars) {
    hit <- targets[,v]; pred <- as.character(comp[,v]); old <- d[[v]]
    if (!identical(unname(pred[!hit]),unname(as.character(old[!hit]))) ||
        anyNA(pred[hit]) || any(!pred[hit] %in% levels(dd[[v]])))
      .aff_abort("Invalid imputation backend values in '",v,"'.")
    if (is.logical(old)) old[hit] <- as.logical(pred[hit]) else old[hit] <- pred[hit]
    d[[v]] <- old
  }
  x$dictionary <- .aff_refresh_dictionary(x,d); x$data <- d
  cells <- which(targets,arr.ind=TRUE)
  entry <- list(engine="missMDA::imputeMCA",engine_version=as.character(utils::packageVersion("missMDA")),
    ncp=ncp,method=method,time=Sys.time(),variables=vars,n_imputed=nrow(cells),
    cells=data.frame(row=rownames(dd)[cells[,1]],variable=vars[cells[,2]],stringsAsFactors=FALSE),
    inference="single reconstruction; does not propagate imputation uncertainty")
  x$provenance$imputation <- entry
  x$provenance$imputation_history <- c(x$provenance$imputation_history,list(entry))
  x$audit_log <- c(x$audit_log,list(list(time=Sys.time(),action="form_impute_mca",n_imputed=nrow(cells))))
  x
}

#' Permutation test for MCA association structure
#'
#' @param x An `agri_mca` object or raw data.
#' @param active Active variables for raw data.
#' @param method MCA variant.
#' @param B Permutations.
#' @param seed Random seed.
#' @param nd Number of tested dimensions; omitted for a fitted object uses its retained
#'  axes.
#' @details Permutes active variables independently under exchangeable respondent rows.
#'   Tests ordered eigenvalues under global independence, not sequential nulls.
#'   Holm adjustment covers the axis family; any failed replicate withholds p-values.
#'   JCA, weights and complex survey designs are not supported.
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
  if(inherits(x,"agri_mca")&&!missing(method)&&!identical(method,x$method)) .aff_abort("Method must match the fitted MCA.")
  if(missing(nd)&&inherits(x,"agri_mca")) nd <- NULL
  B <- .aff_ca_resample_int(B,"B"); .aff_ca_seed(seed)
  r <- .aff_mca_resample_ref(x,active,method,nd); ref <- r$ref; k <- r$k
  if(ref$method=="JCA") .aff_abort("JCA permutation is not yet validated; no method substitution is used.")
  obs <- ref$eigen[seq_len(k)]; sim <- matrix(NA_real_,B,k)
  errors <- warnings <- rep(NA_character_,B)
  .aff_ca_with_seed(seed,function() {
    for(b in seq_len(B)) {
      z <- .aff_ca_capture_draw(function() {
        dd <- ref$data
        for(j in ref$active) dd[[j]] <- dd[[j]][sample.int(nrow(dd))]
        f <- .aff_mca_refit(dd,ref,k)
        if(length(f$eigen)<k||any(!is.finite(f$eigen[seq_len(k)]))) .aff_abort("Incomplete permutation spectrum.")
        f$eigen[seq_len(k)]
      })
      warnings[b] <<- z$warning
      if(is.null(z$value)) errors[b] <<- z$error else sim[b,] <<- z$value
    }
  })
  ok <- apply(is.finite(sim),1,all)
  pv <- if(all(ok)) vapply(seq_len(k),function(j) (1+sum(sim[,j]>=obs[j]-64*.Machine$double.eps*max(1,abs(obs[j]))))/(B+1),numeric(1)) else rep(NA_real_,k)
  if(!all(ok)) .aff_warn("Some MCA permutation fits failed; p-values are withheld. Inspect replicate_log.")
  out <- list(observed=obs,simulated=sim,p_axis=pv,p_axis_holm=stats::p.adjust(pv,"holm"),B=B,seed=seed,
    method=ref$method,reference=ref,nd=k,successful=sum(ok),failed=sum(!ok),
    replicate_log=data.frame(replicate=seq_len(B),success=ok,error=errors,warning=warnings),
    null="global independence of active variables under exchangeable independent rows; fixed marginal counts")
  class(out)<-"agri_mca_permutation";out
}

#' Bootstrap MCA category-coordinate stability
#'
#' @param x An `agri_mca` object or raw data.
#' @param active Active variables for raw data.
#' @param method MCA variant.
#' @param B Bootstrap replicates.
#' @param conf_level Percentile interval level.
#' @param seed Random seed.
#' @param backend `native`, `GDAtools`, or `cabootcrs`. External engines retain their
#'  own contracts.
#' @param nd Number of retained axes; NULL uses fitted dimensions or two for raw data.
#' @param type `total` refits the geometry; `partial` projects on fixed axes.
#' @param alignment `sign` or `procrustes` for native total bootstrap. GDAtools defaults
#'  to its total3 alignment.
#' @param min_success Minimum successful fraction for native summaries.
#' @details Independent respondent rows only; weighted and complex survey fits are
#'  blocked.
#'  Native partial bootstrap is restricted to indicator MCA and checks the centroid
#'  identity.
#' GDAtools requires a compatible specific MCA fit and exactly two axes; returns raw
#'  draws,
#'  not confidence regions. cabootcrs requires Burt or adjusted MCA and uses its own
#'  alignment.
#'  Failed native replicates are logged, including absent categories. Percentile intervals
#'  condition on successful draws; ellipses in the first two axes are not
#'  coverage-calibrated.
#'  Procrustes draws are aligned maps, not replicate eigenaxes. A fixed seed preserves
#'  caller RNG.
#' @return An `agri_mca_stability` object with aligned coordinate draws or trusted
#'  backend output.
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
#' if (requireNamespace("cabootcrs", quietly=TRUE)) {
#'   mca_stability(d, method="Burt", B=1000, backend="cabootcrs")
#' }
mca_stability <- function(x,active=NULL,method="adjusted",B=199,conf_level=.95,seed=123,
                          backend=c("native","GDAtools","cabootcrs"),nd=NULL,
                          type=c("total","partial"),alignment=c("sign","procrustes"),min_success=.8) {
  if(inherits(x,"agri_mca")&&!missing(method)&&!identical(method,x$method)) .aff_abort("Method must match the fitted MCA.")
  backend <- match.arg(backend); type <- match.arg(type)
  if(missing(alignment)&&backend=="GDAtools"&&type=="total") alignment <- "procrustes"
  alignment <- match.arg(alignment)
  B <- .aff_ca_resample_int(B,"B",2L); .aff_ca_seed(seed)
  .aff_ca_probability(conf_level,"conf_level"); .aff_ca_probability(min_success,"min_success",open=FALSE)
  if(min_success<=0) .aff_abort("`min_success` must be positive.")
  r <- .aff_mca_resample_ref(x,active,method,nd); ref <- r$ref; k <- r$k
  if(type=="partial"&&alignment!="sign") .aff_abort("Partial bootstrap has fixed axes; rotation is not applicable.")
  if(backend=="cabootcrs") {
    if(!ref$method%in%c("Burt","adjusted")||length(ref$supplementary)||length(ref$passive))
      .aff_abort("cabootcrs is restricted to Burt or adjusted MCA without supplementary or passive categories. Its indicator bootstrap is experimental; use native indicator bootstrap.")
    if(type!="total"||alignment!="sign"||k<2L) .aff_abort("cabootcrs requires total bootstrap, its internal alignment and at least two axes.")
    if(!any(abs(conf_level-c(.9,.95,.99))<1e-12)) .aff_abort("cabootcrs requires conf_level of .90, .95 or .99 for bootstrap critical values.")
    .aff_require("cabootcrs","MCA bootstrap confidence regions")
    adjusted <- ref$method=="adjusted"
    f <- .aff_ca_with_seed(seed,function() cabootcrs::cabootcrs(ref$data[ref$active],nboots=B,catype="mca",
      mcatype="Burt",mcavariant="mca",resampledistn="nonparametric",mcaadjustinertias=adjusted,
      mcaadjustcoords=adjusted,mcasupplementary=if(adjusted) "offdiag" else "all",
      lastaxis=k,maxrearrange=max(6L,k+1L),crpercent=round(100*conf_level),usebootcrits=TRUE,showresults=FALSE))
    out <- list(backend=backend,backend_fit=f,regions=f,region_source="cabootcrs confidence regions",
      reference=ref,B=B,conf_level=conf_level,seed=seed,nd=k,type=type,alignment="cabootcrs internal",
      min_success_applied=FALSE,method=ref$method)
    class(out)<-"agri_mca_stability";return(out)
  }
  if(backend=="GDAtools") {
    if(ref$method!="specific"||!inherits(ref$backend_fit,"speMCA")||k!=2L||length(ref$supplementary))
      .aff_abort("GDAtools bootstrap requires a stored specific MCA fit with two axes and no supplementary variables.")
    .aff_require("GDAtools","MCA bootstrap validation")
    bt <- if(type=="partial") "partial" else if(alignment=="procrustes") "total3" else "total1"
    draws <- .aff_ca_with_seed(seed,function() GDAtools::bootvalid_variables(ref$backend_fit,axes=c(1,2),type=bt,K=B))
    # GDAtools >= 2.3 returns coordinate columns X1/X2; older versions
    # used x/y. Normalize to x/y so the stored contract is stable.
    if(is.data.frame(draws)&&all(c("X1","X2")%in%names(draws))&&!all(c("x","y")%in%names(draws)))
      names(draws)[match(c("X1","X2"),names(draws))] <- c("x","y")
    if(!is.data.frame(draws)||!all(c("varcat","K","x","y")%in%names(draws))||anyNA(draws$K)||any(!draws$K%in%seq_len(B)))
      .aff_abort("Unexpected GDAtools bootstrap output; no relabelling or fallback was attempted.")
    labs <- rownames(ref$categories$coord)
    ok <- vapply(seq_len(B),function(b) {dd <- draws[draws$K==b,,drop=FALSE];
      nrow(dd)==length(labs)&&!anyDuplicated(dd$varcat)&&setequal(as.character(dd$varcat),labs)&&all(is.finite(dd$x))&&all(is.finite(dd$y))},logical(1))
    if(!all(ok)) .aff_warn("Some GDAtools draws are incomplete; inspect replicate_log. No external regions are synthesized.")
    out <- list(backend=backend,draws=draws,B=B,conf_level=conf_level,seed=seed,reference=ref,nd=k,type=type,
      alignment=bt,method=ref$method,successful=sum(ok),failed=sum(!ok),min_success_applied=FALSE,
      conf_level_applied=FALSE,replicate_log=data.frame(replicate=seq_len(B),success=ok,
      error=ifelse(ok,NA_character_,"Incomplete or nonfinite GDAtools coordinates")))
    class(out)<-"agri_mca_stability";return(out)
  }
  if(type=="partial") {
    if(ref$method!="indicator") .aff_abort("Native partial bootstrap is validated algebraically only for indicator MCA.")
    original <- .aff_mca_partial(ref,seq_len(nrow(ref$data)),k)
    if(!isTRUE(all.equal(unname(original),unname(ref$categories$coord[,seq_len(k),drop=FALSE]),tolerance=1e-7)))
      .aff_abort("Reference category coordinates do not satisfy the indicator centroid contract; partial bootstrap is unavailable.")
  }
  target <- ref$categories$coord[,seq_len(k),drop=FALSE]; mass <- .aff_mca_reference_mass(ref)
  arr <- array(NA_real_,c(nrow(target),k,B),dimnames=list(rownames(target),colnames(target),NULL))
  rot <- array(NA_real_,c(k,k,B)); eig <- matrix(NA_real_,B,k); tot <- rep(NA_real_,B)
  ok <- logical(B); errors <- warnings <- rep(NA_character_,B)
  .aff_ca_with_seed(seed,function() {
    for(b in seq_len(B)) {
      z <- .aff_ca_capture_draw(function() .aff_mca_boot_draw(ref,k,type,alignment,mass))
      warnings[b] <<- z$warning
      if(is.null(z$value)) errors[b] <<- z$error else {
        arr[,,b] <<- z$value$coord; rot[,,b] <<- z$value$rotation; ok[b] <<- TRUE
        if(type=="total") {eig[b,] <<- z$value$eigen; tot[b] <<- z$value$total}
      }
    }
  })
  adequate <- sum(ok)>=max(2L,ceiling(B*min_success))
  if(!adequate) .aff_warn("Insufficient successful MCA bootstrap fits; interval summaries are withheld. Inspect replicate_log.")
  sm <- .aff_ca_boot_summary(arr,ok,conf_level,adequate); names(sm)[names(sm)=="point"] <- "category"
  out <- list(backend=backend,reference=ref,summary=sm,draws=arr,regions=if(adequate) .aff_boot_ellipse(arr,ok,conf_level) else NULL,
    successful=sum(ok),failed=sum(!ok),B=B,conf_level=conf_level,seed=seed,nd=k,type=type,method=ref$method,
    alignment=if(type=="partial") "fixed" else alignment,rotations=rot,min_success=min_success,
    adequate=adequate,eigen_draws=if(type=="total") eig else NULL,total_draws=if(type=="total") tot else NULL,
    replicate_log=data.frame(replicate=seq_len(B),success=ok,error=errors,warning=warnings),
    interval_method="conditional percentile; not coverage-calibrated",resampling="independent respondent rows")
  class(out)<-"agri_mca_stability";out
}

#' @export
print.agri_mca <- function(x,...){cat("Multiple correspondence analysis\nMethod:",x$method,"| Engine:",x$engine,"\n");print(data.frame(Dimension=seq_along(x$eigen),Value=x$eigen,Percent=x$percent[seq_along(x$eigen)]));if(length(x$passive))cat("Passive categories:",paste(x$passive,collapse=", "),"\n");invisible(x)}
#' @export
print.agri_mca_permutation <- function(x,...){cat("MCA permutation test\n");print(data.frame(axis=seq_along(x$p_axis),p=x$p_axis));invisible(x)}
#' @export
print.agri_mca_stability <- function(x,...){cat("MCA bootstrap stability\nBackend:",x$backend,"| B:",x$B,"\n");if(!is.null(x$successful))cat("Successful:",x$successful,"\n");invisible(x)}
#' @export
plot.agri_mca <- function(x,...){if(requireNamespace("ggplot2",quietly=TRUE))print(autoplot_form(x,...))else{z<-x$categories$coord[,seq_len(min(2,ncol(x$categories$coord))),drop=FALSE];if(ncol(z)==1L)z<-cbind(z,0);graphics::plot(z,type="n",xlab="Dim 1",ylab="Dim 2");graphics::text(z,labels=rownames(z))};invisible(x)}
