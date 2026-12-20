#' Correspondence analysis with explicit Greenacre-style diagnostics
#'
#' @param data Two-way table/matrix, an `agri_assoc_table`, or raw data.
#' @param x,y Variable names when raw data are supplied.
#' @param nd Number of dimensions.
#' @param backend `auto`, `ca`, or `native`.
#' @param suprow,supcol Supplementary row/column indices or names. Supplementary
#'   points are projected without contributing to the active geometry.
#' @param subsetrow,subsetcol Active subset indices or names for subset CA (ca
#'   backend only; cannot be combined with supplementary points).
#' @details The reference table excludes supplementary and zero-mass margins.
#'   `n`, `expected` and `chisq` refer to that table; `table` preserves the input.
#'   Subset CA retains reference masses, without renormalizing the subset.
#'   The full spectrum includes numerical zero eigenvalues; coordinates are
#'   available only for retained positive axes. Zero-distance cos2 is undefined.
#'   Fractional frequencies are allowed for descriptive geometry, not count inference.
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
  else {
    d <- .aff_data(data)
    if(is.null(x)||is.null(y)) .aff_abort("Supply `x` and `y` for raw data.")
    x <- .aff_col(d,x); y <- .aff_col(d,y)
    if(length(x)!=1L||length(y)!=1L||anyNA(c(x,y))) .aff_abort("Unknown raw-data column.")
    tab <- table(d[[x]],d[[y]],useNA="no")
  }
  tab <- as.matrix(tab)
  if(!is.numeric(tab)||length(dim(tab))!=2L||any(!is.finite(tab))||any(tab<0)||
     nrow(tab)<2L||ncol(tab)<2L||!is.finite(sum(tab))||sum(tab)<=0)
    .aff_abort("CA requires a finite nonnegative numeric table with at least 2 rows and 2 columns.")
  if(!is.numeric(nd)||length(nd)!=1L||!is.finite(nd)||nd<1||nd!=floor(nd))
    .aff_abort("`nd` must be a positive integer.")
  storage.mode(tab) <- "double"
  if(is.null(rownames(tab))) rownames(tab) <- paste0("Row",seq_len(nrow(tab)))
  if(is.null(colnames(tab))) colnames(tab) <- paste0("Col",seq_len(ncol(tab)))
  if(anyNA(dimnames(tab)[[1]])||anyNA(dimnames(tab)[[2]])||
     any(!nzchar(rownames(tab)))||any(!nzchar(colnames(tab)))||
     anyDuplicated(rownames(tab))||anyDuplicated(colnames(tab)))
    .aff_abort("CA requires unique, nonempty row and column labels.")
  sel <- function(z, labs, arg) {
    if(is.null(z)||!length(z)||all(is.na(z))) return(integer())
    if(is.character(z)) z <- match(z,labs)
    if(!is.numeric(z)||any(!is.finite(z))||any(z!=floor(z))||
       any(z<1|z>length(labs))||anyDuplicated(z))
      .aff_abort(sprintf("Invalid or duplicate indices in `%s`.",arg))
    sort(as.integer(z))
  }
  sr <- sel(suprow,rownames(tab),"suprow"); sc <- sel(supcol,colnames(tab),"supcol")
  qr <- sel(subsetrow,rownames(tab),"subsetrow"); qc <- sel(subsetcol,colnames(tab),"subsetcol")
  is_subset <- length(qr)>0L||length(qc)>0L
  if(is_subset&&(length(sr)||length(sc)))
    .aff_abort("Combined subset and supplementary CA is not yet supported by the validated adapter; fit them separately.")
  if(backend=="auto") backend <- if(requireNamespace("ca",quietly=TRUE)) "ca" else "native"
  if(is_subset&&backend!="ca") .aff_abort("Subset CA requires backend='ca'; native CA cannot substitute ordinary CA.")
  if(backend=="ca") .aff_require("ca","correspondence analysis")
  ar <- setdiff(seq_len(nrow(tab)),sr); ac <- setdiff(seq_len(ncol(tab)),sc)
  active0 <- tab[ar,ac,drop=FALSE]
  dr <- ar[rowSums(active0)==0]; dc <- ac[colSums(active0)==0]
  ar <- setdiff(ar,dr); ac <- setdiff(ac,dc)
  if(length(ar)<2L||length(ac)<2L) .aff_abort("CA requires at least two positive active row and column margins.")
  if(length(dr)||length(dc)) .aff_warn("Zero active margins removed from CA; see `excluded` in the result.")
  if((length(qr)&&!all(qr %in% ar))||(length(qc)&&!all(qc %in% ac)))
    .aff_abort("Subset selection contains a zero or inactive margin.")
  reference <- tab[ar,ac,drop=FALSE]
  n <- sum(reference); P <- reference/n
  rm <- rowSums(P); cm <- colSums(P)
  if(any(rm<=0)||any(cm<=0)) .aff_abort("Active masses underflowed; rescale the input table.")
  # Standardized residuals relative to the reference cloud, not a renormalized subset.
  S0 <- sweep(sweep(P-outer(rm,cm),1,sqrt(rm),"/"),2,sqrt(cm),"/")
  ri <- if(length(qr)) match(qr,ar) else seq_along(ar)
  ci <- if(length(qc)) match(qc,ac) else seq_along(ac)
  if(is_subset&&(length(ri)<2L||length(ci)<2L))
    .aff_abort("The subset adapter requires at least two selected rows and columns.")
  S <- S0[ri,ci,drop=FALSE]
  rr <- rm[ri]; cc <- cm[ci]
  kmax <- min(nrow(S),ncol(S),nrow(P)-1L,ncol(P)-1L)
  z <- svd(S,nu=kmax,nv=kmax)
  tol <- max(dim(S))* .Machine$double.eps * max(1,z$d[1])
  sing <- z$d[seq_len(kmax)]; sing[sing<=tol] <- 0
  rank <- sum(sing>0); k <- as.integer(min(nd,rank)); ix <- seq_len(k)
  eig <- sing^2; inertia_total <- sum(eig)
  dn <- if(k) paste0("Dim",ix) else character()
  if(backend=="ca") {
    # Use ca coordinates, independently check its singular values. Never fall back silently.
    fit <- ca::ca(reference,nd=max(1L,k),
      subsetrow=if(length(qr)) ri else NA,subsetcol=if(length(qc)) ci else NA)
    if(length(fit$sv)<rank||any(!is.finite(fit$sv[seq_len(rank)]))||
       any(abs(fit$sv[seq_len(rank)]-sing[seq_len(rank)])>1e-8*pmax(sing[seq_len(rank)],tol)))
      .aff_abort("The ca backend spectrum disagrees with the reference geometry.")
    rs <- as.matrix(fit$rowcoord)[,ix,drop=FALSE]
    cs <- as.matrix(fit$colcoord)[,ix,drop=FALSE]
    if(nrow(rs)!=length(ri)||nrow(cs)!=length(ci)||any(!is.finite(rs))||any(!is.finite(cs)))
      .aff_abort("The ca backend returned incompatible coordinates.")
  } else {
    rs <- if(k) sweep(z$u[,ix,drop=FALSE],1,sqrt(rr),"/") else matrix(numeric(),length(ri),0L)
    cs <- if(k) sweep(z$v[,ix,drop=FALSE],1,sqrt(cc),"/") else matrix(numeric(),length(ci),0L)
    fit <- NULL
  }
  dimnames(rs) <- list(names(rr),dn); dimnames(cs) <- list(names(cc),dn)
  if(backend=="ca"&&k) {
    U <- sweep(rs,1,sqrt(rr),"*"); V <- sweep(cs,1,sqrt(cc),"*")
    # Verify orientation, normalization and association with the selected residual block.
    if(max(abs(crossprod(U)-diag(k)),abs(crossprod(V)-diag(k)),
           abs(S%*%V-sweep(U,2,sing[ix],"*")),
           abs(t(S)%*%U-sweep(V,2,sing[ix],"*")))>1e-7)
      .aff_abort("The ca backend coordinates disagree with the reference geometry.")
  }
  principal <- function(a) if(k) sweep(a,2,sing[ix],"*") else a
  cos2 <- function(a,dist2) {
    ans <- a^2
    if(k) { good <- is.finite(dist2)&dist2>(64*.Machine$double.eps)^2
      ans[!good,] <- NA_real_
      if(any(good)) ans[good,] <- sweep(ans[good,,drop=FALSE],1,dist2[good],"/") }
    ans
  }
  metrics <- function(a,mass,dist2) {
    f <- principal(a); ctr <- f^2
    if(k) ctr <- sweep(sweep(ctr,1,mass,"*"),2,eig[ix],"/")
    list(mass=mass,standard=a,principal=f,contrib=ctr,cos2=cos2(f,dist2),
         distance2=dist2,status=stats::setNames(rep("active",length(mass)),names(mass)))
  }
  row <- metrics(rs,rr,stats::setNames(rowSums(S^2)/rr,names(rr)))
  col <- metrics(cs,cc,stats::setNames(colSums(S^2)/cc,names(cc)))
  # Profiles use the actual positive masses, including fractional frequencies.
  profiles <- function(a) {
    totals <- rowSums(a); ans <- a
    good <- totals>0
    ans[!good,] <- NA_real_
    if(any(good)) ans[good,] <- sweep(a[good,,drop=FALSE],1,totals[good],"/")
    ans
  }
  rp <- profiles(tab[sort(c(ar[ri],sr)),ac,drop=FALSE])
  cp <- t(profiles(t(tab[ar,sort(c(ac[ci],sc)),drop=FALSE])))
  project <- function(out, prof, opposite_mass, opposite_standard) {
    if(!nrow(prof)) return(out)
    centered <- sweep(prof,2,opposite_mass,"-")
    f <- centered %*% opposite_standard
    dist2 <- rowSums(sweep(centered^2,2,opposite_mass,"/"))
    names(dist2) <- rownames(prof)
    std <- if(k) sweep(f,2,sing[ix],"/") else f
    ctr <- f; ctr[] <- NA_real_
    lab <- rownames(prof)
    out$mass <- c(out$mass,stats::setNames(rep(NA_real_,length(lab)),lab))
    out$standard <- rbind(out$standard,std); out$principal <- rbind(out$principal,f)
    out$contrib <- rbind(out$contrib,ctr); out$cos2 <- rbind(out$cos2,cos2(f,dist2))
    out$distance2 <- c(out$distance2,dist2)
    out$status <- c(out$status,stats::setNames(ifelse(is.finite(dist2),"supplementary","unprojectable"),lab))
    out
  }
  if(length(sr)) row <- project(row,rp[rownames(tab)[sr],,drop=FALSE],cm,cs)
  if(length(sc)) col <- project(col,t(cp[,colnames(tab)[sc],drop=FALSE]),rm,rs)
  reorder <- function(o,labs) lapply(o,function(v) if(is.matrix(v)) v[labs,,drop=FALSE] else v[labs])
  row <- reorder(row,rownames(rp)); col <- reorder(col,colnames(cp))
  if(backend=="native") fit <- list(rowmass=row$mass,colmass=col$mass,row_standard=row$standard,
    col_standard=col$standard,row_principal=row$principal,col_principal=col$principal,
    row_ctr=row$contrib,col_ctr=col$contrib,row_cos2=row$cos2,col_cos2=col$cos2,eigen=eig,sv=sing)
  exp <- outer(rm,cm)*n; dimnames(exp) <- dimnames(reference)
  chisq <- n*sum(S0^2)
  out <- list(call=match.call(),table=tab,n=n,expected=exp,chisq=chisq,inertia_total=inertia_total,
    inertia_identity=if(is_subset) NA_real_ else chisq/n,eigen=eig,
    percent=if(inertia_total>0) 100*eig/inertia_total else rep(NA_real_,length(eig)),
    row_profiles=rp,col_profiles=cp,row=row,col=col,backend=backend,backend_fit=fit,
    subset=list(rows=subsetrow,cols=subsetcol),supplementary=list(rows=suprow,cols=supcol),
    reference_table=reference,original_n=sum(tab),excluded=list(rows=rownames(tab)[dr],cols=colnames(tab)[dc]),
    active=list(rows=names(rr),cols=names(cc)),rank=rank,nd_retained=k,nd_requested=nd,
    rank_tolerance=tol,is_subset=is_subset,
    survey_table=inherits(data,"agri_assoc_table") && isTRUE(data$survey),
    frequency_type=if(all(tab==floor(tab))) "integer" else "fractional")
  class(out) <- "agri_ca"; out
}

