#' Build a contingency table with diagnostic cell statistics
#'
#' @param data A data frame, `agri_form_data`, or `agri_form_design`.
#' @param x,y Variable names.
#' @param design Optional complex survey design.
#' @param na_action `omit` or `explicit`.
#' @return An `agri_assoc_table` object.
#' @export
#' @examples
#' d <- data.frame(test=c("yes","yes","no","no"), plan=c("yes","no","no","yes"))
#' assoc_table(d,"test","plan")
#' assoc_table(d,"test","plan",na_action="explicit")
#' assoc_table(form_data(d),"test","plan")
assoc_table <- function(data, x, y, design = NULL, na_action = c("omit","explicit")) {
  na_action <- match.arg(na_action)
  if (inherits(data,"agri_form_design")) {
    design <- data
    d <- data$data
  } else d <- .aff_data(data)
  xn <- .aff_col(d,x); yn <- .aff_col(d,y)
  des <- design
  if (inherits(des,"agri_form_design")) des <- des$survey_design
  survey_mode <- inherits(des,c("survey.design","survey.design2","svyrep.design"))
  if (survey_mode) {
    .aff_require("survey","survey-weighted contingency tables")
    f <- stats::as.formula(paste0("~",xn,"+",yn))
    tab <- as.matrix(survey::svytable(f, des))
  } else {
    ux <- d[[xn]]; uy <- d[[yn]]
    if (na_action=="explicit") {
      ux <- addNA(factor(ux), ifany=TRUE); uy <- addNA(factor(uy), ifany=TRUE)
      levels(ux)[is.na(levels(ux))] <- "<Missing>"; levels(uy)[is.na(levels(uy))] <- "<Missing>"
    }
    tab <- table(ux,uy,useNA=if(na_action=="omit")"no" else "ifany")
  }
  tab <- as.matrix(tab); e <- .aff_expected(tab)
  pear <- (tab-e)/sqrt(ifelse(e==0,NA_real_,e))
  n <- sum(tab); rp <- rowSums(tab)/max(1,n); cp <- colSums(tab)/max(1,n)
  adj <- (tab-e)/sqrt(ifelse(e==0,NA_real_, e * outer(1-rp,1-cp)))
  contrib <- (tab-e)^2/ifelse(e==0,NA_real_,e)
  rowpct <- sweep(tab,1,pmax(rowSums(tab),1),"/")
  colpct <- sweep(tab,2,pmax(colSums(tab),1),"/")
  out <- list(table=tab, expected=e, pearson_residual=pear, adjusted_residual=adj,
              contribution=contrib, row_percent=rowpct, col_percent=colpct,
              n=n, x=xn, y=yn, x_type=.aff_var_type(d[[xn]]), y_type=.aff_var_type(d[[yn]]), survey=survey_mode, design=des,
              sparse=list(min_expected=min(e,na.rm=TRUE), prop_below_5=mean(e<5), any_below_1=any(e<1)))
  class(out) <- "agri_assoc_table"; out
}

#' Post-hoc cell residuals after a contingency-table test
#'
#' @param x An `agri_assoc_table` object.
#' @param type `adjusted` or `pearson` residuals.
#' @param p_adjust Multiplicity correction for cell-wise two-sided normal tests.
#' @return Data frame of cells, observed/expected values, residuals, contributions, and
#'  adjusted p-values.
#' @export
#' @examples
#' z <- assoc_table(data.frame(a=c("x","x","y","y"),b=c("m","m","n","m")),"a","b")
#' assoc_residuals(z)
#' assoc_residuals(z,type="pearson")
#' assoc_residuals(z,p_adjust="holm")
assoc_residuals <- function(x, type = c("adjusted","pearson"), p_adjust = "BH") {
  type <- match.arg(type); if(!inherits(x,"agri_assoc_table")) .aff_abort("`x` must be an agri_assoc_table.")
  r <- if(type=="adjusted") x$adjusted_residual else x$pearson_residual
  g <- expand.grid(row=rownames(x$table), column=colnames(x$table), KEEP.OUT.ATTRS=FALSE, stringsAsFactors=FALSE)
  g$observed <- as.vector(x$table); g$expected <- as.vector(x$expected); g$residual <- as.vector(r)
  g$contribution_chisq <- as.vector(x$contribution)
  g$p_value <- 2*stats::pnorm(-abs(g$residual)); g$p_adjusted <- stats::p.adjust(g$p_value, method=p_adjust)
  g$direction <- ifelse(g$residual>0,"above expected",ifelse(g$residual<0,"below expected","as expected"))
  g
}

