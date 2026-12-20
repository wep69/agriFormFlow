# Internal metadata contracts. New maps are indexed by current row names and columns.
.aff_missing_map <- function(x) {
  d <- x$data
  if (anyDuplicated(names(d))) .aff_abort("Form metadata requires unique column names.")
  m <- x$missing_map
  if (is.null(m)) return(matrix(NA_character_, nrow(d), ncol(d),
    dimnames=list(rownames(d), names(d))))
  if (!is.matrix(m) || !is.character(m) || !identical(dim(m), dim(d)) ||
      !identical(colnames(m), names(d)) ||
      (!is.null(rownames(m)) && !identical(rownames(m), rownames(d))))
    .aff_abort("Missingness metadata is not aligned with the data; reconstruct it explicitly.")
  dimnames(m) <- list(rownames(d), names(d))
  m
}

.aff_refresh_dictionary <- function(x, d) {
  old <- x$dictionary
  fresh <- form_dictionary(d)
  if (is.null(old)) return(fresh)
  if (!is.data.frame(old) || !"variable" %in% names(old) || anyNA(old$variable) ||
      anyDuplicated(old$variable) || !setequal(old$variable, names(d)))
    .aff_abort("Dictionary variables do not match the data.")
  old <- old[match(names(d), old$variable), , drop=FALSE]
  for (v in c("type", "n_levels")) old[[v]] <- fresh[[v]]
  for (v in setdiff(names(fresh), names(old))) old[[v]] <- fresh[[v]]
  rownames(old) <- NULL
  old
}

.aff_guard_design_change <- function(x, d) {
  des <- x$design
  materialized <- inherits(des,c("survey.design","survey.design2","svyrep.design")) ||
    (inherits(des,"agri_form_design") && !is.null(des$survey_design))
  if (materialized && !identical(x$data,d))
    .aff_abort("Prepare form data before constructing a survey design; rebuild the design after recoding.")
  invisible(NULL)
}

.aff_protect_recodes <- function(x, d) {
  .aff_guard_design_change(x,d)
  m <- .aff_missing_map(x)
  for (v in names(d)) {
    hit <- !is.na(m[,v])
    if (any(hit) && !identical(as.character(x$data[[v]][hit]), as.character(d[[v]][hit])))
      .aff_abort("Recoding would change protected missingness in '", v, "'.")
    passive <- x$passive_categories %||% character()
    old <- as.character(x$data[[v]])
    hit <- !is.na(old) & paste(v, old, sep=":") %in% passive
    new <- as.character(d[[v]])
    new_passive <- !is.na(new) & paste(v,new,sep=":") %in% passive
    if (!identical(hit,new_passive) || (any(hit) && !identical(old[hit], new[hit])))
      .aff_abort("Recoding would change a passive category in '", v, "'.")
  }
  invisible(NULL)
}

.aff_check_named_list <- function(z, allowed, label) {
  if (!is.list(z) || (length(z) && (is.null(names(z)) || anyNA(names(z)) ||
      any(!nzchar(names(z))) || anyDuplicated(names(z)) || any(!names(z) %in% allowed))))
    .aff_abort("Invalid or unknown names in ", label, ".")
  invisible(NULL)
}

#' Create a metadata-aware agricultural form object
#'
#' @param data A data frame.
#' @param dictionary Optional data dictionary.
#' @param design Optional survey-design metadata or survey design object.
#' @param provenance Optional source/provenance information.
#' @return An object of class `agri_form_data`.
#' @export
#' @examples
#' d <- data.frame(region=c("A","B"), adoption=c("yes","no"))
#' form_data(d)
#' form_data(transform(d, adoption=factor(adoption)))
#' form_data(d, provenance=list(source="teaching example"))
form_data <- function(data, dictionary = NULL, design = NULL, provenance = NULL) {
  if (!is.data.frame(data)) .aff_abort("`data` must be a data.frame.")
  dict <- dictionary %||% form_dictionary(data)
  out <- list(data = data, dictionary = dict, design = design,
              missing_map = NULL, passive_categories = character(),
              provenance = provenance %||% list(), audit_log = list())
  class(out) <- "agri_form_data"
  out
}

