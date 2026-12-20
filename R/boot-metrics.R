# Bootstrap of axis statistics, deliberately separate from rotated coordinate maps.
.aff_bm_rows <- function(cloud, labels, dimension, metric, value, sparse=FALSE,
                         threshold=NA_real_, role="active") {
  data.frame(cloud=cloud,point=labels,dimension=dimension,metric=metric,
    estimate=as.numeric(value),sparse=sparse,threshold=threshold,role=role,
    stringsAsFactors=FALSE,row.names=NULL)
}
.aff_bm_metrics <- function(f,k,sparse_prop,sparse_n,signs=rep(1,k)) {
  out <- list(); add <- function(...) {out[[length(out)+1L]] <<- .aff_bm_rows(...)}
  if(inherits(f,"agri_ca")) {
    for(cloud in c("row","col")) {
      o <- f[[cloud]]; labs <- rownames(o$principal)
      rare <- o$mass[labs]<sparse_prop | o$mass[labs]*f$n<sparse_n
      for(j in seq_len(k)) {
        add(cloud,labs,j,"contribution",o$contrib[,j],rare,1/length(labs))
        add(cloud,labs,j,"cos2",o$cos2[,j],rare)
      }
      add(cloud,labs,0L,"cos2_selected",rowSums(o$cos2[,seq_len(k),drop=FALSE]),rare)
    }
    total <- f$inertia_total
  } else {
    m <- .aff_mca_metrics(f,seq_len(k),sparse_prop,sparse_n,.975)
    for(j in seq_len(k)) {
      a <- m$categories[m$categories$dimension==j,,drop=FALSE]
      b <- m$variables[m$variables$dimension==j,,drop=FALSE]
      add("category",a$label,j,"contribution",a$contribution,a$sparse,
          ifelse(a$role=="active",1/sum(a$role=="active"),NA_real_),a$role)
      add("category",a$label,j,"cos2",a$cos2,a$sparse,role=a$role)
      add("category",a$label,j,"v_test",a$v_test*signs[j],a$sparse,role=a$role)
      add("variable",b$variable,j,"contribution",b$contribution,
          threshold=ifelse(b$role=="active",1/length(f$active),NA_real_),role=b$role)
      add("variable",b$variable,j,"eta2",b$eta2,role=b$role)
    }
    a <- m$categories[m$categories$dimension==1L,,drop=FALSE]
    add("category",a$label,0L,"cos2_selected",a$cos2_selected,a$sparse,role=a$role)
    total <- f$total_inertia
    if(f$method %in% c("indicator","Burt","adjusted")) {
      s <- mca_inertia(f)$spectrum
      for(nm in c("indicator","Burt","adjusted","indicator_percent","Burt_percent","Benzecri_percent","Greenacre_percent"))
        add("spectrum","all",s$dimension,nm,s[[nm]])
    }
  }
  add("spectrum","all",seq_along(f$eigen),"eigenvalue",f$eigen)
  add("spectrum","all",seq_along(f$eigen),"percent",f$percent[seq_along(f$eigen)])
  add("spectrum","all",0L,"total_inertia",total)
  do.call(rbind,out)
}
.aff_bm_plan <- function(n,strata,psu) {
  valid <- function(x) length(x)==n && !anyNA(x) && all(nzchar(as.character(x)))
  if(!is.null(strata)&&!valid(strata)) .aff_abort("`strata` must identify every fitted respondent in order, without missing values.")
  if(!is.null(psu)&&!valid(psu)) .aff_abort("`psu` must identify every fitted respondent in order, without missing values.")
  groups <- split(seq_len(n),if(is.null(strata)) rep("all",n) else as.character(strata))
  units <- lapply(groups,function(i) if(is.null(psu)) as.list(i) else split(i,as.character(psu[i])))
  if(any(lengths(units)<2L)) .aff_abort("Each stratum needs at least two independent sampling units.")
  list(units=units,scheme=if(!is.null(psu)) "cluster_within_strata" else if(!is.null(strata)) "rows_within_strata" else "iid_rows")
}
.aff_bm_indices <- function(plan) unlist(lapply(plan$units,function(u)
  unlist(u[sample.int(length(u),length(u),replace=TRUE)],use.names=FALSE)),use.names=FALSE)