#' Test association between two questionnaire variables
#'
#' @param data A data frame, `agri_form_data`, `agri_form_design`, `agri_assoc_table`,
#'  or a two-way matrix/table.
#' @param x,y Variable names when `data` is not already a table object.
#' @param method `auto`, `chisq`, `fisher`, `montecarlo`, `rao_scott`, `kendall`,
#'  `mcnemar`, `stuart_maxwell`, or `mantelhaen`.
#' @param design Optional survey design.
#' @param paired Logical; observations are paired/repeated.
#' @param strata Optional stratifying variable for Mantel-Haenszel tests.
#' @param B Number of Monte Carlo replicates.
#' @return An `agri_assoc_test` object with method rationale and `htest` backend result.
#' @export
#' @examples
#' d <- data.frame(a=factor(c("x","x","y","y","x","y")), b=factor(c("m","m","n","m","n",
#'  "n")))
#' assoc_test(d,"a","b")
#' assoc_test(d,"a","b",method="chisq")
#' paired <- matrix(c(35,10,4,31), 2); assoc_test(paired, method="mcnemar", paired=TRUE)
assoc_test <- function(data, x = NULL, y = NULL, method = c("auto","chisq","fisher","montecarlo","rao_scott","kendall","mcnemar","stuart_maxwell","mantelhaen"),
                       design = NULL, paired = FALSE, strata = NULL, B = 9999) {
  method <- match.arg(method)
  at <- if (inherits(data,"agri_assoc_table")) data else if (is.matrix(data) || inherits(data,"table")) {
    tab0 <- as.matrix(data); if (length(dim(tab0)) != 2L) .aff_abort("A two-way matrix/table is required.")
    if (is.null(rownames(tab0))) rownames(tab0) <- paste0("row", seq_len(nrow(tab0)))
    if (is.null(colnames(tab0))) colnames(tab0) <- paste0("col", seq_len(ncol(tab0)))
    e0 <- .aff_expected(tab0); n0 <- sum(tab0); rp0 <- rowSums(tab0)/max(1,n0); cp0 <- colSums(tab0)/max(1,n0)
    pear0 <- (tab0-e0)/sqrt(ifelse(e0==0,NA_real_,e0))
    adj0 <- (tab0-e0)/sqrt(ifelse(e0==0,NA_real_,e0*outer(1-rp0,1-cp0)))
    out0 <- list(table=tab0, expected=e0, pearson_residual=pear0, adjusted_residual=adj0, contribution=(tab0-e0)^2/ifelse(e0==0,NA_real_,e0), row_percent=sweep(tab0,1,pmax(rowSums(tab0),1),"/"), col_percent=sweep(tab0,2,pmax(colSums(tab0),1),"/"), n=n0, x="row", y="column", survey=FALSE, design=NULL, sparse=list(min_expected=min(e0,na.rm=TRUE), prop_below_5=mean(e0<5), any_below_1=any(e0<1)))
    class(out0) <- "agri_assoc_table"; out0
  } else assoc_table(data,x,y,design=design)
  tab <- at$table; selected <- method; reason <- character()
  if(method=="auto") {
    if(at$survey) { selected <- "rao_scott"; reason <- "Complex survey design detected; second-order Rao-Scott F correction is used." }
    else if(paired && nrow(tab)==2 && ncol(tab)==2) { selected <- "mcnemar"; reason <- "Paired binary table detected." }
    else if(paired && nrow(tab)==ncol(tab)) { selected <- "stuart_maxwell"; reason <- "Paired multicategory square table detected." }
    else if(nrow(tab)==2 && ncol(tab)==2 && (any(at$expected < 5) || any(tab < 5))) { selected <- "fisher"; reason <- "Small expected/observed counts in a 2 x 2 table." }
    else if(any(at$expected < 1) || mean(at$expected < 5) > .20) { selected <- "montecarlo"; reason <- "Sparse table; Monte Carlo chi-square reference distribution is safer than the asymptotic approximation." }
    else { selected <- "chisq"; reason <- "Expected counts are adequate for the Pearson chi-square approximation." }
  }
  res <- switch(selected,
    chisq = suppressWarnings(stats::chisq.test(tab,correct=FALSE)),
    fisher = stats::fisher.test(tab),
    montecarlo = stats::chisq.test(tab,simulate.p.value=TRUE,B=B),
    mcnemar = stats::mcnemar.test(tab),
    stuart_maxwell = { .aff_require("DescTools","Stuart-Maxwell test"); DescTools::StuartMaxwellTest(tab) },
    kendall = {
      if(is.null(x)||is.null(y)) .aff_abort("Kendall testing requires raw data and variable names.")
      d <- .aff_data(data); stats::cor.test(as.numeric(factor(d[[x]],ordered=TRUE)),as.numeric(factor(d[[y]],ordered=TRUE)),method="kendall",exact=FALSE)
    },
    mantelhaen = {
      if(is.null(strata)) .aff_abort("`strata` is required for method='mantelhaen'.")
      d <- .aff_data(data); stats::mantelhaen.test(stats::xtabs(stats::as.formula(paste0("~",x,"+",y,"+",strata)),d))
    },
    rao_scott = {
      des <- design %||% at$design; if(inherits(des,"agri_form_design")) des <- des$survey_design
      if(is.null(des)) .aff_abort("A survey design is required for Rao-Scott inference.")
      .aff_require("survey","Rao-Scott association test")
      survey::svychisq(stats::as.formula(paste0("~",at$x,"+",at$y)),des,statistic="F")
    })
  out <- list(method=selected, reason=reason, result=res, table=at,
              statistic=unname(res$statistic %||% NA_real_), parameter=unname(res$parameter %||% NA_real_),
              p_value=unname(res$p.value %||% NA_real_))
  class(out) <- "agri_assoc_test"; out
}