# A diagnostic threshold is descriptive, never a test or an automatic recode.
.aff_ca_diag_limit <- function(v, name, upper=1, optional=TRUE) {
  if(is.null(v)&&optional) return(invisible(NULL))
  if(!is.numeric(v)||length(v)!=1L||!is.finite(v)||v<0||v>upper)
    .aff_abort(sprintf("`%s` must be a finite number between 0 and %s.",name,upper))
  invisible(NULL)
}

.aff_ca_cells <- function(x, expected_cutoff, top_n) {
  tab <- x$reference_table
  p <- tab/x$n
  e <- outer(rowSums(p),colSums(p))
  # Avoid computing (O-E)^2 directly: probabilities preserve fractional geometry.
  residual <- sweep(sweep(p-e,1,sqrt(rowSums(p)),"/"),2,sqrt(colSums(p)),"/")
  inertia <- residual^2
  ref_total <- sum(inertia)
  ref_tol <- max(dim(tab))*.Machine$double.eps
  selected <- outer(rownames(tab)%in%x$active$rows,colnames(tab)%in%x$active$cols,"&")
  sel_total <- sum(inertia[selected])
  ref_share <- if(ref_total>ref_tol^2&&(isTRUE(x$is_subset)||x$inertia_total>0)) as.vector(inertia/ref_total) else rep(NA_real_,length(tab))
  sel_share <- rep(NA_real_,length(tab))
  if(x$inertia_total>0&&sel_total>0) sel_share[as.vector(selected)] <- inertia[selected]/sel_total
  # Expected counts and Pearson components are descriptive for fractional weights.
  ans <- data.frame(row=rep(rownames(tab),times=ncol(tab)),
    column=rep(colnames(tab),each=nrow(tab)),observed=as.vector(tab),
    expected=as.vector(e*x$n),pearson_residual=as.vector(residual)*sqrt(x$n),
    chisq_component=as.vector(inertia)*x$n,inertia=as.vector(inertia),
    reference_share=ref_share,selected=as.vector(selected),selected_share=sel_share,
    low_expected=as.vector(e*x$n)<expected_cutoff,stringsAsFactors=FALSE)
  top <- function(v) {
    ii <- which(is.finite(v)); ii <- ii[order(-v[ii],ii)]
    out <- ans[utils::head(ii,top_n),,drop=FALSE]
    out$rank <- seq_len(nrow(out)); out
  }
  list(cells=ans,top_reference=top(ans$reference_share),top_selected=top(ans$selected_share),
       reference_inertia=ref_total,selected_inertia=sel_total)
}

