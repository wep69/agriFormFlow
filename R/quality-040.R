# Response-quality indices and combined review rules (0.4.0, Phase 2) -------
# Additive extension of form_response_quality()/form_quality_sensitivity()
# (R/response-quality.R, unchanged). Everything here is descriptive screening:
# respondents are "flagged for review", never classified, and no function in
# this file excludes a respondent automatically. Thresholds are always
# declared by the analyst; there are no embedded classification cut-offs.

.aff_q040_pairs <- function(pairs, item_block, label) {
  if (is.null(pairs)) pairs <- list()
  if (!is.list(pairs)) .aff_abort(label, " must be a list of item pairs, e.g. list(c(\"q1\", \"q7\")).")
  for (i in seq_along(pairs)) {
    p <- pairs[[i]]
    if (!is.character(p) || length(p) != 2L || anyNA(p) || p[1L] == p[2L])
      .aff_abort("Each ", label, " pair must name two distinct items.")
    if (!all(p %in% names(item_block)))
      .aff_abort("Unknown item in ", label, " pair: ", paste(setdiff(p, names(item_block)), collapse = ", "))
    if (item_block[[p[1L]]] != item_block[[p[2L]]])
      .aff_abort(label, " pairs must lie in the same block (common anchors): ",
                 p[1L], " / ", p[2L])
  }
  pairs
}

# Robustified Mahalanobis distances for one block of equally spaced codes.
# Median centre, shrinkage covariance and one Huber-type reweighting step.
# This is deliberately not an MCD estimator; with ordinal codes, ties and a
# small number of categories the chi-square reference p-value is only a rough
# ordering device and must not be read as a calibrated probability.
.aff_q040_mahalanobis <- function(a) {
  n <- nrow(a); p <- ncol(a)
  out <- list(d2 = rep(NA_real_, n), df = NA_integer_, p_value = rep(NA_real_, n),
              n_complete = 0L, items_used = character(), items_dropped = character(),
              shrinkage = NA_real_, note = NA_character_)
  ok <- stats::complete.cases(a)
  out$n_complete <- sum(ok)
  if (p < 2L) { out$note <- "fewer than two items"; return(out) }
  if (out$n_complete <= p + 2L) {
    out$note <- "complete cases do not exceed items + 2; distances not computed"
    return(out)
  }
  x <- a[ok, , drop = FALSE]
  sds <- apply(x, 2L, stats::sd)
  keep <- is.finite(sds) & sds > 0
  out$items_used <- colnames(a)[keep]
  out$items_dropped <- colnames(a)[!keep]
  if (sum(keep) < 2L) { out$note <- "fewer than two items with positive variance"; return(out) }
  x <- x[, keep, drop = FALSE]; p <- ncol(x)
  shrink <- max(0.05, min(0.5, p / nrow(x)))
  out$shrinkage <- shrink
  solve_cov <- function(s) {
    s <- (1 - shrink) * s + shrink * diag(diag(s), nrow = p)
    ee <- eigen(s, symmetric = TRUE)
    floor <- max(max(ee$values), .Machine$double.eps) * 1e-8
    vals <- pmax(ee$values, floor)
    list(inv = ee$vectors %*% (t(ee$vectors) / vals),
         condition = max(vals) / min(vals))
  }
  d2_of <- function(mu, inv) {
    z <- sweep(x, 2L, mu)
    rowSums((z %*% inv) * z)
  }
  mu0 <- apply(x, 2L, stats::median)
  fit0 <- solve_cov(stats::cov(x))
  d2_0 <- d2_of(mu0, fit0$inv)
  crit <- stats::qchisq(0.975, df = p)
  w <- pmin(1, sqrt(crit / pmax(d2_0, .Machine$double.eps)))
  mu1 <- colSums(x * w) / sum(w)
  z <- sweep(x, 2L, mu1)
  s1 <- crossprod(z * sqrt(w)) / max(sum(w) - 1, 1)
  fit1 <- solve_cov(s1)
  d2 <- d2_of(mu1, fit1$inv)
  out$d2[ok] <- d2
  out$df <- p
  out$p_value[ok] <- stats::pchisq(d2, df = p, lower.tail = FALSE)
  out$condition <- fit1$condition
  out$note <- paste0("median centre, shrinkage ", round(shrink, 3),
                     ", one reweighting step; chi-square p is a rough reference only")
  out
}

# Hamming near-duplicates on complete records, chunked one-hot matching.
.aff_q040_hamming <- function(z, k) {
  n <- nrow(z); p <- ncol(z)
  near <- rep(NA, n); min_h <- rep(NA_integer_, n); neighbours <- rep(NA_integer_, n)
  ok <- stats::complete.cases(z)
  idx <- which(ok)
  if (length(idx) >= 2L) {
    zz <- z[idx, , drop = FALSE]
    if (length(idx) > 10000L)
      .aff_warn("Near-duplicate search is O(n^2); ", length(idx),
                " complete records may be slow.")
    # one-hot encode column by column
    blocks <- lapply(seq_len(p), function(j) {
      lev <- sort(unique(zz[, j]))
      m <- matrix(0, nrow = nrow(zz), ncol = length(lev))
      m[cbind(seq_len(nrow(zz)), match(zz[, j], lev))] <- 1
      m
    })
    oh <- do.call(cbind, blocks)
    mh <- rep(Inf, nrow(zz)); nb <- integer(nrow(zz))
    chunk <- 1000L
    for (s in seq(1L, nrow(zz), by = chunk)) {
      e <- min(nrow(zz), s + chunk - 1L)
      matches <- oh[s:e, , drop = FALSE] %*% t(oh)
      ham <- p - matches
      ham[cbind(seq_len(e - s + 1L), s:e)] <- Inf
      mh[s:e] <- apply(ham, 1L, min)
      nb[s:e] <- rowSums(ham <= k)
    }
    near[idx] <- nb > 0L
    min_h[idx] <- as.integer(mh)
    neighbours[idx] <- nb
  }
  list(near_duplicate = near, min_hamming = min_h, neighbours = neighbours,
       n_complete = length(idx), columns = p)
}

.aff_q040_norm_text <- function(x) {
  x <- tolower(trimws(as.character(x)))
  x <- gsub("[[:space:]]+", " ", x)
  x <- sub("[.!?]+$", "", x)
  x
}

