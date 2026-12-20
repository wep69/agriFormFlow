# Memory estimates are planning estimates, not guarantees of peak RSS.
.aff_memory_budget <- function(max_mb, bytes) {
  if (!is.numeric(max_mb) || length(max_mb)!=1L || !is.finite(max_mb) || max_mb<=0)
    .aff_abort("`max_mb` must be a positive finite number.")
  if (!is.finite(bytes) || bytes > max_mb*1024^2)
    .aff_abort("Estimated working memory exceeds max_mb; reduce the problem or explicitly raise the budget.")
}

#' Sparse or dense indicator matrix for complete categorical blocks
#' @param data A data frame or agri_form_data object, without survey design.
#' @param active Explicit categorical variables; default selects categorical columns.
#' @param storage Sparse (Matrix), dense, or auto (sparse if available).
#' @param max_mb Estimated allocation budget in MiB; not a peak-memory guarantee.
#' @return List containing matrix, category map, counts, density and memory estimates.
#' @details Does not fit MCA. Rejects missing values, unused levels, passive categories
#' and protected cells. No automatic collapsing or imputation; explicitly justify
#'  separate checkbox coding.
#' @export
form_indicator <- function(data, active=NULL, storage=c("auto","sparse","dense"), max_mb=512) {
  storage <- match.arg(storage)
  x <- .aff_form(data); d <- x$data
  if (!is.null(x$design)) .aff_abort("Survey design is not supported in this unweighted indicator helper.")
  active <- .aff_mca_names(d,active %||% names(d)[vapply(d,.aff_is_cat,logical(1))],"active")
  if(length(active)<2L) .aff_abort("Select at least two categorical variables.")
  if(!is.null(x$missing_map) && any(!is.na(.aff_missing_map(x)[,active,drop=FALSE]))) .aff_abort("Resolve protected missingness explicitly before constructing an indicator matrix.")
  dd <- .aff_mca_data(d,active)
  map <- .aff_mca_category_map(dd,active,NULL,x$passive_categories %||% character())
  if(any(map$role!="active")) .aff_abort("Passive categories require a specific MCA geometry.")
  .aff_indicator_build(dd,map,storage,max_mb)
}

.aff_indicator_build <- function(d,map,storage,max_mb) {
  n <- nrow(d); Q <- ncol(d); J <- nrow(map); nnz <- as.double(n)*Q
  dense_bytes <- 8*as.double(n)*J
  sparse_bytes <- 12*nnz+4*(as.double(J)+1)
  if(storage=="auto") storage <- if(requireNamespace("Matrix",quietly=TRUE)) "sparse" else "dense"
  # Include integer triplets and temporary index vectors, or dense copies.
  .aff_memory_budget(max_mb, if(storage=="sparse") 3*sparse_bytes+16*nnz else 3*dense_bytes+16*nnz)
  if(nnz>.Machine$integer.max) .aff_abort("Indicator index count exceeds supported integer range.")
  offsets <- c(0,cumsum(vapply(d,nlevels,integer(1))))
  i <- rep(seq_len(n),Q)
  j <- unlist(lapply(seq_len(Q),function(q) as.integer(d[[q]])+offsets[q]),use.names=FALSE)
  if(storage=="sparse") {
    .aff_require("Matrix","sparse indicators")
    Z <- Matrix::sparseMatrix(i=i,j=j,x=rep(1,length(i)),dims=c(n,J),dimnames=list(rownames(d),map$label))
  } else {
    Z <- matrix(0,n,J,dimnames=list(rownames(d),map$label)); Z[cbind(i,j)] <- 1
  }
  counts <- tabulate(j,nbins=J)
  list(matrix=Z,category_map=map,counts=counts,Q=Q,J=J,n=n,nnz=nnz,
       density=Q/J,storage=storage,dense_bytes=dense_bytes,sparse_bytes=sparse_bytes,
       object_bytes=as.numeric(utils::object.size(Z)))
}

