# Small-sample screening and prospective simulation, not automatic model approval.
#' Kish effective sample size from nonnegative weights
#' @param weights Finite nonnegative analytic weights; at least one positive.
#' @return An agri_effective_n object with summary and methodological metadata.
#' @details Describes unequal weighting only. It is not an outcome-specific design
#'  effect, does not account for clustering or stratification and does not imply
#'  representativeness.
#' @export
#' @seealso Worked usage in \code{vignette("v05-complex-surveys")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
#' @examples
#' form_effective_n(c(1, 1, 2, 3))$summary
form_effective_n <- function(weights) {
  if(!is.numeric(weights)||!is.null(dim(weights))||!length(weights)||any(!is.finite(weights))||any(weights<0)||!any(weights>0)) .aff_abort('Supply finite nonnegative weights with positive total.')
  w <- weights/max(weights); s <- sum(w); n <- length(w); np <- sum(w>0)
  ess <- s^2/sum(w^2)
  structure(list(summary=data.frame(n=n,n_positive=np,n_zero=n-np,kish_ess=ess,
    fraction=ess/n,unequal_weighting_effect=n/ess,max_weight_share=max(w)/s),
    metadata=list(method='Kish',scope='unequal weighting only; denominator includes zero weights')),class='agri_effective_n')
}

