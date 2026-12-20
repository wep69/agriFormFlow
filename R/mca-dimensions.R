# Full ordinary indicator spectrum, used only for diagnostic comparison.
.aff_indicator_spectrum <- function(d,storage="auto",max_mb=512) {
  n <- nrow(d); Q <- ncol(d); J <- sum(vapply(d,nlevels,integer(1)))
  if(storage=="auto") storage <- if(as.double(n)*J>1e6 && requireNamespace("Matrix",quietly=TRUE)) "sparse" else "dense"
  m <- min(n,J); nnz <- as.double(n)*Q
  # Exact full spectrum: Gram matrix remains dense; use the smaller side.
  bytes <- if(storage=="sparse") 8*8*as.double(m)^2+3*(12*nnz+4*(J+1))+16*nnz else 8*5*as.double(n)*J+16*nnz+8*8*as.double(m)^2
  .aff_memory_budget(max_mb,bytes)
  z <- .aff_indicator_build(d,.aff_mca_category_map(d,names(d),NULL),storage,max_mb)
  Z <- z$matrix; p <- z$counts/n
  if(any(!is.finite(p)|p<=0) || Q<2L) .aff_abort("Invalid ordinary indicator geometry.")
  k <- min(n-1L,J-Q)
  if(storage=="dense") {
    S <- sweep(sweep(Z,2,p,"-"),2,sqrt(n*Q*p),"/")
    raw <- svd(S,nu=0,nv=0)$d[seq_len(k)]^2
  } else {
    if(J<=n) {
      G <- as.matrix(Matrix::crossprod(Z))/(n*Q*outer(sqrt(p),sqrt(p)))-tcrossprod(sqrt(p))/Q
    } else {
      W <- Z %*% Matrix::Diagonal(x=1/sqrt(p))
      G <- as.matrix(Matrix::tcrossprod(W))/(n*Q)-1/n
    }
    ev <- eigen(G,symmetric=TRUE,only.values=TRUE)$values
    if(min(ev)< -1e-9) .aff_abort("Gram spectrum has negative eigenvalues beyond tolerance.")
    raw <- pmax(0,ev[seq_len(k)])
  }
  raw[raw<max(raw)*1e-12] <- 0
  list(eigen=raw,Q=Q,J=J,storage=storage,estimated_work_bytes=bytes)
}

