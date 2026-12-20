# Nominal local-independence mixtures; poLCA fits the likelihood.
.aff_lca_prepare <- function(data,items,covariates,missing) {
  if(inherits(data,'agri_form_design') || (inherits(data,'agri_form_data')&&!is.null(data$design))) .aff_abort('Complex survey LCA is not supported.')
  d <- .aff_quality_data(data); .aff_quality_columns(d,items,'LCA indicators')
  if(length(items)<3L) .aff_abort('At least three categorical indicators are required.')
  if(!is.character(covariates)||anyNA(covariates)||anyDuplicated(covariates)||any(covariates%in%items)||!all(covariates%in%names(d))) .aff_abort('Invalid LCA covariates.')
  if(!all(vapply(d[items],.aff_is_cat,logical(1)))) .aff_abort('Indicators must be factors, characters or logical; explicitly recode numeric categories.')
  z <- d[c(items,covariates)]; ok <- stats::complete.cases(z)
  if(missing=='error'&&any(!ok)) .aff_abort('Missing or protected responses: resolve them or explicitly select missing="complete".')
  z <- z[ok,,drop=FALSE]; if(nrow(z)<4L) .aff_abort('Too few complete respondents.')
  lev <- lapply(z[items],function(v) if(is.factor(v)) base::levels(v) else sort(unique(as.character(v))))
  for(j in items) {
    z[[j]] <- match(as.character(z[[j]]),lev[[j]])
    if(length(lev[[j]])<2L||any(tabulate(z[[j]],nbins=length(lev[[j]]))==0L)) .aff_abort('Constant or unobserved declared category in ',j)
  }
  for(j in covariates) {
    v <- z[[j]]
    if(.aff_is_cat(v)) v <- droplevels(factor(v)) else if(!is.numeric(v)||any(!is.finite(v))) .aff_abort('Invalid covariate: ',j)
    if(length(unique(v))<2L) .aff_abort('Constant covariate: ',j)
    z[[j]] <- v
  }
  safe <- c(paste0('item',seq_along(items)),if(length(covariates))paste0('cov',seq_along(covariates)))
  names(z) <- safe; rownames(z) <- NULL
  list(z=z,levels=lev,items=items,covariates=covariates,positions=which(ok),n_total=nrow(d),missing=missing)
}
.aff_lca_formula <- function(p,q) stats::as.formula(paste0('cbind(',paste0('item',seq_len(p),collapse=','),') ~ ',if(q)paste0('cov',seq_len(q),collapse='+') else '1'),env=baseenv())
.aff_lca_entropy <- function(post) {
  k <- ncol(post); h <- -sum(post[post>0]*log(post[post>0]))
  if(k==1L) NA_real_ else 1-h/(nrow(post)*log(k))
}
.aff_lca_profile <- function(probs,lev) do.call(rbind,lapply(seq_along(lev),function(j) {
  P <- probs[[j]]; data.frame(item=names(lev)[j],category=rep(lev[[j]],each=nrow(P)),class=rep(seq_len(nrow(P)),ncol(P)),probability=as.vector(P),row.names=NULL)
}))
.aff_lca_check_engine <- function(f,a,k,maxiter,q,ncoef) {
  n <- nrow(a$z); post <- as.matrix(f$posterior); probs <- f$probs
  if(!is.finite(f$llik)||!identical(dim(post),c(n,k))||any(!is.finite(post))||any(post<0)||max(abs(rowSums(post)-1))>1e-6||length(probs)!=length(a$items)) .aff_abort('Invalid likelihood or posterior probabilities returned by poLCA.')
  for(j in seq_along(probs)) if(!identical(dim(probs[[j]]),c(k,length(a$levels[[j]])))||any(!is.finite(probs[[j]]))||any(probs[[j]]<0)||max(abs(rowSums(probs[[j]])-1))>1e-6) .aff_abort('Invalid class-conditional probability matrix.')
  # Without a concomitant model (q=0, which includes the forced k=1 baseline)
  # poLCA returns a scalar NA coeff/coeff.se: there are no estimable
  # coefficients to check. Require that sentinel so an engine contract change
  # is not silently accepted; with covariates require the full finite matrix.
  if(q==0L) {
    if(!(is.null(f$coeff)||(length(f$coeff)==1L&&is.na(f$coeff)))) .aff_abort('Unexpected concomitant coefficients without covariates.')
  } else if(!is.matrix(f$coeff)||!identical(dim(f$coeff),c(ncoef,k-1L))||any(!is.finite(f$coeff))) .aff_abort('Nonfinite concomitant coefficients.')
  if(length(f$numiter)!=1L||!is.finite(f$numiter)) .aff_abort('No iteration count returned.')
  isTRUE(k==1L||f$numiter<maxiter-1L)
}
.aff_lca_fit <- function(a,k,nrep,maxiter,tol,calc_se,start_tol) {
  p <- length(a$items); q <- if(k==1L)0L else length(a$covariates); n <- nrow(a$z)
  fml <- .aff_lca_formula(p,q)
  rhs <- if(q) stats::reformulate(paste0('cov',seq_len(q))) else stats::as.formula('~1')
  X <- stats::model.matrix(rhs,a$z); if(qr(X)$rank<ncol(X)) .aff_abort('Rank deficient concomitant-variable design.')
  npar <- as.double(k)*sum(lengths(a$levels)-1L)+(as.double(k)-1)*ncol(X)
  if(npar>=n) .aff_abort('Number of parameters is not below complete sample size (conservative computational safeguard, not a sample-size recommendation).')
  if(q==0L&&log(npar+1)>sum(log(lengths(a$levels)))+1e-10) .aff_abort('Parameter count exceeds available manifest degrees of freedom.')
  nr <- if(k==1L)1L else nrep
  logs <- vector('list',nr); best <- NULL; bestll <- -Inf
  for(i in seq_len(nr)) {
    cap <- .aff_ca_capture_draw(function() {
      invisible(utils::capture.output(f <- poLCA::poLCA(fml,a$z,nclass=k,nrep=1L,maxiter=maxiter,tol=tol,na.rm=TRUE,verbose=FALSE,graphs=FALSE,calc.se=calc_se)))
      cv <- .aff_lca_check_engine(f,a,k,maxiter,q,ncol(X))
      list(f=f,converged=cv)
    })
    v <- cap$value; ll <- if(is.null(v)) NA_real_ else v$f$llik
    conv <- !is.null(v)&&isTRUE(v$converged)
    logs[[i]] <- data.frame(start=i,converged=conv,logLik=ll,iterations=if(is.null(v))NA_integer_ else as.integer(v$f$numiter),engine_restart=if(is.null(v))NA else isTRUE(v$f$eflag),error=cap$error,warning=cap$warning)
    if(conv&&ll>bestll) {best <- v$f;bestll <- ll}
  }
  log <- do.call(rbind,logs)
  if(is.null(best)) return(list(fit=NULL,starts=log))
  f <- best; if(length(f$npar)!=1L||!is.finite(f$npar)||f$npar!=npar) .aff_abort('Unexpected engine parameter count.'); post <- as.matrix(f$posterior); colnames(post) <- paste0('class',seq_len(k)); rownames(post) <- NULL
  modal <- max.col(post,ties.method='first'); maxp <- apply(post,1,max)
  classes <- data.frame(class=seq_len(k),proportion=colMeans(post),modal_n=tabulate(modal,nbins=k),mean_assigned_probability=vapply(seq_len(k),function(j) if(any(modal==j))mean(post[modal==j,j])else NA_real_,numeric(1)))
  fits <- data.frame(k=k,n=n,npar=as.integer(f$npar),logLik=f$llik,AIC=f$aic,BIC=f$bic,SABIC=-2*f$llik+log((n+2)/24)*f$npar,entropy=.aff_lca_entropy(post),mean_max_posterior=mean(maxp),smallest_proportion=min(classes$proportion),best_repeated=sum(log$converged & abs(log$logLik-bestll)<=start_tol,na.rm=TRUE),converged_starts=sum(log$converged),higher_unconverged=any(!log$converged & log$logLik>bestll+start_tol,na.rm=TRUE),boundary_probabilities=sum(vapply(f$probs,function(v)sum(v<1e-6|v>1-1e-6),integer(1))))
  pars <- if(q&& !is.null(f$coeff)) {b<-as.matrix(f$coeff); se<-as.matrix(f$coeff.se); if(!identical(dim(b),dim(se)))se<-matrix(NA_real_,nrow(b),ncol(b)); data.frame(term=rep(rownames(b)%||%paste0('term',seq_len(nrow(b))),ncol(b)),class=rep(seq_len(ncol(b))+1L,each=nrow(b)),estimate=as.vector(b),se=as.vector(se))} else NULL
  if(!is.null(pars)) {
    original_terms <- pars$term; mapped <- rep(FALSE,nrow(pars)); for(j in rev(seq_along(a$covariates))) { prefix <- paste0('cov',j); hit <- !mapped & startsWith(original_terms,prefix); pars$term[hit] <- paste0(a$covariates[j],substring(original_terms[hit],nchar(prefix)+1L)); mapped[hit] <- TRUE }
  }
  counts <- do.call(rbind,lapply(seq_len(p),function(j) data.frame(item=a$items[j],category=a$levels[[j]],n=tabulate(a$z[[j]],nbins=length(a$levels[[j]])))))
  list(fit=structure(list(backend_fit=f,criteria=fits,profiles=.aff_lca_profile(f$probs,a$levels),classes=classes,posterior=post,classification=data.frame(position=a$positions,class=modal,max_probability=maxp,uncertainty=1-maxp),coefficients=pars,categories=counts,starts=log,prepared=a,metadata=list(engine='poLCA',engine_version=as.character(utils::packageVersion('poLCA')),k=k,n_total=a$n_total,n_complete=n,nrep=nrep,maxiter=maxiter,tol=tol,start_tol=start_tol,calc_se=calc_se,missing=a$missing,covariates=a$covariates,nominal=TRUE)),class='agri_form_lca'),starts=log)
}

