#' Factor analysis for mixed questionnaire data
#'
#' @param data A data frame or `agri_form_data`.
#' @param variables Variables to include.
#' @param nd Number of dimensions.
#' @param backend `FactoMineR` or `PCAmixdata`.
#' @return An `agri_mixed` object preserving the backend result.
#' @export
#' @examples
#' set.seed(1)
#' d <- data.frame(area=rlnorm(40), yield=rnorm(40,4,1),
#'   region=factor(sample(c("N","S"),40,TRUE)),
#'   irrig=factor(sample(c("rain","drip"),40,TRUE)))
#' if(requireNamespace("FactoMineR",quietly=TRUE)) mixed_fit(d,nd=2)
#' if (requireNamespace("FactoMineR", quietly=TRUE))
#'   mixed_fit(d, variables=c("area","yield","region"), nd=2)
#' if(requireNamespace("PCAmixdata",quietly=TRUE)) mixed_fit(d,backend="PCAmixdata",nd=2)
mixed_fit <- function(data, variables = NULL, nd = 5, backend = c("FactoMineR","PCAmixdata")) {
  backend<-match.arg(backend); d<-.aff_data(data); vars<-intersect(variables %||% names(d),names(d)); z<-d[vars]
  types<-vapply(z,.aff_var_type,character(1)); qn<-names(types)[types=="quantitative"]; ql<-names(types)[types!="quantitative"]
  if(!length(qn)||!length(ql)) .aff_abort("mixed_fit() requires at least one quantitative and one categorical variable.")
  for(j in ql) if(!is.factor(z[[j]])) z[[j]]<-factor(z[[j]])
  if(backend=="FactoMineR") {
    .aff_require("FactoMineR","FAMD"); fit<-FactoMineR::FAMD(z,ncp=nd,graph=FALSE)
    ind<-fit$ind$coord; eig<-fit$eig
    var_coord<-rbind(if(!is.null(fit$quanti.var$coord))fit$quanti.var$coord else NULL,if(!is.null(fit$quali.var$coord))fit$quali.var$coord else NULL)
    engine<-"FactoMineR::FAMD"
  } else {
    .aff_require("PCAmixdata","PCAmix"); fit<-PCAmixdata::PCAmix(X.quanti=z[qn],X.quali=z[ql],ndim=nd,rename.level=TRUE,graph=FALSE)
    ind<-fit$ind$coord; eig<-fit$eig
    var_coord<-fit$sqload
    engine<-"PCAmixdata::PCAmix"
  }
  out<-list(call=match.call(),backend=backend,engine=engine,variables=vars,quantitative=qn,categorical=ql,data=z,
            individuals=as.matrix(ind),eigen=eig,variable_coordinates=var_coord,backend_fit=fit)
  class(out)<-"agri_mixed";out
}