# Probability of omission under the declared resampling mechanism, not a p-value.
.aff_bm_rare_risk <- function(ref,plan,sparse_prop,sparse_n) {
  if(inherits(ref,"agri_ca")) {
    tb <- ref$reference_table; n <- sum(tb); nr <- rowSums(tb); nc <- colSums(tb)
    if(plan$scheme=="multinomial") {pr <- exp(n*log1p(-nr/n)); pc <- exp(n*log1p(-nc/n))}
    if(plan$scheme=="poisson") {pr <- exp(-nr); pc <- exp(-nc)}
    if(plan$scheme=="rowsfixed") {pr <- rep(0,length(nr)); pc <- apply(tb,2,function(z) exp(sum(nr*log1p(-z/nr))))}
    if(plan$scheme=="columnsfixed") {pc <- rep(0,length(nc)); pr <- apply(tb,1,function(z) exp(sum(nc*log1p(-z/nc))))}
    count <- c(nr,nc)
    return(data.frame(cloud=rep(c("row","col"),c(length(nr),length(nc))),point=c(names(nr),names(nc)),role="active",n=unname(count),proportion=unname(count/n),sparse=unname(count<sparse_n|count/n<sparse_prop),absence_probability=unname(c(pr,pc)),row.names=NULL))
  }
  m <- ref$category_map; n <- nrow(ref$data)
  hits <- lapply(seq_len(nrow(m)),function(i) ref$data[[m$variable[i]]]==m$level[i])
  count <- vapply(hits,sum,numeric(1))
  probability <- vapply(hits,function(h) {
    prod(vapply(plan$units,function(u) mean(vapply(u,function(i) !any(h[i]),logical(1)))^length(u),numeric(1)))
  },numeric(1))
  data.frame(cloud="category",point=m$label,role=m$role,n=count,proportion=count/n,
    sparse=count<sparse_n|count/n<sparse_prop,absence_probability=probability,row.names=NULL)
}
# Adjacent gaps of the ordered spectrum. Zero gap is not a unique eigenaxis.
.aff_bm_ties <- function(eigen,k,gap_tol) {
  v <- c(eigen,0); v <- v[seq_len(max(k+1L,length(v)))]
  v[!is.finite(v)] <- 0
  g <- abs(diff(v))/pmax(abs(v[-length(v)]),abs(v[-1L]),.Machine$double.eps)
  (c(FALSE,g<=gap_tol)|c(g<=gap_tol,FALSE))[seq_len(k)]
}
.aff_bm_signs <- function(ref,f,k,gap_tol,min_alignment) {
  if(inherits(ref,"agri_ca")) {
    a <- rbind(sweep(ref$row$principal,1,sqrt(ref$row$mass),"*"),sweep(ref$col$principal,1,sqrt(ref$col$mass),"*"))
    b <- rbind(sweep(f$row$principal,1,sqrt(ref$row$mass),"*"),sweep(f$col$principal,1,sqrt(ref$col$mass),"*"))
  } else {
    w <- .aff_mca_reference_mass(ref)
    a <- sweep(ref$categories$coord,1,sqrt(w),"*"); b <- sweep(f$categories$coord,1,sqrt(w),"*")
  }
  a <- a[,seq_len(k),drop=FALSE]; b <- b[,seq_len(k),drop=FALSE]
  sim <- colSums(a*b)/sqrt(colSums(a^2)*colSums(b^2))
  unstable <- .aff_bm_ties(ref$eigen,k,gap_tol)|.aff_bm_ties(f$eigen,k,gap_tol)|!is.finite(sim)|abs(sim)<min_alignment
  list(sign=ifelse(unstable,NA_real_,ifelse(sim<0,-1,1)),similarity=abs(sim),unstable=unstable)
}
.aff_bm_draw <- function(stream,ref,k,plan,resampling,sparse_prop,sparse_n,gap_tol,min_alignment,key) {
  assign(".Random.seed",stream,envir=.GlobalEnv)
  .aff_ca_capture_draw(function() {
    if(inherits(ref,"agri_ca")) {
      tb <- .aff_ca_sample_table(ref$reference_table,resampling)
      if(any(rowSums(tb)==0)||any(colSums(tb)==0)) .aff_abort("Zero bootstrap margin.")
      f <- ca_fit(tb,nd=k,backend=ref$backend)
      if(f$nd_retained<k) .aff_abort("Bootstrap rank below requested dimension.")
    } else {
      idx <- .aff_bm_indices(plan); d <- ref$data[idx,,drop=FALSE]
      .aff_mca_boot_levels(d); f <- .aff_mca_refit(d,ref,k)
      if(f$geometry$retained_nd<k) .aff_abort("Bootstrap rank below requested dimension.")
    }
    align <- .aff_bm_signs(ref,f,k,gap_tol,min_alignment)
    m <- .aff_bm_metrics(f,k,sparse_prop,sparse_n,align$sign)
    if(!identical(m[c("cloud","point","dimension","metric","role")],key)) .aff_abort("Metric keys changed in bootstrap replicate.")
    list(value=m$estimate,similarity=align$similarity,unstable=align$unstable)
  })
}
.aff_bm_streams <- function(B,seed) {
  if(is.null(seed)) seed <- sample.int(.Machine$integer.max,1L)
  .aff_ca_with_seed(seed,function() {
    RNGkind("L'Ecuyer-CMRG", "Inversion", "Rejection"); set.seed(seed)
    s <- vector("list",B); s[[1L]] <- .Random.seed
    if(B>1L) for(i in 2:B) s[[i]] <- parallel::nextRNGStream(s[[i-1L]])
    s
  })
}
.aff_bm_execute <- function(streams,workers,...) {
  args <- list(...)
  if(workers==1L) return(.aff_ca_with_seed(0L,function() lapply(streams,function(s) do.call(.aff_bm_draw,c(list(s),args)))))
  cl <- parallel::makePSOCKcluster(workers); on.exit(parallel::stopCluster(cl),add=TRUE)
  v <- as.character(utils::packageVersion("agriFormFlow"))
  check <- parallel::clusterCall(cl,function(expected) {
    loadNamespace("agriFormFlow")
    identical(as.character(utils::packageVersion("agriFormFlow")),expected)
  },v)
  if(!all(unlist(check))) .aff_abort("Install the same agriFormFlow version on every PSOCK worker.")
  # Send a namespace function and its explicit arguments, not an enclosing socket object.
  do.call(parallel::parLapply,c(list(cl=cl,X=streams,fun=.aff_bm_draw),args))
}
.aff_bm_summarize <- function(ref,draws,ok,level,min_success,top_n) {
  B <- length(ok); required <- max(2L,ceiling(B*min_success)); alpha <- (1-level)/2
  finite <- is.finite(draws)&matrix(ok,nrow(draws),B,byrow=TRUE)
  ref$n_valid <- rowSums(finite); ref$valid_fraction <- ref$n_valid/B
  ref$mean <- ref$se <- ref$lower <- ref$upper <- ref$prob_above_reference <- NA_real_
  ref$rank_point <- ref$rank_median <- ref$rank_lower <- ref$rank_upper <- ref$prob_top_n <- NA_real_
  ref$rank_without_sparse <- ref$prob_top_n_without_sparse <- NA_real_
  ref$n_rank_valid <- ref$n_rank_without_sparse_valid <- NA_integer_
  for(i in seq_len(nrow(ref))) if(ref$n_valid[i]>=required && is.finite(ref$estimate[i])) {
    z <- draws[i,finite[i,]]; q <- stats::quantile(z,c(alpha,1-alpha),names=FALSE)
    ref$mean[i] <- mean(z); ref$se[i] <- stats::sd(z); ref$lower[i] <- q[1]; ref$upper[i] <- q[2]
    if(is.finite(ref$threshold[i])) ref$prob_above_reference[i] <- mean(z>ref$threshold[i])
  }
  ids <- which(ref$metric=="contribution"&ref$role=="active"&is.finite(ref$estimate))
  groups <- split(ids,interaction(ref$cloud[ids],ref$dimension[ids],drop=TRUE))
  for(ii in groups) {
    # Require the entire fixed ranking universe to be observed in a replicate.
    valid <- ok & colSums(finite[ii,,drop=FALSE])==length(ii)
    ref$n_rank_valid[ii] <- sum(valid)
    ref$rank_point[ii] <- rank(-ref$estimate[ii],ties.method="average")
    if(sum(valid)>=required) {
      r <- vapply(which(valid),function(j) rank(-draws[ii,j],ties.method="average"),numeric(length(ii)))
      r <- matrix(r,nrow=length(ii)); ref$rank_median[ii] <- apply(r,1,stats::median)
      ref$rank_lower[ii] <- apply(r,1,stats::quantile,probs=alpha,names=FALSE)
      ref$rank_upper[ii] <- apply(r,1,stats::quantile,probs=1-alpha,names=FALSE)
      ref$prob_top_n[ii] <- rowMeans(r<=top_n)
    }
    jj <- ii[!ref$sparse[ii]]
    if(length(jj)) {
      ref$rank_without_sparse[jj] <- rank(-ref$estimate[jj],ties.method="average")
      valid2 <- ok & colSums(finite[jj,,drop=FALSE])==length(jj)
      ref$n_rank_without_sparse_valid[jj] <- sum(valid2)
      if(sum(valid2)>=required) {
        r <- vapply(which(valid2),function(j) rank(-draws[jj,j],ties.method="average"),numeric(length(jj)))
        ref$prob_top_n_without_sparse[jj] <- rowMeans(matrix(r,nrow=length(jj))<=top_n)
      }
    }
  }
  ref
}