.aff_ca_points <- function(o,eigen,total,axes,top_n,min_mass,min_cos2,min_contribution,sparse_mass) {
  labels <- rownames(o$principal); n <- length(labels)
  active <- o$status[labels]=="active"; active[is.na(active)] <- FALSE
  mass <- as.numeric(o$mass[labels]); dist2 <- as.numeric(o$distance2[labels])
  inertia <- mass*dist2
  share <- if(total>0) inertia/total else rep(NA_real_,n)
  reference <- if(any(active)) 1/sum(active) else NA_real_
  quality <- function(a) {
    if(!ncol(a)) return(rep(NA_real_,n))
    rowSums(a,na.rm=FALSE)
  }
  captured <- function(a) {
    out <- rep(NA_real_,n)
    if(ncol(a)) out[active] <- mass[active]*rowSums(a[active,,drop=FALSE]^2)
    out
  }
  selected_inertia <- captured(o$principal[,axes,drop=FALSE])
  selected_total <- sum(eigen[axes])
  selected_share <- if(selected_total>0) selected_inertia/selected_total else rep(NA_real_,n)
  points <- data.frame(point=labels,status=unname(o$status[labels]),mass=mass,
    distance2=dist2,inertia=inertia,inertia_share=share,
    inertia_retained=captured(o$principal),inertia_selected=selected_inertia,
    contribution_selected=selected_share,cos2_retained=quality(o$cos2),
    cos2_selected=quality(o$cos2[,axes,drop=FALSE]),
    mean_contribution=ifelse(active,reference,NA_real_),
    above_mean_inertia=share>reference,low_mass=ifelse(active,mass<sparse_mass,NA),
    stringsAsFactors=FALSE)
  axis <- data.frame(point=rep(labels,times=length(axes)),axis=rep(axes,each=n),
    status=rep(points$status,times=length(axes)),mass=rep(mass,times=length(axes)),
    coordinate=as.vector(o$principal[,axes,drop=FALSE]),
    contribution=as.vector(o$contrib[,axes,drop=FALSE]),cos2=as.vector(o$cos2[,axes,drop=FALSE]),
    mean_contribution=rep(points$mean_contribution,times=length(axes)),
    low_mass=rep(points$low_mass,times=length(axes)),stringsAsFactors=FALSE)
  axis$above_mean <- axis$contribution>axis$mean_contribution
  axis$side <- ifelse(is.na(axis$coordinate),NA_character_,
    ifelse(axis$coordinate>0,"positive",ifelse(axis$coordinate<0,"negative","zero")))
  eligible <- function(d,metric,quality) {
    ok <- d$status=="active"&is.finite(metric)
    if(!is.null(min_mass)) ok <- ok&is.finite(d$mass)&d$mass>=min_mass
    if(!is.null(min_cos2)) ok <- ok&is.finite(quality)&quality>=min_cos2
    if(!is.null(min_contribution)) ok <- ok&metric>=min_contribution
    which(ok)
  }
  rank_top <- function(d,metric,quality) {
    ii <- eligible(d,metric,quality); ii <- ii[order(-metric[ii],ii)]
    out <- d[utils::head(ii,top_n),,drop=FALSE]
    out$rank <- seq_len(nrow(out)); out
  }
  per_axis <- lapply(axes,function(j) {
    a <- axis[axis$axis==j,,drop=FALSE]; rank_top(a,a$contribution,a$cos2)
  })
  top_axis <- if(length(per_axis)) do.call(rbind,per_axis) else {axis$rank <- integer(nrow(axis)); axis}
  list(points=points,axes=axis,top_axes=top_axis,
       top_total=rank_top(points,points$inertia_share,points$cos2_selected),
       top_selected=rank_top(points,points$contribution_selected,points$cos2_selected))
}

