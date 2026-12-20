# Work on a masked copy, never modify the form or infer an absence reason.
.aff_quality_data <- function(data) {
  x <- .aff_form(data); d <- x$data
  if (!nrow(d) || anyDuplicated(names(d))) .aff_abort("Nonempty data with unique columns required.")
  m <- .aff_missing_map(x)
  for (v in names(d)) {
    if (!is.atomic(d[[v]]) || !is.null(dim(d[[v]]))) .aff_abort("Quality diagnostics require atomic vector columns: ",v)
    hit <- !is.na(m[,v]) | (!is.na(d[[v]]) & paste(v,as.character(d[[v]]),sep=":") %in% (x$passive_categories %||% character()))
    d[[v]][hit] <- NA
  }
  d
}
.aff_quality_named <- function(z,label) {
  if (!is.list(z) || (length(z) && (is.null(names(z)) || anyNA(names(z)) || any(!nzchar(names(z))) || anyDuplicated(names(z))))) .aff_abort("Invalid named list: ",label)
  invisible(NULL)
}
.aff_quality_columns <- function(d,v,label) {
  if(!is.character(v)||!length(v)||anyNA(v)||anyDuplicated(v)||!all(v%in%names(d))) .aff_abort("Invalid columns for ",label)
  invisible(NULL)
}
.aff_quality_long <- function(z) {
  r <- rle(z); a <- r$lengths[!is.na(r$values)]
  if(length(a)) max(a) else NA_integer_
}
.aff_quality_rate <- function(x) if(any(!is.na(x))) mean(x,na.rm=TRUE) else NA_real_

#' Evaluate explicitly declared logical consistency rules
#' @param data Data frame or metadata-aware form.
#' @param rules Named list of functions of the masked data frame. Return TRUE for a
#'  violation, FALSE for no violation, or NA for not assessed, one per row.
#' @return An agri_form_consistency object with flags and aggregate summary.
#' @details Semantic and structural absences and passive categories are masked. The
#'  analyst must encode applicability explicitly. No row is excluded; errors are not
#'  replaced by passing results.
#' @export
#' @examples
#' d <- data.frame(area=c(2,1,NA), irrigated=c(1,3,2))
#' form_consistency(d,list(area=function(d) d$irrigated>d$area))
form_consistency <- function(data,rules) {
  d <- .aff_quality_data(data); .aff_quality_named(rules,"rules")
  if(!length(rules)) .aff_abort("Declare at least one consistency rule.")
  flags <- lapply(names(rules),function(n) {
    if(!is.function(rules[[n]])) .aff_abort("Rule must be a function: ",n)
    z <- rules[[n]](d)
    if(!is.logical(z)||!is.null(dim(z))||length(z)!=nrow(d)||(!is.null(names(z))&&!identical(names(z),rownames(d)))) .aff_abort("Rule must return an aligned logical vector: ",n)
    unname(z)
  })
  names(flags) <- names(rules)
  flags <- as.data.frame(flags,check.names=FALSE)
  summary <- data.frame(rule=names(flags),assessed=vapply(flags,function(z) sum(!is.na(z)),integer(1)),flagged=vapply(flags,function(z) sum(z,na.rm=TRUE),integer(1)),row.names=NULL)
  summary$not_assessed <- nrow(d)-summary$assessed
  summary$flag_rate <- ifelse(summary$assessed>0,summary$flagged/summary$assessed,NA_real_)
  structure(list(flags=flags,summary=summary,n=nrow(d)),class="agri_form_consistency")
}