#' Screen sample information for a declared analysis block
#' @param data Form or data frame.
#' @param variables Explicit analysis columns.
#' @param method Intended method, for tailored diagnostic guidance only.
#' @param parameters Optional analyst-specified number of free parameters.
#' @param weights Optional numeric vector aligned to rows, or column name. No design
#'  inference.
#' @param group Optional grouping column for complete-case group counts.
#' @param sparse_n Descriptive minimum observed count; not an adequacy rule.
#' @return Aggregate sample, category, group and pairwise complete-count tables and
#'  method guidance.
#' @details Protected values are masked in a copy. Declared but unobserved factor levels
#'  are retained in counts. Nonfinite numeric values count as unavailable. No
#'  observations or categories are removed from the input. A supplied design is
#'  flagged, not used for inferential calculations.
#' @export
#' @examples
#' data(farmer_adoption)
#' # Example 1: screen an MCA block
#' form_sample_adequacy(farmer_adoption,
#'                      c("region", "extension", "adoption", "soil_test"),
#'                      method = "MCA")
#' # Example 2: screen a regression block with declared parameters
#' form_sample_adequacy(farmer_adoption, c("adoption", "region"),
#'                      method = "regression", parameters = 4)
#' # Example 3: sparse-category screen
#' form_sample_adequacy(farmer_adoption, c("adoption", "irrigation"),
#'                      method = "CA", sparse_n = 10)
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")} ,
#'  \code{vignette("v14-validation")}. Follow the prerequisites and inspect the
#'  diagnostics; some chunks require optional packages or prior chunks.
form_sample_adequacy <- function(data,variables,method=c('CA','MCA','EFA','CFA','IRT','LCA','regression','reliability'),parameters=NULL,weights=NULL,group=NULL,sparse_n=5L) {
  x <- .aff_form(data); d <- .aff_quality_data(x); method <- match.arg(method)
  .aff_quality_columns(d,variables,'analysis block'); sparse_n <- .aff_ca_resample_int(sparse_n,'sparse_n',1L)
  if(!is.null(parameters)) parameters <- .aff_ca_resample_int(parameters,'parameters',1L)
  if(!is.null(group)) { .aff_quality_columns(d,group,'group'); if(length(group)!=1L) .aff_abort('Supply one group column.') }
  if(is.character(weights)) { .aff_quality_columns(d,weights,'weights'); if(length(weights)!=1L) .aff_abort('Supply one weight column.'); weights <- d[[weights]]; if(!is.numeric(weights)) .aff_abort('Weight column must be numeric.') }
  if(!is.null(weights)) { if(length(weights)!=nrow(d)) .aff_abort('Weights must align with rows.'); invisible(form_effective_n(weights)) }
  z <- d[variables]; p <- .aff_mi_protected(x)[,variables,drop=FALSE]
  for(v in variables) if(is.numeric(z[[v]])) z[[v]][!is.finite(z[[v]])] <- NA
  ok <- stats::complete.cases(z); observed <- !is.na(z); nc <- sum(ok)
  counts <- data.frame(variable=variables,n_observed=as.integer(colSums(observed)),n_protected=as.integer(colSums(p)),n_other_unavailable=as.integer(colSums(!observed & !p)))
  categories <- lapply(variables,function(v) {
    a <- z[[v]]; if(!.aff_is_cat(a)) return(NULL)
    f <- if(is.factor(a)) a else factor(a); lev <- levels(f)
    if(!length(lev)) return(NULL)
    n <- as.integer(table(f)); ncc <- as.integer(table(f[ok]));
    data.frame(variable=v,category=lev,n=n,n_complete=ncc,rare=ncc<sparse_n)
  })
  categories <- do.call(rbind,categories)
  if(is.null(categories)) categories <- data.frame(variable=character(),category=character(),n=integer(),n_complete=integer(),rare=logical())
  pair <- crossprod(1L*as.matrix(observed)); ix <- which(upper.tri(pair,diag=TRUE),arr.ind=TRUE)
  pairs <- data.frame(variable1=variables[ix[,1]],variable2=variables[ix[,2]],n_complete=as.integer(pair[ix]))
  groups <- NULL
  if(!is.null(group)) {
    g <- d[[group]]; if(!.aff_is_cat(g)) .aff_abort('Group must be categorical.')
    g <- if(is.factor(g)) g else factor(g)
    groups <- data.frame(group=levels(g),n=as.integer(table(g)),n_complete=as.integer(table(g[ok])))
  }
  ess <- if(!is.null(weights)&&nc>0&&any(weights[ok]>0)) form_effective_n(weights[ok])$summary else NULL
  s <- data.frame(n=nrow(d),n_complete=nc,n_incomplete=nrow(d)-nc,p=length(variables),
    free_parameters=if(is.null(parameters)) NA_integer_ else parameters,
    complete_per_parameter=if(is.null(parameters)) NA_real_ else nc/parameters,
    kish_ess=if(is.null(ess)) NA_real_ else ess$kish_ess,
    n_sparse_categories=sum(categories$rare),n_absent_categories=sum(categories$n_complete==0L),
    n_group_unavailable=if(is.null(group)) NA_integer_ else sum(is.na(d[[group]])),design_present=!is.null(x$design))
  structure(list(summary=s,variables=counts,categories=categories,pairs=pairs,groups=groups,weights=ess,
    metadata=list(method=method,sparse_n=sparse_n,group=group,design_present=!is.null(x$design),scope='descriptive; complete block, no adequacy cutoff')),class='agri_sample_adequacy')
}

