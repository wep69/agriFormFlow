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
#' form_dictionary(d, blocks=c(region="profile", yield="production"), units=c(yield="t/ha"))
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
  x$data <- d; x$dictionary <- form_dictionary(d,
    questions=stats::setNames(x$dictionary$question, x$dictionary$variable),
    blocks=stats::setNames(x$dictionary$block, x$dictionary$variable),
    units=stats::setNames(x$dictionary$unit, x$dictionary$variable))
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
#'   converts to `NA` without retaining reason labels.
#' @return Updated `agri_form_data`.
#' @export
#' @examples
#' d <- data.frame(advice=c("yes","DK","no","NAp"))
#' form_missing(d, list(advice=list(dont_know="DK", not_applicable="NAp")))
#' form_missing(d, list(advice=list(dont_know="DK")), strategy="passive")
#' form_missing(d, list(advice=list(dont_know="DK")), strategy="missing")
form_missing <- function(data, rules, strategy = c("metadata","passive","missing")) {
  strategy <- match.arg(strategy); x <- .aff_form(data); d <- x$data
  reason <- matrix(NA_character_, nrow(d), ncol(d), dimnames=list(NULL,names(d)))
  passive <- x$passive_categories %||% character()
  for (j in intersect(names(rules), names(d))) {
    z <- as.character(d[[j]])
    for (kind in names(rules[[j]])) {
      vals <- as.character(rules[[j]][[kind]])
      hit <- !is.na(z) & z %in% vals
      reason[hit, j] <- kind
      if (strategy == "passive") {
        lab <- paste0("[", kind, "]")
        z[hit] <- lab
        passive <- unique(c(passive, paste(j, lab, sep=":")))
      } else z[hit] <- NA_character_
    }
    d[[j]] <- if (strategy == "passive") factor(z) else if (is.factor(d[[j]])) factor(z) else z
  }
  x$data <- d
  if (strategy != "missing") x$missing_map <- reason
  x$passive_categories <- passive
  x$audit_log <- c(x$audit_log, list(list(time=Sys.time(), action="form_missing", strategy=strategy)))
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
#' @export
#' @examples
#' d <- data.frame(src=c("extension;coop","coop","web;extension"))
#' form_multiselect(d, variable="src")
#' form_multiselect(d, variable="src", sep=";")
#' b <- data.frame(ext=c(1,0,1), coop=c(1,1,0)); form_multiselect(b, columns=c("ext","coop"))
form_multiselect <- function(data, variable = NULL, columns = NULL, sep = ";") {
  d <- .aff_data(data)
  if (!is.null(variable)) {
    j <- .aff_col(d, variable); spl <- strsplit(as.character(d[[j]]), split=sep, fixed=TRUE)
    spl <- lapply(spl, function(z) unique(trimws(z[nzchar(trimws(z))])))
    lev <- sort(unique(unlist(spl)))
    mat <- matrix(0L, nrow(d), length(lev), dimnames=list(NULL,lev))
    for (i in seq_along(spl)) if (length(spl[[i]])) mat[i, match(spl[[i]], lev)] <- 1L
  } else {
    if (is.null(columns)) .aff_abort("Supply `variable` or `columns`.")
    cols <- intersect(columns, names(d)); if (!length(cols)) .aff_abort("No checkbox columns were found.")
    mat <- as.matrix(data.frame(lapply(d[cols], function(z) as.integer(as.numeric(as.character(z)) > 0))))
    colnames(mat) <- cols
  }
  freq_resp <- colSums(mat > 0, na.rm=TRUE)
  freq_sel <- freq_resp / max(1, sum(freq_resp))
  co <- crossprod(mat)
  jac <- matrix(0, ncol(mat), ncol(mat), dimnames=list(colnames(mat),colnames(mat)))
  for (a in seq_len(ncol(mat))) for (b in seq_len(ncol(mat))) {
    inter <- sum(mat[,a] > 0 & mat[,b] > 0); uni <- sum(mat[,a] > 0 | mat[,b] > 0); jac[a,b] <- if (uni) inter/uni else NA_real_
  }
  out <- list(matrix=mat, respondent_frequency=freq_resp, selection_proportion=freq_sel,
              cooccurrence=co, jaccard=jac, n_respondents=nrow(mat), n_selections=sum(freq_resp))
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
    feature=c("CA/MCA/JCA/subset","FAMD/MFA","specific/between-class MCA","ordered MCA","multiple-response inference","stratified/ordinal association","categorical graphics","complex surveys","MCA imputation","permutation tests","effect sizes","CA bootstrap","mixed categorical/quantitative","scale reliability","Google Sheets","Qualtrics","REDCap","ODK Central","KoboToolbox","LimeSurvey","interactive app","interactive tables"),
    backend=c("ca","FactoMineR","GDAtools","MCAvariants","MRCV","DescTools","vcd","survey","missMDA","coin","effectsize","cabootcrs","PCAmixdata","psych","googlesheets4","qualtRics","REDCapR","ruODK","robotoolbox","limonaid","shiny","DT"),
    stringsAsFactors=FALSE)
  x$available <- vapply(x$backend, requireNamespace, logical(1), quietly=TRUE)
  x
}
