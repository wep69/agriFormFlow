# MCA resampling contracts: ordinary independent respondent rows only.
.aff_mca_resample_ref <- function(x,active,method,nd) {
  if(inherits(x,"agri_mca")) {
    ref <- x
    if(is.null(ref$geometry$design_present)) .aff_abort("Refit older MCA objects before resampling; design provenance is unavailable.")
    if(!is.null(active)&&!identical(active,ref$active)) .aff_abort("Active variables must match the fitted MCA.")
    if(is.null(nd)) nd <- ref$geometry$retained_nd
  } else {
    if(!is.data.frame(x)&&!inherits(x,"agri_form_data")) .aff_abort("Resampling requires raw data or an agri_mca fit; ordered and between-class adapters are not supported.")
    if(is.null(nd)) nd <- 2L
    nd <- .aff_mca_nd(nd)
    if(!is.null(.aff_form(x)$design)) .aff_abort("Design-based MCA resampling is not yet validated.")
    ref <- mca_fit(x,active=active,method=method,nd=nd)
    nd <- min(nd,ref$geometry$retained_nd)
  }
  if(isTRUE(ref$geometry$design_present)||!is.null(ref$row_weights)) .aff_abort("Weighted or complex-design MCA resampling is not yet validated; no weights or design are discarded.")
  nd <- .aff_mca_nd(nd)
  if(nd>ref$geometry$retained_nd) .aff_abort("Requested axes exceed the fitted positive dimensions; refit explicitly.")
  list(ref=ref,k=nd)
}
.aff_mca_refit <- function(d,ref,k) {
  f <- mca_fit(d,active=ref$active,supplementary=ref$supplementary,
               method=ref$method,nd=k,passive=ref$passive,row_weights=ref$row_weights)
  if(!identical(f$engine,ref$engine)||!identical(f$method,ref$method)||
     !identical(f$category_map,ref$category_map)) .aff_abort("MCA replicate changed its geometry contract.")
  f
}
.aff_mca_boot_levels <- function(d) {
  missing <- unlist(lapply(names(d),function(v) {
    lev <- levels(d[[v]])[table(d[[v]])==0L]
    if(length(lev)) paste(v,lev,sep=":") else character()
  }),use.names=FALSE)
  if(length(missing)) .aff_abort("Unobserved bootstrap categories: ",paste(missing,collapse=", "))
  invisible(NULL)
}
.aff_mca_align <- function(target,draw,mass,alignment) {
  if(!identical(dim(target),dim(draw))||!identical(rownames(target),rownames(draw))) .aff_abort("MCA coordinate labels or dimensions differ.")
  if(any(!is.finite(target))||any(!is.finite(draw))) .aff_abort("Nonfinite coordinates in MCA alignment.")
  k <- ncol(target); A <- sweep(target,1,sqrt(mass),"*"); D <- sweep(draw,1,sqrt(mass),"*")
  M <- crossprod(D,A)
  if(alignment=="sign") Q <- diag(ifelse(diag(M)<0,-1,1),nrow=k,ncol=k)
  else {z <- svd(M); if(min(z$d)<=max(z$d)*1e-12) .aff_abort("Procrustes alignment is rank deficient."); Q <- z$u%*%t(z$v)}
  list(rotation=Q,coord=draw%*%Q)
}
.aff_mca_reference_mass <- function(ref) {
  cmap <- ref$category_map; cmap <- cmap[match(rownames(ref$categories$coord),cmap$coordinate_label),,drop=FALSE]
  if(anyNA(cmap$role)) .aff_abort("MCA category map cannot be matched.")
  mass <- vapply(seq_len(nrow(cmap)),function(i) sum(ref$data[[cmap$variable[i]]]==cmap$level[i]),numeric(1))
  mass[cmap$role!="active"] <- 0
  if(sum(mass)<=0) .aff_abort("No active masses for alignment.")
  mass/sum(mass)
}
# Indicator MCA category principal coordinates are centroids of individual
# standard coordinates. Partial bootstrap does not estimate new axes.
.aff_mca_partial <- function(ref,idx,k) {
  cmap <- ref$category_map; cmap <- cmap[match(rownames(ref$categories$coord),cmap$coordinate_label),,drop=FALSE]
  if(anyNA(cmap$role)) .aff_abort("MCA category map cannot be matched.")
  standard <- sweep(ref$individuals$coord[,seq_len(k),drop=FALSE],2,sqrt(ref$eigen[seq_len(k)]),"/")
  out <- t(vapply(seq_len(nrow(cmap)),function(i) {
    hit <- ref$data[[cmap$variable[i]]][idx]==cmap$level[i]
    if(!any(hit)) .aff_abort("Unobserved bootstrap category: ",cmap$label[i])
    colMeans(standard[idx[hit],,drop=FALSE])
  },numeric(k)))
  # vapply simplifies to a vector when k=1; preserve category-by-axis shape.
  out <- matrix(out,nrow=nrow(cmap),ncol=k,dimnames=list(cmap$coordinate_label,colnames(standard)))
  out
}
.aff_mca_boot_draw <- function(ref,k,type,alignment,mass) {
  idx <- sample.int(nrow(ref$data),nrow(ref$data),replace=TRUE)
  d <- ref$data[idx,,drop=FALSE]; .aff_mca_boot_levels(d)
  if(type=="partial") return(list(coord=.aff_mca_partial(ref,idx,k),rotation=diag(k)))
  f <- .aff_mca_refit(d,ref,k)
  if(f$geometry$retained_nd<k) .aff_abort("Bootstrap rank below retained reference dimension.")
  a <- .aff_mca_align(ref$categories$coord[,seq_len(k),drop=FALSE],f$categories$coord[,seq_len(k),drop=FALSE],mass,alignment)
  a$eigen <- f$eigen[seq_len(k)]; a$total <- f$total_inertia
  a
}