#' Association effect sizes with bootstrap confidence intervals
#'
#' @param x An `agri_assoc_table` or matrix/table.
#' @param conf_level Confidence level.
#' @param B Bootstrap replicates. Set to zero to skip intervals.
#' @param seed Random seed.
#' @param bias_correct Apply bias-corrected Cramer's V.
#' @param include_ordinal `auto`, `yes`, or `no`. In `auto`, ordinal measures
#'   are added when an `agri_assoc_table` records both variables as ordinal.
#' @param include_directional Include Goodman-Kruskal lambda and uncertainty
#'   coefficients from `DescTools::Assocs` when available.
#' @return An `agri_assoc_effect` object.
#' @export
#' @examples
#' tab <- matrix(c(30,10,12,28),2,byrow=TRUE)
#' assoc_effect(tab,B=99)
#' assoc_effect(tab,B=0)
#' assoc_effect(tab,B=49,bias_correct=FALSE)
assoc_effect <- function(x, conf_level = 0.95, B = 999, seed = 123, bias_correct = TRUE,
                         include_ordinal = c("auto","yes","no"), include_directional = TRUE) {
  include_ordinal<-match.arg(include_ordinal)
  survey_mode <- inherits(x,"agri_assoc_table") && isTRUE(x$survey)
  tab <- if(inherits(x,"agri_assoc_table")) x$table else as.matrix(x)
  if(length(dim(tab))!=2) .aff_abort("A two-way table is required.")
  n <- sum(tab); e <- .aff_expected(tab); chisq <- sum((tab-e)^2/ifelse(e==0,NA_real_,e),na.rm=TRUE)
  v <- .aff_cramerv(tab,bias_correct=bias_correct)
  phi <- if(all(dim(tab)==2)) sqrt(chisq/n) else NA_real_
  tsch <- sqrt((chisq/n)/sqrt((nrow(tab)-1)*(ncol(tab)-1)))
  orci <- c(NA_real_,NA_real_,NA_real_); ci <- c(NA_real_,NA_real_); ci_method <- "none"
  if(survey_mode) {
    .aff_require("survey","design-aware effect-size uncertainty")
    if(B>1 && !is.null(x$design)) {
      set.seed(seed); des<-x$design
      repdes<-tryCatch(if(inherits(des,"svyrep.design"))des else survey::as.svrepdesign(des,type="bootstrap",replicates=B),error=function(e)NULL)
      if(!is.null(repdes)) {
        rw<-tryCatch(as.matrix(stats::weights(repdes,type="analysis")),error=function(e)NULL); dd<-repdes$variables
        if(!is.null(rw)&&ncol(rw)>1&&all(c(x$x,x$y)%in%names(dd))) {
          xv<-dd[[x$x]];yv<-dd[[x$y]]
          vals<-apply(rw,2,function(w){tb<-stats::xtabs(w~xv+yv,drop.unused.levels=FALSE);.aff_cramerv(tb,bias_correct=bias_correct)})
          a<-(1-conf_level)/2;ci<-stats::quantile(vals,c(a,1-a),na.rm=TRUE,names=FALSE);ci_method<-"survey bootstrap replicate weights"
        }
      }
    }
  } else {
    if(all(dim(tab)==2) && all(tab>0)) {ft<-stats::fisher.test(tab);orci<-c(unname(ft$estimate),ft$conf.int[1],ft$conf.int[2])}
    if(B>0 && n>1) {set.seed(seed);pr<-as.vector(tab)/n;dims<-dim(tab);dn<-dimnames(tab);vals<-replicate(B,{z<-matrix(as.numeric(stats::rmultinom(1,n,pr)),dims[1],dims[2],dimnames=dn);.aff_cramerv(z,bias_correct=bias_correct)});a<-(1-conf_level)/2;ci<-stats::quantile(vals,c(a,1-a),na.rm=TRUE,names=FALSE);ci_method<-"multinomial bootstrap"}
  }
  ord <- dir <- NULL
  wants_ord <- include_ordinal=="yes" || (include_ordinal=="auto" && inherits(x,"agri_assoc_table") && identical(x$x_type,"ordinal") && identical(x$y_type,"ordinal"))
  if((wants_ord || include_directional) && requireNamespace("DescTools",quietly=TRUE)) {
    aa<-tryCatch(as.matrix(DescTools::Assocs(tab,conf.level=conf_level)),error=function(e)NULL)
    if(!is.null(aa)) {
      if(wants_ord) {rn<-intersect(c("Kendall Tau-b","Goodman Kruskal Gamma","Stuart Tau-c","Somers D C|R","Somers D R|C"),rownames(aa));ord<-aa[rn,,drop=FALSE]}
      if(include_directional) {rn<-grep("Lambda|Uncertainty Coeff|Mutual Information",rownames(aa),value=TRUE);dir<-aa[rn,,drop=FALSE]}
    }
  }
  out <- list(cramers_v=v, cramers_v_confint=ci, phi=phi, tschuprow_t=tsch,
              odds_ratio=orci[1], odds_ratio_confint=orci[2:3], n=n, chisq=chisq,
              conf_level=conf_level, B=B, seed=seed, bias_correct=bias_correct,survey=survey_mode,ci_method=ci_method,
              ordinal_measures=ord,directional_measures=dir)
  class(out) <- "agri_assoc_effect"; out
}