#' Fit nominal latent class or latent class regression models
#' @param data Data frame or metadata-aware form; independent unweighted respondents.
#' @param items Distinct categorical indicators (numeric codes must be explicitly
#'  converted to factors).
#' @param k Number of classes.
#' @param covariates Optional distinct concomitant variable names.
#' @param nrep Number of independent engine starts (one for k=1).
#' @param maxiter Maximum iterations per engine attempt.
#' @param tol Engine likelihood tolerance.
#' @param calc_se Request engine standard errors; engine may require them for regression.
#' @param start_tol Absolute log likelihood tolerance for repeated best solution.
#' @param missing Error on incomplete rows or explicitly use complete cases.
#' @param seed Local random seed.
#' @return An agri_form_lca object with fit criteria, conditional probabilities,
#'  posterior probabilities, classification and start log.
#' @details Indicators are modeled nominally. No automatic class-count selection, causal
#'  interpretation, or proof of identification. Failed starts are retained; the best
#'  converged solution is used. A higher unconverged likelihood is flagged. k=1 is an
#'  intercept-only independence baseline, even with covariates declared.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
#' probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
#' d <- as.data.frame(lapply(1:5, function(j) {
#'   factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
#'                   probs[[2]][j] * (class == 2), "yes", "no"),
#'          levels = c("no", "yes"))
#' }))
#' names(d) <- paste0("q", 1:5)
#' d$area <- rnorm(n, 10, 3)
#'
#' if (requireNamespace("poLCA", quietly = TRUE)) {
#'   # Example 1: two latent classes
#'   fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
#'   fit
#'   # Example 2: one-class baseline
#'   form_lca(d, paste0("q", 1:5), k = 1, nrep = 2, seed = 42)
#'   # Example 3: latent class regression on farm area
#'   form_lca(d, paste0("q", 1:5), k = 2, covariates = "area",
#'            nrep = 5, seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_lca <- function(data,items,k=2L,covariates=character(),nrep=20L,maxiter=3000L,tol=1e-8,calc_se=FALSE,start_tol=1e-4,missing=c('error','complete'),seed=123L) {
  .aff_require('poLCA','latent class analysis'); missing <- match.arg(missing)
  k <- .aff_ca_resample_int(k,'k'); nrep <- .aff_ca_resample_int(nrep,'nrep'); maxiter <- .aff_ca_resample_int(maxiter,'maxiter',3L); .aff_ca_seed(seed)
  for(v in list(tol,start_tol)) if(!is.numeric(v)||length(v)!=1L||!is.finite(v)||v<=0) .aff_abort('Tolerances must be positive finite scalars.')
  if(!is.logical(calc_se)||length(calc_se)!=1L||is.na(calc_se)) .aff_abort('calc_se must be logical.')
  a <- .aff_lca_prepare(data,items,covariates,missing)
  z <- .aff_ca_with_seed(seed,function() .aff_lca_fit(a,k,nrep,maxiter,tol,calc_se,start_tol))
  if(is.null(z$fit)) .aff_abort('No converged start. Inspect data, try a simpler model or increase maxiter. ',paste(unique(stats::na.omit(z$starts$error)),collapse=' | '))
  z$fit$metadata$seed <- seed; z$fit
}