#' Descriptive questionnaire response quality diagnostics
#' @param data Data frame or metadata-aware form.
#' @param blocks Named list of item names in actual presentation order, with common
#'  response anchors within each block.
#' @param levels Named list of ordered response labels for each block (at least two),
#'  including unobserved legitimate levels.
#' @param agreement Optional named list of raw agreement labels for agreement-format
#'  blocks only. Do not reverse score items for style diagnostics.
#' @param duration Optional name of a numeric duration column in seconds.
#' @param duplicate_cols Explicit columns for exact complete-response duplicate
#'  candidates; omit to disable.
#' @param rules Optional named consistency functions as in form_consistency().
#' @param thresholds Named list of optional thresholds: longstring_prop (minimum),
#'  irv_max (maximum normalized SD), extreme_prop (minimum), agreement_prop (minimum),
#'  min_seconds (strict lower duration bound). No defaults for flags.
#' @param min_items Minimum observed items per block for person metrics (at least two).
#' @return An agri_response_quality object with individual block metrics, item
#'  floor/ceiling rates, flags, aggregate summaries and settings. Flags are review
#'  signals only.
#' @details Missing responses break consecutive runs. Longstring proportion uses
#'  observed count; IRV is sample SD of equally spaced codes and normalized by the
#'  scale range. Extreme and raw agreement rates are descriptive, not trait-adjusted.
#'  No automatic exclusions or population inference. Duplicate candidates require
#'  complete matching selected columns and may reflect genuine agreement. Durations
#'  must be nonnegative finite seconds; zero is permitted. Thresholds are not validated
#'  classifiers.
#' @export
#' @examples
#' d <- data.frame(a=c(1,2,3),b=c(1,3,2),c=c(1,2,1))
#' form_response_quality(d,list(scale=c("a","b","c")),
#'   list(scale=1:3),thresholds=list(longstring_prop=1))
form_response_quality <- function(data,blocks,levels,agreement=list(),duration=NULL,
                                  duplicate_cols=NULL,rules=list(),thresholds=list(),min_items=3L) {
  d <- .aff_quality_data(data); n <- nrow(d)
  for(nm in c("blocks","levels","agreement","rules","thresholds")) .aff_quality_named(get(nm),nm)
  if(!length(blocks)||!setequal(names(blocks),names(levels))||!all(names(agreement)%in%names(blocks))) .aff_abort("Supply response levels for every named block and agreement labels only for declared blocks.")
  if(!is.numeric(min_items)||length(min_items)!=1L||!is.finite(min_items)||min_items<2||min_items!=floor(min_items)) .aff_abort("min_items must be an integer >= 2.")
  allowed <- c("longstring_prop","irv_max","extreme_prop","agreement_prop","min_seconds")
  if(!all(names(thresholds)%in%allowed)) .aff_abort("Unknown threshold.")
  for(k in names(thresholds)) {
    t <- thresholds[[k]]
    if(!is.numeric(t)||length(t)!=1L||!is.finite(t)||t<0||(k!="min_seconds"&&t>1)) .aff_abort("Invalid threshold: ",k)
  }
  if("min_seconds"%in%names(thresholds)&&is.null(duration)) .aff_abort("min_seconds requires a duration column.")
  if("agreement_prop"%in%names(thresholds)&&!length(agreement)) .aff_abort("agreement_prop requires explicit agreement labels.")
  if(any(grepl("::",names(blocks),fixed=TRUE))||any(names(blocks)%in%c("global","rule"))) .aff_abort("Reserved block identifier.")
  if(anyDuplicated(unlist(blocks,use.names=FALSE))) .aff_abort("Items must occur in only one block.")
  metrics <- items <- list(); flags <- list()
  add_flag <- function(key,z,t,lower=FALSE,strict=FALSE) {
    if(is.null(t)) return(invisible(NULL))
    flags[[key]] <<- if(lower) {if(strict) z<t else z<=t} else z>=t
  }
  for(b in names(blocks)) {
    v <- blocks[[b]]; .aff_quality_columns(d,v,b)
    if(length(v)<min_items) .aff_abort("Block shorter than min_items: ",b)
    lev <- levels[[b]]
    if(!is.atomic(lev)||!is.null(dim(lev))||length(lev)<2||anyNA(lev)||anyDuplicated(as.character(lev))) .aff_abort("Invalid response levels: ",b)
    lev <- as.character(lev); k <- length(lev)
    agree <- agreement[[b]]
    if(!is.null(agree)&&(!length(agree)||anyNA(agree)||!all(as.character(agree)%in%lev))) .aff_abort("Invalid agreement labels: ",b)
    a <- vapply(v,function(j) {
      raw <- as.character(d[[j]]); z <- match(raw,lev)
      if(any(!is.na(raw)&is.na(z))) .aff_abort("Undeclared response label in ",j)
      z
    },integer(n))
    a <- matrix(a,nrow=n,dimnames=list(NULL,v))
    observed <- rowSums(!is.na(a)); eligible <- observed>=min_items
    ls <- apply(a,1,.aff_quality_long); irv <- apply(a,1,function(z) if(sum(!is.na(z))>=2) stats::sd(z,na.rm=TRUE) else NA_real_)
    extreme <- rowSums(a==1L|a==k,na.rm=TRUE)/pmax(observed,1L)
    ag <- if(is.null(agree)) rep(NA_real_,n) else rowSums(matrix(a%in%match(as.character(agree),lev),nrow=n)&!is.na(a))/pmax(observed,1L)
    lp <- ls/pmax(observed,1L); irvn <- irv/(k-1L)
    ls[!eligible] <- lp[!eligible] <- irv[!eligible] <- irvn[!eligible] <- extreme[!eligible] <- ag[!eligible] <- NA_real_
    metrics[[b]] <- data.frame(row_index=seq_len(n),block=b,observed=observed,missing=length(v)-observed,longstring=ls,longstring_prop=lp,irv=irv,irv_normalized=irvn,extreme_prop=extreme,agreement_prop=ag)
    den <- colSums(!is.na(a)); floor_n <- colSums(a==1L,na.rm=TRUE); ceiling_n <- colSums(a==k,na.rm=TRUE)
    items[[b]] <- data.frame(block=b,item=v,observed=den,missing=n-den,floor_n=floor_n,ceiling_n=ceiling_n,floor_prop=ifelse(den>0,floor_n/den,NA_real_),ceiling_prop=ifelse(den>0,ceiling_n/den,NA_real_),row.names=NULL)
    add_flag(paste(b,"longstring",sep="::"),lp,thresholds$longstring_prop)
    add_flag(paste(b,"low_irv",sep="::"),irvn,thresholds$irv_max,TRUE)
    add_flag(paste(b,"extreme",sep="::"),extreme,thresholds$extreme_prop)
    if(!is.null(agree)) add_flag(paste(b,"agreement",sep="::"),ag,thresholds$agreement_prop)
  }
  duration_summary <- NULL
  if(!is.null(duration)) {
    .aff_quality_columns(d,duration,"duration"); if(length(duration)!=1L) .aff_abort("One duration column required.")
    z <- d[[duration]]
    if(!is.numeric(z)||any(!is.na(z)&(!is.finite(z)|z<0))) .aff_abort("Duration must be nonnegative finite numeric seconds or NA.")
    duration_summary <- data.frame(observed=sum(!is.na(z)),missing=sum(is.na(z)),median_seconds=if(any(!is.na(z))) stats::median(z,na.rm=TRUE) else NA_real_)
    add_flag("global::fast",z,thresholds$min_seconds,TRUE,TRUE)
  }
  if(!is.null(duplicate_cols)) {
    .aff_quality_columns(d,duplicate_cols,"duplicate_cols"); z <- d[duplicate_cols]; ok <- stats::complete.cases(z)
    dup <- rep(NA,n); zz <- z[ok,,drop=FALSE]; dup[ok] <- duplicated(zz)|duplicated(zz,fromLast=TRUE)
    flags[["global::duplicate_candidate"]] <- dup
  }
  if(length(rules)) {
    cc <- form_consistency(data,rules)
    for(k in names(cc$flags)) flags[[paste("rule",k,sep="::")]] <- cc$flags[[k]]
  }
  f <- if(length(flags)) as.data.frame(flags,check.names=FALSE) else data.frame(row.names=seq_len(n))
  fm <- as.matrix(f); assessed <- if(ncol(f)) rowSums(!is.na(fm)) else integer(n); counts <- if(ncol(f)) rowSums(fm==TRUE,na.rm=TRUE) else integer(n)
  review <- data.frame(row_index=seq_len(n),assessed=assessed,flag_count=counts,review=ifelse(assessed>0,counts>0,NA))
  summary <- data.frame(indicator=names(flags) %||% character(),assessed=vapply(flags,function(z) sum(!is.na(z)),integer(1)),flagged=vapply(flags,function(z) sum(z,na.rm=TRUE),integer(1)),row.names=NULL)
  summary$not_assessed <- n-summary$assessed
  summary$flag_rate <- ifelse(summary$assessed>0,summary$flagged/summary$assessed,NA_real_)
  overview <- data.frame(n=n,assessed=sum(assessed>0),flagged=sum(counts>0),not_assessed=sum(assessed==0))
  structure(list(metrics=do.call(rbind,unname(metrics)),items=do.call(rbind,unname(items)),flags=f,review=review,summary=summary,overview=overview,duration=duration_summary,settings=list(blocks=blocks,levels=levels,agreement=agreement,thresholds=thresholds,min_items=min_items,duplicate_cols=duplicate_cols,duration=duration,rule_names=names(rules))),class="agri_response_quality")
}