#' Import questionnaire or form data
#'
#' @param path File path to CSV, TSV, XLSX, SAV, or RDS data.
#' @param sheet Sheet for Excel files.
#' @param ... Additional arguments passed to the reader.
#' @return An `agri_form_data` object.
#' @export
#' @examples
#' tf <- tempfile(fileext=".csv")
#' utils::write.csv(data.frame(a=1:3,b=c("x","y","x")),
#'                  tf, row.names=FALSE)
#' form_import(tf)
#' form_import(tf, na.strings=c("", "NA"))
#' form_import(tf, stringsAsFactors=FALSE)
form_import <- function(path, sheet = 1, ...) {
  ext <- tolower(tools::file_ext(path))
  dat <- switch(ext,
    csv = utils::read.csv(path, check.names = FALSE, ...),
    tsv = utils::read.delim(path, check.names = FALSE, ...),
    txt = utils::read.delim(path, check.names = FALSE, ...),
    xls =, xlsx = { .aff_require("readxl", "Excel import"); as.data.frame(readxl::read_excel(path, sheet = sheet, ...)) },
    sav =, zsav = { .aff_require("haven", "SPSS import"); as.data.frame(haven::read_sav(path, ...)) },
    dta = { .aff_require("haven", "Stata import"); as.data.frame(haven::read_dta(path, ...)) },
    rds = readRDS(path),
    .aff_abort(sprintf("Unsupported extension '.%s'.", ext))
  )
  form_data(dat, provenance = list(path = normalizePath(path, winslash="/", mustWork=FALSE), imported = Sys.time()))
}

#' Build or update a data dictionary
#'
#' @param data A data frame or `agri_form_data`.
#' @param questions Optional named character vector with question texts.
#' @param blocks Optional named character vector assigning thematic blocks.
#' @param units Optional named character vector of units.
#' @return A data frame describing variables.
#' @export
#' @examples
#' d <- data.frame(region=c("A","B"), yield=c(2.1,3.0))
#' form_dictionary(d)
#' form_dictionary(d, questions=c(region="Farm region", yield="Yield"))
#' form_dictionary(d, blocks=c(region="profile", yield="production"),
#'  units=c(yield="t/ha"))
form_dictionary <- function(data, questions = NULL, blocks = NULL, units = NULL) {
  dat <- if (inherits(data, "agri_form_data")) data$data else data
  if (!is.data.frame(dat)) .aff_abort("`data` must be a data.frame.")
  nm <- names(dat)
  get_named <- function(x, key) if (is.null(x) || is.na(match(key, names(x)))) NA_character_ else as.character(x[[key]])
  data.frame(
    variable = nm,
    question = vapply(nm, function(z) get_named(questions, z), character(1)),
    type = vapply(dat, .aff_var_type, character(1)),
    n_levels = vapply(dat, function(z) if (.aff_is_cat(z) || is.ordered(z)) length(unique(stats::na.omit(z))) else NA_integer_, integer(1)),
    block = vapply(nm, function(z) get_named(blocks, z), character(1)),
    unit = vapply(nm, function(z) get_named(units, z), character(1)),
    stringsAsFactors = FALSE
  )
}

#' Prepare variable classes and explicit recodes
#'
#' @param data A data frame or `agri_form_data`.
#' @param factors Character vector of variables to convert to factor.
#' @param ordered Named list mapping variables to ordered levels.
#' @param numeric Character vector to convert to numeric.
#' @param recode Named list of named vectors, one per variable.
#' @param trim Logical; trim surrounding white space in character columns.
#' @return Updated `agri_form_data`.
#' @details Protected cells and passive categories cannot be changed. Rebuild a
#'   materialized survey design after preparation.
#' @export
#' @examples
#' d <- data.frame(size=c("small","large"), use=c("Y","N"))
#' form_prepare(d, factors="use")
#' form_prepare(d, ordered=list(size=c("small","large")))
#' form_prepare(d, recode=list(use=c(Y="yes",N="no")))
form_prepare <- function(data, factors = NULL, ordered = list(), numeric = NULL, recode = list(), trim = TRUE) {
  x <- .aff_form(data); d <- x$data
  if (trim) for (j in names(d)) if (is.character(d[[j]])) d[[j]] <- trimws(d[[j]])
  for (j in intersect(factors %||% character(), names(d))) d[[j]] <- factor(d[[j]])
  for (j in intersect(numeric %||% character(), names(d))) d[[j]] <- suppressWarnings(as.numeric(as.character(d[[j]])))
  for (j in intersect(names(ordered), names(d))) d[[j]] <- ordered(d[[j]], levels = ordered[[j]])
  for (j in intersect(names(recode), names(d))) {
    map <- recode[[j]]; old <- as.character(d[[j]]); hit <- match(old, names(map)); old[!is.na(hit)] <- unname(map[hit[!is.na(hit)]])
    d[[j]] <- if (is.factor(d[[j]])) factor(old) else old
  }
  .aff_protect_recodes(x, d)
  x$dictionary <- .aff_refresh_dictionary(x, d); x$data <- d
  x$audit_log <- c(x$audit_log, list(list(time=Sys.time(), action="form_prepare")))
  x
}