#' Conditional exact or Monte Carlo independence test for integer counts
#' @param table Two-dimensional nonnegative integer count table with positive margins.
#' @param method Exact Fisher test or conditional Monte Carlo Fisher test.
#' @param B Number of simulated tables for Monte Carlo (at least 99).
#' @param seed Optional nonnegative integer seed.
#' @param conf_level Confidence level for exact 2 by 2 odds ratio interval.
#' @param workspace Fisher exact workspace in units specified by stats::fisher.test.
#' @return agri_small_exact with test summary, observed and expected counts.
#' @details Independent sampling units, fixed-margin conditional null. Not for weighted,
#'  paired, clustered or structurally constrained cells. No silent fallback. For Monte
#'  Carlo the p-value uses (b+1)/(B+1); reported MCSE is a plug-in approximation. Exact
#'  2 by 2 odds ratio is conditional, not the cross-product ratio.
#' @export
#' @examples
#' # Example 1: Fisher exact test on a small 2x2 table
#' tab <- matrix(c(1, 9, 11, 3), nrow = 2)
#' form_small_exact(tab)
#' # Example 2: exact test on a 2x3 table
#' tab2 <- matrix(c(4, 1, 2, 6, 5, 3), nrow = 2)
#' form_small_exact(tab2)
#' # Example 3: Monte Carlo route for larger tables, fixed seed
#' form_small_exact(tab2, method = "montecarlo", B = 999, seed = 42)
#' @seealso Worked usage in \code{vignette("v12-agronomic-case-studies")} ,
#'  \code{vignette("v14-validation")}. Follow the prerequisites and inspect the
#'  diagnostics; some chunks require optional packages or prior chunks.
form_small_exact <- function(table,method=c('exact','montecarlo'),B=9999L,seed=123L,conf_level=.95,workspace=200000L) {
  method <- match.arg(method); .aff_ca_seed(seed); .aff_ca_probability(conf_level,'conf_level')
  B <- .aff_ca_resample_int(B,'B',99L); workspace <- .aff_ca_resample_int(workspace,'workspace',1L)
  a <- as.matrix(table)
  if(!is.numeric(a)||length(dim(a))!=2L||any(dim(a)<2L)||any(!is.finite(a))||any(a<0)||any(a!=floor(a))||sum(a)>.Machine$integer.max||any(rowSums(a)==0)||any(colSums(a)==0)) .aff_abort('Require an integer count table with positive margins and at least two rows and columns.')
  if(method=='montecarlo'&&all(dim(a)==2L)) .aff_abort('For 2 by 2 tables use the exact method; the Monte Carlo engine is for larger tables.')
  ft <- .aff_ca_with_seed(seed,function() stats::fisher.test(a,simulate.p.value=method=='montecarlo',B=B,conf.level=conf_level,workspace=workspace))
  expected <- outer(rowSums(a)/sum(a),colSums(a)); dimnames(expected)<-dimnames(a)
  b <- if(method=='montecarlo') round(ft$p.value*(B+1)-1) else NA_real_
  # Exact binomial interval quantifies MC uncertainty even when b = 0 or B.
  mc <- if(method=='montecarlo') stats::binom.test(b,B,conf.level=conf_level)$conf.int else c(NA_real_,NA_real_)
  s <- data.frame(n=sum(a),p_value=ft$p.value,expected_min=min(expected),expected_lt5=sum(expected<5),
    B=if(method=='montecarlo') B else NA_integer_,exceedances=b,
    mcse=if(method=='montecarlo') sqrt((b/B)*(1-b/B)/B)*B/(B+1) else NA_real_,
    mc_lower=mc[1],mc_upper=mc[2],odds_ratio=if(length(ft$estimate)) unname(ft$estimate) else NA_real_,
    lower=if(length(ft$conf.int)) ft$conf.int[1] else NA_real_,upper=if(length(ft$conf.int)) ft$conf.int[2] else NA_real_)
  structure(list(summary=s,observed=a,expected=expected,test=ft,metadata=list(method=method,seed=seed,conf_level=conf_level,workspace=workspace,scope='fixed-margin independent integer counts')),class='agri_small_exact')
}

.aff_small_sim_result <- function(z) {
  if(!is.list(z)||is.null(names(z))||anyDuplicated(names(z))||!all(names(z)%in%c('estimate','lower','upper','p_value','recovery'))||!'estimate'%in%names(z)) .aff_abort('Analysis callback must return named list: estimate, optional lower/upper, p_value, recovery.')
  out <- stats::setNames(rep(NA_real_,5L),c('estimate','lower','upper','p_value','recovery'))
  for(k in names(z)) { v<-z[[k]]; if(!is.numeric(v)||length(v)!=1L||!is.finite(v)) .aff_abort('Nonfinite or nonscalar simulation result: ',k); out[k]<-v }
  if(xor('lower'%in%names(z),'upper'%in%names(z))||(!is.na(out['lower'])&&out['lower']>out['upper'])) .aff_abort('Invalid interval.')
  if(any(out[c('p_value','recovery')]<0|out[c('p_value','recovery')]>1,na.rm=TRUE)) .aff_abort('p_value and recovery must be in [0,1].')
  out
}
.aff_small_sim_rate <- function(z) {
  z<-z[!is.na(z)]; n<-length(z); p<-if(n) mean(z) else NA_real_
  ci <- if(n) stats::binom.test(sum(z),n)$conf.int else c(NA_real_,NA_real_)
  c(n=n,rate=p,mcse=if(n) sqrt(p*(1-p)/n) else NA_real_,lower=ci[1],upper=ci[2])
}