#' Diagnostics and interpretation quantities for correspondence analysis
#'
#' @param x An `agri_ca` object fitted with the current geometry contract.
#' @param axes Axes to retain in contribution/cos2 tables. Unavailable axes
#'   are omitted with a warning; all eigenvalues remain in the eigen table.
#' @param top_n Maximum number of active points per ranking and axis, and cells
#'   per cell ranking (zero returns empty rankings).
#' @param min_mass,min_cos2,min_contribution Optional minimum fractions in [0,1]
#'   applied only to point rankings. Total and selected rankings use selected-axis
#'   cos2; axis rankings use axis-specific cos2. Contribution refers to the
#'   quantity being ranked. Ties follow input order.
#' @param sparse_mass Descriptive low-mass flag threshold, as a fraction.
#' @param expected_cutoff Descriptive low expected frequency flag threshold.
#' @details Contributions and cos2 are fractions, not percentages. Full point
#'   inertia is mass times squared distance, even if some axes were not retained.
#'   Selected-axis contribution weights axes by their eigenvalues. Supplementary
#'   points have no active mass or contribution; undefined quantities are NA.
#'   Subset cells retain reference expected frequencies and have separate reference
#'   and selected shares. Fractional/weighted frequencies are descriptive only.
#'   Equal-share and sparsity thresholds are guides, not significance tests.
#'   Coordinate signs are arbitrary across fits; tied axes may rotate.
#' @return A list with class `agri_ca_diagnostics`, compatible with `interpret()`. The
#'  original diagnostic list plus row and column point/axis tables,
#'   filtered rankings, cell Pearson components and metadata.
#' @export
#' @examples
#' z<-ca_fit(matrix(c(20,10,8,22),2),backend="native")
#' ca_diagnostics(z)
#' ca_diagnostics(z,axes=1,top_n=2)$row_top_axes
ca_diagnostics <- function(x,axes=seq_len(ncol(x$row$principal)),top_n=10L,
                           min_mass=NULL,min_cos2=NULL,min_contribution=NULL,
                           sparse_mass=.01,expected_cutoff=5) {
  if(!inherits(x,"agri_ca")) .aff_abort("`x` must be an agri_ca object.")
  if(is.null(x$reference_table)||is.null(x$active)||is.null(x$row$status)||is.null(x$col$status))
    .aff_abort("Refit this legacy CA object with the current ca_fit() geometry contract.")
  if(!is.numeric(axes)||any(!is.finite(axes))||any(axes<1|axes!=floor(axes))||anyDuplicated(axes))
    .aff_abort("`axes` must contain unique positive integer indices.")
  if(!is.numeric(top_n)||length(top_n)!=1L||!is.finite(top_n)||top_n<0||top_n!=floor(top_n)||top_n>.Machine$integer.max)
    .aff_abort("`top_n` must be a nonnegative integer.")
  .aff_ca_diag_limit(min_mass,"min_mass"); .aff_ca_diag_limit(min_cos2,"min_cos2")
  .aff_ca_diag_limit(min_contribution,"min_contribution")
  .aff_ca_diag_limit(sparse_mass,"sparse_mass",optional=FALSE)
  .aff_ca_diag_limit(expected_cutoff,"expected_cutoff",upper=Inf,optional=FALSE)
  if(any(axes>ncol(x$row$principal))) .aff_warn("Unavailable CA axes omitted; eigenvalues are still reported in full.")
  axes<-axes[axes<=ncol(x$row$principal)]
  r <- .aff_ca_points(x$row,x$eigen,x$inertia_total,axes,top_n,min_mass,min_cos2,min_contribution,sparse_mass)
  c <- .aff_ca_points(x$col,x$eigen,x$inertia_total,axes,top_n,min_mass,min_cos2,min_contribution,sparse_mass)
  cell <- .aff_ca_cells(x,expected_cutoff,top_n)
  structure(list(eigen=data.frame(dimension=seq_along(x$eigen),eigenvalue=x$eigen,percent=x$percent,cumulative=cumsum(x$percent)),
       total_inertia=x$inertia_total,chisq_over_n=x$chisq/x$n,inertia_difference=if(is.finite(x$inertia_identity))x$inertia_total-x$chisq/x$n else NA_real_,
       row_contrib=x$row$contrib[,axes,drop=FALSE],row_cos2=x$row$cos2[,axes,drop=FALSE],
       col_contrib=x$col$contrib[,axes,drop=FALSE],col_cos2=x$col$cos2[,axes,drop=FALSE],
       row_points=r$points,col_points=c$points,row_axes=r$axes,col_axes=c$axes,
       row_top_axes=r$top_axes,col_top_axes=c$top_axes,row_top_total=r$top_total,col_top_total=c$top_total,
       row_top_selected=r$top_selected,col_top_selected=c$top_selected,
       cells=cell$cells,cell_top_reference=cell$top_reference,cell_top_selected=cell$top_selected,
       metadata=list(method="CA",engine=x$backend,n_reference=x$n,survey_table=x$survey_table,axes=axes,retained_axes=seq_len(ncol(x$row$principal)),top_n=top_n,
         min_mass=min_mass,min_cos2=min_cos2,min_contribution=min_contribution,sparse_mass=sparse_mass,
         expected_cutoff=expected_cutoff,frequency_type=x$frequency_type,is_subset=x$is_subset,
         reference_inertia=cell$reference_inertia,selected_residual_inertia=cell$selected_inertia,
         numerical_inertia_difference=cell$selected_inertia-x$inertia_total,excluded=x$excluded,
         scale="fraction",thresholds="descriptive only",inference="not performed",
         orientation="sign arbitrary; tied axes may rotate")),class=c("agri_ca_diagnostics","list"))
}