#' Treat semantic missing categories explicitly
#'
#' @param data A data frame or `agri_form_data`.
#' @param rules Named list by variable. Each variable contains named vectors such
#'   as `dont_know`, `not_applicable`, `refused`, or `not_recorded`.
#' @param strategy `metadata` converts codes to `NA` and records reasons;
#'   `passive` keeps labelled categories for passive/specific MCA; `missing`
#'   converts to `NA`, retaining a generic protection flag for nonstructural
#'   codes and the original reason for recognized structural codes.
#' @param structural Named list of logical masks (one per row) declaring
#'   structural skips in already missing cells. Observed values are conflicts.
#' @details Reasons accumulate across calls. All recorded reasons and passive
#'   categories are protected from MCA imputation. Unlabelled NA values are
#'   not assumed to be structural. Masks must follow the original row order.
#' @return Updated `agri_form_data`.
#' @export
#' @examples
#' d <- data.frame(advice=c("yes","DK","no","NAp"))
#' form_missing(d, list(advice=list(dont_know="DK", not_applicable="NAp")))
#' form_missing(d, list(advice=list(dont_know="DK")), strategy="passive")
#' form_missing(d, list(advice=list(dont_know="DK")), strategy="missing")
form_missing <- function(data, rules = list(), strategy = c("metadata","passive","missing"), structural = list()) {
  strategy <- match.arg(strategy); x <- .aff_form(data); d <- x$data
  reason <- .aff_missing_map(x)
  .aff_check_named_list(rules, names(d), "rules")
  .aff_check_named_list(structural, names(d), "structural")
  passive <- x$passive_categories %||% character()
  structural_names <- c("not_applicable", "structural", "structural_skip", "not_asked", "skip", "ineligible")
  for (j in names(rules)) {
    rule <- rules[[j]]
    if (!is.list(rule) || (length(rule) && (is.null(names(rule)) || anyNA(names(rule)) ||
        any(!nzchar(names(rule))) || anyDuplicated(names(rule))))) .aff_abort("Invalid reasons for '",j,"'.")
    if (any(vapply(rule, function(z) !is.atomic(z) || anyNA(z), logical(1))))
      .aff_abort("Missing codes must be explicit non-NA values; use structural masks for existing NA cells.")
    codes <- unlist(lapply(rule, as.character), use.names=FALSE)
    if (anyDuplicated(codes)) .aff_abort("Overlapping missing codes in '",j,"'.")
    old <- d[[j]]; z <- as.character(old); changed <- rep(FALSE,length(z)); labels <- character()
    for (kind in names(rule)) {
      hit <- !is.na(z) & as.character(old) %in% as.character(rule[[kind]])
      if (!any(hit)) next
      if (any(!is.na(reason[hit,j]))) .aff_abort("Cannot overwrite a recorded missingness reason in '",j,"'.")
      changed <- changed | hit
      # The legacy missing strategy drops detailed nonstructural labels, not protection.
      reason[hit,j] <- if (strategy == "missing" && !kind %in% structural_names) "semantic_missing" else kind
      if (strategy == "passive") {
        lab <- paste0("[",kind,"]")
        if (lab %in% as.character(old[!hit]) && !paste(j,lab,sep=":") %in% passive) .aff_abort("Passive label collides with an existing category in '",j,"'.")
        z[hit] <- lab; labels <- c(labels,lab)
        passive <- unique(c(passive,paste(j,lab,sep=":")))
      } else z[hit] <- NA_character_
    }
    if (any(changed)) {
      if (strategy == "passive") {
        lev <- if (is.factor(old)) unique(c(levels(old),labels)) else unique(c(as.character(old[!changed]),labels))
        lev <- lev[!is.na(lev) & lev %in% z]
        d[[j]] <- factor(z,levels=lev,ordered=is.ordered(old))
      } else {
        old[changed] <- NA
        d[[j]] <- if (is.factor(old)) droplevels(old) else old
      }
    }
  }
  for (j in names(structural)) {
    hit <- structural[[j]]
    if (!is.logical(hit) || length(hit)!=nrow(d) || anyNA(hit) ||
        (!is.null(names(hit)) && !identical(names(hit),rownames(d))))
      .aff_abort("Structural mask for '",j,"' must be one aligned TRUE/FALSE value per row.")
    if (any(!is.na(d[[j]][hit]))) .aff_abort("Structural mask conflicts with an observed value in '",j,"'; resolve explicitly.")
    # A declared skip takes precedence over a prior semantic nonresponse reason.
    reason[hit,j] <- "structural_skip"
  }
  .aff_guard_design_change(x,d)
  x$dictionary <- .aff_refresh_dictionary(x,d)
  x$data <- d; x$missing_map <- reason; x$passive_categories <- passive
  x$audit_log <- c(x$audit_log, list(list(time=Sys.time(), action="form_missing", strategy=strategy,
    structural_n=vapply(structural,function(z) as.integer(sum(z)),integer(1)))))
  x
}