#' Compare latent class counts on identical respondents
#' @param data,items,covariates,nrep,maxiter,tol,calc_se,start_tol,missing,seed See
#'  form_lca.
#' @param k_range Candidate positive integer class counts.
#' @return An agri_form_lca_compare object with criteria, fits and start/failure logs.
#' @details Criteria are descriptive aids, not a decision rule. All candidates share the
#'  same complete cases and covariates; one class has no concomitant regression.
#'  Entropy is not an index of likelihood fit.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
#' probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
#' d <- as.data.frame(lapply(1:5, function(j) {
#'   factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
#'                   probs[[2]][j] * (class == 2), "yes", "no"),
#'          levels = c("no", "yes"))
#' }))
#' names(d) <- paste0("q", 1:5)
#' d$area <- rnorm(n, 10, 3)
#'
#' if (requireNamespace("poLCA", quietly = TRUE)) {
#'   # Example 1: compare one to three classes on the same respondents
#'   form_lca_compare(d, paste0("q", 1:5), k_range = 1:3, nrep = 5,
#'                    seed = 42)
#'   # Example 2: comparison with a covariate
#'   form_lca_compare(d, paste0("q", 1:5), k_range = 1:2,
#'                    covariates = "area", nrep = 5, seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v10-farmer-typologies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_lca_compare <- function(data,items,k_range=1:4,covariates=character(),nrep=20L,maxiter=3000L,tol=1e-8,calc_se=FALSE,start_tol=1e-4,missing=c('error','complete'),seed=123L) {
  .aff_require('poLCA','latent class analysis'); missing <- match.arg(missing)
  if(!is.numeric(k_range)||!length(k_range)||any(!is.finite(k_range))||any(k_range<1|k_range!=floor(k_range)|k_range>.Machine$integer.max)) .aff_abort('Invalid class counts.')
  k_range <- sort(unique(as.integer(k_range))); nrep <- .aff_ca_resample_int(nrep,'nrep'); maxiter <- .aff_ca_resample_int(maxiter,'maxiter',3L); .aff_ca_seed(seed)
  for(v in list(tol,start_tol)) if(!is.numeric(v)||length(v)!=1L||!is.finite(v)||v<=0) .aff_abort('Invalid tolerances.')
  if(!is.logical(calc_se)||length(calc_se)!=1L||is.na(calc_se)) .aff_abort('calc_se must be logical.')
  a <- .aff_lca_prepare(data,items,covariates,missing)
  caps <- .aff_ca_with_seed(seed,function() lapply(k_range,function(k) .aff_ca_capture_draw(function() .aff_lca_fit(a,k,nrep,maxiter,tol,calc_se,start_tol))))
  fits <- lapply(caps,function(v)v$value$fit); names(fits) <- as.character(k_range)
  good <- !vapply(fits,is.null,logical(1)); criteria <- if(any(good))do.call(rbind,lapply(fits[good],function(f)f$criteria))else NULL
  logs <- do.call(rbind,lapply(seq_along(caps),function(i){v<-caps[[i]]$value$starts;if(is.null(v))return(NULL);data.frame(k=k_range[i],v)}))
  fail <- data.frame(k=k_range,success=good,error=vapply(caps,function(v)if(is.null(v$value))v$error else if(is.null(v$value$fit))'No converged start' else NA_character_,character(1)),warning=vapply(caps,function(v)v$warning,character(1)),row.names=NULL)
  structure(list(criteria=criteria,fits=fits,starts=logs,model_log=fail,metadata=list(n_total=a$n_total,n_complete=nrow(a$z),covariates=covariates,seed=seed,missing=missing)),class='agri_form_lca_compare')
}