#' Subset correspondence analysis
#'
#' @param x An `agri_ca` object or a two-way table.
#' @param rows,cols Row and column indices/names retained as the active subset.
#' @param nd Number of dimensions.
#' @return An `agri_ca` subset solution using the `ca` backend.
#' @export
#' @examples
#' tab<-matrix(c(20,10,5,12,25,8,9,7,18),3,dimnames=list(c("A","B","Other"),c("yes",
#'  "no","DK")))
#' if(requireNamespace("ca",quietly=TRUE)) subset_ca(tab,rows=c("A","B"),cols=c("yes",
#'  "no"))
#' if(requireNamespace("ca",quietly=TRUE)) subset_ca(tab,rows=1:2,cols=1:2)
#' if(requireNamespace("ca",quietly=TRUE)) subset_ca(ca_fit(tab),rows=1:2,cols=1:2,nd=1)
subset_ca <- function(x,rows=NULL,cols=NULL,nd=2) {
  tab<-if(inherits(x,"agri_ca"))x$table else as.matrix(x)
  to_idx<-function(sel,nms,n){ if(is.null(sel))seq_len(n) else if(is.character(sel))match(sel,nms) else sel }
  ri<-to_idx(rows,rownames(tab),nrow(tab)); ci<-to_idx(cols,colnames(tab),ncol(tab)); if(anyNA(c(ri,ci))) .aff_abort("Unknown subset row/column name.")
  ca_fit(tab,nd=nd,backend="ca",subsetrow=ri,subsetcol=ci)
}