#' Additional per-respondent response-quality indices
#'
#' Computes the screening indices that complement
#' \code{\link{form_response_quality}}: even-odd consistency, declared
#' synonym/antonym pair consistency, robustified Mahalanobis distance,
#' speeding relative to the sample median duration, Hamming near-duplicates
#' and open-text emptiness/genericness. Longstring proportion and normalized
#' intra-individual variability are carried over with the same definitions as
#' in \code{form_response_quality()} so that
#' \code{\link{form_quality_rules}} can combine all signals in one place.
#' No index is a classifier and no respondent is excluded.
#'
#' @param data Data frame or metadata-aware form. Semantic absences and
#'   passive categories are masked exactly as in
#'   \code{form_response_quality()}.
#' @param blocks Named list of item names in actual presentation order, with
#'   common response anchors within each block.
#' @param levels Named list of ordered response labels for each block.
#' @param synonyms,antonyms Lists of declared item pairs, each
#'   \code{c("item_a", "item_b")}, within a single block. Synonym pairs are
#'   expected to receive similar answers; antonym pairs are expected to
#'   receive mirrored answers on the block anchors. The package cannot infer
#'   which pairs these are; undeclared pairs are not assessed.
#' @param duration Optional name of a numeric duration column in seconds.
#'   The speeding index is \code{duration / median(duration)} over observed
#'   durations, so values well below 1 mean much faster than the typical
#'   respondent in this sample.
#' @param block_durations Optional named list mapping block names to duration
#'   columns (paradata per block); the per-block ratio to that block's
#'   median is reported and the minimum ratio is carried to the person level.
#' @param text_cols Optional character columns with open-text answers.
#' @param generic_text Character vector of analyst-declared generic answers
#'   (compared after lower-casing, trimming and collapsing whitespace).
#'   No generic phrase list is embedded in the package.
#' @param hamming_k Declared Hamming distance for near-duplicate candidates
#'   (default 1). Records incomplete on the duplicate columns are not
#'   assessed (\code{NA}).
#' @param duplicate_cols Columns for the near-duplicate search; default is
#'   all declared block items.
#' @param mahalanobis Compute robustified Mahalanobis distances per block
#'   (default \code{TRUE}).
#' @param min_items Minimum observed items per block for person metrics.
#' @param min_pairs Minimum complete even-odd pairs for the even-odd
#'   correlation (the mean absolute half difference needs two pairs).
#' @return An \code{agri_quality_indices} object with per-person
#'   \code{metrics}, per-block \code{by_block}, an index \code{summary},
#'   \code{diagnostics}, \code{settings}, and the invariant fields
#'   \code{estimand}, \code{assumptions}, \code{limitations}, \code{n} and
#'   \code{call}.
#' @details Even-odd consistency pairs the 1st with the 2nd presented item,
#'   the 3rd with the 4th, and so on within each block; it reports the
#'   intra-individual Pearson correlation across pairs (minimum across
#'   blocks) and the normalized mean absolute difference between halves
#'   (maximum across blocks). A constant responder has zero variance in both
#'   halves, so the correlation is \code{NA} (counted in
#'   \code{diagnostics}) while the mean absolute difference is 0; such
#'   records are visible through longstring/IRV, not through even-odd.
#'   Synonym/antonym indices are mean normalized absolute deviations from
#'   the expected (mirrored) answer, in \code{[0, 1]}.
#'   Mahalanobis distances use a median centre, a shrinkage covariance and
#'   one reweighting step on complete cases per block; this is not an MCD
#'   estimator. Ordinal codes are treated as equally spaced, ties are
#'   pervasive, and the chi-square reference p-value is a rough ordering
#'   device only, especially with few categories or few complete cases.
#'   Speeding is relative to this sample's median, which itself shifts if
#'   many respondents are fast; it says nothing about reading time in
#'   absolute terms. Near-duplicates and identical open text can reflect
#'   genuinely homogeneous respondents (for example consistent
#'   non-adopters answering the lowest anchor throughout) and shared
#'   household or enumerator contexts; they are candidates for review, not
#'   evidence about any individual. Empty text may be legitimate
#'   non-response to an optional item.
#' @export
#' @examples
#' set.seed(41)
#' n <- 60; theta <- rnorm(n)
#' mk <- function(loc, sign = 1) as.integer(cut(
#'   sign * theta - loc + rlogis(n), c(-Inf, -1.5, -.5, .5, 1.5, Inf)))
#' d <- data.frame(q1 = mk(-1), q2 = mk(0), q3 = mk(1), q4 = mk(-.5),
#'                 q5 = mk(-1), q6 = mk(0), q7 = mk(1, -1), q8 = mk(-.5, -1),
#'                 seconds = round(rlnorm(n, log(240), .4)))
#' d[1, paste0("q", 1:8)] <- 5L; d$seconds[1] <- 18
#' idx <- form_quality_indices(d, list(scale = paste0("q", 1:8)),
#'   list(scale = 1:5), synonyms = list(c("q1", "q5"), c("q2", "q6")),
#'   antonyms = list(c("q3", "q7"), c("q4", "q8")), duration = "seconds")
#' idx$metrics[1, c("even_odd_r", "antonym_mad", "speeding_ratio")]
#'
#' ## Open text and near-duplicates (declared generic phrases only)
#' d$comment <- sample(c("uses cover crops", "no credit access", "", "ok"),
#'                     n, replace = TRUE)
#' idx2 <- form_quality_indices(d, list(scale = paste0("q", 1:8)),
#'   list(scale = 1:5), text_cols = "comment", generic_text = c("ok", "none"),
#'   hamming_k = 0L)
#' idx2$summary
#'
#' ## Two blocks with per-block paradata durations
#' d$t_scale <- d$seconds; d$t_other <- round(rlnorm(n, log(90), .4))
#' d$r1 <- mk(0); d$r2 <- mk(.5); d$r3 <- mk(-.5); d$r4 <- mk(0)
#' idx3 <- form_quality_indices(d,
#'   list(scale = paste0("q", 1:8), other = paste0("r", 1:4)),
#'   list(scale = 1:5, other = 1:5),
#'   block_durations = list(scale = "t_scale", other = "t_other"))
#' head(idx3$by_block)
form_quality_indices <- function(data, blocks, levels, synonyms = list(),
                                 antonyms = list(), duration = NULL,
                                 block_durations = list(), text_cols = NULL,
                                 generic_text = character(), hamming_k = 1L,
                                 duplicate_cols = NULL, mahalanobis = TRUE,
                                 min_items = 3L, min_pairs = 3L) {
  call <- match.call()
  d <- .aff_quality_data(data); n <- nrow(d)
  for (nm in c("blocks", "levels", "block_durations"))
    .aff_quality_named(get(nm), nm)
  if (!length(blocks) || !setequal(names(blocks), names(levels)))
    .aff_abort("Supply response levels for every named block.")
  if (!all(names(block_durations) %in% names(blocks)))
    .aff_abort("block_durations must name declared blocks only.")
  if (anyDuplicated(unlist(blocks, use.names = FALSE)))
    .aff_abort("Items must occur in only one block.")
  if (!is.numeric(min_items) || length(min_items) != 1L || !is.finite(min_items) ||
      min_items < 2 || min_items != floor(min_items))
    .aff_abort("min_items must be an integer >= 2.")
  if (!is.numeric(min_pairs) || length(min_pairs) != 1L || !is.finite(min_pairs) ||
      min_pairs < 2 || min_pairs != floor(min_pairs))
    .aff_abort("min_pairs must be an integer >= 2.")
  if (!is.numeric(hamming_k) || length(hamming_k) != 1L || !is.finite(hamming_k) ||
      hamming_k < 0 || hamming_k != floor(hamming_k))
    .aff_abort("hamming_k must be a nonnegative integer.")
  if (!is.logical(mahalanobis) || length(mahalanobis) != 1L || is.na(mahalanobis))
    .aff_abort("mahalanobis must be TRUE or FALSE.")
  if (!is.character(generic_text) || anyNA(generic_text))
    .aff_abort("generic_text must be a character vector without NA.")

  item_block <- rep(names(blocks), lengths(blocks))
  names(item_block) <- unlist(blocks, use.names = FALSE)
  synonyms <- .aff_q040_pairs(synonyms, item_block, "synonyms")
  antonyms <- .aff_q040_pairs(antonyms, item_block, "antonyms")

  codes <- list(); block_k <- integer()
  for (b in names(blocks)) {
    v <- blocks[[b]]; .aff_quality_columns(d, v, b)
    if (length(v) < min_items) .aff_abort("Block shorter than min_items: ", b)
    lev <- levels[[b]]
    if (!is.atomic(lev) || !is.null(dim(lev)) || length(lev) < 2 || anyNA(lev) ||
        anyDuplicated(as.character(lev)))
      .aff_abort("Invalid response levels: ", b)
    lev <- as.character(lev); block_k[b] <- length(lev)
    a <- vapply(v, function(j) {
      raw <- as.character(d[[j]]); z <- match(raw, lev)
      if (any(!is.na(raw) & is.na(z))) .aff_abort("Undeclared response label in ", j)
      z
    }, integer(n))
    codes[[b]] <- matrix(a, nrow = n, dimnames = list(NULL, v))
  }

  ## Per-block indices -------------------------------------------------------
  by_block <- list(); mahal_diag <- list()
  zero_var_eo <- 0L
  for (b in names(blocks)) {
    a <- codes[[b]]; k <- block_k[[b]]; p <- ncol(a)
    observed <- rowSums(!is.na(a)); eligible <- observed >= min_items
    odd <- a[, seq(1L, p, by = 2L), drop = FALSE]
    even <- a[, seq(2L, p, by = 2L), drop = FALSE]
    npair <- min(ncol(odd), ncol(even))
    odd <- odd[, seq_len(npair), drop = FALSE]
    even <- even[, seq_len(npair), drop = FALSE]
    eo_r <- rep(NA_real_, n); eo_mad <- rep(NA_real_, n); eo_pairs <- integer(n)
    for (i in seq_len(n)) {
      ok <- !is.na(odd[i, ]) & !is.na(even[i, ])
      eo_pairs[i] <- sum(ok)
      if (sum(ok) >= 2L)
        eo_mad[i] <- mean(abs(odd[i, ok] - even[i, ok])) / (k - 1L)
      if (sum(ok) >= min_pairs) {
        so <- stats::sd(odd[i, ok]); se <- stats::sd(even[i, ok])
        if (is.finite(so) && is.finite(se) && so > 0 && se > 0)
          eo_r[i] <- stats::cor(odd[i, ok], even[i, ok])
        else zero_var_eo <- zero_var_eo + 1L
      }
    }
    ls <- apply(a, 1L, .aff_quality_long) / pmax(observed, 1L)
    irv <- apply(a, 1L, function(z)
      if (sum(!is.na(z)) >= 2L) stats::sd(z, na.rm = TRUE) else NA_real_) / (k - 1L)
    ls[!eligible] <- NA_real_; irv[!eligible] <- NA_real_
    eo_r[!eligible] <- NA_real_; eo_mad[!eligible] <- NA_real_
    if (mahalanobis) {
      mh <- .aff_q040_mahalanobis(a)
    } else {
      mh <- list(d2 = rep(NA_real_, n), df = NA_integer_,
                 p_value = rep(NA_real_, n), n_complete = sum(stats::complete.cases(a)),
                 items_used = character(), items_dropped = character(),
                 shrinkage = NA_real_, note = "not requested")
    }
    mahal_diag[[b]] <- mh[c("n_complete", "df", "items_used", "items_dropped",
                            "shrinkage", "note")]
    by_block[[b]] <- data.frame(
      row_index = seq_len(n), block = b, observed = observed,
      even_odd_r = eo_r, even_odd_pairs = eo_pairs, even_odd_mad = eo_mad,
      mahalanobis_d2 = mh$d2, mahalanobis_df = mh$df,
      mahalanobis_p = mh$p_value, longstring_prop = ls, irv_normalized = irv,
      block_speeding_ratio = NA_real_, stringsAsFactors = FALSE)
  }

  ## Synonym / antonym pair deviations (pooled across declared pairs) -------
  pair_index <- function(pairs, mirror) {
    mad <- rep(NA_real_, n); np <- integer(n)
    if (!length(pairs)) return(list(mad = mad, pairs = np))
    dev <- matrix(NA_real_, nrow = n, ncol = length(pairs))
    for (i in seq_along(pairs)) {
      pr <- pairs[[i]]; b <- item_block[[pr[1L]]]; k <- block_k[[b]]
      x <- codes[[b]][, pr[1L]]; y <- codes[[b]][, pr[2L]]
      expected <- if (mirror) (k + 1L) - y else y
      dev[, i] <- abs(x - expected) / (k - 1L)
    }
    np <- rowSums(!is.na(dev))
    has <- np > 0L
    mad[has] <- rowMeans(dev[has, , drop = FALSE], na.rm = TRUE)
    list(mad = mad, pairs = np)
  }
  syn <- pair_index(synonyms, mirror = FALSE)
  ant <- pair_index(antonyms, mirror = TRUE)

  ## Speeding relative to the sample median ---------------------------------
  duration_seconds <- rep(NA_real_, n); speeding_ratio <- rep(NA_real_, n)
  duration_median <- NA_real_
  check_duration <- function(col, label) {
    .aff_quality_columns(d, col, label)
    if (length(col) != 1L) .aff_abort("One duration column required for ", label)
    z <- d[[col]]
    if (!is.numeric(z) || any(!is.na(z) & (!is.finite(z) | z < 0)))
      .aff_abort("Duration must be nonnegative finite numeric seconds or NA: ", col)
    z
  }
  if (!is.null(duration)) {
    duration_seconds <- check_duration(duration, "duration")
    if (any(!is.na(duration_seconds)))
      duration_median <- stats::median(duration_seconds, na.rm = TRUE)
    if (is.finite(duration_median) && duration_median > 0)
      speeding_ratio <- duration_seconds / duration_median
  }
  block_medians <- list()
  for (b in names(block_durations)) {
    z <- check_duration(block_durations[[b]], paste0("block_durations$", b))
    med <- if (any(!is.na(z))) stats::median(z, na.rm = TRUE) else NA_real_
    block_medians[[b]] <- med
    if (is.finite(med) && med > 0)
      by_block[[b]]$block_speeding_ratio <- z / med
  }
  bb <- do.call(rbind, unname(by_block)); rownames(bb) <- NULL

  agg <- function(col, fun) {
    m <- matrix(bb[[col]], nrow = n)  # blocks stacked in order
    apply(m, 1L, function(z) if (all(is.na(z))) NA_real_ else fun(z, na.rm = TRUE))
  }
  block_speeding_min <- agg("block_speeding_ratio", min)

  ## Near-duplicates ---------------------------------------------------------
  if (is.null(duplicate_cols)) {
    dup_mat <- do.call(cbind, unname(codes))
    dup_source <- "all declared block items"
  } else {
    .aff_quality_columns(d, duplicate_cols, "duplicate_cols")
    dup_mat <- as.matrix(as.data.frame(
      lapply(d[duplicate_cols], as.character), stringsAsFactors = FALSE))
    dup_source <- "declared duplicate_cols"
  }
  ham <- .aff_q040_hamming(dup_mat, as.integer(hamming_k))

  ## Open text ---------------------------------------------------------------
  text_empty <- rep(NA_real_, n); text_generic <- rep(NA_real_, n)
  text_dup <- rep(NA_real_, n); text_nchar <- rep(NA_real_, n)
  generic_norm <- unique(.aff_q040_norm_text(generic_text))
  generic_norm <- generic_norm[nzchar(generic_norm)]
  if (!is.null(text_cols)) {
    .aff_quality_columns(d, text_cols, "text_cols")
    empty_m <- generic_m <- dup_m <- nchar_m <-
      matrix(NA_real_, nrow = n, ncol = length(text_cols))
    for (j in seq_along(text_cols)) {
      raw <- d[[text_cols[j]]]
      if (!is.character(raw) && !is.factor(raw))
        .aff_abort("text_cols must be character or factor columns: ", text_cols[j])
      norm <- .aff_q040_norm_text(raw)
      is_empty <- is.na(raw) | !nzchar(norm)
      empty_m[, j] <- as.numeric(is_empty)
      if (length(generic_norm))
        generic_m[, j] <- as.numeric(!is_empty & norm %in% generic_norm)
      vals <- norm[!is_empty]
      counts <- table(vals)
      dup_m[!is_empty, j] <- as.numeric(counts[norm[!is_empty]] >= 2L)
      nchar_m[!is_empty, j] <- nchar(norm[!is_empty])
    }
    text_empty <- rowMeans(empty_m)
    if (length(generic_norm)) text_generic <- rowMeans(generic_m)
    has_text <- rowSums(!is.na(dup_m)) > 0L
    text_dup[has_text] <- rowMeans(dup_m[has_text, , drop = FALSE], na.rm = TRUE)
    text_nchar[has_text] <- apply(nchar_m[has_text, , drop = FALSE], 1L,
                                  stats::median, na.rm = TRUE)
  }

  metrics <- data.frame(
    row_index = seq_len(n),
    observed_items = rowSums(vapply(codes, function(a) rowSums(!is.na(a)),
                                    numeric(n))),
    even_odd_r = agg("even_odd_r", min),
    even_odd_blocks = rowSums(matrix(!is.na(bb$even_odd_r), nrow = n)),
    even_odd_mad = agg("even_odd_mad", max),
    synonym_mad = syn$mad, synonym_pairs = syn$pairs,
    antonym_mad = ant$mad, antonym_pairs = ant$pairs,
    mahalanobis_d2 = agg("mahalanobis_d2", max),
    mahalanobis_p = agg("mahalanobis_p", min),
    duration_seconds = duration_seconds,
    speeding_ratio = speeding_ratio,
    block_speeding_min_ratio = block_speeding_min,
    near_duplicate = ham$near_duplicate,
    min_hamming = ham$min_hamming,
    hamming_neighbours = ham$neighbours,
    text_empty_prop = text_empty,
    text_generic_prop = text_generic,
    text_duplicate_prop = text_dup,
    text_median_nchar = text_nchar,
    longstring_prop = agg("longstring_prop", max),
    irv_normalized = agg("irv_normalized", min),
    stringsAsFactors = FALSE)
  # df belonging to the block that produced the maximum D2
  metrics$mahalanobis_df <- NA_integer_
  if (any(!is.na(bb$mahalanobis_d2))) {
    d2m <- matrix(bb$mahalanobis_d2, nrow = n)
    dfm <- matrix(bb$mahalanobis_df, nrow = n)
    pick <- max.col(ifelse(is.na(d2m), -Inf, d2m), ties.method = "first")
    has <- rowSums(!is.na(d2m)) > 0L
    metrics$mahalanobis_df[has] <- dfm[cbind(which(has), pick[has])]
  }

  numeric_idx <- c("even_odd_r", "even_odd_mad", "synonym_mad", "antonym_mad",
                   "mahalanobis_d2", "mahalanobis_p", "speeding_ratio",
                   "block_speeding_min_ratio", "min_hamming", "text_empty_prop",
                   "text_generic_prop", "text_duplicate_prop", "longstring_prop",
                   "irv_normalized")
  summary <- do.call(rbind, lapply(numeric_idx, function(v) {
    z <- metrics[[v]]; z <- z[!is.na(z)]
    data.frame(index = v, assessed = length(z), not_assessed = n - length(z),
               median = if (length(z)) stats::median(z) else NA_real_,
               q1 = if (length(z)) unname(stats::quantile(z, .25)) else NA_real_,
               q3 = if (length(z)) unname(stats::quantile(z, .75)) else NA_real_,
               min = if (length(z)) min(z) else NA_real_,
               max = if (length(z)) max(z) else NA_real_,
               row.names = NULL, stringsAsFactors = FALSE)
  }))

  structure(list(
    metrics = metrics, by_block = bb, summary = summary,
    estimand = paste0("Per-respondent descriptive response-quality screening ",
                      "indices for this responding sample; not an estimate of ",
                      "any latent trait and not a population quantity."),
    assumptions = c(
      "Blocks list items in presentation order with common anchors; codes are equally spaced.",
      "Synonym/antonym pairs and generic text phrases are declared correctly by the analyst.",
      "Duration paradata measure comparable completion effort across respondents."),
    limitations = c(
      "Indices are review signals, not validated classifiers; genuine homogeneous respondents can score as extreme on several indices.",
      "Even-odd correlation is undefined (NA) for constant responders and noisy with few pairs or similar item locations.",
      "Mahalanobis distances treat ordinal codes as interval, use complete cases, and their chi-square p-value is a rough reference only.",
      "Speeding is relative to this sample median, which shifts with the share of fast respondents.",
      "Near-duplicates and repeated text can arise from genuinely similar respondents or shared enumerator/household context.",
      "No respondent is excluded by this object; any exclusion is a separate, documented analyst decision."),
    diagnostics = list(
      mahalanobis = mahal_diag,
      even_odd_zero_variance = zero_var_eo,
      duration_median_seconds = duration_median,
      block_duration_medians = block_medians,
      hamming = list(k = as.integer(hamming_k), source = dup_source,
                     columns = ham$columns, n_complete = ham$n_complete,
                     n_near_duplicate = sum(ham$near_duplicate, na.rm = TRUE)),
      text = list(columns = text_cols %||% character(),
                  generic_declared = length(generic_norm))),
    settings = list(blocks = blocks, levels = levels, synonyms = synonyms,
                    antonyms = antonyms, duration = duration,
                    block_durations = block_durations, text_cols = text_cols,
                    generic_text = generic_text,
                    hamming_k = as.integer(hamming_k),
                    duplicate_cols = duplicate_cols,
                    mahalanobis = mahalanobis, min_items = min_items,
                    min_pairs = min_pairs),
    n = n, call = call),
    class = "agri_quality_indices")
}