#' Descriptive local independence and classification diagnostics
#' @param x An agri_form_lca fit.
#' @param max_cells Maximum pairwise table cells per pair.
#' @return An agri_form_lca_diagnostics object with bivariate Pearson discrepancy and
#'  posterior classification summaries.
#' @details Expected pair counts integrate the class-conditional product over the mean
#'  posterior class shares (equal to fitted average shares at convergence).
#'  Discrepancies are descriptive, not chi-square tests. Zero expected cells with
#'  observed counts give infinite discrepancy.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
#' probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
#' d <- as.data.frame(lapply(1:5, function(j) {
#'   factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
#'                   probs[[2]][j] * (class == 2), "yes", "no"),
#'          levels = c("no", "yes"))
#' }))
#' names(d) <- paste0("q", 1:5)
#' d$area <- rnorm(n, 10, 3)
#'
#' if (requireNamespace("poLCA", quietly = TRUE)) {
#'   fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
#'   # Example 1: local independence and classification diagnostics
#'   form_lca_diagnostics(fit)
#'   # Example 2: explicit cell budget
#'   form_lca_diagnostics(fit, max_cells = 100)
#' }
#' @seealso Worked usage in \code{vignette("v10-farmer-typologies")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_lca_diagnostics <- function(x,max_cells=10000L) {
  if(!inherits(x,'agri_form_lca')) .aff_abort('LCA fit required.')
  max_cells <- .aff_ca_resample_int(max_cells,'max_cells'); a <- x$prepared; p <- length(a$items); n <- nrow(a$z); P <- x$classes$proportion; pr <- x$backend_fit$probs
  pairs <- utils::combn(seq_len(p),2L,simplify=FALSE)
  out <- lapply(pairs,function(ij){i<-ij[1];j<-ij[2];ki<-length(a$levels[[i]]);kj<-length(a$levels[[j]]);v<-data.frame(item1=a$items[i],item2=a$items[j],discrepancy=NA_real_,min_expected=NA_real_,zero_expected=NA_integer_,status='cell_budget');if(as.double(ki)*kj>max_cells)return(v)
    O<-table(factor(a$z[[i]],levels=seq_len(ki)),factor(a$z[[j]],levels=seq_len(kj))); E<-n*crossprod(pr[[i]],pr[[j]]*P); pos<-E>0
    v$discrepancy<-if(any(!pos&O>0))Inf else sum((O[pos]-E[pos])^2/E[pos]);v$min_expected<-min(E);v$zero_expected<-sum(!pos);v$status<-'computed';v})
  structure(list(pairs=do.call(rbind,out),classes=x$classes,criteria=x$criteria,metadata=x$metadata),class='agri_form_lca_diagnostics')
}

