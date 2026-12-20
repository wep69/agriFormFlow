#' Analyze an ordinal or Likert-style questionnaire block
#'
#' @param data A data frame or `agri_form_data`.
#' @param items Ordered/ordinal item names.
#' @param levels Optional common ordered levels.
#' @param conf_level Confidence level for category proportions.
#' @return An `agri_likert` object with item distributions and ordinal summaries.
#' @export
#' @examples
#' lev <- c("low","mid","high")
#' d <- data.frame(q1=ordered(c("low","mid","high","mid"), levels=lev),
#'                 q2=ordered(c("mid","mid","high","low"), levels=lev))
#' form_likert(d,c("q1","q2"))
#' form_likert(d,"q1")
#' form_likert(transform(d,q1=as.character(q1)),c("q1","q2"),levels=c("low","mid","high"))
form_likert <- function(data,items,levels=NULL,conf_level=.95) {
  d<-.aff_data(data)
  blocks<-NULL
  if(is.list(items)) {
    if(is.null(names(items))||any(!nzchar(names(items)))) names(items)<-paste0("Block",seq_along(items))
    blocks<-lapply(items,function(v)intersect(as.character(v),names(d))); items<-unique(unlist(blocks,use.names=FALSE))
  } else items<-intersect(as.character(items),names(d))
  if(!length(items)).aff_abort("No Likert items were found.")
  if(!is.null(levels))for(j in items)d[[j]]<-ordered(d[[j]],levels=levels)
  for(j in items)if(!is.ordered(d[[j]])) .aff_warn(sprintf("Item '%s' is not an ordered factor; its current level order will be used.",j))
  z<-stats::qnorm(1-(1-conf_level)/2);rows<-list();summ<-list()
  for(j in items){x<-if(is.ordered(d[[j]]))d[[j]]else ordered(d[[j]]);tt<-table(x,useNA="no");n<-sum(tt);p<-as.numeric(tt)/max(1,n);se<-sqrt(p*(1-p)/max(1,n));rows[[j]]<-data.frame(item=j,category=names(tt),n=as.numeric(tt),proportion=p,conf_low=pmax(0,p-z*se),conf_high=pmin(1,p+z*se));score<-as.numeric(x);med<-stats::median(score,na.rm=TRUE);summ[[j]]<-data.frame(item=j,n=sum(!is.na(score)),median_category=if(is.finite(med))levels(x)[max(1,min(length(levels(x)),round(med)))]else NA_character_,median_score=med,IQR=stats::IQR(score,na.rm=TRUE))}
  block_summary<-block_distribution<-NULL
  if(!is.null(blocks)) {
    block_summary<-do.call(rbind,lapply(names(blocks),function(b){it<-blocks[[b]];mat<-as.data.frame(lapply(d[it],function(x)as.numeric(if(is.ordered(x))x else ordered(x))));rs<-rowMeans(mat,na.rm=TRUE);rs[rowSums(!is.na(mat))==0]<-NA_real_;data.frame(block=b,n_items=length(it),respondents_with_any=sum(is.finite(rs)),mean_item_score=mean(rs,na.rm=TRUE),median_item_score=stats::median(rs,na.rm=TRUE),IQR=stats::IQR(rs,na.rm=TRUE))}))
    block_distribution<-do.call(rbind,lapply(names(blocks),function(b){it<-blocks[[b]];zz<-unlist(lapply(d[it],function(x)as.character(x)),use.names=FALSE);tt<-table(zz,useNA="no");data.frame(block=b,category=names(tt),n=as.integer(tt),proportion=as.numeric(tt)/max(1,sum(tt)),stringsAsFactors=FALSE)}))
  }
  out<-list(distribution=do.call(rbind,rows),summary=do.call(rbind,summ),items=items,blocks=blocks,block_summary=block_summary,block_distribution=block_distribution,conf_level=conf_level);class(out)<-"agri_likert";out
}

#' Internal-consistency diagnostics for a planned questionnaire scale
#'
#' @param data A data frame or `agri_form_data`.
#' @param items Item names intended a priori to measure one construct.
#' @param backend Currently `psych`.
#' @return An `agri_form_scale` object. This function does not decide whether
#' the items form a scientifically valid construct.
#' @export
#' @examples
#' set.seed(2); d<-data.frame(q1=sample(1:5,40,TRUE),q2=sample(1:5,40,TRUE),
#'  q3=sample(1:5,40,TRUE))
#' if(requireNamespace("psych",quietly=TRUE)) form_scale(d,c("q1","q2","q3"))
#' if(requireNamespace("psych",quietly=TRUE)) form_scale(form_data(d),c("q1","q2","q3"))
#' if(requireNamespace("psych",quietly=TRUE)) form_scale(d,c("q1","q2","q3"),
#'  backend="psych")
form_scale <- function(data,items,backend=c("psych")) {
  backend<-match.arg(backend);.aff_require("psych","scale reliability diagnostics");d<-.aff_data(data);items<-intersect(items,names(d));if(length(items)<2).aff_abort("At least two planned scale items are required.")
  z<-as.data.frame(lapply(d[items],function(x)if(is.numeric(x))x else as.numeric(ordered(x))));fit<-psych::alpha(z,check.keys=FALSE,warnings=FALSE,na.rm=TRUE)
  out<-list(items=items,alpha=unname(fit$total$raw_alpha),standardized_alpha=unname(fit$total$std.alpha),item_stats=fit$item.stats,alpha_drop=fit$alpha.drop,backend_fit=fit,engine="psych::alpha");class(out)<-"agri_form_scale";out
}