#' Prospective simulation of precision, rejection, coverage and recovery
#' @param n_grid Positive integer sample sizes.
#' @param generate Function of n returning a simulated dataset; must generate
#'  independent replicates under the specified scenario.
#' @param analyse Named list of functions of the simulated data, returning a list with
#'  finite scalar estimate, optional lower and upper, p_value and recovery (0 to 1).
#' @param truth Known scalar estimand shared by methods.
#' @param B Replicates per sample size, at least two.
#' @param alpha Significance threshold for rejection summaries.
#' @param seed Required nonnegative seed for reproducible independent streams.
#' @param accept_warnings Whether fits with warnings may enter summaries; default FALSE.
#' @param min_success Descriptive threshold for flagging low success, not filtering
#'  summaries.
#' @param keep_draws Retain per-replicate results.
#' @return agri_power_simulation with summary, logs and optionally draws.
#' @details Prospective scenario-specific study (ADEMP). Methods receive the same
#'  simulated data per replicate. Rejection is power only under a specified
#'  alternative; at a true null it is type I error. Conditional performance uses valid
#'  estimates; unconditional success-and-reject counts failures in the denominator and
#'  is not a power estimate. Recovery is a user-defined bounded score, not
#'  automatically comparable across methods. Callback validity is the
#'  analyst's responsibility. Serial execution.
#' @export
#' @examples
#' generate <- function(n) data.frame(y = rnorm(n, mean = 0.5))
#' analyse <- list(t_test = function(d) {
#'   tt <- t.test(d$y)
#'   list(estimate = unname(tt$estimate), p_value = tt$p.value,
#'        lower = tt$conf.int[1], upper = tt$conf.int[2])
#' })
#' # Example 1: precision and rejection rate over a sample-size grid
#' sim <- form_power_simulation(c(10, 30), generate, analyse, truth = 0.5,
#'                              B = 50, seed = 42)
#' sim
#' # Example 2: keep the replicate draws
#' form_power_simulation(20, generate, analyse, truth = 0.5, B = 20,
#'                       seed = 42, keep_draws = TRUE)
#' # Example 3: null scenario (type-I behaviour)
#' form_power_simulation(20, function(n) data.frame(y = rnorm(n)), analyse,
#'                       truth = 0, B = 50, seed = 42)
#' @seealso Worked usage in \code{vignette("v14-validation")}. Follow the prerequisites
#'  and inspect the diagnostics; some chunks require optional packages or prior chunks.
form_power_simulation <- function(n_grid,generate,analyse,truth,B=1000L,alpha=.05,seed=123L,accept_warnings=FALSE,min_success=.80,keep_draws=FALSE) {
  if(!is.numeric(n_grid)||!length(n_grid)||anyDuplicated(n_grid)) .aff_abort('Supply distinct sample sizes.')
  n_grid <- vapply(n_grid,.aff_ca_resample_int,integer(1),name='sample size',minimum=1L)
  if(!is.function(generate)||!is.list(analyse)||!length(analyse)||is.null(names(analyse))||anyNA(names(analyse))||any(!nzchar(names(analyse)))||anyDuplicated(names(analyse))||!all(vapply(analyse,is.function,logical(1)))) .aff_abort('Supply generator and uniquely named analysis functions.')
  if(!is.numeric(truth)||length(truth)!=1L||!is.finite(truth)) .aff_abort('Truth must be one finite scalar.')
  B <- .aff_ca_resample_int(B,'B',2L); .aff_ca_probability(alpha,'alpha'); .aff_ca_probability(min_success,'min_success',open=FALSE)
  seed <- .aff_ca_resample_int(seed,'seed',0L)
  for(v in list(accept_warnings,keep_draws)) if(!is.logical(v)||length(v)!=1L||is.na(v)) .aff_abort('Flags must be logical scalars.')
  total <- as.double(length(n_grid))*B
  if(total*length(analyse)>.Machine$integer.max) .aff_abort('Simulation grid too large.')
  streams <- .aff_bm_streams(as.integer(total),seed)
  draws <- .aff_ca_with_seed(seed,function() {
    out <- vector('list',as.integer(total*length(analyse))); ii<-0L; jj<-0L
    for(n in n_grid) for(r in seq_len(B)) {
      jj<-jj+1L; assign('.Random.seed',streams[[jj]],envir=.GlobalEnv)
      g <- .aff_ca_capture_draw(function() generate(n))
      # Different analysis RNG substreams; generator unaffected by method failures.
      sub <- streams[[jj]]
      for(k in names(analyse)) {
        sub <- parallel::nextRNGSubStream(sub); assign('.Random.seed',sub,envir=.GlobalEnv)
        a <- if(!is.na(g$error)||is.null(g$value)||(!accept_warnings&&!is.na(g$warning))) list(value=NULL,error=if(!is.na(g$error)) g$error else 'Generator returned NULL or warnings.',warning=NA_character_) else .aff_ca_capture_draw(function() .aff_small_sim_result(analyse[[k]](g$value)))
        success <- !is.null(a$value) && is.na(a$error) && (accept_warnings||is.na(a$warning))
        v <- if(success) a$value else rep(NA_real_,5L)
        ii<-ii+1L; out[[ii]]<-data.frame(n=n,replicate=r,method=k,success=success,estimate=v[1],lower=v[2],upper=v[3],p_value=v[4],recovery=v[5],generator_warning=g$warning,warning=a$warning,error=a$error,row.names=NULL)
      }
    }
    do.call(rbind,out)
  })
  summary <- do.call(rbind,lapply(n_grid,function(n) do.call(rbind,lapply(names(analyse),function(k) {
    d <- draws[draws$n==n & draws$method==k,,drop=FALSE]; z<-d[d$success,,drop=FALSE]; m<-nrow(z)
    rejection <- .aff_small_sim_rate(z$p_value<=alpha); coverage <- .aff_small_sim_rate(z$lower<=truth & z$upper>=truth)
    recovery <- z$recovery[!is.na(z$recovery)]; nr<-length(recovery)
    success_ci <- stats::binom.test(m,B)$conf.int
    data.frame(n=n,method=k,B=B,n_success=m,success_rate=m/B,success_mcse=sqrt((m/B)*(1-m/B)/B),success_lower=success_ci[1],success_upper=success_ci[2],low_success=m/B<min_success,
      bias=if(m) mean(z$estimate-truth) else NA_real_,bias_mcse=if(m>1L) stats::sd(z$estimate)/sqrt(m) else NA_real_,
      empirical_sd=if(m>1L) stats::sd(z$estimate) else NA_real_,rmse=if(m) sqrt(mean((z$estimate-truth)^2)) else NA_real_,
      n_test=unname(rejection['n']),rejection_rate=unname(rejection['rate']),rejection_mcse=unname(rejection['mcse']),rejection_lower=unname(rejection['lower']),rejection_upper=unname(rejection['upper']),
      success_and_reject=if(rejection['n']>0) sum(z$p_value<=alpha,na.rm=TRUE)/B else NA_real_,
      n_interval=unname(coverage['n']),coverage=unname(coverage['rate']),coverage_mcse=unname(coverage['mcse']),coverage_lower=unname(coverage['lower']),coverage_upper=unname(coverage['upper']),
      mean_width=if(any(!is.na(z$lower))) mean(z$upper-z$lower,na.rm=TRUE) else NA_real_,n_recovery=nr,
      mean_recovery=if(nr) mean(recovery) else NA_real_,recovery_mcse=if(nr>1L) stats::sd(recovery)/sqrt(nr) else NA_real_)
  }))))
  structure(list(summary=summary,log=draws[c('n','replicate','method','success','generator_warning','warning','error')],draws=if(keep_draws) draws else NULL,
    metadata=list(truth=truth,B=B,alpha=alpha,seed=seed,accept_warnings=accept_warnings,min_success=min_success,scope='prospective scenario; conditional performance')),class='agri_power_simulation')
}