#' Full ordinary MCA spectrum and adjusted inertia
#' @param x An ordinary indicator, Burt or adjusted `agri_mca` fit, without passive
#'  categories or weights.
#' @param target Descriptive cumulative percentage target, strictly above zero and at
#'  most 100.
#' @param storage Indicator spectrum storage: auto, dense or sparse.
#' @param max_mb Estimated memory budget in MiB.
#' @return A list with class `agri_mca_inertia`, compatible with `interpret()`. A list
#'  with full spectrum table, denominators and descriptive dimension criteria.
#' @details Uses the active indicator geometry independently of the number of retained
#'  axes.
#' Corrections are not applied to JCA, specific MCA or ordered MCA. Greenacre percentages
#' need not sum to 100. Undefined percentages are NA. Criteria are descriptive, not tests.
#' @references Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed. CRC Press.
#' @export
#' @examples
#' data(soil_practices)
#' fit <- mca_fit(soil_practices,
#'                active = c("soil_testing", "fertilizer_plan", "liming",
#'                           "cover_crop", "no_till"),
#'                method = "indicator")
#' # Example 1: full spectrum and adjusted inertia
#' mca_inertia(fit)
#' # Example 2: descriptive cumulative target
#' mca_inertia(fit, target = 60)
#' # Example 3: sparse storage route
#' mca_inertia(fit, storage = "sparse")
#' @seealso Worked usage in \code{vignette("v08-advanced-mca")} ,
#'  \code{vignette("v09-mixed-data")}. Follow the prerequisites and inspect the
#'  diagnostics; some chunks require optional packages or prior chunks.
mca_inertia <- function(x,target=80,storage=c("auto","dense","sparse"),max_mb=512) {
  storage <- match.arg(storage)
  if(!inherits(x,"agri_mca") || !x$method %in% c("indicator","Burt","adjusted") ||
     length(x$passive) || !is.null(x$row_weights)) .aff_abort("Ordinary unweighted indicator, Burt or adjusted MCA is required; no correction for this geometry.")
  if(!is.numeric(target)||length(target)!=1L||!is.finite(target)||target<=0||target>100) .aff_abort("`target` must be in (0,100].")
  d <- .aff_mca_data(x$data,x$active); s <- .aff_indicator_spectrum(d,storage,max_mb)
  l <- s$eigen; Q <- s$Q; J <- s$J; threshold <- 1/Q
  # Numerical tolerance is dimensionless on the ordinary indicator scale.
  tol <- 1e-12; above <- l>threshold+tol
  adj <- ifelse(above,(Q/(Q-1)*(l-threshold))^2,0)
  den <- c(indicator=(J-Q)/Q,Burt=sum(l^2),Benzecri=sum(adj),Greenacre=Q/(Q-1)*(sum(l^2)-(J-Q)/Q^2))
  if(den[["Greenacre"]]< -tol) .aff_abort("Negative Greenacre denominator beyond numerical tolerance.")
  if(abs(den[["Greenacre"]])<=tol) den[["Greenacre"]] <- 0
  pct <- function(z,t) if(t>tol) 100*z/t else rep(NA_real_,length(z))
  tab <- data.frame(dimension=seq_along(l),retained=seq_along(l)<=ncol(x$categories$coord),
    indicator=l,Burt=l^2,adjusted=adj,above_average=above,
    indicator_percent=pct(l,den[["indicator"]]),Burt_percent=pct(l^2,den[["Burt"]]),
    Benzecri_percent=pct(adj,den[["Benzecri"]]),Greenacre_percent=pct(adj,den[["Greenacre"]]))
  cols <- c("indicator_percent","Burt_percent","Benzecri_percent","Greenacre_percent")
  for(nm in cols) tab[[sub("_percent$","_cumulative",nm)]] <- cumsum(tab[[nm]])
  first <- function(v) {i <- which(cumsum(v)>=target-1e-9); if(length(i)) i[1L] else NA_integer_}
  criteria <- data.frame(criterion=c("positive_rank","above_1_over_Q",paste0(sub("_percent$","",cols),"_target")),
    dimensions=c(sum(l>0),sum(above),vapply(tab[cols],first,integer(1))),stringsAsFactors=FALSE)
  structure(list(spectrum=tab,denominators=den,criteria=criteria,Q=Q,J=J,target=target,threshold=threshold,
    fitted_method=x$method,storage=s$storage,estimated_work_bytes=s$estimated_work_bytes,source="full active indicator spectrum",caution="Descriptive criteria only; compare permutation, stability and substantive meaning. Corrections do not alter the fitted coordinates."),class=c("agri_mca_inertia","list"))
}