#' @export
print.agri_quality_indices <- function(x, ...) {
  cat("Response-quality indices for", x$n, "respondents (descriptive screening;\n",
      "no respondent is classified or excluded)\n", sep = "")
  print(x$summary, row.names = FALSE)
  cat("Near-duplicate candidates (Hamming <=", x$diagnostics$hamming$k, "): ",
      x$diagnostics$hamming$n_near_duplicate, " of ",
      x$diagnostics$hamming$n_complete, " complete records\n", sep = "")
  invisible(x)
}

#' Combined pre-specified review rule over quality signals
#'
#' Applies analyst-declared thresholds to the indices from
#' \code{\link{form_quality_indices}} (optionally merged with the flags of a
#' \code{\link{form_response_quality}} object) and flags respondents who
#' accumulate at least \code{min_signals} signals \emph{for review}. The
#' rule is a transparent counting device chosen before looking at outcomes,
#' not a validated classifier: no threshold is embedded in the package, no
#' respondent is excluded automatically, and a flag is not evidence about
#' any individual's honesty or effort.
#'
#' @param indices An \code{agri_quality_indices} object.
#' @param thresholds Named list of declared signal thresholds. Allowed names:
#'   \code{even_odd_r_below}, \code{even_odd_mad_above},
#'   \code{synonym_mad_above}, \code{antonym_mad_above},
#'   \code{mahalanobis_p_below}, \code{speeding_ratio_below},
#'   \code{block_speeding_ratio_below}, \code{near_duplicate} (must be
#'   \code{TRUE}; uses the \code{hamming_k} declared in
#'   \code{form_quality_indices()}), \code{text_empty_prop_at_least},
#'   \code{text_generic_prop_above}, \code{text_duplicate_prop_above},
#'   \code{longstring_prop_at_least}, \code{irv_normalized_at_most}.
#'   Declaring a threshold for an index that was not computed (for example
#'   speeding without a duration column) is an error, not a silent pass.
#' @param min_signals Minimum number of simultaneous signals required to
#'   flag a respondent for review (default 2). Signals that could not be
#'   assessed (\code{NA}) never count as present or absent: a respondent is
#'   \code{NA} (indeterminate) when the unassessed signals could still
#'   change the verdict.
#' @param quality Optional \code{agri_response_quality} object on the same
#'   respondents; each configured flag column becomes an additional signal
#'   named \code{quality::<flag>}.
#' @return An \code{agri_quality_rules} object with the logical
#'   \code{signals} matrix, per-respondent \code{review} table,
#'   \code{flagged} row positions, per-signal \code{summary}, the
#'   co-occurrence \code{overlap} matrix of signals, the distribution of
#'   signal counts, and the invariant fields \code{estimand},
#'   \code{assumptions}, \code{limitations}, \code{diagnostics}, \code{n}
#'   and \code{call}.
#' @details Because signals are correlated (a constant responder triggers
#'   longstring, low IRV and often near-duplicate status together), the
#'   overlap matrix is part of the result: \code{min_signals = 2} does not
#'   mean two independent pieces of evidence. Report the rule, the
#'   thresholds and the flagged share alongside any sensitivity analysis,
#'   for example \code{\link{form_quality_sensitivity}} or
#'   \code{\link{form_quality_sensitivity_design}}.
#' @export
#' @examples
#' set.seed(41)
#' n <- 60; theta <- rnorm(n)
#' mk <- function(loc, sign = 1) as.integer(cut(
#'   sign * theta - loc + rlogis(n), c(-Inf, -1.5, -.5, .5, 1.5, Inf)))
#' d <- data.frame(q1 = mk(-1), q2 = mk(0), q3 = mk(1), q4 = mk(-.5),
#'                 q5 = mk(-1), q6 = mk(0), q7 = mk(1, -1), q8 = mk(-.5, -1),
#'                 seconds = round(rlnorm(n, log(240), .4)))
#' d[1, paste0("q", 1:8)] <- 5L; d$seconds[1] <- 18
#' idx <- form_quality_indices(d, list(scale = paste0("q", 1:8)),
#'   list(scale = 1:5), synonyms = list(c("q1", "q5"), c("q2", "q6")),
#'   antonyms = list(c("q3", "q7"), c("q4", "q8")), duration = "seconds")
#' rules <- form_quality_rules(idx, thresholds = list(
#'   antonym_mad_above = .375, speeding_ratio_below = .4,
#'   longstring_prop_at_least = .9, irv_normalized_at_most = .05))
#' rules$flagged
#'
#' ## Merge flags from form_response_quality() as additional signals
#' q <- form_response_quality(d, list(scale = paste0("q", 1:8)),
#'   list(scale = 1:5), thresholds = list(longstring_prop = 1))
#' form_quality_rules(idx, thresholds = list(speeding_ratio_below = .4),
#'                    quality = q)$summary
#'
#' ## Signal overlap: correlated signals are not independent evidence
#' rules$overlap
form_quality_rules <- function(indices, thresholds, min_signals = 2L,
                               quality = NULL) {
  call <- match.call()
  if (!inherits(indices, "agri_quality_indices"))
    .aff_abort("indices must be an agri_quality_indices object.")
  if (!is.list(thresholds) || !length(thresholds) || is.null(names(thresholds)) ||
      anyNA(names(thresholds)) || any(!nzchar(names(thresholds))) ||
      anyDuplicated(names(thresholds)))
    .aff_abort("Declare at least one named threshold; no classification ",
               "threshold is embedded in the package.")
  if (!is.numeric(min_signals) || length(min_signals) != 1L ||
      !is.finite(min_signals) || min_signals < 1 ||
      min_signals != floor(min_signals))
    .aff_abort("min_signals must be a positive integer.")
  m <- indices$metrics; n <- indices$n
  spec <- list(
    even_odd_r_below            = list(col = "even_odd_r", dir = "below",
                                       range = c(-1, 1), needs = "even-odd pairs"),
    even_odd_mad_above          = list(col = "even_odd_mad", dir = "above",
                                       range = c(0, 1), needs = "even-odd pairs"),
    synonym_mad_above           = list(col = "synonym_mad", dir = "above",
                                       range = c(0, 1), needs = "declared synonyms"),
    antonym_mad_above           = list(col = "antonym_mad", dir = "above",
                                       range = c(0, 1), needs = "declared antonyms"),
    mahalanobis_p_below         = list(col = "mahalanobis_p", dir = "below",
                                       range = c(0, 1), needs = "mahalanobis = TRUE"),
    speeding_ratio_below        = list(col = "speeding_ratio", dir = "below",
                                       range = c(0, Inf), needs = "a duration column"),
    block_speeding_ratio_below  = list(col = "block_speeding_min_ratio",
                                       dir = "below", range = c(0, Inf),
                                       needs = "block_durations"),
    text_empty_prop_at_least    = list(col = "text_empty_prop", dir = "at_least",
                                       range = c(0, 1), needs = "text_cols"),
    text_generic_prop_above     = list(col = "text_generic_prop", dir = "above",
                                       range = c(0, 1),
                                       needs = "text_cols and generic_text"),
    text_duplicate_prop_above   = list(col = "text_duplicate_prop", dir = "above",
                                       range = c(0, 1), needs = "text_cols"),
    longstring_prop_at_least    = list(col = "longstring_prop", dir = "at_least",
                                       range = c(0, 1), needs = "item blocks"),
    irv_normalized_at_most      = list(col = "irv_normalized", dir = "at_most",
                                       range = c(0, 1), needs = "item blocks"))
  unknown <- setdiff(names(thresholds), c(names(spec), "near_duplicate"))
  if (length(unknown))
    .aff_abort("Unknown threshold(s): ", paste(unknown, collapse = ", "))
  signals <- list()
  for (nm in names(thresholds)) {
    t <- thresholds[[nm]]
    if (nm == "near_duplicate") {
      if (!isTRUE(t))
        .aff_abort("near_duplicate threshold must be TRUE (the Hamming ",
                   "distance is declared in form_quality_indices()).")
      signals[[nm]] <- m$near_duplicate
      next
    }
    s <- spec[[nm]]
    if (!is.numeric(t) || length(t) != 1L || !is.finite(t) ||
        t < s$range[1L] || t > s$range[2L])
      .aff_abort("Invalid threshold value for ", nm, ".")
    z <- m[[s$col]]
    if (all(is.na(z)))
      .aff_abort("Threshold ", nm, " declared but the index was not assessed ",
                 "for any respondent; supply ", s$needs,
                 " in form_quality_indices().")
    signals[[nm]] <- switch(s$dir,
                            below = z < t, above = z > t,
                            at_least = z >= t, at_most = z <= t)
  }
  if (!is.null(quality)) {
    if (!inherits(quality, "agri_response_quality"))
      .aff_abort("quality must be an agri_response_quality object.")
    if (quality$overview$n != n)
      .aff_abort("quality and indices cover different numbers of respondents.")
    if (!ncol(quality$flags))
      .aff_abort("quality has no configured flags; declare thresholds in ",
                 "form_response_quality() first.")
    for (nm in names(quality$flags))
      signals[[paste0("quality::", nm)]] <- quality$flags[[nm]]
  }
  if (min_signals > length(signals))
    .aff_abort("min_signals (", min_signals, ") exceeds the number of ",
               "configured signals (", length(signals), ").")
  sig <- as.data.frame(signals, check.names = FALSE)
  sm <- as.matrix(sig)
  assessed <- rowSums(!is.na(sm))
  count <- rowSums(sm == TRUE, na.rm = TRUE)
  potential <- count + (ncol(sm) - assessed)
  flagged <- ifelse(count >= min_signals, TRUE,
                    ifelse(potential < min_signals, FALSE, NA))
  review <- data.frame(row_index = seq_len(n), assessed = assessed,
                       signal_count = count, flagged_for_review = flagged)
  summary <- data.frame(
    signal = names(sig),
    assessed = vapply(sig, function(z) sum(!is.na(z)), integer(1)),
    flagged = vapply(sig, function(z) sum(z, na.rm = TRUE), integer(1)),
    row.names = NULL, stringsAsFactors = FALSE)
  summary$not_assessed <- n - summary$assessed
  summary$flag_rate <- ifelse(summary$assessed > 0,
                              summary$flagged / summary$assessed, NA_real_)
  present <- sm == TRUE; present[is.na(present)] <- FALSE
  overlap <- crossprod(present * 1)
  dimnames(overlap) <- list(names(sig), names(sig))
  count_dist <- as.data.frame(table(signal_count = factor(
    count, levels = 0:ncol(sm))), stringsAsFactors = FALSE)
  names(count_dist) <- c("signal_count", "respondents")
  count_dist$signal_count <- as.integer(as.character(count_dist$signal_count))
  structure(list(
    signals = sig, review = review, flagged = which(flagged %in% TRUE),
    summary = summary, overlap = overlap, count_distribution = count_dist,
    min_signals = as.integer(min_signals), thresholds = thresholds,
    estimand = paste0("Respondents accumulating at least ", min_signals,
                      " declared review signals; a screening count, not a ",
                      "classification of any respondent."),
    assumptions = c(
      "Thresholds and min_signals were specified by the analyst, ideally before examining outcomes.",
      "Signals merged from form_response_quality() refer to the same respondents in the same order."),
    limitations = c(
      "Flagged means flagged for review only; it is not evidence about an individual's honesty or effort and never triggers automatic exclusion.",
      "Signals are correlated, so min_signals is not a count of independent pieces of evidence; see the overlap matrix.",
      "Thresholds are analyst-declared conventions, not validated cut-offs; flagged shares move with them.",
      "Respondents with unassessed signals can be indeterminate (NA) rather than passed."),
    diagnostics = list(
      n_signals = ncol(sm), n_flagged = sum(flagged, na.rm = TRUE),
      n_indeterminate = sum(is.na(flagged)),
      flagged_share = mean(flagged, na.rm = TRUE),
      quality_merged = !is.null(quality)),
    n = n, call = call),
    class = "agri_quality_rules")
}

