#' Audit form-data quality before analysis
#'
#' @param data A data frame or `agri_form_data`.
#' @param rare_threshold Proportion below which a category is flagged as rare.
#' @param high_cardinality Number of levels above which a categorical variable is flagged.
#' @return An `agri_form_audit` object.
#' @export
#' @examples
#' d <- data.frame(region=c("A","A","B",NA), use=c("yes","yes","no","yes"))
#' form_audit(d)
#' form_audit(d, rare_threshold=.30)
#' form_audit(form_data(d), high_cardinality=2)
form_audit <- function(data, rare_threshold = 0.05, high_cardinality = 20) {
  x <- .aff_form(data); d <- x$data
  info <- data.frame(variable=names(d), type=vapply(d,.aff_var_type,character(1)),
                     n_nonmissing=vapply(d,function(z)sum(!is.na(z)),integer(1)),
                     missing_n=vapply(d,function(z)sum(is.na(z)),integer(1)),
                     missing_pct=vapply(d,function(z)mean(is.na(z))*100,numeric(1)),
                     unique_n=vapply(d,function(z)length(unique(stats::na.omit(z))),integer(1)), stringsAsFactors=FALSE)
  rare <- do.call(rbind, lapply(names(d), function(j) {
    if (!.aff_is_cat(d[[j]]) && !is.ordered(d[[j]])) return(NULL)
    tt <- prop.table(table(d[[j]], useNA="no")); hit <- tt < rare_threshold
    if (!any(hit)) return(NULL)
    data.frame(variable=j, category=names(tt)[hit], proportion=as.numeric(tt[hit]), stringsAsFactors=FALSE)
  }))
  dup <- duplicated(d)
  constant <- info$variable[info$unique_n <= 1]
  high <- info$variable[info$unique_n > high_cardinality & info$type %in% c("nominal","binary","ordinal")]
  m <- .aff_missing_map(x)
  info$protected_n <- as.integer(colSums(!is.na(m)))
  info$unlabelled_na_n <- vapply(names(d),function(v) sum(is.na(d[[v]]) & is.na(m[,v])),integer(1))
  ix <- which(!is.na(m),arr.ind=TRUE)
  reasons <- data.frame(variable=names(d)[ix[,2]],reason=m[ix],stringsAsFactors=FALSE)
  if (nrow(reasons)) {
    reasons <- as.data.frame(table(reasons),stringsAsFactors=FALSE)
    reasons <- reasons[reasons$Freq>0L,,drop=FALSE]
  }
  out <- list(n=nrow(d), p=ncol(d), variables=info, rare_categories=rare %||% data.frame(),
              duplicate_rows=sum(dup), constant_variables=constant, high_cardinality=high,
              semantic_missing=reasons %||% data.frame(), passive_categories=x$passive_categories,
              design=x$design)
  class(out) <- "agri_form_audit"; out
}

#' Build an auditable analysis plan for form data
#'
#' @param data A data frame or `agri_form_data`.
#' @param variables Variables to consider. Default uses all columns.
#' @param outcome Optional focal variable.
#' @param design Optional `agri_form_design`, `survey.design`, or metadata.
#' @param goal `explore`, `association`, `dimension`, or `typology`.
#' @param sparse_expected Threshold for flagging small expected counts.
#' @return An `agri_form_plan` object explaining recommended methods and reasons.
#' @export
#' @examples
#' d <- data.frame(region=factor(c("A","A","B","B")),
#'                 adoption=factor(c("yes","no","yes","yes")),
#'                 area=c(2,4,5,8))
#' form_plan(d)
#' form_plan(d, outcome="adoption", goal="association")
#' form_plan(d, variables=c("region","adoption"), goal="dimension")
form_plan <- function(data, variables = NULL, outcome = NULL, design = NULL,
                      goal = c("explore","association","dimension","typology"), sparse_expected = 5) {
  goal <- match.arg(goal); x <- .aff_form(data); d <- x$data
  vars <- variables %||% names(d); vars <- intersect(vars, names(d)); if (!length(vars)) .aff_abort("No analysis variables remain.")
  types <- stats::setNames(vapply(d[vars], .aff_var_type, character(1)), vars)
  des <- design %||% x$design
  is_complex <- inherits(des, c("survey.design","survey.design2","svyrep.design")) || inherits(des,"agri_form_design") && !is.null(des$survey_design)
  rec <- data.frame(stage=character(), method=character(), reason=character(), stringsAsFactors=FALSE)
  add <- function(stage, method, reason) rec <<- rbind(rec, data.frame(stage=stage,method=method,reason=reason,stringsAsFactors=FALSE))
  add("quality", "form_audit", "Audit missingness, duplicates, rare categories, class consistency, and semantic nonresponse before inferential analysis.")
  if (length(vars) >= 2) {
    cats <- names(types)[types %in% c("nominal","binary","ordinal")]; nums <- names(types)[types=="quantitative"]
    if (length(cats) >= 2) add("association", if (is_complex) "Rao-Scott chi-square" else "Pearson/exact/permutation selected by table diagnostics",
                               if (is_complex) "Sampling weights/strata/clusters invalidate simple-random-sample chi-square reference distributions." else "Association tests should depend on expected counts, ordinality, pairing, and stratification rather than p-value selection.")
    if (length(cats) == length(vars) && length(vars) >= 3) add("dimension", "MCA (adjusted by default)", "Three or more categorical questionnaire variables are naturally represented by MCA; adjusted inertia is easier to interpret than raw indicator inertia.")
    if (length(cats) == 2 && length(vars)==2) add("dimension", "CA", "A two-way contingency table can be decomposed using chi-square geometry, profiles, masses, inertia, contributions, and cos-squared quality.")
    if (length(cats) > 0 && length(nums) > 0) add("dimension", "FAMD / PCAmix", "The selected form contains both categorical and quantitative variables.")
    if (goal=="typology" && length(cats)>=2) add("typology", "MCA scores followed by stability-aware clustering", "Typologies should be built in a reduced categorical factor space and reported as exploratory groups.")
  }
  sparse <- list()
  if (!is.null(outcome) && outcome %in% vars) {
    for (v in setdiff(vars,outcome)) if (types[[v]] %in% c("nominal","binary","ordinal") && types[[outcome]] %in% c("nominal","binary","ordinal")) {
      tab <- table(d[[v]], d[[outcome]], useNA="no")
      e <- .aff_expected(tab); prop_small <- if(length(e)) mean(e < sparse_expected) else NA_real_
      sparse[[v]] <- data.frame(variable=v, outcome=outcome, min_expected=min(e,na.rm=TRUE), prop_expected_below_threshold=prop_small)
    }
  }
  warnings <- character()
  if (length(x$passive_categories)) warnings <- c(warnings, "Semantic categories marked as passive are available; consider specific MCA instead of silently deleting them.")
  if (is_complex) warnings <- c(warnings, "Complex survey design detected: use design-aware estimates and Rao-Scott/Wald inference.")
  out <- list(goal=goal, variables=vars, types=types, outcome=outcome, design=des,
              recommendations=rec, sparse_checks=if(length(sparse))do.call(rbind,sparse) else data.frame(), warnings=warnings,
              audit=form_audit(x))
  class(out) <- "agri_form_plan"; out
}