# Exact assignment for small class counts; deterministic lexicographic ties.
.aff_lca_match <- function(ref,draw) {
  k<-nrow(ref[[1L]]); cost<-matrix(0,k,k)
  for(i in seq_len(k))for(j in seq_len(k))cost[i,j]<-mean(vapply(seq_along(ref),function(s)sum((ref[[s]][i,]-draw[[s]][j,])^2),numeric(1)))
  solve <- function(i,left){if(!length(left))return(list(path=integer(),cost=0,second=Inf)); cand<-lapply(left,function(j){r<-solve(i+1L,setdiff(left,j));list(path=c(j,r$path),cost=cost[i,j]+r$cost,second=cost[i,j]+r$second)}); vv<-vapply(cand,function(r)r$cost,numeric(1));o<-order(vv); b<-cand[[o[1L]]];b$second<-min(b$second,if(length(o)>1L)vv[o[2L]]else Inf);b}
  solve(1L,seq_len(k))
}
.aff_lca_predict <- function(z,probs,P) {
  n<-nrow(z); k<-length(P); lp<-matrix(rep(log(P),each=n),n,k)
  for(j in seq_along(probs))lp<-lp+t(log(probs[[j]][,z[[j]],drop=FALSE]))
  m<-apply(lp,1,max); if(any(!is.finite(m))) .aff_abort('At least one reference pattern has zero fitted probability.')
  w<-exp(lp-m);w/rowSums(w)
}
.aff_lca_ari <- function(a,b) {
  tab<-table(a,b); c2<-function(x)sum(as.double(x)*(x-1)/2); N<-c2(sum(tab)); if(N==0)return(NA_real_)
  r<-c2(rowSums(tab));c<-c2(colSums(tab));ex<-r*c/N;den<-(r+c)/2-ex
  if(abs(den)<1e-12) return(if(c2(tab)==r&&r==c)1 else NA_real_)
  (c2(tab)-ex)/den
}