#' @export
print.agri_quality_rules <- function(x, ...) {
  cat("Combined review rule: >=", x$min_signals, "of", x$diagnostics$n_signals,
      "declared signals\n")
  print(x$summary, row.names = FALSE)
  cat(x$diagnostics$n_flagged, "of", x$n,
      "respondents flagged for review;", x$diagnostics$n_indeterminate,
      "indeterminate (unassessed signals).\n",
      "Flagging is not a classification and excludes nobody automatically.\n")
  invisible(x)
}

#' Design-based sensitivity of an estimate to reviewed respondents
#'
#' Design-based counterpart of \code{\link{form_quality_sensitivity}}:
#' estimates a survey mean (numeric outcome) or category proportions
#' (factor/character outcome) on the full design and on the domain retained
#' after removing respondents flagged for review, and reports the
#' displacement with a confidence interval that accounts for the overlap
#' between the two estimates (influence functions for Taylor designs,
#' replicate weights for replicate designs, via the \pkg{survey} package).
#' The retained-domain estimate answers a different estimand than the full
#' estimate; the displacement is a sensitivity diagnostic, not a bias
#' correction, and weights are not recalibrated.
#'
#' @param design An \code{agri_form_design}, \code{survey.design} or
#'   \code{svyrep.design} object.
#' @param flagged Aligned logical vector; \code{TRUE} marks a respondent
#'   flagged for review whose removal defines the sensitivity domain.
#'   \code{NA} is not accepted: resolve indeterminate cases explicitly
#'   before calling.
#' @param outcome Name of one outcome column in the design variables.
#' @param reason Nonempty explanation of the reviewed flagging rule.
#' @param conf_level Confidence level for the reported intervals.
#' @return An \code{agri_quality_sensitivity_design} object with an
#'   \code{estimates} table (full, retained and displacement, each with SE
#'   and interval), Kish effective sample sizes, and the invariant fields
#'   \code{estimand}, \code{assumptions}, \code{limitations},
#'   \code{diagnostics}, \code{n}, \code{n_eff} and \code{call}.
#' @details The flagged set is treated as fixed: uncertainty in the
#'   flagging rule itself is not propagated. Respondents with a missing
#'   outcome are outside both estimates and are counted in
#'   \code{diagnostics}. Degrees of freedom come from
#'   \code{survey::degf()}; intervals use the corresponding t quantile.
#' @export
#' @examples
#' if (requireNamespace("survey", quietly = TRUE)) {
#'   set.seed(7)
#'   d <- data.frame(y = rnorm(120, 10, 2), w = runif(120, .5, 2),
#'                   stratum = rep(1:4, each = 30), psu = rep(1:24, each = 5))
#'   d$y[1:6] <- 25
#'   des <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
#'   flagged <- seq_len(120) \%in\% 1:6
#'   form_quality_sensitivity_design(des, flagged, "y",
#'     "Illustrative reviewed flags")$estimates
#'
#'   ## Category proportions
#'   d$adopted <- factor(ifelse(d$y > 10, "yes", "no"))
#'   des2 <- form_design(d, weights = "w", strata = "stratum", cluster = "psu")
#'   form_quality_sensitivity_design(des2, flagged, "adopted",
#'     "Illustrative reviewed flags")$estimates
#'
#'   ## Replicate design
#'   rep_des <- survey::as.svrepdesign(des$survey_design, type = "JKn")
#'   form_quality_sensitivity_design(rep_des, flagged, "y",
#'     "Illustrative reviewed flags")$estimates
#' }
form_quality_sensitivity_design <- function(design, flagged, outcome, reason,
                                            conf_level = 0.95) {
  call <- match.call()
  .aff_require("survey", "design-based quality sensitivity")
  u <- .aff_unwrap_design(design); des <- u$design
  vars <- des$variables
  n <- nrow(vars)
  if (!is.logical(flagged) || !is.null(dim(flagged)) || length(flagged) != n ||
      anyNA(flagged) || all(flagged))
    .aff_abort("flagged must be an aligned logical vector without NA, ",
               "retaining at least one respondent.")
  if (!is.character(outcome) || length(outcome) != 1L || is.na(outcome) ||
      !outcome %in% names(vars))
    .aff_abort("outcome must name one column of the design variables.")
  if (!is.character(reason) || length(reason) != 1L || is.na(reason) ||
      !nzchar(trimws(reason)))
    .aff_abort("Supply a nonempty review reason.")
  if (!is.numeric(conf_level) || length(conf_level) != 1L ||
      !is.finite(conf_level) || conf_level <= 0 || conf_level >= 1)
    .aff_abort("conf_level must lie in (0, 1).")
  y_raw <- vars[[outcome]]
  if (is.numeric(y_raw) || is.logical(y_raw)) {
    terms <- outcome
    y_mat <- matrix(as.numeric(y_raw), ncol = 1L, dimnames = list(NULL, outcome))
    outcome_type <- "mean"
  } else if (is.factor(y_raw) || is.character(y_raw)) {
    lev <- if (is.factor(y_raw)) levels(y_raw)
           else sort(unique(y_raw[!is.na(y_raw)]))
    if (length(lev) < 2L) .aff_abort("Categorical outcome needs two or more levels.")
    terms <- paste0(outcome, "=", lev)
    y_mat <- vapply(lev, function(l) as.numeric(y_raw == l), numeric(n))
    colnames(y_mat) <- terms
    outcome_type <- "proportion"
  } else {
    .aff_abort("outcome must be numeric, logical, factor or character.")
  }
  observed <- !is.na(y_raw)
  if (!any(observed & !flagged))
    .aff_abort("No retained respondent has an observed outcome.")
  keep <- as.numeric(!flagged)
  work <- vars
  y_names <- paste0(".aff_q040_y", seq_along(terms))
  for (j in seq_along(terms)) {
    work[[y_names[j]]] <- y_mat[, j]
    work[[paste0(y_names[j], "_keep")]] <- y_mat[, j] * keep
  }
  work$.aff_q040_keep <- keep
  work$.aff_q040_observed <- observed
  des$variables <- work
  if (!all(observed)) des <- des[observed, ]
  f_full <- stats::as.formula(paste("~", paste(y_names, collapse = " + ")))
  full_fit <- survey::svymean(f_full, des, na.rm = FALSE, influence = TRUE)
  # One svyratio per term: with several numerators survey returns influence
  # functions for the first ratio only.
  dom_fits <- lapply(y_names, function(nm)
    survey::svyratio(stats::as.formula(paste0("~", nm, "_keep")),
                     ~.aff_q040_keep, des, influence = TRUE))
  est_full <- as.numeric(stats::coef(full_fit))
  est_dom <- vapply(dom_fits, function(f) as.numeric(stats::coef(f))[1L],
                    numeric(1))
  p <- length(terms)
  if (inherits(des, "svyrep.design")) {
    rw <- des$repweights
    if (inherits(rw, "repweights_compressed"))
      rw <- rw$weights[rw$index, , drop = FALSE]
    rw <- as.matrix(rw)
    if (!is.null(des$combined.weights) && !des$combined.weights)
      rw <- rw * des$pweights
    yo <- y_mat[observed, , drop = FALSE]
    ko <- keep[observed]
    rep_full <- sweep(crossprod(rw, yo), 1L, colSums(rw), "/")
    rep_dom <- sweep(crossprod(rw, yo * ko), 1L,
                     as.numeric(crossprod(rw, ko)), "/")
    reps <- cbind(rep_full, rep_dom)
    centre <- if (isTRUE(des$mse)) c(est_full, est_dom) else colMeans(reps)
    dev <- sweep(reps, 2L, centre)
    vcov_all <- des$scale * crossprod(dev * sqrt(des$rscales))
  } else {
    inf <- cbind(attr(full_fit, "influence"),
                 do.call(cbind, lapply(dom_fits, function(f)
                   as.numeric(attr(f, "influence")))))
    if (is.null(inf) || nrow(inf) != sum(observed))
      .aff_abort("Influence functions unavailable for this design; ",
                 "supply a Taylor or replicate survey design.")
    vcov_all <- survey::svyrecvar(inf, des$cluster, des$strata, des$fpc,
                                  postStrata = des$postStrata)
  }
  vcov_all <- as.matrix(vcov_all)
  se_full <- sqrt(pmax(diag(vcov_all)[seq_len(p)], 0))
  se_dom <- sqrt(pmax(diag(vcov_all)[p + seq_len(p)], 0))
  disp <- est_dom - est_full
  var_disp <- diag(vcov_all)[p + seq_len(p)] + diag(vcov_all)[seq_len(p)] -
    2 * diag(vcov_all[seq_len(p), p + seq_len(p), drop = FALSE])
  se_disp <- sqrt(pmax(var_disp, 0))
  df <- survey::degf(des)
  crit <- if (is.finite(df) && df > 0) stats::qt(1 - (1 - conf_level) / 2, df = df)
          else stats::qnorm(1 - (1 - conf_level) / 2)
  w_all <- if (inherits(des, "svyrep.design")) des$pweights
           else 1 / des$prob
  kish <- function(w) if (length(w) && sum(w) > 0) sum(w)^2 / sum(w^2) else NA_real_
  n_eff_full <- kish(w_all)
  n_eff_dom <- kish(w_all[keep[observed] == 1])
  estimates <- data.frame(
    term = terms, estimate_full = est_full, se_full = se_full,
    ci_full_lower = est_full - crit * se_full,
    ci_full_upper = est_full + crit * se_full,
    estimate_retained = est_dom, se_retained = se_dom,
    ci_retained_lower = est_dom - crit * se_dom,
    ci_retained_upper = est_dom + crit * se_dom,
    displacement = disp, se_displacement = se_disp,
    ci_displacement_lower = disp - crit * se_disp,
    ci_displacement_upper = disp + crit * se_disp,
    row.names = NULL, stringsAsFactors = FALSE)
  structure(list(
    estimates = estimates, outcome = outcome, outcome_type = outcome_type,
    reason = reason, conf_level = conf_level,
    flagged = which(flagged),
    estimand = paste0("Design-based ", outcome_type, " of ", outcome,
                      " in the full responding sample versus the domain ",
                      "retained after removing reviewed respondents; the ",
                      "displacement is a sensitivity diagnostic."),
    assumptions = c(
      "The declared survey design (weights, strata, clusters) is correct.",
      "The flagged set is fixed and was defined by a documented review rule."),
    limitations = c(
      "The retained-domain estimate targets a different population than the full estimate; displacement is not a bias correction.",
      "Weights are not recalibrated after removing flagged respondents.",
      "Uncertainty in the flagging rule itself is not propagated into the displacement interval.",
      "Flagging for review is not a classification of any respondent."),
    diagnostics = list(
      design_class = class(des), degf = df,
      n_flagged = sum(flagged), n_outcome_missing = sum(!observed),
      n_full = sum(observed), n_retained = sum(observed & !flagged)),
    n = n, n_eff = c(full = n_eff_full, retained = n_eff_dom), call = call),
    class = "agri_quality_sensitivity_design")
}

#' @export
print.agri_quality_sensitivity_design <- function(x, ...) {
  cat("Design-based quality sensitivity for", x$outcome,
      "(", x$diagnostics$n_flagged, "flagged for review of", x$n, ")\n")
  print(x$estimates, row.names = FALSE)
  cat("Reason:", x$reason, "\n")
  invisible(x)
}