#' Plot scenario-specific simulation performance
#' @param x Simulation result.
#' @param metric Summary metric to display.
#' @param language English or Brazilian Portuguese.
#' @return ggplot object. Intervals quantify Monte Carlo uncertainty (exact binomial for
#'  rates, normal approximation for means), not parameter confidence intervals.
#' @export
#' @examples
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   generate <- function(n) data.frame(y = rnorm(n, mean = 0.5))
#'   analyse <- list(t_test = function(d) {
#'     tt <- t.test(d$y)
#'     list(estimate = unname(tt$estimate), p_value = tt$p.value,
#'          lower = tt$conf.int[1], upper = tt$conf.int[2])
#'   })
#'   sim <- form_power_simulation(c(10, 30), generate, analyse, truth = 0.5,
#'                                B = 50, seed = 42)
#'   # Example 1: rejection rate by sample size
#'   form_plot_sample(sim, "rejection_rate")
#'   # Example 2: interval coverage
#'   form_plot_sample(sim, "coverage")
#'   # Example 3: bias in Portuguese
#'   form_plot_sample(sim, "bias", language = "pt-BR")
#' }
#' @seealso Worked usage in \code{vignette("v14-validation")}. Follow the prerequisites
#'  and inspect the diagnostics; some chunks require optional packages or prior chunks.
form_plot_sample <- function(x,metric=c('rejection_rate','coverage','success_rate','bias','rmse','mean_recovery'),language=c('en','pt-BR')) {
  if(!inherits(x,'agri_power_simulation')) .aff_abort('Expected simulation result.')
  .aff_require('ggplot2','simulation plot'); metric<-match.arg(metric); l<-.aff_language(language); d<-x$summary
  d$value<-d[[metric]]; se<-switch(metric,rejection_rate='rejection_mcse',coverage='coverage_mcse',success_rate='success_mcse',bias='bias_mcse',mean_recovery='recovery_mcse',NULL)
  if(!any(is.finite(d$value))) .aff_abort('Selected metric unavailable.')
  labs<-c(rejection_rate='Rejection rate',coverage='Coverage',success_rate='Success rate',bias='Bias',rmse='RMSE',mean_recovery='Mean recovery')
  pt<-c(rejection_rate='Taxa de rejei\u00e7\u00e3o',coverage='Cobertura',success_rate='Taxa de sucesso',bias='Vi\u00e9s',rmse='REQM',mean_recovery='Recupera\u00e7\u00e3o m\u00e9dia')
  p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$n,y=.data$value,colour=.data$method,group=.data$method))+ggplot2::geom_line()+ggplot2::geom_point()+ggplot2::theme_bw()+ggplot2::labs(x=.aff_tr(l,'Sample size','Tamanho amostral'),y=if(l=='pt-BR') pt[[metric]] else labs[[metric]],colour=.aff_tr(l,'Method','M\u00e9todo'),caption=.aff_tr(l,'Scenario-specific performance; error bars: 95% Monte Carlo uncertainty.','Desempenho condicionado ao cen\u00e1rio; barras: incerteza de Monte Carlo a 95%.'))
  if(!is.null(se)) {
    prefix<-switch(metric,rejection_rate='rejection',coverage='coverage',success_rate='success',NULL)
    if(!is.null(prefix)) {d$lo<-d[[paste0(prefix,'_lower')]];d$hi<-d[[paste0(prefix,'_upper')]]}
    else {d$lo<-d$value-1.96*d[[se]];d$hi<-d$value+1.96*d[[se]];if(metric=='mean_recovery') {d$lo<-pmax(0,d$lo);d$hi<-pmin(1,d$hi)}}
    p<-p+ggplot2::geom_errorbar(data=d,ggplot2::aes(ymin=.data$lo,ymax=.data$hi),width=0)
  }
  p
}