#' Descriptive arch diagnostic for correspondence maps
#' @param x An `agri_ca` or `agri_mca` fit with two retained dimensions.
#' @param cloud Point cloud: categories or individuals for MCA; rows or columns for CA.
#' @param axes Two distinct retained axis indices.
#' @return A list with class `agri_form_arch`, compatible with `interpret()`. A list of
#'  weighted linear and quadratic R squared, incremental R squared, and fitted points.
#' @details Active points only, weighted by masses (CA or MCA categories) or descriptive
#'  respondent weights.
#' No p-values, automatic detrending or claim of unidimensionality. At least five
#'  distinct first-axis values are required.
#' @export
#' @examples
#' data(soil_practices)
#' fit <- mca_fit(soil_practices,
#'                active = c("soil_testing", "fertilizer_plan", "liming",
#'                           "cover_crop", "no_till"))
#' # Example 1: arch diagnostic for MCA categories
#' form_arch(fit, cloud = "categories")
#' # Example 2: arch diagnostic for MCA individuals
#' form_arch(fit, cloud = "individuals")
#' # Example 3: arch diagnostic on a CA map
#' tab <- matrix(c(20, 12, 6, 3, 2, 1, 4, 10, 14, 8, 3, 2,
#'                 1, 3, 7, 12, 16, 9), nrow = 6,
#'               dimnames = list(paste0("region", 1:6),
#'                               c("never", "occasional", "regular")))
#' form_arch(ca_fit(tab))
#' @seealso Worked usage in \code{vignette("v08-advanced-mca")} ,
#'  \code{vignette("v13-reporting-interface")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_arch <- function(x,cloud=NULL,axes=c(1L,2L)) {
  if(!is.numeric(axes)||length(axes)!=2L||any(!is.finite(axes))||any(axes<1|axes!=floor(axes))||anyDuplicated(axes)) .aff_abort("`axes` must specify two distinct positive integers.")
  if(inherits(x,"agri_ca")) {
    cloud <- match.arg(cloud %||% "rows",c("rows","columns"))
    if(isTRUE(x$is_subset)) .aff_abort("Arch diagnostic for subset CA is not validated.")
    o <- if(cloud=="rows") x$row else x$col
    z <- o$principal; w <- o$mass; keep <- rownames(z) %in% x$active[[if(cloud=="rows") "rows" else "cols"]]
  } else if(inherits(x,"agri_mca")) {
    if(x$method=="JCA" || is.null(x$category_map)) .aff_abort("Arch diagnostic is not available for JCA or legacy MCA fits.")
    cloud <- match.arg(cloud %||% "categories",c("categories","individuals"))
    w0 <- x$row_weights %||% rep(1,nrow(x$data)); w0 <- w0/sum(w0)
    if(cloud=="categories") {
      z <- x$categories$coord; m <- x$category_map; i <- match(rownames(z),m$coordinate_label)
      if(anyNA(i)) .aff_abort("Category map mismatch.")
      keep <- m$role[i]=="active"
      w <- vapply(i,function(j)sum(w0[x$data[[m$variable[j]]]==m$level[j]]),numeric(1))
    } else {z <- x$individuals$coord; w <- w0; keep <- rep(TRUE,nrow(z))}
  } else .aff_abort("A current CA or MCA fit is required.")
  if(max(axes)>ncol(z)) .aff_abort("Requested axes are not retained.")
  z <- z[keep,axes,drop=FALSE]; w <- w[keep]; w <- w/sum(w)
  if(nrow(z)<5L||length(w)!=nrow(z)||any(!is.finite(z))||any(!is.finite(w)|w<=0)||length(unique(signif(z[,1],10)))<5L) .aff_abort("Arch diagnostic requires finite points, positive masses and five distinct first-axis values.")
  a <- z[,1]; b <- z[,2]; a0 <- a-sum(w*a); sd0 <- sqrt(sum(w*a0^2)); a0 <- a0/sd0
  sst <- sum(w*(b-sum(w*b))^2)
  if(!is.finite(sst)||sst<=0) .aff_abort("Second-axis variation is zero.")
  l <- stats::lm(b~a0,weights=w); q <- stats::lm(b~a0+I(a0^2),weights=w)
  r <- function(f) 1-sum(w*stats::residuals(f)^2)/sst
  structure(list(cloud=cloud,axes=axes,linear_r2=r(l),quadratic_r2=r(q),delta_r2=r(q)-r(l),
    quadratic_coefficient=unname(stats::coef(q)[3]),points=data.frame(label=rownames(z),axis1=a,axis2=b,weight=w,fitted=stats::fitted(q)),
    caution="Exploratory curvature only; dependent map points preclude ordinary regression inference. Check ordered levels, rare points and stability; do not automatically detrend."),class=c("agri_form_arch","list"))
}