# Ordinary count-table resampling only. Weighted tables must not be treated as counts.
.aff_ca_resampling_table <- function(x) {
  if(inherits(x,"agri_ca")) {
    if(isTRUE(x$is_subset)||any(!is.na(unlist(x$subset)))||any(!is.na(unlist(x$supplementary))))
      .aff_abort("Resampling subset or supplementary CA is not supported by this adapter.")
    if(isTRUE(x$survey_table)) .aff_abort("Count-table resampling is not valid for survey-weighted tables.")
    tab <- x$table
  } else if(inherits(x,"agri_assoc_table")) {
    if(isTRUE(x$survey)) .aff_abort("Count-table resampling is not valid for survey-weighted tables.")
    tab <- x$table
  } else tab <- as.matrix(x)
  if(!is.numeric(tab)||length(dim(tab))!=2L||any(!is.finite(tab))||any(tab<0)||any(tab!=floor(tab)))
    .aff_abort("Count-table CA resampling requires finite nonnegative integer frequencies.")
  if(!is.finite(sum(tab))||sum(tab)>.Machine$integer.max)
    .aff_abort("Count-table resampling requires a total within the integer range.")
  tab
}

#' Permutation inference for CA inertia
#'
#' @param x An `agri_ca` object or a two-way table.
#' @param B Number of fixed-margin random tables (positive integer).
#' @param seed Nonnegative integer seed; NULL uses the current random stream.
#' @param nd Number of dimensions tested; defaults to the fitted request for a fitted
#'  object.
#' @return An `agri_ca_permutation` object with axis-wise and total-inertia p-values.
#' @details Only ordinary CA of independent integer counts is supported. Axis tests
#'   compare ordered eigenvalues under global independence, not sequential nulls.
#'   Inference is withheld if any replicate fails. Holm-adjusted axis p-values
#'   are provided separately; the total test is not part of that family.
#' @export
#' @examples
#' tab<-matrix(c(30,10,12,28),2)
#' ca_permute(tab,B=99)
#' ca_permute(ca_fit(tab,backend="native"),B=49,seed=4)
#' ca_permute(tab,B=19,nd=1)
ca_permute <- function(x,B=999,seed=123,nd=2) {
  if(missing(nd)&&inherits(x,"agri_ca")) nd <- x$nd_requested %||% 2L
  B <- .aff_ca_resample_int(B,"B"); nd <- .aff_ca_resample_int(nd,"nd")
  .aff_ca_seed(seed)
  tab <- .aff_ca_resampling_table(x)
  engine <- if(inherits(x,"agri_ca")) x$backend else "native"
  ref <- ca_fit(tab,nd=nd,backend=engine); tab <- ref$reference_table
  k <- min(nd,length(ref$eigen)); ix <- seq_len(k)
  eig <- matrix(NA_real_,B,k); tot <- rep(NA_real_,B)
  errors <- rep(NA_character_,B); warnings <- rep(NA_character_,B)
  # Draw sequentially to avoid retaining B contingency tables in memory.
  .aff_ca_with_seed(seed, function() {
    for(b in seq_len(B)) {
      z <- .aff_ca_capture_draw(function() {
        tb <- stats::r2dtable(1L,rowSums(tab),colSums(tab))[[1L]]
        dimnames(tb) <- dimnames(tab)
        ca_fit(tb,nd=nd,backend=engine)
      })
      warnings[b] <<- z$warning
      if(is.null(z$value)) errors[b] <<- z$error else {
        eig[b,] <<- z$value$eigen[ix]; tot[b] <<- z$value$inertia_total
      }
    }
  })
  ok <- is.finite(tot)&apply(is.finite(eig),1,all)
  p <- function(v,obs) if(all(ok)) (1+sum(v>=obs-64*.Machine$double.eps*max(1,abs(obs))))/(B+1) else NA_real_
  if(!all(ok)) .aff_warn("Some permutation fits failed; p-values are withheld. Inspect replicate_log.")
  paxis <- vapply(ix,function(j)p(eig[,j],ref$eigen[j]),numeric(1))
  out <- list(observed_eigen=ref$eigen[ix],simulated_eigen=eig,observed_total=ref$inertia_total,
    simulated_total=tot,p_axis=paxis,p_axis_holm=stats::p.adjust(paxis,"holm"),
    p_total=p(tot,ref$inertia_total),B=B,seed=seed,reference=ref,nd=k,
    full_observed_eigen=ref$eigen,successful=sum(ok),failed=sum(!ok),
    replicate_log=data.frame(replicate=seq_len(B),success=ok,error=errors,warning=warnings),
    null="global independence conditional on both margins", fit_backend=engine)
  class(out)<-"agri_ca_permutation";out
}