#' Batch nominal association analysis with a declared multiplicity family
#' @param data Data frame or agri_form_data; independent respondents only.
#' @param variables Explicit categorical variables or all categorical columns.
#' @param groups Optional named, disjoint blocks partitioning variables.
#' @param scope All pairs, within blocks, or between blocks.
#' @param adjust Holm, BY, BH, Bonferroni, or none.
#' @param B Monte Carlo replicates for sparse tables.
#' @param seed Local reproducible seed.
#' @param min_n Minimum pairwise eligible count.
#' @param max_pairs Maximum planned tests.
#' @param max_cells Maximum cells in any contingency table.
#' @param redundancy Descriptive threshold for bias-corrected Cramer's V.
#' @return List of pair results, high-association flags, and family metadata.
#' @details All planned pairs count in the multiplicity family, including unavailable
#' tests. Protected cells are omitted pairwise, not imputed. Ordinal variables are
#' treated as nominal here. No automatic deletion; repeated or multiple-response
#' inference requires a separate model. BH requires suitable dependence assumptions.
#' @export
form_assoc_batch <- function(data,variables=NULL,groups=NULL,scope=c("all","within","between"),
                             adjust=c("holm","BY","BH","bonferroni","none"),B=9999,seed=123,
                             min_n=5,max_pairs=10000,max_cells=100000,redundancy=.85) {
  scope <- match.arg(scope); adjust <- match.arg(adjust)
  x <- .aff_form(data); d <- x$data
  if(!is.null(x$design)) .aff_abort("Batch nominal inference requires independent unweighted respondents; use a design-aware method for survey data.")
  vars <- .aff_mca_names(d,variables %||% names(d)[vapply(d,.aff_is_cat,logical(1))],"batch")
  if(length(vars)<2L || any(!vapply(d[vars],.aff_is_cat,logical(1)))) .aff_abort("Select at least two categorical variables.")
  for(z in list(B,min_n,max_pairs,max_cells)) if(!is.numeric(z)||length(z)!=1L||!is.finite(z)||z<1||z!=floor(z)||z>.Machine$integer.max) .aff_abort("Invalid positive integer control.")
  if(!is.numeric(seed)||length(seed)!=1L||!is.finite(seed)||seed!=floor(seed)||abs(seed)>.Machine$integer.max) .aff_abort("Invalid seed.")
  if(!is.numeric(redundancy)||length(redundancy)!=1L||!is.finite(redundancy)||redundancy<0||redundancy>1) .aff_abort("Redundancy threshold must be in [0,1].")
  if(is.null(groups)) {
    if(scope!="all") .aff_abort("Within/between scope requires explicit groups.")
    block <- stats::setNames(rep("all",length(vars)),vars)
  } else {
    .aff_validate_blocks(d,groups)
    if(!setequal(unlist(groups,use.names=FALSE),vars)) .aff_abort("Groups must partition the selected variables.")
    block <- stats::setNames(rep(names(groups),lengths(groups)),unlist(groups,use.names=FALSE))
  }
  total <- choose(length(vars),2); within <- sum(choose(as.numeric(table(block)),2))
  planned <- switch(scope,all=total,within=within,between=total-within)
  if(planned<1 || planned>max_pairs) .aff_abort("Planned family is empty or exceeds max_pairs.")
  # Store only the requested family, rather than a p by p matrix.
  pairs <- matrix(NA_integer_,nrow=as.integer(planned),ncol=2L); k <- 0L
  for(i in seq_len(length(vars)-1L)) {
    js <- seq.int(i+1L,length(vars)); same <- block[vars[i]]==block[vars[js]]
    if(scope=="within") js <- js[same] else if(scope=="between") js <- js[!same]
    if(length(js)) { idx <- k+seq_along(js); pairs[idx,1L] <- i; pairs[idx,2L] <- js; k <- k+length(js) }
  }
  mm <- if(is.null(x$missing_map)) NULL else .aff_missing_map(x)
  clean <- lapply(vars,function(v) {
    a <- d[[v]]; hit <- (if(is.null(mm)) rep(FALSE,nrow(d)) else !is.na(mm[,v])) | (!is.na(a)&paste(v,as.character(a),sep=":") %in% (x$passive_categories %||% character()))
    a[hit] <- NA; a
  })
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  if(had) old <- get(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  oldkind <- RNGkind()
  on.exit({do.call(RNGkind,as.list(oldkind)); if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv)},add=TRUE)
  set.seed(seed)
  rows <- lapply(seq_len(nrow(pairs)),function(h) {
    i <- pairs[h,1L]; j <- pairs[h,2L]; a <- clean[[i]]; b <- clean[[j]]
    ok <- stats::complete.cases(a,b); n <- sum(ok)
    a <- droplevels(factor(a[ok])); b <- droplevels(factor(b[ok]))
    r <- data.frame(var1=vars[i],var2=vars[j],block1=unname(block[vars[i]]),block2=unname(block[vars[j]]),n=n,
      levels1=nlevels(a),levels2=nlevels(b),cramers_v=NA_real_,p_value=NA_real_,method=NA_character_,status="ok",message="",stringsAsFactors=FALSE)
    if(n<min_n || nlevels(a)<2L || nlevels(b)<2L) {r$status <- "ineligible";r$message <- "Insufficient observations or observed levels.";return(r)}
    if(as.double(nlevels(a))*nlevels(b)>max_cells) {r$status <- "budget";r$message <- "Table exceeds max_cells.";return(r)}
    tab <- table(a,b); r$cramers_v <- .aff_cramerv(tab)
    warnings <- character()
    tt <- tryCatch(withCallingHandlers(assoc_test(tab,B=B),warning=function(w){warnings <<- c(warnings,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e)e)
    if(inherits(tt,"error")) {r$status <- "error";r$message <- conditionMessage(tt)} else {
      r$method <- tt$method; r$p_value <- tt$p_value; r$message <- paste(warnings,collapse="; ")
      if(!is.finite(r$p_value)) r$status <- "undefined"
    }
    r
  })
  tab <- do.call(rbind,rows); valid <- is.finite(tab$p_value)
  tab$p_adjusted <- NA_real_; if(any(valid)) tab$p_adjusted[valid] <- stats::p.adjust(tab$p_value[valid],method=adjust,n=planned)
  tab$high_association <- is.finite(tab$cramers_v)&tab$cramers_v>=redundancy
  list(pairs=tab,redundancy=tab[tab$high_association,,drop=FALSE],metadata=list(scope=scope,groups=groups,planned=planned,
    successful=sum(valid),adjust=adjust,B=B,seed=seed,min_n=min_n,max_cells=max_cells,redundancy_threshold=redundancy,
    caution="Independent respondents; nominal association; missingness is pairwise. High association is not proof of redundant content. BH needs suitable dependence assumptions."))
}

.aff_validate_blocks <- function(d,groups) {
  if(!is.list(groups)||!length(groups)||is.null(names(groups))||anyNA(names(groups))||any(!nzchar(names(groups)))||anyDuplicated(names(groups))||
     any(!vapply(groups,function(g)is.character(g)&&length(g)>0L&&!anyNA(g),logical(1)))) .aff_abort("Groups must be nonempty named lists of variable names.")
  .aff_mca_names(d,unlist(groups,use.names=FALSE),"block")
  invisible(TRUE)
}