#' Summarize form variables
#'
#' @param data A data frame or `agri_form_data`.
#' @param variables Optional variables.
#' @param conf_level Confidence level for binomial category proportions.
#' @return An `agri_form_summary` object with categorical and quantitative summaries.
#' @export
#' @examples
#' d <- data.frame(region=c("A","B","A"), area=c(2,5,4))
#' form_summary(d)
#' form_summary(d, variables="region")
#' form_summary(d, conf_level=.90)
form_summary <- function(data, variables = NULL, conf_level = 0.95) {
  d <- .aff_data(data); vars <- intersect(variables %||% names(d), names(d)); z <- stats::qnorm(1-(1-conf_level)/2)
  cat_rows <- list(); num_rows <- list()
  for (j in vars) {
    x <- d[[j]]
    if (.aff_is_cat(x) || is.ordered(x)) {
      tt <- table(x, useNA="ifany"); n <- sum(tt); p <- as.numeric(tt)/max(1,n); se <- sqrt(p*(1-p)/max(1,n))
      cat_rows[[j]] <- data.frame(variable=j, category=names(tt), n=as.numeric(tt), proportion=p,
                                  conf_low=pmax(0,p-z*se), conf_high=pmin(1,p+z*se), stringsAsFactors=FALSE)
    } else if (.aff_is_num(x)) {
      num_rows[[j]] <- data.frame(variable=j, n=sum(!is.na(x)), mean=mean(x,na.rm=TRUE), sd=stats::sd(x,na.rm=TRUE),
                                  median=stats::median(x,na.rm=TRUE), q1=stats::quantile(x,.25,na.rm=TRUE,names=FALSE),
                                  q3=stats::quantile(x,.75,na.rm=TRUE,names=FALSE), min=min(x,na.rm=TRUE), max=max(x,na.rm=TRUE))
    }
  }
  out <- list(categorical=if(length(cat_rows))do.call(rbind,cat_rows)else data.frame(),
              quantitative=if(length(num_rows))do.call(rbind,num_rows)else data.frame(), conf_level=conf_level)
  class(out) <- "agri_form_summary"; out
}

#' @export
print.agri_form_audit <- function(x, ...) { cat("agriFormFlow data audit\n", sprintf("Rows: %d | Variables: %d | Duplicate rows: %d\n",x$n,x$p,x$duplicate_rows)); print(x$variables,row.names=FALSE); if(nrow(x$rare_categories)){cat("\nRare categories:\n");print(x$rare_categories,row.names=FALSE)}; invisible(x) }
#' @export
print.agri_form_plan <- function(x, ...) { cat("agriFormFlow analysis plan\nGoal:",x$goal,"\n\n"); print(x$recommendations,row.names=FALSE); if(length(x$warnings))cat("\nWarnings:\n-",paste(x$warnings,collapse="\n- "),"\n"); invisible(x) }
#' @export
print.agri_form_summary <- function(x, ...) { if(nrow(x$categorical)){cat("Categorical summary\n");print(x$categorical,row.names=FALSE)}; if(nrow(x$quantitative)){cat("\nQuantitative summary\n");print(x$quantitative,row.names=FALSE)}; invisible(x) }
#' @export
print.agri_multiselect <- function(x, ...) { cat("Multiple-response item\nRespondents:",x$n_respondents,"| Selections:",x$n_selections,"\n"); print(x$respondent_frequency); invisible(x) }
#' @export
print.agri_form_design <- function(x, ...) { cat("agriFormFlow survey design\n"); print(x$metadata); if(!is.null(x$survey_design))cat("survey.design object created.\n"); invisible(x) }