#' Bootstrap stability of CA coordinates
#'
#' @param x An `agri_ca` object or a two-way table.
#' @param B Bootstrap replicates (at least two).
#' @param conf_level Percentile interval level.
#' @param seed Nonnegative integer seed; NULL uses the current random stream.
#' @param backend `native` or `cabootcrs`. The latter returns the trusted backend object.
#' @param nd Number of dimensions; defaults to the fitted request or two for a table.
#' @param type `total` refits CA; `partial` projects resampled profiles on fixed
#'  reference axes.
#' @param alignment `sign` reflects matched ordered axes; `procrustes` rotates/reflects
#'  the retained map jointly.
#' @param resampling NULL uses whole-table multinomial (native) or Poisson (cabootcrs);
#'   explicit options are `multinomial`, `poisson`, `rowsfixed`, `columnsfixed`.
#' @param min_success Minimum successful fraction required to publish summaries.
#' @return An `agri_ca_stability` object with draws, failure log and conditional
#'  summaries.
#' @details Count-table methods assume independent observations and sampling compatible
#'   with the selected scheme. Native ellipses are approximate bootstrap dispersion
#'   regions, not calibrated population confidence regions. Partial bootstrap omits
#'   axis estimation uncertainty. Procrustes coordinates are aligned map coordinates,
#'   not replicate eigenaxes. A fixed seed preserves the caller RNG state.
#' @export
#' @examples
#' tab<-matrix(c(30,10,12,28),2,dimnames=list(c("A","B"),c("yes","no")))
#' ca_stability(tab,B=49)
#' ca_stability(tab,B=19,conf_level=.90,type="partial")
#' if (requireNamespace("cabootcrs", quietly=TRUE)) {
#'   tab3 <- matrix(c(18,7,5,8,20,6,4,9,23),3,byrow=TRUE)
#'   ca_stability(tab3, B=1000, backend="cabootcrs")
#' }
ca_stability <- function(x,B=999,conf_level=.95,seed=123,backend=c("native","cabootcrs"),
                         nd=NULL,type=c("total","partial"),alignment=c("sign","procrustes"),
                         resampling=NULL,min_success=.8) {
  backend <- match.arg(backend); type <- match.arg(type); alignment <- match.arg(alignment)
  B <- .aff_ca_resample_int(B,"B",2L); .aff_ca_seed(seed)
  .aff_ca_probability(conf_level,"conf_level",open=TRUE)
  .aff_ca_probability(min_success,"min_success",open=FALSE)
  if(min_success<=0) .aff_abort("`min_success` must be positive.")
  if(is.null(nd)) nd <- if(inherits(x,"agri_ca")) x$nd_requested %||% 2L else 2L
  nd <- .aff_ca_resample_int(nd,"nd")
  if(is.null(resampling)) resampling <- if(backend=="native") "multinomial" else "poisson"
  resampling <- match.arg(resampling,c("multinomial","poisson","rowsfixed","columnsfixed"))
  tab <- .aff_ca_resampling_table(x)
  engine <- if(inherits(x,"agri_ca")) x$backend else "native"
  ref <- ca_fit(tab,nd=nd,backend=engine); tab <- ref$reference_table; k <- ref$nd_retained
  if(k==0L) .aff_abort("Coordinate bootstrap requires a positive CA axis.")
  if(backend=="cabootcrs") {
    .aff_require("cabootcrs","bootstrap CA confidence regions")
    if(type!="total"||alignment!="sign") .aff_abort("cabootcrs uses its own total-bootstrap alignment; native partial/Procrustes options are not supported.")
    if(k<2L||nrow(tab)<3L||ncol(tab)<3L) .aff_abort("The cabootcrs adapter requires at least two positive axes and a 3 x 3 table.")
    if(!any(abs(conf_level-c(.9,.95,.99))<1e-12)) .aff_abort("cabootcrs bootstrap critical values require conf_level of .90, .95 or .99.")
    fit <- .aff_ca_with_seed(seed,function() cabootcrs::cabootcrs(tab,nboots=B,catype="sca",
      resampledistn=if(resampling=="poisson") "Poisson" else "multinomial",
      multinomialtype=if(resampling%in%c("rowsfixed","columnsfixed")) resampling else "whole",
      lastaxis=k,maxrearrange=max(6L,k+1L),crpercent=round(100*conf_level),
      usebootcrits=TRUE,showresults=FALSE))
    out <- list(backend="cabootcrs",backend_fit=fit,regions=fit,region_source="cabootcrs confidence regions",
      B=B,conf_level=conf_level,seed=seed,reference=ref,nd=k,type=type,resampling=resampling,
      alignment="cabootcrs internal",min_success_applied=FALSE)
    class(out)<-"agri_ca_stability";return(out)
  }
  if(type=="partial"&&alignment!="sign") .aff_abort("Partial bootstrap has fixed axes; rotation is not applicable.")
  rr <- array(NA_real_,c(nrow(tab),k,B),dimnames=list(rownames(tab),colnames(ref$row$principal),NULL))
  cc <- array(NA_real_,c(ncol(tab),k,B),dimnames=list(colnames(tab),colnames(ref$col$principal),NULL))
  eig <- matrix(NA_real_,B,length(ref$eigen)); tot <- rep(NA_real_,B)
  transforms <- array(NA_real_,c(k,k,B)); errors <- warnings <- rep(NA_character_,B)
  ok <- logical(B)
  .aff_ca_with_seed(seed,function() {
    for(b in seq_len(B)) {
      z <- .aff_ca_capture_draw(function() .aff_ca_boot_draw(tab,ref,type,alignment,resampling))
      warnings[b] <<- z$warning
      if(is.null(z$value)) {errors[b] <<- z$error; next}
      v <- z$value
      rr[,,b] <<- v$row; cc[,,b] <<- v$col; transforms[,,b] <<- v$rotation
      if(type=="total") {eig[b,] <<- v$eigen;tot[b] <<- v$total}
      ok[b] <<- TRUE
    }
  })
  adequate <- sum(ok)>=2L && mean(ok)>=min_success
  if(!adequate) .aff_warn("Too few successful bootstrap replicates; summaries withheld. Inspect replicate_log.")
  else if(!all(ok)) .aff_warn("Some bootstrap replicates failed; summaries are conditional on successful draws.")
  summarize <- function(a) .aff_ca_boot_summary(a,ok,conf_level,adequate)
  out <- list(backend="native",reference=ref,row=summarize(rr),col=summarize(cc),row_draws=rr,col_draws=cc,
    row_regions=if(adequate) .aff_boot_ellipse(rr,ok,conf_level) else NULL,
    col_regions=if(adequate) .aff_boot_ellipse(cc,ok,conf_level) else NULL,
    region_source="approximate bootstrap dispersion ellipse on first two axes",
    successful=sum(ok),failed=sum(!ok),B=B,conf_level=conf_level,seed=seed,nd=k,type=type,
    alignment=if(type=="partial") "fixed" else alignment,resampling=resampling,fit_backend=engine,
    min_success=min_success,min_success_applied=TRUE,adequate=adequate,rotation_draws=transforms,
    eigen_draws=if(type=="total") eig else NULL,total_draws=if(type=="total") tot else NULL,
    replicate_log=data.frame(replicate=seq_len(B),success=ok,error=errors,warning=warnings),
    gap=if(length(ref$eigen)>1L) -diff(ref$eigen) else numeric(),
    interval_method="conditional percentile; not coverage-calibrated")
  class(out)<-"agri_ca_stability";out
}