interpret.agri_effective_n <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Kish ESS measures weight dispersion only; not full design precision or representativeness.','O tamanho efetivo de Kish mede apenas a dispers\u00e3o dos pesos; n\u00e3o representa a precis\u00e3o integral do delineamento ou a representatividade.')
interpret.agri_sample_adequacy <- function(x,...,language=c('en','pt-BR')) {
  l<-.aff_language(language); m<-x$metadata$method
  guide<-switch(m,CA=c('Review expected counts, empty margins and axis stability.','Examine frequ\u00eancias esperadas, margens vazias e estabilidade dos eixos.'),MCA=c('Review rare categories, rank and bootstrap omissions.','Examine categorias raras, posto e omiss\u00f5es no bootstrap.'),EFA=c('Review communalities, correlation stability and dimensional recovery.','Examine comunalidades, estabilidade das correla\u00e7\u00f5es e recupera\u00e7\u00e3o dimensional.'),CFA=c('Review identification, convergence, thresholds and coverage.','Examine identifica\u00e7\u00e3o, converg\u00eancia, limiares e cobertura.'),IRT=c('Review response frequencies, item information and identification.','Examine frequ\u00eancias de resposta, informa\u00e7\u00e3o dos itens e identifica\u00e7\u00e3o.'),LCA=c('Review class size, repeated maxima and profile recovery.','Examine tamanho das classes, m\u00e1ximos repetidos e recupera\u00e7\u00e3o dos perfis.'),regression=c('Review separation, model rank and precision; consider explicit bias reduction or a simpler model.','Examine separa\u00e7\u00e3o, posto e precis\u00e3o; considere redu\u00e7\u00e3o de vi\u00e9s expl\u00edcita ou modelo mais simples.'),reliability=c('Review item variability, dimensionality and interval precision.','Examine variabilidade dos itens, dimensionalidade e precis\u00e3o dos intervalos.'))
  c(sprintf(.aff_tr(l,'%s: %d of %d complete rows in the declared block.','%s: %d de %d linhas completas no bloco declarado.'),m,x$summary$n_complete,x$summary$n),.aff_tr(l,guide[1],guide[2]),.aff_tr(l,'No universal minimum N or automatic approval; counts are not inferential diagnostics.','Sem N m\u00ednimo universal ou aprova\u00e7\u00e3o autom\u00e1tica; contagens n\u00e3o s\u00e3o diagn\u00f3sticos inferenciais.'))
}
interpret.agri_small_exact <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Conditional independence test for independent integer counts; review sampling assumptions. Monte Carlo uncertainty is distinct from sampling uncertainty.','Teste condicional de independ\u00eancia para contagens inteiras independentes; examine os pressupostos. A incerteza de Monte Carlo difere da incerteza amostral.')
interpret.agri_power_simulation <- function(x,...,language=c('en','pt-BR')) .aff_tr(.aff_language(language),'Results are conditional on the generator, estimand and method; inspect failure rates and Monte Carlo error. Rejection is power only under an alternative.','Os resultados dependem do gerador, estimando e m\u00e9todo; examine falhas e erro de Monte Carlo. Rejei\u00e7\u00e3o representa poder apenas sob alternativa.')