#' Describe raw agreement and extreme response styles
#' @inheritParams form_response_quality
#' @return An agri_response_quality object; style measures are in metrics.
#' @export
form_response_style <- function(data,blocks,levels,agreement=list(),min_items=3L) {
  form_response_quality(data,blocks,levels,agreement=agreement,min_items=min_items)
}

#' Compare full and explicitly reviewed subsets without modifying input
#' @param data Data frame or metadata-aware form with no attached survey design.
#' @param exclude Explicit aligned logical vector; TRUE excludes a reviewed row in the
#'  sensitivity analysis only.
#' @param analysis Function receiving the same input type as data; returns an analysis
#'  object.
#' @param reason Nonempty explanation for the reviewed exclusions.
#' @return List with full and sensitivity results, counts, excluded positions and reason.
#' @details No flag-derived automatic filtering. Metadata, missingness and audit trail
#'  are retained for form objects. Attached designs are rejected because subsetting may
#'  change the estimand or variance. A stochastic callback should set its own
#'  reproducible seed.
#' @export
#' @examples
#' d <- data.frame(y=1:4)
#' form_quality_sensitivity(d,c(FALSE,FALSE,FALSE,TRUE),
#'   function(d) mean(d$y),"Illustrative reviewed exclusion")
form_quality_sensitivity <- function(data,exclude,analysis,reason) {
  d <- .aff_data(data); n <- nrow(d)
  if(!is.logical(exclude)||!is.null(dim(exclude))||length(exclude)!=n||anyNA(exclude)||(!is.null(names(exclude))&&!identical(names(exclude),rownames(d)))||all(exclude)) .aff_abort("Supply an aligned logical exclusion vector retaining at least one row.")
  if(!is.function(analysis)||!is.character(reason)||length(reason)!=1L||is.na(reason)||!nzchar(trimws(reason))) .aff_abort("Supply an analysis function and a nonempty review reason.")
  sub <- data
  if(inherits(data,"agri_form_data")) {
    if(!is.null(data$design)) .aff_abort("Sensitivity subsetting with attached survey designs is not supported.")
    sub$data <- d[!exclude,,drop=FALSE]; sub$missing_map <- .aff_missing_map(data)[!exclude,,drop=FALSE]
    sub$dictionary <- .aff_refresh_dictionary(data,sub$data)
    sub$audit_log <- c(data$audit_log,list(list(action="quality_sensitivity",reason=reason,excluded=which(exclude))))
  } else sub <- d[!exclude,,drop=FALSE]
  list(full=analysis(data),sensitivity=analysis(sub),n_full=n,n_sensitivity=sum(!exclude),excluded=which(exclude),reason=reason)
}