#' Parse multiple-response or checkbox questions
#'
#' @param data A data frame or `agri_form_data`.
#' @param variable Character name of a delimited multiple-response column.
#' @param columns Optional character vector of pre-existing binary checkbox columns.
#' @param sep Separator used in `variable`.
#' @return An `agri_multiselect` object containing binary matrix, respondent
#'   frequencies, selection frequencies, co-occurrence, and Jaccard similarity.
#' @details NA and protected cells remain unknown, not unchecked. An explicit
#'   empty string represents no selections. Checkbox columns must contain 0/1
#'   or logical values. Co-occurrence and Jaccard use pairwise observed rows;
#'   `pair_n` and `n_observed` give the corresponding denominators.
#' @export
#' @examples
#' d <- data.frame(src=c("extension;coop","coop","web;extension"))
#' form_multiselect(d, variable="src")
#' form_multiselect(d, variable="src", sep=";")
#' b <- data.frame(ext=c(1,0,1), coop=c(1,1,0)); form_multiselect(b, columns=c("ext",
#'  "coop"))
form_multiselect <- function(data, variable = NULL, columns = NULL, sep = ";") {
  x <- .aff_form(data); d <- x$data; m <- .aff_missing_map(x)
  if (!is.null(variable) && !is.null(columns)) .aff_abort("Supply only one of `variable` or `columns`.")
  protected <- function(j) !is.na(m[,j]) | (!is.na(d[[j]]) &
    paste(j,as.character(d[[j]]),sep=":") %in% (x$passive_categories %||% character()))
  if (!is.null(variable)) {
    j <- .aff_col(d, variable)
    z <- as.character(d[[j]]); z[protected(j)] <- NA_character_
    known <- !is.na(z)
    spl <- strsplit(z[known], split=sep, fixed=TRUE)
    spl <- lapply(spl, function(z) unique(trimws(z[nzchar(trimws(z))])))
    lev <- sort(unique(as.character(unlist(spl))))
    mat <- matrix(0L,nrow(d),length(lev),dimnames=list(rownames(d),lev))
    mat[!known,] <- NA_integer_
    for (i in seq_along(spl)) if (length(spl[[i]])) mat[which(known)[i],match(spl[[i]],lev)] <- 1L
    n_answered <- sum(known)
  } else {
    if (is.null(columns)) .aff_abort("Supply `variable` or `columns`.")
    cols <- .aff_mca_names(d,columns,"checkbox")
    if (!length(cols)) .aff_abort("No checkbox columns were found.")
    mat <- vapply(cols,function(j) {
      z <- d[[j]]; z[protected(j)] <- NA
      if (is.logical(z)) return(as.integer(z))
      z <- as.character(z)
      if (any(!is.na(z) & !z %in% c("0","1"))) .aff_abort("Checkbox values must be explicitly coded 0/1 or logical: '",j,"'.")
      as.integer(z)
    },integer(nrow(d)))
    mat <- matrix(mat,nrow=nrow(d),ncol=length(cols),dimnames=list(rownames(d),cols))
    n_answered <- sum(rowSums(!is.na(mat))>0L)
  }
  freq_resp <- colSums(mat > 0, na.rm=TRUE)
  n_observed <- colSums(!is.na(mat))
  n_selected <- sum(freq_resp)
  freq_sel <- if (n_selected>0) freq_resp/n_selected else rep(NA_real_,length(freq_resp))
  names(freq_sel) <- colnames(mat)
  co <- jac <- pair_n <- matrix(NA_real_,ncol(mat),ncol(mat),dimnames=list(colnames(mat),colnames(mat)))
  for (a in seq_len(ncol(mat))) for (b in seq_len(ncol(mat))) {
    ok <- !is.na(mat[,a]) & !is.na(mat[,b]); pair_n[a,b] <- sum(ok)
    if (!any(ok)) next
    aa <- mat[ok,a]>0; bb <- mat[ok,b]>0
    co[a,b] <- sum(aa & bb); uni <- sum(aa | bb)
    if (uni>0) jac[a,b] <- co[a,b]/uni
  }
  out <- list(matrix=mat, respondent_frequency=freq_resp, selection_proportion=freq_sel,
    cooccurrence=co,jaccard=jac,n_respondents=nrow(mat),n_selections=n_selected,
    n_answered=n_answered,n_observed=n_observed,
    respondent_proportion=ifelse(n_observed>0,freq_resp/n_observed,NA_real_),pair_n=pair_n)
  class(out) <- "agri_multiselect"; out
}