#' Pairwise association map for a whole form
#'
#' @param data A data frame or `agri_form_data`.
#' @param variables Variables to include.
#' @param p_adjust Multiplicity correction across pairs.
#' @param design Optional complex survey design. Categorical pairs use weighted tables
#'  and Rao-Scott p-values.
#' @return An `agri_assoc_matrix` object containing effect, p-value, measure, and
#'  sample-size matrices.
#' @export
#' @examples
#' d <- data.frame(
#'   a=factor(c("x","x","y","y","x","y")),
#'   b=factor(c("m","n","m","n","m","n")), z=c(1,2,3,4,2,5))
#' assoc_matrix(d)
#' assoc_matrix(d,variables=c("a","b"))
#' assoc_matrix(d,p_adjust="holm")
assoc_matrix <- function(data, variables = NULL, p_adjust = "BH", design = NULL) {
  if(inherits(data,"agri_form_design")){design<-data;d<-data$data}else d <- .aff_data(data); vars <- intersect(variables %||% names(d),names(d)); p <- length(vars)
  des<-design;if(inherits(des,"agri_form_design"))des<-des$survey_design;survey_mode<-inherits(des,c("survey.design","survey.design2","svyrep.design"))
  eff <- pv <- nn <- matrix(NA_real_,p,p,dimnames=list(vars,vars)); meas <- matrix("",p,p,dimnames=list(vars,vars))
  diag(eff) <- 1; diag(pv) <- 0; diag(nn) <- vapply(d[vars],function(z)sum(!is.na(z)),numeric(1)); diag(meas) <- "self"
  pairs <- list(); k <- 0L
  for(i in seq_len(p-1)) for(j in (i+1):p) {
    a <- d[[vars[i]]]; b <- d[[vars[j]]]; ok <- stats::complete.cases(a,b); aa<-a[ok]; bb<-b[ok]; n<-sum(ok)
    ta <- .aff_var_type(aa); tb <- .aff_var_type(bb); val<-pp<-NA_real_; m<-""
    if(survey_mode && ta!="quantitative" && tb!="quantitative") {at<-assoc_table(d,vars[i],vars[j],design=des);val<-.aff_cramerv(at$table);tt<-assoc_test(at,method="rao_scott",design=des);pp<-tt$p_value;m<-"weighted Cramer's V"}
    else if(survey_mode && ta=="quantitative" && tb=="quantitative") {.aff_require("survey","design-aware correlations");vv<-survey::svyvar(stats::as.formula(paste0("~",vars[i],"+",vars[j])),des,na.rm=TRUE);val<-stats::cov2cor(as.matrix(vv))[1,2];pp<-NA_real_;m<-"survey Pearson correlation"}
    else if(survey_mode) {val<-NA_real_;pp<-NA_real_;m<-"mixed design-aware effect not summarized"}
    else if(ta=="quantitative" && tb=="quantitative") { ct<-suppressWarnings(stats::cor.test(aa,bb,method="spearman",exact=FALSE)); val<-unname(ct$estimate);pp<-ct$p.value;m<-"Spearman rho" }
    else if(ta=="quantitative" && tb!="quantitative") { val<-.aff_eta(aa,bb); fit<-stats::lm(aa~as.factor(bb)); pp<-stats::anova(fit)$`Pr(>F)`[1];m<-"eta" }
    else if(tb=="quantitative" && ta!="quantitative") { val<-.aff_eta(bb,aa); fit<-stats::lm(bb~as.factor(aa)); pp<-stats::anova(fit)$`Pr(>F)`[1];m<-"eta" }
    else if(ta=="ordinal" && tb=="ordinal") { ct<-suppressWarnings(stats::cor.test(as.numeric(aa),as.numeric(bb),method="kendall",exact=FALSE));val<-unname(ct$estimate);pp<-ct$p.value;m<-"Kendall tau" }
    else { tt<-table(aa,bb); val<-.aff_cramerv(tt); ch<-suppressWarnings(stats::chisq.test(tt,simulate.p.value=any(.aff_expected(tt)<5),B=499));pp<-ch$p.value;m<-"Cramer's V" }
    eff[i,j]<-eff[j,i]<-val; pv[i,j]<-pv[j,i]<-pp; nn[i,j]<-nn[j,i]<-n; meas[i,j]<-meas[j,i]<-m
    k<-k+1L; pairs[[k]]<-c(i,j,pp)
  }
  upper <- upper.tri(pv); adj <- matrix(NA_real_,p,p,dimnames=list(vars,vars)); diag(adj)<-0; adj[upper] <- stats::p.adjust(pv[upper],method=p_adjust); adj[lower.tri(adj)] <- t(adj)[lower.tri(adj)]
  out <- list(effect=eff,p_value=pv,p_adjusted=adj,measure=meas,n=nn,variables=vars,p_adjust=p_adjust,data=d)
  class(out)<-"agri_assoc_matrix";out
}