#' Multiple factor analysis for thematic questionnaire blocks
#'
#' @param data A data frame or `agri_form_data`.
#' @param groups Named list of variable names, one element per thematic block.
#' @param types Optional MFA group types. If omitted, each group is inferred as
#'   `s` for quantitative, `n` for nominal, or `m` for mixed.
#' @param nd Number of dimensions.
#' @param allow_mixed Explicitly enable FactoMineR type m for mixed blocks.
#' @return An `agri_mfa` object.
#' @export
#' @examples
#' set.seed(2)
#' d <- data.frame(area=rnorm(50), yield=rnorm(50),
#'   soil=factor(sample(c("low","high"),50,TRUE)),
#'   irrig=factor(sample(c("rain","drip"),50,TRUE)))
#' g<-list(production=c("area","yield"),management=c("soil","irrig"))
#' if(requireNamespace("FactoMineR",quietly=TRUE)) mfa_fit(d,g,nd=2)
#' if(requireNamespace("FactoMineR",quietly=TRUE)) mfa_fit(form_data(d),g,nd=2)
#' if(requireNamespace("FactoMineR",quietly=TRUE)) mfa_fit(d,g,types=c("s","n"),nd=2)
mfa_fit <- function(data, groups, types = NULL, nd = 5, allow_mixed = FALSE) {
  x <- .aff_form(data); d <- x$data
  .aff_validate_blocks(d,groups)
  if(!is.null(x$design)) .aff_abort("MFA does not implement complex survey inference; explicitly select an unweighted analysis if justified.")
  if(!is.logical(allow_mixed)||length(allow_mixed)!=1L||is.na(allow_mixed)) .aff_abort("`allow_mixed` must be TRUE or FALSE.")
  vars <- unlist(groups,use.names=FALSE); z <- d[vars]; sizes <- lengths(groups)
  if(!is.null(x$missing_map) && any(!is.na(.aff_missing_map(x)[,vars,drop=FALSE]))) .aff_abort("Resolve protected missingness before MFA.")
  if(any(vapply(vars,function(v) any(paste(v,as.character(d[[v]]),sep=":") %in% (x$passive_categories %||% character())),logical(1)))) .aff_abort("Passive categories require explicit resolution before MFA.")
  if(anyNA(z)) .aff_abort("Resolve missing values explicitly before MFA.")
  if(nrow(z)<2L) .aff_abort("MFA requires at least two rows.")
  if(any(!vapply(z,function(v) .aff_is_cat(v)||is.numeric(v),logical(1)))) .aff_abort("Unsupported MFA variable type.")
  inferred <- vapply(groups,function(g){tt<-vapply(d[g],.aff_var_type,character(1));if(all(tt=="quantitative"))"s" else if(all(tt!="quantitative"))"n" else "m"},character(1))
  if(is.null(types)) types <- inferred
  if(!is.character(types)||length(types)!=length(groups)||anyNA(types)||any(!types %in% c("s","c","n","m"))) .aff_abort("Provide one supported MFA type (s, c, n, m) per group.")
  if(!is.null(names(types))) {
    if(anyDuplicated(names(types))||!setequal(names(types),names(groups))) .aff_abort("Named types must match group names.")
    types <- types[names(groups)]
  }
  if(any(ifelse(inferred=="s",!types %in% c("s","c"),types!=inferred))) .aff_abort("MFA group types do not match their variables.")
  if(any(types=="m")&&!allow_mixed) .aff_abort("A thematic block mixes quantitative and categorical variables. Set allow_mixed=TRUE explicitly or split into homogeneous subgroups.")
  for(j in names(z)) {
    if(.aff_var_type(z[[j]])!="quantitative") {
      if(!is.factor(z[[j]])) z[[j]] <- factor(z[[j]])
      if(nlevels(z[[j]])<2L||any(table(z[[j]])==0L)) .aff_abort("MFA requires at least two observed levels and no unused levels in '",j,"'.")
    } else if(any(!is.finite(z[[j]]))||length(unique(z[[j]]))<2L) .aff_abort("Nonfinite or constant quantitative MFA variable '",j,"'.")
  }
  nd <- .aff_mca_nd(nd)
  .aff_require("FactoMineR","multiple factor analysis")
  # FactoMineR::MFA can fail internally for ncp = 1 when nominal groups are present.
  # Fit at least two backend axes, then expose only the number requested by the user.
  backend_nd<-max(2L,nd)
  fit<-FactoMineR::MFA(z,group=sizes,type=types,name.group=names(groups),ncp=backend_nd,graph=FALSE)
  ind<-as.matrix(fit$ind$coord); ind<-ind[,seq_len(min(nd,ncol(ind))),drop=FALSE]
  out<-list(call=match.call(),groups=groups,types=types,data=z,eigen=fit$eig,individuals=ind,groups_result=fit$group,block_summary=data.frame(block=names(groups),size=as.integer(sizes),type=unname(types)),backend_fit=fit,engine="FactoMineR::MFA",requested_nd=nd,backend_nd=backend_nd)
  class(out)<-"agri_mfa";out
}