#' Fit hierarchical log-linear models to multiway categorical tables
#'
#' @param data Raw data, `agri_form_data`, or a contingency table.
#' @param formula Hierarchical log-linear formula, for example `~ region * adoption +
#'  extension * adoption`.
#' @param fit Logical; if `FALSE`, return only the constructed multiway table.
#' @return An `agri_loglinear` object using `MASS::loglm`.
#' @export
#' @examples
#' set.seed(3)
#' d <- data.frame(region=factor(sample(c("N","S"),100,TRUE)),
#'   adopt=factor(sample(c("yes","no"),100,TRUE)),
#'   extension=factor(sample(c("yes","no"),100,TRUE)))
#' if(requireNamespace("MASS",quietly=TRUE)) assoc_loglinear(d,
#'  ~region*adopt+extension*adopt)
#' if(requireNamespace("MASS",quietly=TRUE)) assoc_loglinear(d,~region+adopt+extension)
#' if(requireNamespace("MASS",quietly=TRUE)) assoc_loglinear(d,~region*adopt*extension,
#'  fit=FALSE)
assoc_loglinear <- function(data,formula,fit=TRUE) {
  .aff_require("MASS","log-linear models");vars<-all.vars(formula)
  if(inherits(data,"table")){tab<-data}else{d<-.aff_data(data);if(any(!vars%in%names(d))).aff_abort("Some formula variables were not found.");tab<-stats::xtabs(stats::reformulate(vars),data=d)}
  model<-if(fit)MASS::loglm(formula,data=tab)else NULL
  out<-list(table=tab,formula=formula,fit=model,deviance=if(fit)unname(model$lrt)else NA_real_,df=if(fit)unname(model$df)else NA_real_,p_value=if(fit)stats::pchisq(model$lrt,model$df,lower.tail=FALSE)else NA_real_,engine="MASS::loglm");class(out)<-"agri_loglinear";out
}

#' Import form data from supported online services
#'
#' @param source `sheets`, `qualtrics`, `redcap`, `odk`, `kobo`, or `limesurvey`.
#' @param ... Service-specific arguments. Google Sheets uses arguments of
#' `googlesheets4::read_sheet`; Qualtrics uses `qualtRics::fetch_survey`;
#' REDCap uses `REDCapR::redcap_read`; ODK uses `ruODK::odata_submission_get`;
#' KoboToolbox uses `robotoolbox::kobo_data`; LimeSurvey uses
#'  `limonaid::limer_get_responses`.
#' @return An `agri_form_data` object with connector provenance.
#' @export
#' @examples
#' if(FALSE) form_import_connector("sheets",
#'  ss="https://docs.google.com/spreadsheets/d/...",sheet=1)
#' if(FALSE) form_import_connector("qualtrics",surveyID="SV_xxxxx")
#' if (FALSE) form_import_connector("redcap",
#'   redcap_uri="https://example.org/redcap/api/",
#'   token=Sys.getenv("REDCAP_TOKEN"))
form_import_connector <- function(source=c("sheets","qualtrics","redcap","odk","kobo","limesurvey"),...) {
  source<-match.arg(source);args<-list(...)
  dat<-switch(source,
    sheets={.aff_require("googlesheets4","Google Sheets import");as.data.frame(do.call(googlesheets4::read_sheet,args))},
    qualtrics={.aff_require("qualtRics","Qualtrics import");as.data.frame(do.call(qualtRics::fetch_survey,args))},
    redcap={.aff_require("REDCapR","REDCap import");res<-do.call(REDCapR::redcap_read,args);as.data.frame(res$data)},
    odk={
      pkg <- paste0("ru", "ODK")
      .aff_require(pkg,"ODK Central import")
      reader <- getExportedValue(pkg,"odata_submission_get")
      res<-do.call(reader,args)
      if(is.data.frame(res))as.data.frame(res)else if(is.data.frame(res$value))as.data.frame(res$value)else .aff_abort("ODK response was not returned as a rectangular data frame. Use ruODK parsing options before importing.")},
    kobo={.aff_require("robotoolbox","KoboToolbox import");reader<-getExportedValue("robotoolbox","kobo_data");res<-do.call(reader,args);if(is.data.frame(res))as.data.frame(res)else .aff_abort("KoboToolbox response was not rectangular; inspect robotoolbox parsing options.")},
    limesurvey={.aff_require("limonaid","LimeSurvey import");reader<-getExportedValue("limonaid","limer_get_responses");res<-do.call(reader,args);if(is.data.frame(res))as.data.frame(res)else .aff_abort("LimeSurvey response was not returned as a data frame.")})
  form_data(dat,provenance=list(connector=source,imported=Sys.time()))
}

#' @export
print.agri_likert <- function(x,...){cat("Ordinal/Likert block\nItems:",paste(x$items,collapse=", "),"\n");print(x$summary,row.names=FALSE);invisible(x)}
#' @export
print.agri_form_scale <- function(x,...){cat(sprintf("Scale reliability diagnostics (%s)\nRaw alpha: %.3f | Standardized alpha: %.3f\n",x$engine,x$alpha,x$standardized_alpha));cat("Reliability does not by itself establish unidimensionality or construct validity.\n");invisible(x)}
#' @export
print.agri_loglinear <- function(x,...){cat("Hierarchical log-linear model\n",deparse(x$formula),"\n");if(!is.null(x$fit))cat(sprintf("Likelihood-ratio G2 = %.3f, df = %.0f, p = %s\n",x$deviance,x$df,format.pval(x$p_value,digits=3)));invisible(x)}
