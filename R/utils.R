`%||%` <- function(x, y) if (is.null(x)) y else x

.aff_abort <- function(..., call. = FALSE) stop(..., call. = call.)
.aff_warn <- function(...) warning(..., call. = FALSE)

.aff_require <- function(pkg, feature = NULL) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    msg <- sprintf("Package '%s' is required%s. Install it to use this feature.",
                   pkg, if (is.null(feature)) "" else paste0(" for ", feature))
    .aff_abort(msg)
  }
  invisible(TRUE)
}

.aff_data <- function(x) {
  if (inherits(x, "agri_form_data")) return(x$data)
  if (is.data.frame(x)) return(x)
  .aff_abort("`data` must be a data.frame or an agri_form_data object.")
}

.aff_form <- function(x) {
  if (inherits(x, "agri_form_data")) return(x)
  form_data(x)
}

.aff_col <- function(data, x) {
  if (is.character(x) && length(x) == 1L) {
    if (!x %in% names(data)) .aff_abort(sprintf("Column '%s' was not found.", x))
    return(x)
  }
  if (is.numeric(x) && length(x) == 1L) return(names(data)[x])
  .aff_abort("Columns must be supplied as one name or one column index.")
}

.aff_is_cat <- function(x) is.factor(x) || is.character(x) || is.logical(x)
.aff_is_ord <- function(x) is.ordered(x)
.aff_is_num <- function(x) is.numeric(x) || is.integer(x)

.aff_var_type <- function(x) {
  if (is.ordered(x)) return("ordinal")
  if (is.logical(x)) return("binary")
  if (is.factor(x) || is.character(x)) {
    k <- length(unique(stats::na.omit(x)))
    return(if (k == 2L) "binary" else "nominal")
  }
  if (is.numeric(x) || is.integer(x)) return("quantitative")
  class(x)[1]
}

.aff_expected <- function(tab) {
  n <- sum(tab)
  if (n <= 0) return(matrix(NA_real_, nrow(tab), ncol(tab), dimnames = dimnames(tab)))
  outer(rowSums(tab), colSums(tab)) / n
}

.aff_cramerv <- function(tab, bias_correct = TRUE) {
  tab <- as.matrix(tab); n <- sum(tab)
  if (n <= 0 || nrow(tab) < 2 || ncol(tab) < 2) return(NA_real_)
  e <- .aff_expected(tab)
  x2 <- sum((tab - e)^2 / ifelse(e == 0, NA_real_, e), na.rm = TRUE)
  phi2 <- x2 / n
  r <- nrow(tab); k <- ncol(tab)
  if (bias_correct && n > 1) {
    phi2 <- max(0, phi2 - ((k - 1) * (r - 1)) / (n - 1))
    r <- r - ((r - 1)^2) / (n - 1)
    k <- k - ((k - 1)^2) / (n - 1)
  }
  den <- min(k - 1, r - 1)
  if (!is.finite(den) || den <= 0) return(NA_real_)
  sqrt(phi2 / den)
}

.aff_eta <- function(y, g) {
  ok <- stats::complete.cases(y, g); y <- y[ok]; g <- as.factor(g[ok])
  if (!length(y) || nlevels(g) < 2) return(NA_real_)
  grand <- mean(y); ni <- table(g); mi <- tapply(y, g, mean)
  ssb <- sum(as.numeric(ni) * (mi - grand)^2)
  sst <- sum((y - grand)^2)
  if (sst == 0) return(0)
  sqrt(ssb / sst)
}

.aff_align_sign <- function(ref, boot) {
  common <- intersect(rownames(ref), rownames(boot))
  if (length(common) < 2) return(boot)
  d <- min(ncol(ref), ncol(boot))
  for (j in seq_len(d)) {
    rr <- suppressWarnings(stats::cor(ref[common, j], boot[common, j], use = "pairwise.complete.obs"))
    if (is.finite(rr) && rr < 0) boot[, j] <- -boot[, j]
  }
  boot
}

.aff_capture <- function(x) paste(utils::capture.output(print(x)), collapse = "\n")

.aff_md_table <- function(x, digits = 3) {
  if (is.null(x) || !NROW(x)) return("_No rows._")
  x <- as.data.frame(x, stringsAsFactors = FALSE)
  x[] <- lapply(x, function(z) if (is.numeric(z)) format(round(z, digits), trim = TRUE) else as.character(z))
  header <- paste0("| ", paste(names(x), collapse = " | "), " |")
  sep <- paste0("| ", paste(rep("---", ncol(x)), collapse = " | "), " |")
  rows <- apply(x, 1, function(z) paste0("| ", paste(gsub("\\|", "\\\\|", z), collapse = " | "), " |"))
  paste(c(header, sep, rows), collapse = "\n")
}


.aff_boot_ellipse <- function(draws, ok = NULL, conf_level = .95) {
  if (length(dim(draws)) != 3L || dim(draws)[2] < 2L) return(NULL)
  if (is.null(ok)) ok <- rep(TRUE, dim(draws)[3])
  rad <- sqrt(stats::qchisq(conf_level, df=2))
  out <- lapply(seq_len(dim(draws)[1]), function(i) {
    m <- cbind(draws[i,1,ok], draws[i,2,ok]); m <- matrix(as.numeric(m), ncol=2)
    m <- m[stats::complete.cases(m),,drop=FALSE]
    if (nrow(m) < 3L) return(data.frame(point=dimnames(draws)[[1]][i],n=nrow(m),center1=NA_real_,center2=NA_real_,axis1=NA_real_,axis2=NA_real_,angle=NA_real_))
    cv <- stats::cov(m); ee <- eigen(cv,symmetric=TRUE); lens <- rad*sqrt(pmax(ee$values,0)); ang <- atan2(ee$vectors[2,1],ee$vectors[1,1])*180/pi
    data.frame(point=dimnames(draws)[[1]][i],n=nrow(m),center1=mean(m[,1]),center2=mean(m[,2]),axis1=lens[1],axis2=lens[2],angle=ang)
  })
  do.call(rbind,out)
}