#' Drill down from an association map to one pair
#'
#' @param x An `agri_assoc_matrix` or raw data.
#' @param var1,var2 Variable names.
#' @param ... Passed to `assoc_test`.
#' @return List containing contingency table, test, effect, and residuals for
#'  categorical pairs.
#' @export
#' @examples
#' d <- data.frame(a=factor(c("x","x","y","y")),b=factor(c("m","n","m","n")))
#' m <- assoc_matrix(d); drill_down(m,"a","b")
#' drill_down(d,"a","b")
#' drill_down(m,"b","a",method="chisq")
drill_down <- function(x,var1,var2,...) {
  d <- if(inherits(x,"agri_assoc_matrix")) x$data else .aff_data(x)
  if(!.aff_is_cat(d[[var1]]) || !.aff_is_cat(d[[var2]])) {
    return(list(measure=assoc_matrix(d,c(var1,var2))$measure[var1,var2], effect=assoc_matrix(d,c(var1,var2))$effect[var1,var2]))
  }
  tab<-assoc_table(d,var1,var2); list(table=tab,test=assoc_test(tab,...),effect=assoc_effect(tab,B=199),residuals=assoc_residuals(tab))
}

#' @export
print.agri_assoc_table <- function(x,...) { cat(sprintf("Contingency table: %s x %s (n = %.1f)\n",x$x,x$y,x$n)); print(x$table); cat(sprintf("Expected counts: min %.2f; %.1f%% below 5\n",x$sparse$min_expected,100*x$sparse$prop_below_5)); invisible(x) }
#' @export
print.agri_assoc_test <- function(x,...) { cat("Association test:",x$method,"\n"); if(length(x$reason))cat("Reason:",x$reason,"\n"); print(x$result); invisible(x) }
#' @export
print.agri_assoc_effect <- function(x,...) { cat(sprintf("Cramer's V = %.3f",x$cramers_v)); if(all(is.finite(x$cramers_v_confint)))cat(sprintf(" (%.1f%% CI %.3f to %.3f; %s)",100*x$conf_level,x$cramers_v_confint[1],x$cramers_v_confint[2],x$ci_method));cat("\n"); if(is.finite(x$odds_ratio))cat(sprintf("Odds ratio = %.3f\n",x$odds_ratio)); invisible(x) }
#' @export
print.agri_assoc_matrix <- function(x,...) { cat("Pairwise association effect matrix\n"); print(round(x$effect,3)); invisible(x) }