#' Create exploratory farmer or farm typologies
#'
#' @param x An `agri_mca` or `agri_mixed` object, or raw form data.
#' @param active Active categorical variables when raw data are supplied.
#' @param dims Dimensions used for clustering.
#' @param k Number of clusters. If `NULL`, candidate values are compared by mean
#'  silhouette.
#' @param k_range Candidate cluster counts.
#' @param method `ward` or `kmeans`.
#' @param seed Random seed.
#' @return An `agri_typology` object with clusters and selection diagnostics.
#' @export
#' @examples
#' set.seed(3)
#' d <- data.frame(a=factor(sample(letters[1:3],80,TRUE)),
#'   b=factor(sample(c("yes","no"),80,TRUE)),
#'   c=factor(sample(c("low","mid","high"),80,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)) form_typology(d,k=3)
#' if (requireNamespace("ca", quietly=TRUE)) {
#'   m <- mca_fit(d, method="indicator")
#'   form_typology(m, k=2, dims=1:2)
#' }
#' if (requireNamespace("ca", quietly=TRUE) &&
#'     requireNamespace("cluster", quietly=TRUE))
#'   form_typology(d, k=NULL, k_range=2:4)
form_typology <- function(x, active = NULL, dims = 1:2, k = NULL, k_range = 2:6, method = c("ward","kmeans"), seed = 123) {
  method<-match.arg(method)
  if(inherits(x,"agri_mca")){fit<-x; scores<-fit$individuals$coord; raw<-fit$data}
  else if(inherits(x,"agri_mixed")){fit<-x;scores<-fit$individuals;raw<-fit$data}
  else {raw<-.aff_data(x);fit<-mca_fit(raw,active=active,method="indicator",nd=max(dims));scores<-fit$individuals$coord}
  dims<-dims[dims<=ncol(scores)];if(!length(dims)).aff_abort("Requested typology dimensions are unavailable.");sc<-as.matrix(scores[,dims,drop=FALSE]);ok<-stats::complete.cases(sc);sc0<-sc[ok,,drop=FALSE]
  if(nrow(sc0)<3) .aff_abort("Too few complete observations for typology.")
  cluster_one<-function(kk){if(method=="ward"){hc<-stats::hclust(stats::dist(sc0),method="ward.D2");stats::cutree(hc,k=kk)}else{set.seed(seed+kk);stats::kmeans(sc0,centers=kk,nstart=25)$cluster}}
  candidates<-sort(unique(k_range[k_range>=2 & k_range<nrow(sc0)])); diagnostics<-data.frame(k=candidates,silhouette=NA_real_)
  if(requireNamespace("cluster",quietly=TRUE)&&length(candidates)) for(i in seq_along(candidates)){cl<-cluster_one(candidates[i]);diagnostics$silhouette[i]<-mean(cluster::silhouette(cl,stats::dist(sc0))[,3])}
  if(is.null(k)){if(any(is.finite(diagnostics$silhouette)))k<-diagnostics$k[which.max(diagnostics$silhouette)] else k<-min(3,max(2,nrow(sc0)-1))}
  cl0<-cluster_one(k);cl<-rep(NA_integer_,nrow(scores));cl[ok]<-cl0
  prof<-NULL
  if(is.data.frame(raw)&&nrow(raw)==length(cl)) {
    cats<-names(raw)[vapply(raw,function(z).aff_var_type(z)!="quantitative",logical(1))]
    prof<-do.call(rbind,lapply(cats,function(j){tt<-prop.table(table(cluster=cl,value=raw[[j]],useNA="no"),1);g<-as.data.frame(tt,stringsAsFactors=FALSE);names(g)<-c("cluster","variable_value","proportion");g$variable<-j;g}))
  }
  out<-list(source=fit,scores=sc,cluster=cl,k=k,method=method,dims=dims,diagnostics=diagnostics,profiles=prof,seed=seed)
  class(out)<-"agri_typology";out
}