#' Bootstrap a fixed latent class solution
#' @param x An intercept-only agri_form_lca fit with 2 to 7 classes.
#' @param B Number of respondent bootstrap replicates, at least two.
#' @param nrep Starts per replicate.
#' @param conf_level Percentile interval level.
#' @param min_success Minimum successful fraction for intervals.
#' @param seed Local seed.
#' @return An agri_form_lca_boot object with aligned profile and share intervals,
#'  reference-sample ARI, and replicate log.
#' @details Nonparametric independent respondent resampling. Categories disappearing in
#'  a draw trigger failure. Exact minimum-distance class assignment aligns profiles;
#'  ambiguous matches are reported. ARI is evaluated on original respondents, not
#'  independent validation. Intervals condition on successful refits and fixed k; no
#'  calibrated coverage claim.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
#' probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
#' d <- as.data.frame(lapply(1:5, function(j) {
#'   factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
#'                   probs[[2]][j] * (class == 2), "yes", "no"),
#'          levels = c("no", "yes"))
#' }))
#' names(d) <- paste0("q", 1:5)
#' d$area <- rnorm(n, 10, 3)
#'
#' if (requireNamespace("poLCA", quietly = TRUE)) {
#'   fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
#'   # Example 1: bootstrap the fixed two-class solution (small B here;
#'   # use B >= 199 for reporting)
#'   form_lca_boot(fit, B = 10, nrep = 3, seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v10-farmer-typologies")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_lca_boot <- function(x,B=199L,nrep=10L,conf_level=.95,min_success=.80,seed=123L) {
  if(!inherits(x,'agri_form_lca')||length(x$metadata$covariates)||x$metadata$k<2L||x$metadata$k>7L) .aff_abort('Bootstrap requires intercept-only LCA with 2 to 7 classes.')
  if(isTRUE(x$criteria$higher_unconverged)) .aff_abort('Reference fit has a higher unconverged likelihood; revisit starts before bootstrap.')
  B<-.aff_ca_resample_int(B,'B',2L);nrep<-.aff_ca_resample_int(nrep,'nrep');.aff_ca_seed(seed)
  if(!is.numeric(conf_level)||length(conf_level)!=1L||!is.finite(conf_level)||conf_level<=0||conf_level>=1||!is.numeric(min_success)||length(min_success)!=1L||!is.finite(min_success)||min_success<=0||min_success>1) .aff_abort('Invalid interval or success level.')
  a<-x$prepared;n<-nrow(a$z);k<-x$metadata$k;ref<-x$backend_fit$probs;md<-x$metadata
  caps<-.aff_ca_with_seed(seed,function()lapply(seq_len(B),function(i).aff_ca_capture_draw(function(){b<-a;b$z<-a$z[sample.int(n,n,replace=TRUE),,drop=FALSE];b$positions<-seq_len(n)
    for(j in seq_along(a$levels))if(any(tabulate(b$z[[j]],nbins=length(a$levels[[j]]))==0L)) .aff_abort('Category absent in bootstrap replicate.')
    r<-.aff_lca_fit(b,k,nrep,md$maxiter,md$tol,FALSE,md$start_tol);if(is.null(r$fit)) .aff_abort('No converged bootstrap start.')
    f<-r$fit; if(f$criteria$higher_unconverged) .aff_abort('Higher unconverged likelihood in bootstrap.')
    m<-.aff_lca_match(ref,f$backend_fit$probs);pr<-lapply(f$backend_fit$probs,function(v)v[m$path,,drop=FALSE]);P<-f$classes$proportion[m$path]
    pp<-.aff_lca_predict(a$z,pr,P);list(profiles=.aff_lca_profile(pr,a$levels)$probability,shares=P,ari=.aff_lca_ari(x$classification$class,max.col(pp,ties.method='first')),cost=m$cost,gap=m$second-m$cost,best_repeated=f$criteria$best_repeated, failed_starts=sum(!f$starts$converged), start_warnings=paste(unique(stats::na.omit(f$starts$warning)),collapse=' | '))})))
  valid<-!vapply(caps,function(v)is.null(v$value),logical(1));success<-sum(valid); vv<-lapply(caps[valid],function(v)v$value)
  log<-data.frame(replicate=seq_len(B),success=valid,error=vapply(caps,function(v)v$error,character(1)),warning=vapply(caps,function(v)v$warning,character(1)),ari=NA_real_,match_cost=NA_real_,match_gap=NA_real_,best_repeated=NA_integer_,failed_starts=NA_integer_,start_warnings=NA_character_)
  if(success){log$ari[valid]<-vapply(vv,function(v)v$ari,numeric(1));log$match_cost[valid]<-vapply(vv,function(v)v$cost,numeric(1));log$match_gap[valid]<-vapply(vv,function(v)v$gap,numeric(1));log$best_repeated[valid]<-vapply(vv,function(v)as.integer(v$best_repeated),integer(1));log$failed_starts[valid]<-vapply(vv,function(v)as.integer(v$failed_starts),integer(1));log$start_warnings[valid]<-vapply(vv,function(v)v$start_warnings,character(1))}
  ci<-function(key,point){out<-data.frame(estimate=point,lower=NA_real_,upper=NA_real_,successful=success);if(success>=2L&&success/B>=min_success){M<-do.call(rbind,lapply(vv,function(v)v[[key]]));q<-apply(M,2,stats::quantile,probs=c((1-conf_level)/2,(1+conf_level)/2),names=FALSE);out$lower<-q[1,];out$upper<-q[2,]};out}
  structure(list(profiles=cbind(x$profiles[c('item','category','class')],ci('profiles',x$profiles$probability)),shares=cbind(x$classes['class'],ci('shares',x$classes$proportion)),replicate_log=log,metadata=list(k=k,B=B,successful=success,conf_level=conf_level,min_success=min_success,nrep=nrep,seed=seed,ambiguous_matches=sum(log$match_gap<=1e-8,na.rm=TRUE))),class='agri_form_lca_boot')
}