#' Define a complex survey design
#'
#' @param data A data frame or `agri_form_data`.
#' @param weights Optional weight variable name.
#' @param strata Optional stratum variable name.
#' @param cluster Optional PSU/cluster variable name or names.
#' @param fpc Optional finite-population correction variable name or names.
#' @param nest Passed to `survey::svydesign`.
#' @return An `agri_form_design` object. If `survey` is installed and design
#'   variables are supplied, it also contains a `survey.design` object.
#' @export
#' @examples
#' d <- data.frame(y=factor(c("a","b","a","b")), w=c(1,2,1,2), str=c(1,1,2,2), psu=1:4)
#' form_design(d, weights="w")
#' form_design(d, weights="w", strata="str", cluster="psu")
#' form_design(d)
form_design <- function(data, weights = NULL, strata = NULL, cluster = NULL, fpc = NULL, nest = TRUE) {
  d <- .aff_data(data)
  meta <- list(weights=weights, strata=strata, cluster=cluster, fpc=fpc, nest=nest)
  svy <- NULL
  if (!is.null(weights) || !is.null(strata) || !is.null(cluster) || !is.null(fpc)) {
    .aff_require("survey", "complex survey designs")
    fml <- function(z, default="~1") if (is.null(z)) stats::as.formula(default) else stats::as.formula(paste("~", paste(z, collapse="+")))
    svy <- survey::svydesign(ids=fml(cluster), strata=if(is.null(strata)) NULL else fml(strata),
                             weights=if(is.null(weights)) NULL else fml(weights),
                             fpc=if(is.null(fpc)) NULL else fml(fpc), data=d, nest=nest)
  }
  out <- list(metadata=meta, survey_design=svy, data=d); class(out) <- "agri_form_design"; out
}

#' Inspect backend capabilities
#'
#' @return Data frame of optional engines and availability.
#' @export
#' @examples
#' form_capabilities()
#' subset(form_capabilities(), available)
#' form_capabilities()[c("feature","backend","available")]
form_capabilities <- function() {
  x <- data.frame(
    feature=c("CA/MCA/JCA/subset","FAMD/MFA","specific/between-class MCA","ordered MCA","multiple-response inference","stratified/ordinal association","categorical graphics","complex surveys","MCA imputation","permutation tests","effect sizes","CA bootstrap","mixed categorical/quantitative","scale reliability","Google Sheets","Qualtrics","REDCap","ODK Central","KoboToolbox","LimeSurvey","interactive app","interactive tables","categorical PCA","interactive graphics","HTML widget export","sparse indicator spectrum","nonprobability inference"),
    backend=c("ca","FactoMineR","GDAtools","MCAvariants","MRCV","DescTools","vcd","survey","missMDA","coin","effectsize","cabootcrs","PCAmixdata","psych","googlesheets4","qualtRics","REDCapR","ruODK","robotoolbox","limonaid","shiny","DT","Gifi","plotly","htmlwidgets","Matrix","nonprobsvy"),
    stringsAsFactors=FALSE)
  x$available <- vapply(x$backend, requireNamespace, logical(1), quietly=TRUE)
  if (any(x$backend=="nonprobsvy" & x$available)) x$available[x$backend=="nonprobsvy"] <- utils::packageVersion("nonprobsvy") >= "0.3.0"
  x
}