#' Categorical PCA by optimal scaling
#' @param data Data frame or `agri_form_data`.
#' @param active Active variable names; defaults to categorical variables.
#' @param nd Positive number of dimensions.
#' @param itmax Positive maximum iterations.
#' @param eps Positive convergence tolerance.
#' @return A list with class `agri_form_catpca`, compatible with `interpret()`. A list
#'  preserving the Gifi PRINCALS fit, variable scales, scores and iteration
#'  diagnostics.
#' @details Ordered factors are ordinal, unordered factors are nominal, and explicitly
#'  selected numeric variables are metric. Missing values, passive categories and
#'  survey designs are rejected. This is CATPCA, not ordered MCA. No automatic method
#'  fallback.
#' @export
#' @examples
#' set.seed(42)
#' z <- rnorm(120)
#' d <- data.frame(
#'   a = ordered(cut(z + rnorm(120, sd = 0.6), 3)),
#'   b = ordered(cut(z + rnorm(120, sd = 0.6), 3)),
#'   c = ordered(cut(z + rnorm(120, sd = 0.8), 4)),
#'   e = ordered(cut(rnorm(120), 3)))
#' # Example 1: categorical PCA by optimal scaling
#' fit <- form_catpca(d, nd = 2)
#' fit
#' # Example 2: category quantifications
#' fit$quantifications
#' # Example 3: one-dimensional solution
#' form_catpca(d, nd = 1)
#' @seealso Worked usage in \code{vignette("v08-advanced-mca")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_catpca <- function(data,active=NULL,nd=2,itmax=1000,eps=1e-6) {
  x <- .aff_form(data); d <- x$data; nd <- .aff_mca_nd(nd); itmax <- .aff_mca_nd(itmax)
  if(!is.numeric(eps)||length(eps)!=1L||!is.finite(eps)||eps<=0) .aff_abort("`eps` must be positive and finite.")
  active <- .aff_mca_names(d,active %||% names(d)[vapply(d,.aff_is_cat,logical(1))],"active")
  if(length(active)<2L||nrow(d)<3L||nd>min(nrow(d)-1L,length(active))) .aff_abort("CATPCA requires at least two active variables and a valid dimension count.")
  .aff_mca_design_guard(x)
  if(any(vapply(x$passive_categories %||% character(),function(z)any(startsWith(z,paste0(active,":"))),logical(1)))) .aff_abort("CATPCA does not support passive categories.")
  if(any(!is.na(.aff_missing_map(x)[,active,drop=FALSE]))) .aff_abort("CATPCA block contains protected semantic missingness.")
  dd <- d[active]; scales <- stats::setNames(character(length(active)),active)
  for(v in active) {
    a <- dd[[v]]
    if(anyNA(a)) .aff_abort("Resolve missingness explicitly before CATPCA.")
    if(is.ordered(a)) scales[v] <- "ordinal"
    else if(.aff_is_cat(a)) {scales[v] <- "nominal"; if(!is.factor(a)) a <- factor(a)}
    else if(is.numeric(a)&&all(is.finite(a))) scales[v] <- "metric"
    else .aff_abort("Unsupported CATPCA variable: ",v)
    if(length(unique(a))<2L || (is.factor(a)&&any(table(a)==0))) .aff_abort("Constant variable or unused levels: ",v)
    dd[[v]] <- a
  }
  .aff_require("Gifi","categorical PCA")
  fit <- tryCatch(Gifi::princals(dd,ndim=nd,levels=unname(scales),itmax=itmax,eps=eps),error=function(e).aff_abort("CATPCA backend failed: ",conditionMessage(e),". No fallback was used."))
  z <- as.matrix(fit$objectscores)
  if(!identical(dim(z),c(nrow(dd),nd))||any(!is.finite(z))) .aff_abort("CATPCA backend returned incompatible scores.")
  rownames(z) <- rownames(dd)
  if(length(fit$ntel)!=1L||!is.finite(fit$ntel)) .aff_abort("CATPCA backend returned invalid iteration diagnostics.")
  if(fit$ntel>=itmax) .aff_warn("CATPCA reached the iteration limit; inspect the fit before interpretation.")
  structure(list(method="CATPCA",engine="Gifi::princals",engine_version=as.character(utils::packageVersion("Gifi")),
    active=active,scales=scales,individuals=list(coord=z),quantifications=fit$quantifications,
    transformed_eigen=fit$evals,discrimination=fit$dmeasures,iterations=fit$ntel,loss=fit$f,
    iteration_limit_reached=fit$ntel>=itmax,backend_fit=fit,design_inference=FALSE),class=c("agri_form_catpca","list"))
}