#' Compare modal LCA classification with explicitly aligned typologies
#' @param x An agri_form_lca fit.
#' @param partitions Named list of vectors of class labels on original input rows
#'  (including incomplete rows).
#' @return An agri_form_lca_typology object with pairwise ARI on the same complete
#'  respondents, and cross-tabulations.
#' @details Compare e.g. Ward and k-means on MCA coordinates, but do not infer
#'  equivalence or choose a method solely by agreement. Only the LCA complete rows are
#'  used; all supplied labels on those rows must be observed. Row order must match the
#'  original input.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
#' probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
#' d <- as.data.frame(lapply(1:5, function(j) {
#'   factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
#'                   probs[[2]][j] * (class == 2), "yes", "no"),
#'          levels = c("no", "yes"))
#' }))
#' names(d) <- paste0("q", 1:5)
#' d$area <- rnorm(n, 10, 3)
#'
#' if (requireNamespace("poLCA", quietly = TRUE)) {
#'   fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
#'   # Example 1: agreement with a simple rule-based typology
#'   rule <- ifelse(rowSums(d[paste0("q", 1:5)] == "yes") >= 3,
#'                  "adopter", "non_adopter")
#'   form_lca_typology(fit, list(rule = rule))
#'   # Example 2: relabelled classes agree perfectly
#'   form_lca_typology(fit, list(relabel = 3 - fit$classification$class))
#' }
#' @seealso Worked usage in \code{vignette("v10-farmer-typologies")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_lca_typology <- function(x,partitions) {
  if(!inherits(x,'agri_form_lca')) .aff_abort('LCA fit required.');.aff_quality_named(partitions,'partitions')
  if(!length(partitions)||'LCA'%in%names(partitions)) .aff_abort('Supply named external partitions distinct from LCA.')
  a<-x$prepared; z<-lapply(partitions,function(v){if(!is.atomic(v)||!is.null(dim(v))||length(v)!=a$n_total||anyNA(v[a$positions])) .aff_abort('Partitions must align with original rows and cover all complete LCA respondents.');v[a$positions]});z<-c(list(LCA=x$classification$class),z)
  pairs<-utils::combn(names(z),2,simplify=FALSE); out<-do.call(rbind,lapply(pairs,function(v)data.frame(method1=v[1],method2=v[2],n=length(z[[1]]),ARI=.aff_lca_ari(z[[v[1]]],z[[v[2]]]))))
  cross<-lapply(pairs,function(v)as.data.frame(table(z[[v[1]]],z[[v[2]]]),stringsAsFactors=FALSE));names(cross)<-vapply(pairs,paste,collapse=' vs ',FUN.VALUE=character(1))
  structure(list(agreement=out,cross_tables=cross,metadata=list(n_complete=length(z[[1]]))),class='agri_form_lca_typology')
}