#' @export
print.agri_ca <- function(x,...) {cat("Correspondence analysis\nBackend:",x$backend,"| n:",x$n,"\n");print(data.frame(Dimension=seq_along(x$eigen),Eigenvalue=x$eigen,Percent=x$percent));cat(sprintf("Total inertia %.6f | %schi-square/n %.6f\n",x$inertia_total,if(isTRUE(x$is_subset)) "reference " else "",x$chisq/x$n));invisible(x)}
#' @export
print.agri_ca_permutation <- function(x,...){cat("CA permutation test\nTotal inertia p =",format.pval(x$p_total),"\n");print(data.frame(axis=seq_along(x$p_axis),p=x$p_axis));invisible(x)}
#' @export
print.agri_ca_stability <- function(x,...){cat("CA bootstrap stability\nBackend:",x$backend,"| B:",x$B,"\n");if(!is.null(x$successful))cat("Successful:",x$successful,"\n");invisible(x)}
#' @export
plot.agri_ca <- function(x,...){
  if(ncol(x$row$principal)==0L) .aff_abort("No nontrivial CA axis is available to plot.")
  if(ncol(x$row$principal)<2){r<-cbind(x$row$principal[,1],0);c<-cbind(x$col$principal[,1],0);rownames(r)<-rownames(x$row$principal);rownames(c)<-rownames(x$col$principal);graphics::plot(r,type="n",xlab="Dim 1",ylab="",yaxt="n");graphics::text(r,labels=rownames(r));graphics::text(c,labels=rownames(c),pos=3);return(invisible(x))}
  if(requireNamespace("ggplot2",quietly=TRUE))print(autoplot_form(x,...))else{r<-x$row$principal[,1:2,drop=FALSE];c<-x$col$principal[,1:2,drop=FALSE];graphics::plot(r,type="n",xlab="Dim 1",ylab="Dim 2");graphics::text(r,labels=rownames(r));graphics::text(c,labels=rownames(c),pch=2)};invisible(x)}
