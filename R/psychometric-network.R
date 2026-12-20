# Networks use explicitly scored complete cases; mixed edge magnitudes are not signed
# partial correlations.
.aff_net_prepare <- function(data,items,levels,reverse,model,correlation,types) {
  f <- .aff_form(data)
  if(!is.null(f$design)) .aff_abort('Complex survey networks are not supported.')
  d <- .aff_quality_data(f); .aff_quality_columns(d,items,'network items')
  if(length(items)<3L) .aff_abort('At least three distinct items required.')
  if(model!='mgm') {
    if(!is.null(types)) .aff_abort('types is reserved for MGM.')
    a <- .aff_rel_scores(f,items,levels,reverse,model=='ising'||correlation!='pearson')
    z <- a$z; lev <- a$levels
    if(model=='ising' && any(lengths(lev)!=2L)) .aff_abort('Ising requires two explicitly ordered levels per item.')
    if(model=='ising') z[] <- lapply(z,function(v) v-1L)
    type <- rep(if(model=='ising') 'c' else 'g',length(items)); level <- if(model=='ising') rep(2L,length(items)) else rep(1L,length(items))
    n_total <- a$n_total
  } else {
    if(length(levels)||length(reverse)) .aff_abort('MGM uses declared factor levels; recode explicitly before fitting.')
    if(!is.character(types)||is.null(names(types))||anyDuplicated(names(types))||!setequal(names(types),items)||!all(types%in%c('g','c','p'))) .aff_abort('MGM requires named types g, c or p for every item.')
    type <- unname(types[items]); lev <- stats::setNames(vector('list',length(items)),items)
    z <- d[items]
    for(j in seq_along(items)) {
      v <- z[[j]]
      if(type[j]=='c') {
        if(!is.factor(v)||nlevels(v)<2L) .aff_abort('MGM categorical items must be factors with declared levels.')
        lev[j] <- list(base::levels(v)); z[[j]] <- as.integer(v)
      } else {
        if(!is.numeric(v)||any(!is.na(v)&!is.finite(v))) .aff_abort('MGM Gaussian/Poisson variables must be finite numeric.')
        if(type[j]=='p'&&any(!is.na(v)&(v<0|v!=floor(v)))) .aff_abort('Poisson variables must be nonnegative integer counts.')
      }
    }
    n_total <- nrow(z); z <- z[stats::complete.cases(z),,drop=FALSE]; level <- ifelse(type=='c',lengths(lev),1L)
  }
  if(nrow(z)<3L) .aff_abort('At least three complete cases required; not a sample adequacy recommendation.')
  list(z=z,levels=lev,type=type,level=as.integer(level),n_total=n_total)
}
.aff_net_check_draw <- function(a,model,correlation) {
  if(any(vapply(a$z,function(v) length(unique(v))<2L,logical(1)))) .aff_abort('Constant item in retained cases.')
  if(model%in%c('ising','mgm')||correlation!='pearson') for(j in seq_along(a$levels)) if(length(a$levels[[j]])) {
    expected <- seq_along(a$levels[[j]])-(if(model=='ising') 1L else 0L)
    if(!setequal(unique(a$z[[j]]),expected)) .aff_abort('Declared category absent: ',names(a$z)[j])
  }
}
.aff_net_corr <- function(a,correlation,npd,correct) {
  if(correlation=='polychoric'&&length(unique(lengths(a$levels)))!=1L) .aff_abort('Polychoric items require equal numbers of declared categories.')
  if(correlation!='pearson'||npd=='smooth') .aff_require('psych','network correlation estimation')
  r <- .aff_factor_corr(a$z,a$levels,correlation,npd,correct)
  if(.aff_rel_matrix(r$correlation)<=1e-8) .aff_abort('Network correlation matrix must be positive definite.')
  r
}
.aff_net_matrix <- function(w,items,signed) {
  w <- as.matrix(w)
  if(!identical(dim(w),rep(length(items),2L))||any(!is.finite(w))||max(abs(w-t(w)))>1e-7) .aff_abort('Invalid symmetric network returned by engine.')
  if(!is.null(rownames(w))&&setequal(rownames(w),items)&&!is.null(colnames(w))&&setequal(colnames(w),items)) w<-w[items,items,drop=FALSE]
  if(!signed) w <- abs(w)
  dimnames(w) <- list(items,items); diag(w) <- 0; w
}
.aff_net_metrics <- function(w,signed=TRUE) {
  ij <- which(upper.tri(w),arr.ind=TRUE)
  edges <- data.frame(from=rownames(w)[ij[,1]],to=colnames(w)[ij[,2]],weight=w[ij],selected=w[ij]!=0)
  nodes <- data.frame(item=rownames(w),strength=rowSums(abs(w)),expected_influence=if(signed) rowSums(w) else rep(NA_real_,nrow(w)),degree=rowSums(w!=0))
  list(edges=edges,nodes=nodes,connectivity=data.frame(n_edges=sum(edges$selected),possible=nrow(edges),density=mean(edges$selected)))
}
.aff_net_fit <- function(a,s) {
  .aff_net_check_draw(a,s$model,s$correlation); r <- NULL; engine <- NULL
  if(s$model%in%c('pcor','glasso')) {
    r <- .aff_net_corr(a,s$correlation,s$npd,s$correct)
    if(s$model=='pcor') {
      K <- solve(r$correlation); w <- -stats::cov2cor(K)
    } else {
      .aff_require('qgraph','EBIC graphical lasso')
      w <- qgraph::EBICglasso(r$correlation,n=nrow(a$z),gamma=s$gamma,checkPD=TRUE,verbose=FALSE)
    }
  } else if(s$model=='ising') {
    .aff_require('bootnet','Ising network')
    engine <- bootnet::estimateNetwork(a$z,default='IsingFit',tuning=s$gamma,missing='stop',rule=s$rule,verbose=FALSE,principalDirection=FALSE)
    w <- engine$graph
  } else {
    .aff_require('mgm','mixed graphical model')
    engine <- mgm::mgm(data=as.matrix(a$z),type=a$type,level=a$level,k=2,lambdaSel='EBIC',lambdaGam=s$gamma,alphaSeq=1,ruleReg=s$rule,binarySign=FALSE,scale=TRUE,pbar=FALSE,verbatim=FALSE)
    w <- engine$pairwise$wadj
  }
  signed <- s$model!='mgm'; w <- .aff_net_matrix(w,names(a$z),signed)
  c(list(weights=w,correlation=r,engine=engine,signed=signed),.aff_net_metrics(w,signed))
}
#' Fit a psychometric conditional association network
#' @param data Data frame or metadata-aware form, independent respondents only.
#' @param items Distinct item names.
#' @param model Partial correlations, EBIC graphical lasso, Ising or mixed graphical
#'  model.
#' @param correlation Pearson, polychoric or tetrachoric for Gaussian networks; leave
#'  Pearson for Ising and MGM. Polychoric scoring requires the same number of declared
#'  categories per item.
#' @param levels Named ordered levels for scoring; ordered factors retain levels.
#' @param reverse Explicit reverse-scored items, never automatic.
#' @param types Named MGM variable types g (Gaussian), c (factor) or p (Poisson).
#' @param gamma EBIC tuning parameter, not a significance level.
#' @param npd Error or explicitly authorize correlation smoothing.
#' @param correct Nonnegative continuity correction for ordinal correlations.
#' @param rule AND or OR rule for nodewise Ising/MGM estimation.
#' @param seed Optional local seed.
#' @param redundancy Absolute marginal correlation screening threshold.
#' @return An agri_form_network with adjacency, edge/node metrics and metadata; retains
#'  private scored cases for refitting.
#' @details Complete cases; protected values masked. GGM on ordinal correlations
#'  concerns latent responses. MGM uses unsigned aggregate edge magnitudes; expected
#'  influence is unavailable. Edges are conditional associations, not causal effects or
#'  tests. No automatic deletion or minimum sample size recommendation.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
#' d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
#'                 c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
#'                 f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))
#'
#' # Example 1: partial-correlation network (no optional package needed)
#' net <- form_network(d, names(d), model = "pcor")
#' net
#' # Example 2: glasso network when qgraph is available
#' if (requireNamespace("qgraph", quietly = TRUE)) {
#'   form_network(d, names(d), model = "glasso")
#' }
#' # Example 3: stronger EBIC penalty
#' if (requireNamespace("qgraph", quietly = TRUE)) {
#'   form_network(d, names(d), model = "glasso", gamma = 0.25)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_network <- function(data,items,model=c('glasso','pcor','ising','mgm'),correlation=c('pearson','polychoric','tetrachoric'),levels=list(),reverse=character(),types=NULL,gamma=.5,npd=c('error','smooth'),correct=.5,rule=c('AND','OR'),seed=123L,redundancy=.85) {
  model<-match.arg(model); correlation<-match.arg(correlation); npd<-match.arg(npd); rule<-match.arg(rule)
  if(model%in%c('ising','mgm')&&correlation!='pearson') .aff_abort('Correlation option applies only to GGM.')
  .aff_ca_probability(gamma,'gamma',open=FALSE); .aff_ca_probability(redundancy,'redundancy',open=FALSE); .aff_ca_seed(seed)
  if(!is.numeric(correct)||length(correct)!=1L||!is.finite(correct)||correct<0) .aff_abort('Invalid continuity correction.')
  a <- .aff_net_prepare(data,items,levels,reverse,model,correlation,types)
  s <- list(model=model,correlation=correlation,gamma=gamma,npd=npd,correct=correct,rule=rule)
  cap <- .aff_ca_capture_draw(function() .aff_ca_with_seed(seed,function() .aff_net_fit(a,s)))
  if(is.null(cap$value)) .aff_abort(cap$error)
  v<-cap$value; v$redundancy<-NULL
  if(!is.null(v$correlation)) {
    r<-v$correlation$raw_correlation; ij<-which(upper.tri(r),arr.ind=TRUE)
    v$redundancy<-data.frame(from=rownames(r)[ij[,1]],to=colnames(r)[ij[,2]],correlation=r[ij],flag=abs(r[ij])>=redundancy)
  }
  v$prepared<-a; v$settings<-s; v$metadata<-c(s,list(n_total=a$n_total,n_complete=nrow(a$z),n_items=ncol(a$z),n_le_p=nrow(a$z)<=ncol(a$z),seed=seed,redundancy=redundancy,warning=cap$warning,repaired=if(is.null(v$correlation)) NA else v$correlation$repaired,repair_max=if(is.null(v$correlation)) NA_real_ else v$correlation$repair_max))
  structure(v,class='agri_form_network')
}
#' Bootstrap edge accuracy and case-deletion centrality stability
#' @param x A form_network result.
#' @param B Number of independent replicates per scheme.
#' @param conf_level Percentile interval level.
#' @param drop Fractions of cases deleted without replacement; empty disables case
#'  deletion.
#' @param min_success Minimum fraction of successful fits for summaries.
#' @param seed Optional local seed.
#' @return An agri_network_boot with edge intervals, selection frequencies,
#'  case-deletion correlations and replicate logs.
#' @details Refits the identical estimator. Percentile intervals of selected/shrunken
#'  edges are descriptive, not calibrated post-selection inference. Case-deletion
#'  correlation quantiles are not a formal CS coefficient. Undefined correlations and
#'  failed draws remain explicit.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
#' d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
#'                 c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
#'                 f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))
#'
#' net <- form_network(d, names(d), model = "pcor")
#' # Example 1: bootstrap edge accuracy (small B here; use B >= 500
#' # for reporting)
#' form_network_boot(net, B = 20, seed = 42)
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_network_boot <- function(x,B=500L,conf_level=.95,drop=c(.1,.3,.5),min_success=.8,seed=123L) {
  if(!inherits(x,'agri_form_network')) .aff_abort('Expected form_network result.')
  B<-.aff_ca_resample_int(B,'B',2L); .aff_ca_probability(conf_level,'conf_level'); .aff_ca_probability(min_success,'min_success',open=FALSE); if(min_success<=0) .aff_abort('min_success must be positive.'); .aff_ca_seed(seed)
  n<-nrow(x$prepared$z); if(!is.numeric(drop)||any(!is.finite(drop)|drop<=0|drop>=1)||anyDuplicated(drop)||any(floor(n*(1-drop))<3)) .aff_abort('Invalid case-deletion fractions.')
  runs <- .aff_ca_with_seed(seed,function() lapply(c(0,drop),function(f) lapply(seq_len(B),function(i) .aff_ca_capture_draw(function(){a<-x$prepared; a$z<-a$z[sample.int(n,if(f==0)n else floor(n*(1-f)),replace=f==0),,drop=FALSE]; .aff_net_fit(a,x$settings)[c('edges','nodes')]}))))
  alpha<-(1-conf_level)/2; need<-max(2L,ceiling(B*min_success)); logs<-list(); stability<-list(); edge<-x$edges; edge$lower<-edge$upper<-edge$selection_frequency<-NA_real_; edge$n_success<-0L
  for(k in seq_along(runs)) {
    f<-c(0,drop)[k]; d<-runs[[k]]; ok<-vapply(d,function(v)!is.null(v$value),logical(1)); vals<-lapply(d[ok],`[[`,'value')
    logs[[k]]<-data.frame(drop=f,replicate=seq_len(B),success=ok,error=vapply(d,`[[`,character(1),'error'),warning=vapply(d,`[[`,character(1),'warning'))
    if(k==1L) {
      edge$n_success<-sum(ok)
      if(sum(ok)>=need) {M<-vapply(vals,function(v)v$edges$weight,numeric(nrow(edge))); edge$lower<-apply(M,1,stats::quantile,probs=alpha,names=FALSE); edge$upper<-apply(M,1,stats::quantile,probs=1-alpha,names=FALSE); edge$selection_frequency<-rowMeans(M!=0)}
    } else for(metric in if(x$signed)c('strength','expected_influence') else 'strength') {
      cr<-vapply(vals,function(v){a<-x$nodes[[metric]];b<-v$nodes[[metric]];if(stats::sd(a)>0&&stats::sd(b)>0)stats::cor(a,b) else NA_real_},numeric(1)); good<-is.finite(cr); q<-if(sum(good)>=need) stats::quantile(cr[good],c(alpha,.5,1-alpha),names=FALSE) else rep(NA_real_,3L)
      stability[[length(stability)+1L]]<-data.frame(drop=f,metric=metric,n_success=sum(ok),n_defined=sum(good),lower=q[1],median=q[2],upper=q[3])
    }
  }
  structure(list(edges=edge,centrality=if(length(stability))do.call(rbind,stability) else NULL,replicate_log=do.call(rbind,logs),metadata=c(x$metadata,list(B=B,conf_level=conf_level,bootstrap_seed=seed,min_success=min_success))),class='agri_network_boot')
}
.aff_ega_fit <- function(a,s) {
  .aff_net_check_draw(a,'glasso',s$correlation); r<-.aff_net_corr(a,s$correlation,s$npd,s$correct)
  .aff_require('EGAnet','exploratory graph analysis')
  # A correlation matrix is supplied so the ordinal estimator and smoothing are explicit.
  engine<-EGAnet::EGA(data=r$correlation,n=nrow(a$z),model=s$model,algorithm=s$algorithm,uni.method='LE',plot.EGA=FALSE,verbose=TRUE,seed=sample.int(.Machine$integer.max,1L))
  wc<-engine$wc; items<-names(a$z)
  if(length(wc)!=length(items)) .aff_abort('Unexpected EGA membership length.')
  if(!is.null(names(wc))) {if(!setequal(names(wc),items)) .aff_abort('Unexpected EGA membership names.');wc<-wc[items]}
  wc<-stats::setNames(as.character(wc),items); w<-.aff_net_matrix(engine$network,items,TRUE)
  list(engine=engine,membership=data.frame(item=items,community=unname(wc)),weights=w,n_dimensions=length(unique(stats::na.omit(wc))),correlation=r)
}
#' Exploratory graph analysis with explicit correlation estimation
#' @param data Data frame or metadata-aware form, independent cases.
#' @param items Distinct item names.
#' @param levels Named ordered levels.
#' @param reverse Explicit reverse keys.
#' @param correlation Pearson, polychoric or tetrachoric. Polychoric scoring requires
#'  the same number of declared categories per item.
#' @param model glasso or TMFG as implemented by EGAnet.
#' @param algorithm Walktrap or Louvain community detection.
#' @param npd Error or explicitly smooth non-positive definite matrices.
#' @param correct Nonnegative ordinal continuity correction.
#' @param seed Optional local seed.
#' @return An agri_form_ega with memberships, network, metadata and private scored data.
#' @details Uses complete cases and
#' EGAnet's leading-eigenvector unidimensional check. Disconnected nodes retain NA
#'  membership. No automatic item deletion or equivalence to latent factors.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
#' d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
#'                 c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
#'                 f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))
#'
#' if (requireNamespace("EGAnet", quietly = TRUE)) {
#'   # Example 1: exploratory graph analysis, Pearson correlations
#'   ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
#'   ega
#'   # Example 2: TMFG model
#'   form_ega(d, names(d), correlation = "pearson", model = "TMFG",
#'            seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_ega <- function(data,items,levels=list(),reverse=character(),correlation=c('polychoric','tetrachoric','pearson'),model=c('glasso','TMFG'),algorithm=c('walktrap','louvain'),npd=c('error','smooth'),correct=.5,seed=123L) {
  correlation<-match.arg(correlation);model<-match.arg(model);algorithm<-match.arg(algorithm);npd<-match.arg(npd);.aff_ca_seed(seed)
  if(!is.numeric(correct)||length(correct)!=1L||!is.finite(correct)||correct<0) .aff_abort('Invalid continuity correction.')
  a<-.aff_net_prepare(data,items,levels,reverse,'glasso',correlation,NULL); s<-list(correlation=correlation,model=model,algorithm=algorithm,npd=npd,correct=correct)
  cap<-.aff_ca_capture_draw(function() .aff_ca_with_seed(seed,function() .aff_ega_fit(a,s))); if(is.null(cap$value)) .aff_abort(cap$error)
  v<-cap$value; v$prepared<-a;v$settings<-s;v$metadata<-c(s,list(n_total=a$n_total,n_complete=nrow(a$z),n_items=ncol(a$z),n_dimensions=v$n_dimensions,seed=seed,warning=cap$warning,repaired=v$correlation$repaired,repair_max=v$correlation$repair_max));structure(v,class='agri_form_ega')
}
#' Assess EGA dimensional stability with respondent bootstrap
#' @param x A form_ega result.
#' @param B Number of bootstrap replicates.
#' @param min_success Minimum successful fraction for summaries.
#' @param seed Optional local seed.
#' @return An agri_ega_boot with dimension frequencies, pair co-membership, exact
#'  community recovery and failure log.
#' @details Reestimates the same correlation and EGA on each nonparametric draw; not a
#'  call to bootEGA. Item neighborhood Jaccard includes the item itself, comparing its
#'  reference and draw communities; disconnected draws count as zero and disconnected
#'  reference items are NA. Disconnected nodes are not a common community. Exact
#'  recovery is invariant to class label permutations; frequencies condition on
#'  successful fits. Pair co-membership conditions additionally on both nodes being
#'  assigned. No item deletion.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
#' d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
#'                 c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
#'                 f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))
#'
#' if (requireNamespace("EGAnet", quietly = TRUE)) {
#'   ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
#'   # Example 1: respondent bootstrap stability (small B here;
#'   # use B >= 500 for reporting)
#'   form_ega_boot(ega, B = 10, seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_ega_boot <- function(x,B=500L,min_success=.8,seed=123L) {
  if(!inherits(x,'agri_form_ega')) .aff_abort('Expected form_ega result.')
  B<-.aff_ca_resample_int(B,'B',2L);.aff_ca_probability(min_success,'min_success',open=FALSE); if(min_success<=0) .aff_abort('min_success must be positive.');.aff_ca_seed(seed)
  n<-nrow(x$prepared$z); p<-ncol(x$prepared$z)
  d<-.aff_ca_with_seed(seed,function()lapply(seq_len(B),function(i).aff_ca_capture_draw(function(){a<-x$prepared;a$z<-a$z[sample.int(n,n,replace=TRUE),,drop=FALSE];.aff_ega_fit(a,x$settings)[c('membership','n_dimensions')]})))
  ok<-vapply(d,function(v)!is.null(v$value),logical(1)); vals<-lapply(d[ok],`[[`,'value'); enough<-sum(ok)>=max(2L,ceiling(B*min_success)); ref<-x$membership$community
  nd<-vapply(vals,`[[`,integer(1),'n_dimensions'); counts<-tabulate(nd+1L,nbins=p+1L); freq<-data.frame(dimensions=0:p,count=counts,frequency=if(enough)counts/sum(ok) else rep(NA_real_,p+1L))
  M<-if(length(vals))do.call(rbind,lapply(vals,function(v)v$membership$community)) else matrix(NA_character_,0,p)
  ij<-which(upper.tri(matrix(0,p,p)),arr.ind=TRUE); pair<-do.call(rbind,lapply(seq_len(nrow(ij)),function(i){j<-ij[i,1];k<-ij[i,2];g<-!is.na(M[,j])&!is.na(M[,k]);data.frame(from=x$membership$item[j],to=x$membership$item[k],n_assigned=sum(g),frequency=if(enough&&sum(g)>0)mean(M[g,j]==M[g,k]) else NA_real_)}))
  groups<-unique(stats::na.omit(ref)); exact<-if(length(groups))do.call(rbind,lapply(groups,function(g){idx<-which(!is.na(ref)&ref==g); hit<-if(enough)apply(M,1,function(z){if(anyNA(z[idx]))return(FALSE);length(unique(z[idx]))==1L&&identical(which(!is.na(z)&z==z[idx[1]]),idx)}) else logical();data.frame(community=g,n_items=length(idx),frequency=if(enough)mean(hit) else NA_real_)})) else NULL
  item<-data.frame(item=x$membership$item,reference=ref,assignment_frequency=if(enough)colMeans(!is.na(M)) else rep(NA_real_,p),reference_neighborhood_jaccard=rep(NA_real_,p))
  if(enough) for(j in which(!is.na(ref))) {refset<-which(!is.na(ref)&ref==ref[j]);item$reference_neighborhood_jaccard[j]<-mean(apply(M,1,function(z){if(is.na(z[j]))return(0); g<-which(!is.na(z)&z==z[j]);length(intersect(g,refset))/length(union(g,refset))}))}
  structure(list(dimensions=freq,pairs=pair,communities=exact,items=item,replicate_log=data.frame(replicate=seq_len(B),success=ok,error=vapply(d,`[[`,character(1),'error'),warning=vapply(d,`[[`,character(1),'warning')),metadata=c(x$metadata,list(B=B,min_success=min_success,bootstrap_seed=seed))),class='agri_ega_boot')
}
#' Compare EGA and EFA item allocations descriptively
#' @param ega A form_ega result.
#' @param efa A form_efa result fitted to the same substantive sample and items.
#' @return An agri_network_compare with allocations and adjusted Rand index for assigned
#'  items.
#' @details Requires same item set and complete-case count but cannot verify identical
#'  respondents; analyst must confirm. EFA uses largest absolute pattern loading, with
#'  ties unassigned. Does not select a superior method.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
#' d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
#'                 c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
#'                 f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))
#'
#' if (requireNamespace("EGAnet", quietly = TRUE) &&
#'     requireNamespace("psych", quietly = TRUE)) {
#'   ega <- form_ega(d, names(d), correlation = "pearson", seed = 42)
#'   efa <- form_efa(d, names(d), nfactors = 2, correlation = "pearson")
#'   # Example 1: descriptive comparison of item allocations
#'   form_ega_compare(ega, efa)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_ega_compare <- function(ega,efa) {
  if(!inherits(ega,'agri_form_ega')||!inherits(efa,'agri_form_efa')) .aff_abort('Expected EGA and EFA results.')
  L<-as.matrix(efa$fit$loadings); items<-ega$membership$item
  if(!setequal(rownames(L),items)||ega$metadata$n_complete!=efa$metadata$n_complete||ega$metadata$correlation!=efa$metadata$correlation) .aff_abort('Require comparable item sets, correlation family and complete-case counts.')
  L<-abs(L[items,,drop=FALSE]); group<-apply(L,1,function(v)if(any(!is.finite(v))||sum(abs(v-max(v))<1e-10)>1L)NA_integer_ else which.max(v)); z<-data.frame(item=items,EGA=ega$membership$community,EFA=unname(group));ok<-stats::complete.cases(z)
  structure(list(allocations=z,comparison=data.frame(n_assigned=sum(ok),ega_dimensions=ega$n_dimensions,efa_factors=ncol(L),ARI=if(sum(ok)>1L).aff_lca_ari(z$EGA[ok],z$EFA[ok]) else NA_real_)),class='agri_network_compare')
}
#' Plot psychometric networks and their diagnostics
#' @param x Network, EGA or corresponding bootstrap object.
#' @param type Network map, centrality, edge intervals, case stability, dimensions or
#'  co-membership.
#' @param language English or Brazilian Portuguese.
#' @param min_weight Nonnegative display-only edge magnitude threshold.
#' @return A ggplot object, suitable for form_export_figure.
#' @export
#' @examples
#' set.seed(42)
#' n <- 240
#' z1 <- rnorm(n); z2 <- 0.6 * z1 + 0.8 * rnorm(n)
#' d <- data.frame(a = z1 + rnorm(n, sd = 0.6), b = z1 + rnorm(n, sd = 0.6),
#'                 c = z1 + rnorm(n, sd = 0.8), e = z2 + rnorm(n, sd = 0.6),
#'                 f = z2 + rnorm(n, sd = 0.6), g = z2 + rnorm(n, sd = 0.8))
#'
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   net <- form_network(d, names(d), model = "pcor")
#'   # Example 1: network plot
#'   form_plot_network(net, "network")
#'   # Example 2: centrality
#'   form_plot_network(net, "centrality")
#'   # Example 3: hide weak edges, Portuguese labels
#'   form_plot_network(net, "network", language = "pt-BR",
#'                     min_weight = 0.1)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_plot_network <- function(x,type=c('network','centrality','intervals','stability','dimensions','comembership'),language=c('en','pt-BR'),min_weight=0) {
  .aff_require('ggplot2','network graphics'); type<-match.arg(type);language<-.aff_language(language);tr<-function(en,pt).aff_tr(language,en,pt)
  if(!is.numeric(min_weight)||length(min_weight)!=1L||!is.finite(min_weight)||min_weight<0) .aff_abort('Invalid display threshold.')
  if(type=='network'&&inherits(x,c('agri_form_network','agri_form_ega'))) {
    w<-x$weights; a<-seq(0,2*pi,length.out=nrow(w)+1L)[seq_len(nrow(w))]; v<-data.frame(item=rownames(w),x=cos(a),y=sin(a),group=if(inherits(x,'agri_form_ega'))ifelse(is.na(x$membership$community),'NA',x$membership$community) else rep('1',nrow(w)))
    v$label<-if(inherits(x,'agri_form_ega')) paste0(v$item,' [',v$group,']') else v$item
    ij<-which(upper.tri(w)&abs(w)>min_weight,arr.ind=TRUE); e<-data.frame(x=v$x[ij[,1]],y=v$y[ij[,1]],xend=v$x[ij[,2]],yend=v$y[ij[,2]],magnitude=abs(w[ij]),sign=if(inherits(x,'agri_form_network')&&!x$signed)rep('unsigned',nrow(ij)) else ifelse(w[ij]>0,'positive','negative'))
    p<-ggplot2::ggplot()+ggplot2::geom_segment(data=e,ggplot2::aes(x=.data$x,y=.data$y,xend=.data$xend,yend=.data$yend,linewidth=.data$magnitude,colour=.data$sign),alpha=.7)+ggplot2::scale_colour_manual(values=c(positive='#0072B2',negative='#D55E00',unsigned='#666666'))+ggplot2::geom_point(data=v,ggplot2::aes(x=.data$x,y=.data$y,shape=.data$group=='NA'),size=3)+ggplot2::geom_text(data=v,ggplot2::aes(x=1.14*.data$x,y=1.14*.data$y,label=.data$label),check_overlap=TRUE)+ggplot2::coord_equal(xlim=c(-1.35,1.35),ylim=c(-1.35,1.35))+ggplot2::theme_void()
  } else if(type=='centrality'&&inherits(x,'agri_form_network')) {
    p<-ggplot2::ggplot(x$nodes,ggplot2::aes(x=.data$strength,y=stats::reorder(.data$item,.data$strength)))+ggplot2::geom_point()+ggplot2::labs(x=tr('Strength','For\u00e7a'),y=NULL)
  } else if(type=='intervals'&&inherits(x,'agri_network_boot')) {
    z<-x$edges;z$edge<-paste(z$from,z$to,sep=' / ');p<-ggplot2::ggplot(z,ggplot2::aes(x=stats::reorder(.data$edge,.data$weight),y=.data$weight))+ggplot2::geom_errorbar(ggplot2::aes(ymin=.data$lower,ymax=.data$upper),width=.2)+ggplot2::geom_point()+ggplot2::coord_flip()+ggplot2::labs(x=NULL,y=tr('Edge weight','Peso da aresta'))
  } else if(type=='stability'&&inherits(x,'agri_network_boot')&&!is.null(x$centrality)) {
    p<-ggplot2::ggplot(x$centrality,ggplot2::aes(x=.data$drop,y=.data$median,colour=.data$metric))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::geom_errorbar(ggplot2::aes(ymin=.data$lower,ymax=.data$upper),width=.015)+ggplot2::labs(x=tr('Requested fraction deleted','Fra\u00e7\u00e3o solicitada de exclus\u00e3o'),y=tr('Centrality correlation','Correla\u00e7\u00e3o da centralidade'))
  } else if(type=='dimensions'&&inherits(x,'agri_ega_boot')) {
    p<-ggplot2::ggplot(x$dimensions,ggplot2::aes(x=.data$dimensions,y=.data$frequency))+ggplot2::geom_col()+ggplot2::labs(x=tr('Dimensions','Dimens\u00f5es'),y=tr('Bootstrap frequency','Frequ\u00eancia bootstrap'))
  } else if(type=='comembership'&&inherits(x,'agri_ega_boot')) {
    p<-ggplot2::ggplot(x$pairs,ggplot2::aes(x=.data$from,y=.data$to,fill=.data$frequency))+ggplot2::geom_tile()+ggplot2::scale_fill_viridis_c(limits=c(0,1))+ggplot2::labs(x=NULL,y=NULL)
  } else .aff_abort('Plot type unavailable for this result.')
  if(type!='network')p<-p+ggplot2::theme_bw()
  p+ggplot2::labs(caption=tr('Exploratory conditional associations; not causal evidence.','Associa\u00e7\u00f5es condicionais explorat\u00f3rias; n\u00e3o constituem evid\u00eancia causal.'))
}
interpret.agri_form_network <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Network edges are conditional associations, not causal effects. Centrality depends on the estimator and requires stability assessment.','Arestas representam associa\u00e7\u00f5es condicionais, n\u00e3o efeitos causais. A centralidade depende do estimador e requer avalia\u00e7\u00e3o de estabilidade.')
interpret.agri_network_boot <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Bootstrap summaries condition on successful draws; regularized edge intervals are descriptive. Case-deletion correlations are not a formal CS coefficient.','Resumos bootstrap s\u00e3o condicionados \u00e0s r\u00e9plicas bem-sucedidas; intervalos de arestas regularizadas s\u00e3o descritivos. Correla\u00e7\u00f5es de exclus\u00e3o de casos n\u00e3o constituem o coeficiente CS formal.')
interpret.agri_form_ega <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Communities are exploratory dimensions, not validated latent factors. Disconnected items are not automatically deleted.','Comunidades s\u00e3o dimens\u00f5es explorat\u00f3rias, n\u00e3o fatores latentes validados. Itens desconectados n\u00e3o s\u00e3o exclu\u00eddos automaticamente.')
interpret.agri_ega_boot <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Community recovery is invariant to labels and conditional on successful fits; pair probabilities also require both nodes assigned.','A recupera\u00e7\u00e3o de comunidades independe dos r\u00f3tulos e condiciona-se aos ajustes bem-sucedidos; probabilidades por par tamb\u00e9m exigem ambos os itens atribu\u00eddos.')
interpret.agri_network_compare <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Agreement of exploratory allocations does not establish construct validity or superiority.','A concord\u00e2ncia de aloca\u00e7\u00f5es explorat\u00f3rias n\u00e3o comprova validade dos construtos nem superioridade.')