#' Design-aware summaries for complex agricultural surveys
#'
#' @param design An `agri_form_design` or `survey.design` object.
#' @param variables Variables to summarize.
#' @param conf_level Confidence level.
#' @return An `agri_survey_summary` object whose `summary` table carries, per
#'  estimate, the design effect (`deff`, `deft`, `kish_deff`), the
#'  non-missing `n`, the effective sample size `n_eff = n / deff` and the
#'  design degrees of freedom, alongside the estimate and interval columns.
#' @details Since 0.4.0 each row also carries the per-estimate design
#'  effect from [form_design_deff()] (variance ratio against simple random
#'  sampling of the same size; see that page for the exact definition and
#'  its declared limitations, including that a single-sample DEFF is itself
#'  a noisy estimate). Columns present before 0.4.0 are unchanged.
#' @export
#' @examples
#' d <- data.frame(region=factor(rep(c("N","S"),each=10)),
#'   adopt=factor(sample(c("yes","no"),20,TRUE)), area=1:20,
#'   w=runif(20,.5,2))
#' if (requireNamespace("survey", quietly=TRUE)) {
#'   des <- form_design(d, weights="w")
#'   form_survey_summary(des, c("adopt","area"))
#' }
#' if (requireNamespace("survey", quietly=TRUE)) {
#'   des <- form_design(d, weights="w")
#'   form_survey_summary(des, "adopt", conf_level=.90)
#' }
#' if (requireNamespace("survey", quietly=TRUE)) {
#'   form_survey_summary(survey::svydesign(~1, data=d), "area")
#' }
form_survey_summary <- function(design, variables, conf_level=.95) {
  .aff_require("survey","complex survey summaries");des<-if(inherits(design,"agri_form_design"))design$survey_design else design
  if(is.null(des)||!inherits(des,c("survey.design","survey.design2","svyrep.design"))) .aff_abort("A valid survey design is required.")
  rows<-list()
  for(j in variables){v<-des$variables[[j]];if(is.null(v))next
    if(.aff_var_type(v)=="quantitative") {z<-survey::svymean(stats::as.formula(paste0("~",j)),des,na.rm=TRUE);ci<-stats::confint(z,level=conf_level);rows[[j]]<-data.frame(variable=j,category=NA,estimate=unname(stats::coef(z)[1]),se=unname(survey::SE(z)[1]),conf_low=ci[1,1],conf_high=ci[1,2])}
    else {z<-survey::svymean(stats::as.formula(paste0("~factor(",j,")")),des,na.rm=TRUE);ci<-stats::confint(z,level=conf_level);rows[[j]]<-data.frame(variable=j,category=sub(paste0("factor\\(",j,"\\)"),"",names(stats::coef(z))),estimate=unname(stats::coef(z)),se=unname(survey::SE(z)),conf_low=ci[,1],conf_high=ci[,2])}
  }
  summ<-if(length(rows))do.call(rbind,rows)else data.frame()
  if(nrow(summ)) {
    # 0.4.0 additive columns: per-estimate DEFF/n_eff from form_design_deff().
    estimable<-intersect(variables,names(des$variables))
    estimable<-estimable[vapply(estimable,function(j) any(!is.na(des$variables[[j]])),logical(1))]
    if(length(estimable)) {
      dt<-form_design_deff(design,estimable,conf_level=conf_level)$table
      key<-function(v,c) paste(v,ifelse(is.na(c),"\u0001NA",c),sep="\u0001")
      m<-match(key(summ$variable,as.character(summ$category)),key(dt$variable,dt$category))
      summ$deff<-dt$deff[m];summ$deft<-dt$deft[m];summ$kish_deff<-dt$kish_deff[m]
      summ$n<-dt$n[m];summ$n_eff<-dt$n_eff[m];summ$design_df<-dt$design_df[m]
    } else {
      summ$deff<-summ$deft<-summ$kish_deff<-summ$n_eff<-summ$design_df<-NA_real_;summ$n<-NA_integer_
    }
    rownames(summ)<-NULL
  }
  out<-list(summary=summ,conf_level=conf_level,design=des);class(out)<-"agri_survey_summary";out
}

#' Mosaic plot using the vcd categorical-data engine
#'
#' @param x An `agri_assoc_table` or contingency table.
#' @param shade Shade cells by residuals.
#' @param ... Passed to `vcd::mosaic`.
#' @return Invisibly returns the table.
#' @export
#' @examples
#' z<-assoc_table(data.frame(a=c("x","x","y","y"),b=c("m","m","n","m")),"a","b")
#' if(requireNamespace("vcd",quietly=TRUE)) assoc_mosaic(z)
#' if(requireNamespace("vcd",quietly=TRUE)) assoc_mosaic(z,shade=FALSE)
#' if(requireNamespace("vcd",quietly=TRUE)) assoc_mosaic(z,main="Agronomic association")
assoc_mosaic <- function(x,shade=TRUE,...) {
  .aff_require("vcd","mosaic plots");tab<-if(inherits(x,"agri_assoc_table"))x$table else as.table(x);vcd::mosaic(tab,shade=shade,...);invisible(tab)
}

#' @export
print.agri_mixed <- function(x,...){cat("Mixed-data factor analysis\nEngine:",x$engine,"\nQuantitative:",paste(x$quantitative,collapse=", "),"\nCategorical:",paste(x$categorical,collapse=", "),"\n");invisible(x)}
#' @export
print.agri_mfa <- function(x,...){cat("Multiple factor analysis\nGroups:",paste(names(x$groups),collapse=", "),"\n");print(x$eigen);invisible(x)}
#' @export
print.agri_typology <- function(x,...){cat("Exploratory typology\nMethod:",x$method,"| k:",x$k,"| dimensions:",paste(x$dims,collapse=","),"\n");if(nrow(x$diagnostics))print(x$diagnostics,row.names=FALSE);invisible(x)}
#' @export
print.agri_survey_summary <- function(x,...){cat("Design-aware survey summary\n");print(x$summary,row.names=FALSE);invisible(x)}