#' Bootstrap uncertainty of correspondence-analysis metrics
#' @param x Current ordinary count CA or unweighted non-JCA MCA fit.
#' @param B Number of total refits, at least two.
#' @param nd Number of retained axes to summarize, or NULL for all retained axes.
#' @param conf_level Percentile interval level.
#' @param seed Nonnegative integer, or NULL to consume a random seed from the caller.
#' @param workers Number of PSOCK workers; one executes sequentially. Parallel use
#'  requires the installed package.
#' @param resampling CA count-table scheme, or NULL for multinomial. Not used for MCA.
#' @param strata,psu Optional vectors in fitted MCA row order, declaring independent
#'  strata and primary sampling units. Not allowed for CA or attached survey designs.
#' @param min_success Minimum fraction of all requested draws required per summary.
#' @param top_n Descriptive ranking cutoff, using average ranks for ties.
#' @param sparse_prop,sparse_n Reference rarity thresholds (proportion and count).
#' @param gap_tol Relative adjacent eigenvalue gap at or below which signed axes are
#'  ambiguous.
#' @param min_alignment Minimum absolute weighted axis cosine for signed v-tests.
#' @param keep_draws Retain the metric-by-replicate matrix.
#' @return An `agri_boot_metrics` object containing point estimates, percentile
#'  summaries, ranking frequencies, axis diagnostics, omission risks and replicate
#'  logs.
#' @details Only total refits estimate uncertainty in eigenvalues and contributions.
#' Axis statistics refer to ordered eigenaxes, not Procrustes-rotated coordinates.
#' Signed v-tests are withheld on ambiguous axes. Percentiles and ranking frequencies
#' condition on valid draws and are not calibrated confidence or posterior probabilities.
#' Stratum/cluster resampling is an unweighted with-replacement approximation for
#' independent units, not a survey-weight variance estimator. Attached designs and
#' unequal weights are rejected. Excluding rare categories from rankings does not refit
#' the geometry. Individual MCA identities cannot be tracked in row bootstrap.
#' @examples
#' fit <- ca_fit(matrix(c(30, 10, 12, 28), 2), backend = "native")
#' b <- form_boot_metrics(fit, B = 19, nd = 1, seed = 7)
#' b$summary
#' @export
form_boot_metrics <- function(x,B=999,nd=NULL,conf_level=.95,seed=123,workers=1L,
                              resampling=NULL,strata=NULL,psu=NULL,min_success=.8,top_n=10L,
                              sparse_prop=.01,sparse_n=5L,gap_tol=.05,min_alignment=.5,keep_draws=FALSE) {
  B <- .aff_ca_resample_int(B,"B",2L); workers <- .aff_ca_resample_int(workers,"workers")
  if(workers>B) .aff_abort("`workers` cannot exceed B.")
  top_n <- .aff_ca_resample_int(top_n,"top_n"); sparse_n <- .aff_ca_resample_int(sparse_n,"sparse_n",0L)
  .aff_ca_seed(seed); .aff_ca_probability(conf_level,"conf_level")
  for(nm in c("min_success","sparse_prop","gap_tol","min_alignment")) .aff_ca_probability(get(nm),nm,open=FALSE)
  if(min_success<=0) .aff_abort("`min_success` must be positive.")
  if(!is.logical(keep_draws)||length(keep_draws)!=1L||is.na(keep_draws)) .aff_abort("`keep_draws` must be TRUE or FALSE.")
  if(inherits(x,"agri_ca")) {
    if(!is.null(strata)||!is.null(psu)) .aff_abort("Count tables cannot recover respondent sampling units.")
    tab <- .aff_ca_resampling_table(x)
    if(is.null(x$nd_retained)||is.null(x$reference_table)) .aff_abort("Refit legacy CA before metric bootstrap.")
    k <- .aff_ca_resample_int(nd %||% x$nd_retained,"nd")
    if(k>x$nd_retained) .aff_abort("Requested axes exceed the fitted positive dimensions.")
    ref <- x
    resampling <- match.arg(resampling %||% "multinomial",c("multinomial","poisson","rowsfixed","columnsfixed"))
    plan <- list(scheme=resampling)
  } else if(inherits(x,"agri_mca")) {
    if(!is.null(resampling)) .aff_abort("`resampling` is only for CA count tables.")
    r <- .aff_mca_resample_ref(x,NULL,x$method,nd); k <- r$k
    if(!r$ref$method %in% c("indicator","Burt","adjusted","specific")) .aff_abort("Metric bootstrap is not available for this MCA variant.")
    ref <- r$ref
    plan <- .aff_bm_plan(nrow(ref$data),strata,psu)
  } else .aff_abort("Supply a current agri_ca or agri_mca fit.")
  point <- .aff_bm_metrics(ref,k,sparse_prop,sparse_n)
  key <- point[c("cloud","point","dimension","metric","role")]
  if(anyDuplicated(key)) .aff_abort("Duplicate metric keys.")
  streams <- .aff_bm_streams(B,seed)
  results <- .aff_bm_execute(streams,workers,ref=ref,k=k,plan=plan,resampling=resampling,
    sparse_prop=sparse_prop,sparse_n=sparse_n,gap_tol=gap_tol,min_alignment=min_alignment,key=key)
  draws <- matrix(NA_real_,nrow(point),B); sim <- matrix(NA_real_,k,B); unstable <- matrix(NA,k,B)
  ok <- vapply(results,function(z)!is.null(z$value),logical(1))
  for(i in which(ok)) {draws[,i] <- results[[i]]$value$value; sim[,i] <- results[[i]]$value$similarity; unstable[,i] <- results[[i]]$value$unstable}
  # Signed reference values are not uniquely interpretable when eigenaxes are tied.
  tied <- .aff_bm_ties(ref$eigen,k,gap_tol)
  point$estimate[point$metric=="v_test" & point$dimension %in% which(tied)] <- NA_real_
  summary <- .aff_bm_summarize(point,draws,ok,conf_level,min_success,top_n)
  if(!all(ok)) .aff_warn("Metric bootstrap has failed draws; inspect replicate_log. Summaries condition on valid draws.")
  if(sum(ok)<max(2L,ceiling(B*min_success))) .aff_warn("Insufficient successful draws; uncertainty summaries withheld.")
  rate <- function(z) if(any(is.finite(z))) mean(z,na.rm=TRUE) else NA_real_
  axes <- data.frame(dimension=seq_len(k),reference_near_tie=tied,
    mean_abs_alignment=apply(sim,1,rate),ambiguous_fraction=apply(unstable,1,rate))
  structure(list(summary=summary,axis_diagnostics=axes,rare_risk=.aff_bm_rare_risk(ref,plan,sparse_prop,sparse_n),
    replicate_log=data.frame(replicate=seq_len(B),success=ok,
      error=vapply(results,`[[`,character(1),"error"),warning=vapply(results,`[[`,character(1),"warning")),
    draws=if(keep_draws) draws else NULL,reference=ref,B=B,successful=sum(ok),failed=sum(!ok),
    adequate=sum(ok)>=max(2L,ceiling(B*min_success)),conf_level=conf_level,seed=seed,workers=workers,
    metadata=list(scheme=plan$scheme,units_per_stratum=if(!is.null(plan$units)) lengths(plan$units) else NULL,
      nd=k,top_n=top_n,min_success=min_success,sparse_prop=sparse_prop,sparse_n=sparse_n,gap_tol=gap_tol,
      min_alignment=min_alignment,rng="L'Ecuyer-CMRG per replicate",type="total",design_inference=FALSE,
      interval="conditional percentile",axis="ordered eigenaxes; near ties weaken axis-specific interpretation",
      rarity="fixed reference ranking filter, not geometry refit")),class="agri_boot_metrics")
}

#' @export
print.agri_boot_metrics <- function(x,...) {
  cat("Correspondence metric bootstrap\n",x$successful,"/",x$B,"successful total refits\n",sep="")
  print(x$axis_diagnostics); invisible(x)
}