#' Plot latent class profiles, selection criteria or bootstrap uncertainty
#' @param x LCA fit, comparison, diagnostics or bootstrap object.
#' @param type Plot type: profiles, criteria, classes, dependence or uncertainty.
#' @param language English or Brazilian Portuguese.
#' @return Editable ggplot2 object; no individual identifiers shown.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' class <- sample(1:2, n, TRUE, prob = c(0.6, 0.4))
#' probs <- list(c(0.2, 0.3, 0.25, 0.35, 0.3), c(0.8, 0.7, 0.75, 0.65, 0.7))
#' d <- as.data.frame(lapply(1:5, function(j) {
#'   factor(ifelse(runif(n) < probs[[1]][j] * (class == 1) +
#'                   probs[[2]][j] * (class == 2), "yes", "no"),
#'          levels = c("no", "yes"))
#' }))
#' names(d) <- paste0("q", 1:5)
#' d$area <- rnorm(n, 10, 3)
#'
#' if (requireNamespace("poLCA", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   fit <- form_lca(d, paste0("q", 1:5), k = 2, nrep = 5, seed = 42)
#'   # Example 1: class profiles
#'   form_plot_lca(fit, "profiles")
#'   # Example 2: class sizes in Portuguese
#'   form_plot_lca(fit, "classes", language = "pt-BR")
#'   # Example 3: profiles with Portuguese labels
#'   form_plot_lca(fit, "profiles", language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v10-farmer-typologies")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_plot_lca <- function(x,type=c('profiles','criteria','classes','dependence','uncertainty'),language=c('en','pt-BR')) {
  .aff_require('ggplot2','LCA plots');type<-match.arg(type);language<-.aff_language(language);tr<-function(en,pt).aff_tr(language,en,pt)
  if(type=='profiles'&&inherits(x,'agri_form_lca')) {d<-x$profiles;p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$category,y=.data$probability,fill=factor(.data$class)))+ggplot2::geom_col(position='dodge')+ggplot2::scale_fill_viridis_d()+ggplot2::facet_wrap(~item,scales='free_x')+ggplot2::labs(x=tr('Category','Categoria'),y=tr('Conditional probability','Probabilidade condicional'),fill=tr('Class','Classe'))}
  else if(type=='criteria'&&inherits(x,'agri_form_lca_compare')&&!is.null(x$criteria)){d<-do.call(rbind,lapply(c('AIC','BIC','SABIC'),function(v)data.frame(k=x$criteria$k,criterion=v,value=x$criteria[[v]])));p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$k,y=.data$value,colour=.data$criterion))+ggplot2::geom_point()+ggplot2::scale_colour_viridis_d()+ggplot2::labs(x=tr('Classes','Classes'),y=tr('Information criterion','Crit\u00e9rio de informa\u00e7\u00e3o'),colour=NULL)}
  else if(type=='classes'&&inherits(x,'agri_form_lca')){p<-ggplot2::ggplot(x$classes,ggplot2::aes(x=factor(.data$class),y=.data$proportion))+ggplot2::geom_col()+ggplot2::labs(x=tr('Class','Classe'),y=tr('Estimated share','Propor\u00e7\u00e3o estimada'))}
  else if(type=='dependence'&&inherits(x,'agri_form_lca_diagnostics')){d<-x$pairs;d<-d[is.finite(d$discrepancy),,drop=FALSE];if(!nrow(d)).aff_abort('No finite pair discrepancies.');p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$item1,y=.data$item2,fill=.data$discrepancy))+ggplot2::geom_tile()+ggplot2::scale_fill_viridis_c()+ggplot2::labs(x=NULL,y=NULL,fill=tr('Discrepancy','Discrep\u00e2ncia'))}
  else if(type=='uncertainty'&&inherits(x,'agri_form_lca_boot')){d<-x$profiles;if(!any(is.finite(d$lower))).aff_abort('Bootstrap intervals unavailable.');p<-ggplot2::ggplot(d,ggplot2::aes(x=factor(.data$class),y=.data$estimate,ymin=.data$lower,ymax=.data$upper,colour=.data$category))+ggplot2::geom_pointrange(position=ggplot2::position_dodge(width=.5))+ggplot2::scale_colour_viridis_d()+ggplot2::facet_wrap(~item)+ggplot2::labs(x=tr('Class','Classe'),y=tr('Probability and percentile interval','Probabilidade e intervalo percentil'),colour=tr('Category','Categoria'))}
  else .aff_abort('Plot type is unavailable for this object.')
  p+ggplot2::labs(alt=tr('Latent class analysis summary; inspect the associated numerical table.','Resumo da an\u00e1lise de classes latentes; consulte a tabela num\u00e9rica associada.'))+ggplot2::theme_minimal()+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=30,hjust=1))
}
interpret.agri_form_lca <- function(x,...,language=c('en','pt-BR')) {l<-.aff_language(language);c(sprintf(.aff_tr(l,'%d classes, %d complete respondents. BIC: %s.','%d classes, %d respondentes completos. BIC: %s.'),x$metadata$k,x$metadata$n_complete,.aff_fmt(x$criteria$BIC,l,2)),.aff_tr(l,'Examine repeated maxima, boundaries, class sizes and local dependence. Modal assignment is uncertain; classes are not causal or natural groups.','Examine m\u00e1ximos repetidos, limites, tamanhos de classe e depend\u00eancia local. A classifica\u00e7\u00e3o modal \u00e9 incerta; as classes n\u00e3o s\u00e3o grupos naturais ou causais.'))}
interpret.agri_form_lca_compare <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Compare AIC, BIC and SABIC alongside class sizes, repeated maxima, uncertainty and substantive interpretation. No automatic class selection.','Compare AIC, BIC e SABIC com tamanhos de classe, m\u00e1ximos repetidos, incerteza e interpreta\u00e7\u00e3o substantiva. Sem sele\u00e7\u00e3o autom\u00e1tica de classes.')
interpret.agri_form_lca_diagnostics <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Bivariate discrepancies describe residual dependence under the fitted mixture; they are not calibrated significance tests.','As discrep\u00e2ncias bivariadas descrevem depend\u00eancia residual sob a mistura ajustada; n\u00e3o s\u00e3o testes de signific\u00e2ncia calibrados.')
interpret.agri_form_lca_boot <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Intervals condition on successful fixed-k refits; inspect failures and matching ambiguity. Reference-sample ARI is not out-of-sample validation.','Os intervalos condicionam-se aos reajustes bem-sucedidos com k fixo; examine falhas e ambiguidade de alinhamento. O ARI na amostra de refer\u00eancia n\u00e3o \u00e9 valida\u00e7\u00e3o externa.')
interpret.agri_form_lca_typology <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'ARI describes agreement, not accuracy or evidence of true classes.','O ARI descreve concord\u00e2ncia, n\u00e3o acur\u00e1cia ou evid\u00eancia de classes verdadeiras.')