#' @export
interpret.agri_response_quality <- function(x,language=c("en","pt-BR"),...) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  c(sprintf(tr("Of %d responses, %d had at least one configured review signal; %d had no assessed signals.","De %d respostas, %d apresentaram ao menos um sinal de revis\u00e3o configurado; %d n\u00e3o tiveram sinais avaliados."),x$overview$n,x$overview$flagged,x$overview$not_assessed),tr("Signals may be correlated and reflect genuine responses. No automatic exclusion or inference of carelessness is justified.","Os sinais podem ser correlacionados e refletir respostas genu\u00ednas. N\u00e3o justificam exclus\u00e3o autom\u00e1tica nem infer\u00eancia de desaten\u00e7\u00e3o."))
}
#' @export
interpret.agri_form_consistency <- function(x,language=c("en","pt-BR"),...) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  c(sprintf(tr("%d explicit consistency rules evaluated; %d rule-response violations (not unique respondents).","%d regras expl\u00edcitas de consist\u00eancia avaliadas; %d viola\u00e7\u00f5es regra-resposta (n\u00e3o respondentes distintos)."),nrow(x$summary),sum(x$summary$flagged)),tr("Unavailable evaluations are not counted as passes. Review the rules and source records.","Avalia\u00e7\u00f5es indispon\u00edveis n\u00e3o contam como aprova\u00e7\u00f5es. Revise as regras e os registros de origem."))
}
