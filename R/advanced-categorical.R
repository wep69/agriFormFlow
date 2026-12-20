# Advanced categorical and survey workflows ---------------------------------

.aff_binary01 <- function(x, name = "variable") {
  if (is.logical(x)) return(as.integer(x))
  if (is.numeric(x) || is.integer(x)) {
    u <- sort(unique(stats::na.omit(x)))
    if (all(u %in% c(0, 1))) return(as.integer(x))
  }
  z <- factor(x)
  if (nlevels(z) != 2L) .aff_abort(sprintf("`%s` must have exactly two observed levels.", name))
  as.integer(z) - 1L
}

.aff_unwrap_design <- function(x) {
  if (inherits(x, "agri_form_design")) {
    des <- x$survey_design
    if (is.null(des)) .aff_abort("The agri_form_design does not contain a survey design. Define weights/strata/clusters first.")
    return(list(design = des, wrapper = x))
  }
  if (inherits(x, c("survey.design", "survey.design2", "svyrep.design")))
    return(list(design = x, wrapper = NULL))
  .aff_abort("`design` must be an agri_form_design, survey.design, or svyrep.design object.")
}

#' Stratified association analysis
#'
#' Analyze association between two categorical variables while controlling one
#' or more stratifying variables. General Cochran-Mantel-Haenszel statistics are
#' reported, and 2 x 2 x K tables additionally receive a common odds ratio,
#' stratum-specific odds ratios, and a Breslow-Day homogeneity test.
#'
#' @param data A data frame or `agri_form_data`.
#' @param x,y Names of the two categorical variables.
#' @param strata One or more stratifying variable names.
#' @param conf_level Confidence level for stratum-specific odds ratios.
#' @param correction Continuity correction passed to `stats::mantelhaen.test`
#'   and the Breslow-Day test for 2 x 2 x K tables.
#' @return An `agri_assoc_stratified` object.
#' @export
#' @examples
#' set.seed(101)
#' d <- data.frame(training=factor(sample(c("yes","no"),180,TRUE)),
#'   adoption=factor(sample(c("yes","no"),180,TRUE)),
#'   region=factor(sample(c("Coast","Plateau","Valley"),180,TRUE)))
#' assoc_stratified(d,"training","adoption","region")
#' assoc_stratified(d,"training","adoption","region",conf_level=.90)
#' d$system <- factor(sample(c("irrigated","rainfed"),180,TRUE))
#' assoc_stratified(d,"training","adoption",c("region","system"))
assoc_stratified <- function(data, x, y, strata, conf_level = .95, correction = FALSE) {
  .aff_require("vcdExtra", "stratified Cochran-Mantel-Haenszel analysis")
  d <- .aff_data(data); x <- .aff_col(d, x); y <- .aff_col(d, y)
  strata <- as.character(strata)
  if (!length(strata) || any(!strata %in% names(d))) .aff_abort("All `strata` variables must exist in `data`.")
  keep <- stats::complete.cases(d[c(x, y, strata)])
  dd <- d[keep, c(x, y, strata), drop = FALSE]
  if (!nrow(dd)) .aff_abort("No complete observations remain for the stratified analysis.")
  sf <- if (length(strata) == 1L) factor(dd[[strata]]) else interaction(dd[strata], drop = TRUE, lex.order = TRUE, sep = " | ")
  dat <- data.frame(.x = factor(dd[[x]]), .y = factor(dd[[y]]), .stratum = sf)
  tab <- stats::xtabs(~ .x + .y + .stratum, data = dat, drop.unused.levels = TRUE)
  if (any(dim(tab)[1:2] < 2L)) .aff_abort("Both focal variables need at least two observed levels after stratification.")
  cmh <- vcdExtra::CMHtest(tab, overall = TRUE)
  overall <- if (!is.null(cmh$ALL)) as.data.frame(cmh$ALL$table) else NULL
  mh <- bd <- NULL; strata_or <- NULL
  if (dim(tab)[1] == 2L && dim(tab)[2] == 2L) {
    mh <- stats::mantelhaen.test(tab, correct = correction, conf.level = conf_level)
    .aff_require("DescTools", "Breslow-Day homogeneity test")
    bd <- DescTools::BreslowDayTest(tab, OR = unname(mh$estimate), correct = correction)
    z <- stats::qnorm(1 - (1-conf_level)/2)
    strata_or <- do.call(rbind, lapply(seq_len(dim(tab)[3]), function(k) {
      m <- as.matrix(tab[,,k]); corrected <- any(m == 0)
      a <- m[1,1]; b <- m[1,2]; c <- m[2,1]; e <- m[2,2]
      if (corrected) { a<-a+.5; b<-b+.5; c<-c+.5; e<-e+.5 }
      lor <- log((a*e)/(b*c)); se <- sqrt(1/a+1/b+1/c+1/e)
      data.frame(stratum=dimnames(tab)[[3]][k], odds_ratio=exp(lor),
                 conf_low=exp(lor-z*se), conf_high=exp(lor+z*se),
                 haldane_correction=corrected, stringsAsFactors=FALSE)
    }))
  }
  out <- list(table=tab, x=x, y=y, strata=strata, n=sum(tab), cmh=cmh,
              overall=overall, mantel_haenszel=mh, breslow_day=bd,
              stratum_odds_ratios=strata_or, conf_level=conf_level,
              correction=correction)
  class(out) <- "agri_assoc_stratified"; out
}

#' Analyze paired or repeated categorical responses
#'
#' Selects McNemar, exact McNemar, Stuart-Maxwell, Bowker symmetry, or
#' Cochran's Q according to the paired response structure.
#'
#' @param data Raw paired data or a square contingency matrix/table.
#' @param before,after Names of two paired response variables.
#' @param variables Three or more repeated binary variables for Cochran's Q.
#' @param method `auto`, `mcnemar`, `mcnemar_exact`, `stuart_maxwell`,
#'   `bowker`, or `cochran_q`.
#' @param conf_level Confidence level used by exact McNemar.
#' @return An `agri_assoc_paired` object.
#' @export
#' @examples
#' tab <- matrix(c(42,12,5,41),2,byrow=TRUE,
#'   dimnames=list(before=c("adopt","not"),after=c("adopt","not")))
#' assoc_paired(tab)
#' d <- data.frame(pre=c("no","no","yes","no","yes","yes"),
#'                 post=c("yes","no","yes","yes","yes","no"))
#' assoc_paired(d,"pre","post",method="mcnemar_exact")
#' q <- data.frame(t1=c(1,1,0,0,1,0),t2=c(1,0,0,1,1,0),t3=c(1,1,1,0,0,0))
#' assoc_paired(q,variables=c("t1","t2","t3"))
assoc_paired <- function(data, before = NULL, after = NULL, variables = NULL,
                         method = c("auto","mcnemar","mcnemar_exact","stuart_maxwell","bowker","cochran_q"),
                         conf_level = .95) {
  method <- match.arg(method); tab <- NULL; repeated <- NULL
  if (is.matrix(data) || inherits(data,"table")) {
    tab <- as.matrix(data)
    if (length(dim(tab)) != 2L || nrow(tab) != ncol(tab)) .aff_abort("Paired contingency input must be a square two-way table.")
  } else {
    d <- .aff_data(data)
    if (!is.null(variables)) {
      variables <- intersect(as.character(variables), names(d))
      if (length(variables) < 3L) .aff_abort("`variables` must contain at least three repeated binary variables for Cochran's Q.")
      repeated <- as.data.frame(lapply(variables, function(v) .aff_binary01(d[[v]],v)))
      names(repeated) <- variables
    } else {
      if (is.null(before) || is.null(after)) .aff_abort("Supply `before` and `after`, or `variables` for repeated binary responses.")
      before <- .aff_col(d,before); after <- .aff_col(d,after)
      tab <- table(d[[before]],d[[after]],useNA="no")
      if (nrow(tab) != ncol(tab)) .aff_abort("Paired multicategory responses must form a square table with matching response categories.")
    }
  }
  selected <- method
  if (selected == "auto") {
    if (!is.null(repeated)) selected <- "cochran_q"
    else if (nrow(tab) == 2L) selected <- "mcnemar"
    else selected <- "stuart_maxwell"
  }
  if (selected == "cochran_q") {
    if (is.null(repeated)) .aff_abort("Cochran's Q requires raw data with three or more binary `variables`.")
    .aff_require("DescTools","Cochran's Q test")
    res <- DescTools::CochranQTest(as.matrix(repeated))
  } else {
    if (is.null(tab)) .aff_abort("The selected paired test requires two paired categorical responses or a square table.")
    res <- switch(selected,
      mcnemar = stats::mcnemar.test(tab),
      mcnemar_exact = {
        if(nrow(tab)!=2L || ncol(tab)!=2L) .aff_abort("Exact McNemar requires a 2 x 2 paired table.")
        b <- unname(tab[1,2]); c <- unname(tab[2,1]); disc <- b + c
        if(disc == 0) {
          res <- structure(list(statistic=c(discordant=0), parameter=NULL, p.value=1,
            estimate=c(`paired odds ratio`=NA_real_), conf.int=c(0,Inf),
            null.value=c(`paired odds ratio`=1), alternative="two.sided",
            method="Exact conditional McNemar test", data.name="paired contingency table"), class="htest")
          attr(res$conf.int,"conf.level") <- conf_level
          res
        } else {
          bt <- stats::binom.test(b, disc, p=.5, alternative="two.sided", conf.level=conf_level)
          pci <- unname(bt$conf.int)
          orci <- c(if(pci[1] <= 0) 0 else pci[1]/(1-pci[1]),
                    if(pci[2] >= 1) Inf else pci[2]/(1-pci[2]))
          or <- if(c==0) Inf else b/c
          res <- structure(list(statistic=c(discordant=disc), parameter=NULL, p.value=bt$p.value,
            estimate=c(`paired odds ratio`=or), conf.int=orci,
            null.value=c(`paired odds ratio`=1), alternative="two.sided",
            method="Exact conditional McNemar test", data.name="paired contingency table"), class="htest")
          attr(res$conf.int,"conf.level") <- conf_level
          res
        }
      },
      stuart_maxwell = { .aff_require("DescTools","Stuart-Maxwell test"); DescTools::StuartMaxwellTest(tab) },
      bowker = {
        num <- den <- numeric(); labs <- character()
        for(i in seq_len(nrow(tab)-1L)) for(j in (i+1L):ncol(tab)) if((tab[i,j]+tab[j,i])>0) {
          num <- c(num,(tab[i,j]-tab[j,i])^2); den <- c(den,tab[i,j]+tab[j,i]); labs<-c(labs,paste(rownames(tab)[i],rownames(tab)[j],sep=" vs "))
        }
        stat <- sum(num/den); df <- length(den); p <- stats::pchisq(stat,df,lower.tail=FALSE)
        structure(list(statistic=c("X-squared"=stat),parameter=c(df=df),p.value=p,
                       method="Bowker test of symmetry",data.name="paired contingency table"),class="htest")
      }, .aff_abort("Unsupported paired method."))
  }
  out <- list(method=selected,result=res,table=tab,repeated=repeated,
              statistic=unname(res$statistic %||% NA_real_), parameter=unname(res$parameter %||% NA_real_),
              p_value=unname(res$p.value %||% NA_real_), conf_level=conf_level)
  class(out)<-"agri_assoc_paired"; out
}

#' Ordinal association measures and trend inference
#'
#' @param data Raw data, an `agri_assoc_table`, or a two-way table.
#' @param x,y Variable names when raw data are supplied.
#' @param conf_level Confidence level for ordinal association measures.
#' @param somers_direction Direction for the primary Somers' D estimate.
#' @return An `agri_assoc_ordinal` object containing Gamma, Somers' D,
#'   Kendall tau-b, Stuart tau-c, and an ordered linear-by-linear test when raw
#'   paired observations are available.
#' @export
#' @examples
#' lev <- c("low","medium","high")
#' d <- data.frame(farm_size=ordered(c("low","medium","high","medium","high","low"),
#'  levels=lev),
#'   adoption=ordered(c("low","medium","high","high","high","medium"),levels=lev))
#' assoc_ordinal(d,"farm_size","adoption")
#' assoc_ordinal(d,"farm_size","adoption",somers_direction="column")
#' tab <- matrix(c(20,5,2,4,18,6,1,5,19),3,byrow=TRUE)
#' assoc_ordinal(tab,conf_level=.90)
assoc_ordinal <- function(data, x = NULL, y = NULL, conf_level = .95,
                          somers_direction = c("row","column")) {
  somers_direction <- match.arg(somers_direction); raw <- NULL
  if (inherits(data,"agri_assoc_table")) tab <- data$table
  else if (is.matrix(data) || inherits(data,"table")) tab <- as.matrix(data)
  else {
    d <- .aff_data(data); x <- .aff_col(d,x); y <- .aff_col(d,y)
    ok <- stats::complete.cases(d[[x]],d[[y]]); raw <- d[ok,c(x,y),drop=FALSE]
    xx <- if(is.ordered(raw[[x]])) raw[[x]] else ordered(raw[[x]])
    yy <- if(is.ordered(raw[[y]])) raw[[y]] else ordered(raw[[y]])
    raw[[x]]<-xx; raw[[y]]<-yy; tab<-table(xx,yy)
  }
  if(nrow(tab)<2L || ncol(tab)<2L) .aff_abort("Ordinal association requires at least two row and two column categories.")
  .aff_require("DescTools","ordinal association measures")
  g <- DescTools::GoodmanKruskalGamma(tab,conf.level=conf_level)
  sr <- DescTools::SomersDelta(tab,direction="row",conf.level=conf_level)
  sc <- DescTools::SomersDelta(tab,direction="column",conf.level=conf_level)
  kb <- DescTools::KendallTauB(tab,conf.level=conf_level)
  tc <- DescTools::StuartTauC(tab,conf.level=conf_level)
  measures <- data.frame(
    measure=c("Goodman-Kruskal gamma","Somers D row|column","Somers D column|row","Kendall tau-b","Stuart tau-c"),
    estimate=c(g[1],sr[1],sc[1],kb[1],tc[1]),
    conf_low=c(g[2],sr[2],sc[2],kb[2],tc[2]), conf_high=c(g[3],sr[3],sc[3],kb[3],tc[3]),
    stringsAsFactors=FALSE)
  trend <- NULL
  if(!is.null(raw)) {
    .aff_require("coin","linear-by-linear ordinal association test")
    dat <- data.frame(.x=ordered(raw[[x]]),.y=ordered(raw[[y]]))
    trend <- coin::lbl_test(.y ~ .x, data=dat, distribution="asymptotic")
  }
  out<-list(table=tab,measures=measures,trend_test=trend,conf_level=conf_level,
            primary_somers=somers_direction,x=x,y=y)
  class(out)<-"agri_assoc_ordinal";out
}

#' Association tests for multiple-response questions
#'
#' Perform inference for "select all that apply" items while retaining the
#' within-respondent dependence that invalidates ordinary independent-cell tests.
#'
#' @param data A data frame or `agri_form_data`.
#' @param responses Binary columns belonging to the first multiple-response set.
#' @param group Optional single categorical grouping variable. When supplied,
#'   tests one single-response variable against the multiple-response set.
#' @param responses2 Optional binary columns belonging to a second multiple-response set.
#' @param type MRCV adjustment: `rs2`, `boot`, or `all`.
#' @param B Bootstrap/simulation replicates used by `MRCV::MI.test`.
#' @param add_constant Constant used by the MRCV backend where required.
#' @return An `agri_multiselect_assoc` object.
#' @details Explicit 0/1 or logical checkbox coding is required. Protected
#'   semantic cells are masked before complete-case selection.
#' @export
#' @examples
#' set.seed(102)
#' d <- data.frame(region=factor(sample(c("North","South","Central"),80,TRUE)),
#'   mulch=rbinom(80,1,.5),cover=rbinom(80,1,.4),compost=rbinom(80,1,.35))
#' if(requireNamespace("MRCV",quietly=TRUE))
#'   form_multiselect_assoc(d,c("mulch","cover","compost"),group="region",B=19)
#' d2 <- transform(d,credit=rbinom(80,1,.4),labor=rbinom(80,1,.5))
#' if(requireNamespace("MRCV",quietly=TRUE))
#'  form_multiselect_assoc(d2,c("mulch","cover","compost"),responses2=c("credit",
#'  "labor"),B=19)
#' if(requireNamespace("MRCV",quietly=TRUE))
#'   form_multiselect_assoc(d,c("mulch","cover","compost"),group="region",type="all",B=19)
form_multiselect_assoc <- function(data, responses, group = NULL, responses2 = NULL,
                                   type = c("rs2","boot","all"), B = 1999,
                                   add_constant = .5) {
  type<-match.arg(type); .aff_require("MRCV","multiple-response association inference")
  xform <- .aff_form(data); d <- xform$data; mm <- .aff_missing_map(xform)
  fields <- unique(c(as.character(responses),as.character(responses2),if(!is.null(group)) .aff_col(d,group)))
  for (v in intersect(fields,names(d))) {
    hit <- !is.na(mm[,v]) | (!is.na(d[[v]]) & paste(v,as.character(d[[v]]),sep=":") %in% (xform$passive_categories %||% character()))
    d[[v]][hit] <- NA
  }
  responses<-intersect(as.character(responses),names(d))
  if(length(responses)<2L) .aff_abort("At least two binary `responses` are required.")
  to_bin <- function(cols) as.data.frame(lapply(cols,function(v) {
    z <- d[[v]]; if(is.logical(z)) return(as.integer(z))
    z <- as.character(z)
    if(any(!is.na(z) & !z %in% c("0","1"))) .aff_abort("Checkbox values must be explicitly coded 0/1 or logical: '",v,"'.")
    as.integer(z)
  }))
  if(!is.null(group) && !is.null(responses2)) .aff_abort("Supply either `group` or `responses2`, not both.")
  if(!is.null(group)) {
    group<-.aff_col(d,group); g<-factor(d[[group]]); if(nlevels(g)<2L).aff_abort("`group` needs at least two levels.")
    gcode<-as.integer(g); dat<-data.frame(group=gcode,to_bin(responses),check.names=FALSE)
    I<-1L; J<-length(responses); mode<-"single_vs_multiple"
  } else if(!is.null(responses2)) {
    responses2<-intersect(as.character(responses2),names(d)); if(length(responses2)<2L).aff_abort("`responses2` must contain at least two binary items.")
    dat<-data.frame(to_bin(responses),to_bin(responses2),check.names=FALSE); I<-length(responses); J<-length(responses2); mode<-"multiple_vs_multiple"
  } else .aff_abort("Supply a categorical `group` or a second multiple-response set in `responses2`.")
  ok<-stats::complete.cases(dat); dat<-dat[ok,,drop=FALSE]
  if (!nrow(dat)) .aff_abort("No complete responses remain for MRCV inference.")
  fit<-MRCV::MI.test(dat,I=I,J=J,type=type,B=B,B.max=B,summary.data=FALSE,
                     add.constant=add_constant,plot.hist=FALSE,print.status=FALSE)
  rs2<-fit$rs2 %||% NULL
  out<-list(mode=mode,responses=responses,responses2=responses2,group=group,
            n=nrow(dat),I=I,J=J,type=type,B=B,backend_fit=fit,
            statistic=if(!is.null(rs2))unname(rs2$X.sq.S.rs2)else NA_real_,
            df=if(!is.null(rs2))unname(rs2$df.rs2)else NA_real_,
            p_value=if(!is.null(rs2))unname(rs2$p.value.rs2)else NA_real_,
            component_chisq=fit$general$X.sq.S.ij)
  class(out)<-"agri_multiselect_assoc";out
}

#' Calibrate complex-survey weights
#'
#' @param design An `agri_form_design` or survey design.
#' @param population Population totals/margins. For `poststratify`, use a data
#'   frame with factor columns and `Freq`. For `rake`, use a list of population
#'   margin tables/data frames. For calibration methods, use a named numeric
#'   vector compatible with `survey::calibrate`.
#' @param method `poststratify`, `rake`, `linear`, `raking`, or `logit`.
#' @param formula Calibration/post-stratification formula. For post-stratification
#'   it is inferred from population columns when omitted.
#' @param sample_margins Formula list for raking; inferred from population margins when
#'  omitted.
#' @param bounds Bounds passed to calibration methods.
#' @param partial Allow partial post-stratification cells.
#' @param ... Additional arguments passed to the survey backend.
#' @return An `agri_form_design` with calibrated survey design and provenance.
#' @export
#' @examples
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d <- data.frame(region=factor(c("N","N","S","S","S","N")),y=1:6,w=c(1,2,1,2,1,1))
#'   des <- form_design(d,weights="w")
#'   pop <- data.frame(region=factor(c("N","S"),levels=levels(d$region)),Freq=c(60,40))
#'   form_survey_calibrate(des,pop,method="poststratify")
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d <- data.frame(region=factor(rep(c("N","S"),5)),y=1:10,w=1)
#'   des <- form_design(d, weights="w")
#'   pop <- table(region=factor(c(rep("N",7),rep("S",3)),
#'                              levels=c("N","S")))
#'   form_survey_calibrate(des,list(pop),method="rake",sample_margins=list(~region))
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d <- data.frame(x=c(0,0,1,1,1,0),y=1:6,w=1); des<-form_design(d,weights="w")
#'   form_survey_calibrate(des,c(`(Intercept)`=6,x=3),method="linear",formula=~x)
#' }
form_survey_calibrate <- function(design, population,
                                  method=c("poststratify","rake","linear","raking","logit"),
                                  formula=NULL, sample_margins=NULL, bounds=c(-Inf,Inf),
                                  partial=FALSE, ...) {
  method<-match.arg(method); .aff_require("survey","survey weight calibration")
  u<-.aff_unwrap_design(design); des<-u$design
  calibrated <- switch(method,
    poststratify = {
      if(is.null(formula)) {
        if(!is.data.frame(population)) .aff_abort("For inferred post-stratification, `population` must be a data frame.")
        vars<-setdiff(names(population),c("Freq","freq","frequency")); if(!length(vars)).aff_abort("Population data must identify post-stratification variables.")
        formula<-stats::reformulate(vars)
      }
      survey::postStratify(des, strata=formula, population=population, partial=partial, ...)
    },
    rake = {
      if(!is.list(population)) .aff_abort("For raking, `population` must be a list of population margins.")
      if(is.null(sample_margins)) {
        sample_margins<-lapply(population,function(p){nm<-if(is.data.frame(p))setdiff(names(p),c("Freq","freq","frequency"))else names(dimnames(p)); if(!length(nm)||any(!nzchar(nm))).aff_abort("Name each raking margin variable or supply `sample_margins`.");stats::reformulate(nm)})
      }
      survey::rake(des,sample.margins=sample_margins,population.margins=population,...)
    },
    linear = {if(is.null(formula)).aff_abort("`formula` is required for linear calibration.");survey::calibrate(des,formula=formula,population=population,calfun="linear",bounds=bounds,...)},
    raking = {if(is.null(formula)).aff_abort("`formula` is required for calibration with calfun='raking'.");survey::calibrate(des,formula=formula,population=population,calfun="raking",bounds=bounds,...)},
    logit = {if(is.null(formula)).aff_abort("`formula` is required for logit calibration.");survey::calibrate(des,formula=formula,population=population,calfun="logit",bounds=bounds,...)})
  wrapper<-u$wrapper %||% list(metadata=list(),data=calibrated$variables)
  wrapper$survey_design<-calibrated; wrapper$data<-calibrated$variables
  wrapper$metadata$calibration<-list(method=method,formula=if(is.null(formula))NULL else deparse(formula),time=Sys.time())
  class(wrapper)<-"agri_form_design";wrapper
}

#' Diagnose complex-survey weights and effective sample size
#'
#' @param design An `agri_form_design` or survey design.
#' @param trimming Optional upper quantiles (for example `.99`, `.975`) used only
#'   for a sensitivity table. Weights are never modified by this function.
#' @return An `agri_weight_diagnostics` object.
#' @export
#' @examples
#' if(requireNamespace("survey",quietly=TRUE)) {
#'  d<-data.frame(y=1:8,w=c(1,1,1,2,2,4,7,10)); form_weight_diagnostics(form_design(d,
#'  weights="w"))
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d <- data.frame(y=1:8, w=c(1,1,1,2,2,4,7,10))
#'   des <- form_design(d, weights="w")
#'   form_weight_diagnostics(des, trimming=c(.95,.90))
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d<-data.frame(y=1:6,w=rep(1,6)); form_weight_diagnostics(form_design(d,weights="w"))
#' }
form_weight_diagnostics <- function(design,trimming=NULL) {
  u<-.aff_unwrap_design(design); des<-u$design
  w<-as.numeric(stats::weights(des,type="sampling")); w<-w[is.finite(w)&w>=0]
  if(!length(w)||sum(w)<=0).aff_abort("No finite nonnegative sampling weights were available.")
  n<-length(w); ess<-(sum(w)^2)/sum(w^2); cv<-stats::sd(w)/mean(w); deff<-n/ess
  q<-stats::quantile(w,c(0,.25,.5,.75,1),names=FALSE,na.rm=TRUE)
  sm<-data.frame(raw_n=n,sum_weights=sum(w),min=q[1],q1=q[2],median=q[3],mean=mean(w),q3=q[4],max=q[5],
                 cv_weights=cv,kish_ess=ess,ess_ratio=ess/n,kish_design_effect=deff,
                 design_df=tryCatch(survey::degf(des),error=function(e)NA_real_))
  sens<-NULL
  if(length(trimming)) {
    trimming<-sort(unique(as.numeric(trimming)),decreasing=TRUE); if(any(trimming<=0|trimming>=1)).aff_abort("`trimming` values must be probabilities strictly between 0 and 1.")
    sens<-do.call(rbind,lapply(trimming,function(pr){cap<-stats::quantile(w,pr,names=FALSE);wt<-pmin(w,cap);et<-(sum(wt)^2)/sum(wt^2);data.frame(upper_quantile=pr,cap=cap,percent_capped=mean(w>cap)*100,kish_ess=et,ess_ratio=et/n,kish_design_effect=n/et)}))
  }
  out<-list(summary=sm,trimming_sensitivity=sens,weights=w,n=n);class(out)<-"agri_weight_diagnostics";out
}

#' Define a valid survey-analysis domain (subpopulation)
#'
#' @param design An `agri_form_design` or survey design.
#' @param domain Logical vector, one-sided formula, or character expression
#'   evaluated in the survey variables.
#' @param label Optional descriptive domain label.
#' @return An `agri_form_design` retaining the parent survey design structure.
#' @export
#' @examples
#' if(requireNamespace("survey",quietly=TRUE)) {
#'  d<-data.frame(system=factor(c("irrigated","rainfed","irrigated","rainfed")),y=1:4,
#'  w=c(1,2,1,2))
#'   des<-form_design(d,weights="w"); form_domain(des,~system=="irrigated")
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'  d<-data.frame(system=factor(c("irrigated","rainfed","irrigated","rainfed")),y=1:4,w=1)
#'  des<-form_design(d,weights="w"); form_domain(des,d$system=="rainfed",
#'  label="Rainfed farms")
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d<-data.frame(region=c("N","S","N","S"),y=1:4,w=1); des<-form_design(d,weights="w")
#'   form_domain(des,"region == 'N'")
#' }
form_domain <- function(design,domain,label=NULL) {
  u<-.aff_unwrap_design(design);des<-u$design;vars<-des$variables
  idx<-if(is.logical(domain))domain else if(inherits(domain,"formula")) {
    mf<-stats::model.frame(domain,data=vars,na.action=stats::na.pass);as.logical(mf[[1]])
  } else if(is.character(domain)&&length(domain)==1L) {
    if(domain%in%names(vars)&&is.logical(vars[[domain]]))vars[[domain]] else eval(parse(text=domain),envir=vars,enclos=parent.frame())
  } else .aff_abort("`domain` must be a logical vector, one-sided formula, or character expression.")
  if(length(idx)!=nrow(vars)).aff_abort("The domain indicator length must equal the number of survey rows.")
  idx[is.na(idx)]<-FALSE;if(!any(idx)).aff_abort("The requested domain contains no observations.")
  sub<-des[idx,]
  wrapper<-u$wrapper %||% list(metadata=list(),data=sub$variables)
  wrapper$survey_design<-sub;wrapper$data<-vars[idx,,drop=FALSE];wrapper$metadata$domain<-list(label=label %||% deparse(substitute(domain)),n=sum(idx),time=Sys.time())
  class(wrapper)<-"agri_form_design";wrapper
}

#' Describe MCA dimensions with variables and categories
#'
#' @param x An `agri_mca` object.
#' @param axes Dimensions to describe.
#' @param top Maximum number of variables/categories retained per dimension.
#' @param engine `auto`, `GDAtools`, or `native`. `auto` uses GDAtools only for
#'   compatible backend objects and otherwise describes the stored individual coordinates.
#' @details Native summaries share the diagnostic definitions in `mca_diagnostics`.
#'   The legacy p_value column is NA because axes are selected on the same data.
#'   Explicit GDAtools output is preserved and its significance is exploratory.
#' @return An `agri_mca_dimdesc` object.
#' @export
#' @examples
#' set.seed(103)
#' d<-data.frame(irrig=factor(sample(c("drip","sprinkler","rainfed"),100,TRUE)),
#'  advice=factor(sample(c("yes","no"),100,TRUE)),market=factor(sample(c("easy",
#'  "hard"),100,TRUE)))
#' if(requireNamespace("ca",quietly=TRUE)){m<-mca_fit(d,
#'  method="indicator");mca_dimdesc(m)}
#' if(requireNamespace("ca",quietly=TRUE)) {
#'   m <- mca_fit(d, method="indicator")
#'   mca_dimdesc(m, axes=1, top=4)
#' }
#' if(requireNamespace("GDAtools",quietly=TRUE)) {
#'   m <- mca_fit(d, method="specific")
#'   mca_dimdesc(m, engine="GDAtools")
#' }
mca_dimdesc <- function(x,axes=1:min(2,ncol(x$individuals$coord)),top=8,
                        engine=c("auto","GDAtools","native")) {
  if(!inherits(x,"agri_mca")).aff_abort("`x` must be an agri_mca object.")
  engine<-match.arg(engine)
  if(!is.numeric(axes)||!length(axes)||anyNA(axes)||any(!axes%in%seq_len(ncol(x$individuals$coord)))||anyDuplicated(axes)) .aff_abort("Requested MCA axes are unavailable or duplicated.")
  if(!is.numeric(top)||length(top)!=1L||!is.finite(top)||top<1||top!=floor(top)||top>.Machine$integer.max) .aff_abort("`top` must be a positive integer.")
  compatible<-inherits(x$backend_fit,c("MCA","speMCA","csMCA","wcMCA","bcMCA"))
  if(engine=="auto")engine<-if(compatible && requireNamespace("GDAtools",quietly=TRUE))"GDAtools" else "native"
  if(engine=="GDAtools") {
    .aff_require("GDAtools","MCA dimension description");if(!compatible).aff_abort("The stored MCA backend is not directly compatible with GDAtools::dimdescr; use engine='native'.")
    z<-GDAtools::dimdescr(x$backend_fit,dim=axes,shortlabs=TRUE)
    out<-list(engine="GDAtools::dimdescr",axes=axes,description=z,variables=NULL,categories=NULL,reference=x,metadata=list(design_inference=FALSE,caution="Backend significance is exploratory; axes were estimated from the data."))
  } else {
    m <- mca_diagnostics(x,axes=axes,top_n=top)
    vr <- m$rankings$eta2
    vr$p_value <- rep(NA_real_,nrow(vr)) # axes are selected from the data
    cr <- m$rankings$v_test
    # For unequal weights or JCA, retain the descriptive category means.
    if(!nrow(cr)) cr <- .aff_mca_top(m$categories[m$categories$role!="passive",,drop=FALSE],"mean_coordinate",top,TRUE)
    out <- list(engine="coordinate-based description",axes=axes,description=NULL,
      variables=vr,categories=cr,reference=x,metadata=m$metadata)
  }
  class(out)<-"agri_mca_dimdesc";out
}

# Print methods ---------------------------------------------------------------
#' @export
print.agri_assoc_stratified <- function(x,...){cat("Stratified categorical association\n");if(!is.null(x$overall))print(x$overall);if(!is.null(x$mantel_haenszel))print(x$mantel_haenszel);if(!is.null(x$breslow_day))print(x$breslow_day);invisible(x)}
#' @export
print.agri_assoc_paired <- function(x,...){cat("Paired categorical analysis |",x$method,"\n");print(x$result);invisible(x)}
#' @export
print.agri_assoc_ordinal <- function(x,...){cat("Ordinal association measures\n");print(x$measures,row.names=FALSE);if(!is.null(x$trend_test))print(x$trend_test);invisible(x)}
#' @export
print.agri_multiselect_assoc <- function(x,...){cat("Multiple-response association |",x$mode,"\n");if(is.finite(x$p_value))cat(sprintf("Rao-Scott adjusted chi-square = %.3f, df = %.2f, p = %s\n",x$statistic,x$df,format.pval(x$p_value,digits=3)));invisible(x)}
#' @export
print.agri_weight_diagnostics <- function(x,...){cat("Survey-weight diagnostics\n");print(x$summary,row.names=FALSE);if(!is.null(x$trimming_sensitivity)){cat("Sensitivity only (weights not modified):\n");print(x$trimming_sensitivity,row.names=FALSE)};invisible(x)}
#' @export
print.agri_mca_dimdesc <- function(x,...){cat("MCA dimension description |",x$engine,"\n");if(!is.null(x$variables))print(x$variables,row.names=FALSE)else print(x$description);invisible(x)}


# Phase B: multivariate and advanced survey workflows -------------------------

#' Ordered multiple correspondence analysis
#'
#' Fit ordered MCA using `MCAvariants`. The current stable adapter deliberately
#' requires all active variables to be ordered factors; mixed ordered/nominal
#' solutions are not silently substituted because backend support is version-sensitive.
#'
#' @param data A data frame or `agri_form_data`.
#' @param active Ordered-factor variables. Defaults to all ordered factors.
#' @param nd Number of dimensions retained.
#' @return An `agri_mca_ordered` object preserving the `MCAvariants` backend fit.
#' @details The backend-specific adjusted inertia table, category map, requested and
#' retained dimension counts, and engine version are preserved. Ordinary indicator
#' corrections are not applied to this geometry.
#' @export
#' @examples
#' set.seed(301); lev<-c("never","sometimes","often")
#' d<-data.frame(irrig=ordered(sample(lev,90,TRUE),lev),
#'  monitoring=ordered(sample(lev,90,TRUE),lev),training=ordered(sample(lev,90,TRUE),lev))
#' if(requireNamespace("MCAvariants",quietly=TRUE)) mca_ordered(d,nd=2)
#' if(requireNamespace("MCAvariants",quietly=TRUE))
#'   mca_ordered(d, active=c("irrig","monitoring","training"), nd=1)
#' if(requireNamespace("MCAvariants",quietly=TRUE)) mca_ordered(form_data(d),nd=2)
mca_ordered <- function(data,active=NULL,nd=2) {
  nd <- .aff_mca_nd(nd); x <- .aff_form(data); d <- x$data
  active <- .aff_mca_names(d,active %||% names(d)[vapply(d,is.ordered,logical(1))],"active")
  if(length(active)<2L).aff_abort("Ordered MCA requires at least two active ordered factors.")
  bad<-active[!vapply(d[active],is.ordered,logical(1))]
  if(length(bad)).aff_abort("The current MCAvariants adapter requires every active variable to be an ordered factor. Convert scientifically ordered variables explicitly; unsupported mixed nominal/ordered MCA is not substituted. Offending variables: ",paste(bad,collapse=", "))
  if(any(vapply(d[active],function(z)nlevels(z)<3L,logical(1)))) .aff_abort("The current MCAvariants 2.6.x ordered-MCA backend is unreliable for binary active variables. Use variables with at least three ordered levels or a standard/specific MCA workflow.")
  dd <- .aff_mca_data(d,active)
  cmap <- .aff_mca_category_map(dd,active,NULL,x$passive_categories %||% character())
  if(any(cmap$role=="passive")) .aff_abort("Ordered MCA does not support passive categories.")
  .aff_mca_design_guard(x)
  .aff_require("MCAvariants","ordered multiple correspondence analysis")
  code<-as.data.frame(lapply(dd,as.integer));names(code)<-active;rownames(code)<-rownames(d)
  fit<-tryCatch(MCAvariants::MCAvariants(code,catype="omca",np=length(active),vordered=rep(TRUE,length(active))),
                error=function(e).aff_abort("Ordered MCA backend failed: ",conditionMessage(e),". No fallback method was substituted."))
  k<-min(nd,ncol(fit$Rprinccoord),ncol(fit$Cprinccoord));if(k<1L).aff_abort("The ordered MCA backend returned no usable dimensions.")
  ind<-as.matrix(fit$Rprinccoord[,seq_len(k),drop=FALSE]);rownames(ind)<-rownames(d)%||%as.character(seq_len(nrow(d)));colnames(ind)<-paste0("Dim",seq_len(k))
  catlab<-unlist(lapply(active,function(v)paste(v,levels(d[[v]]),sep=":")),use.names=FALSE)
  catc<-as.matrix(fit$Cprinccoord[,seq_len(k),drop=FALSE]); if(nrow(catc)!=length(catlab) || nrow(ind)!=nrow(dd) || any(!is.finite(catc)) || any(!is.finite(ind))) .aff_abort("Ordered MCA backend returned incompatible or nonfinite coordinates."); rownames(catc)<-catlab
  colnames(catc)<-paste0("Dim",seq_len(k))
  ia<-as.matrix(fit$inertiasAdjusted)
  if(nrow(ia)<1L || ncol(ia)<3L || !is.numeric(ia)) .aff_abort("Ordered MCA backend returned an incompatible inertia table.")
  inertia<-data.frame(dimension=seq_len(nrow(ia)),adjusted_inertia=ia[,1],percent=ia[,2],cumulative=ia[,3])
  out<-list(call=match.call(),active=active,data=d[active],individuals=list(coord=ind),categories=list(coord=catc),inertia=inertia,backend_fit=fit,engine="MCAvariants::MCAvariants(catype='omca')",
    category_map=cmap,geometry=list(requested_nd=nd,retained_nd=k,inertia_type="ordered backend adjusted",design_inference=FALSE),
    engine_version=as.character(utils::packageVersion("MCAvariants")))
  class(out)<-"agri_mca_ordered";out
}

#' Between-class multiple correspondence analysis
#'
#' @param data A data frame or `agri_form_data`.
#' @param active Active categorical variables.
#' @param group Grouping variable whose barycentres define the between-class solution.
#' @param passive Optional category labels `variable:level` excluded from the active
#'  geometry.
#' @param row_weights Optional row weights.
#' @return An `agri_mca_between` object with group and category coordinates and
#'  between-class inertia ratio.
#' @export
#' @examples
#' set.seed(302); d<-data.frame(region=factor(sample(c("N","S","C"),120,TRUE)),
#'   irrig=factor(sample(c("drip","sprinkler","rainfed"),120,TRUE)),
#'  soil=factor(sample(c("tested","not"),120,TRUE)),market=factor(sample(c("easy",
#'  "hard"),120,TRUE)))
#' if(requireNamespace("GDAtools",quietly=TRUE)) mca_between(d,c("irrig","soil",
#'  "market"),"region")
#' if(requireNamespace("GDAtools",quietly=TRUE))
#'   mca_between(d, c("irrig","soil","market"), "region",
#'               row_weights=rep(1,nrow(d)))
#' if(requireNamespace("GDAtools",quietly=TRUE))
#'   mca_between(form_data(d), c("irrig","soil","market"), "region")
mca_between <- function(data,active,group,passive=NULL,row_weights=NULL) {
  x <- .aff_form(data); d <- x$data; active <- .aff_mca_names(d,active,"active"); group <- .aff_col(d,group)
  if(length(active)<2L).aff_abort("Between-class MCA requires at least two active categorical variables.")
  if(group%in%active).aff_abort("The grouping variable must not also be an active MCA variable.")
  dd <- .aff_mca_data(d,active)
  if(anyNA(d[[group]])) .aff_abort("Missing group values are not supported.")
  g<-factor(d[[group]]);if(nlevels(g)<2L).aff_abort("`group` requires at least two observed classes.")
  cmap <- .aff_mca_category_map(dd,active,passive,x$passive_categories %||% character())
  passive <- cmap$label[cmap$role=="passive"]
  if(anyDuplicated(cmap$backend_label)) .aff_abort("Ambiguous GDAtools category labels.")
  row_weights <- .aff_mca_weights(row_weights,nrow(dd)); .aff_mca_design_guard(x,row_weights)
  excl <- if(length(passive)) which(cmap$role=="passive") else NULL
  .aff_require("GDAtools","between-class MCA")
  fit<-GDAtools::bcMCA(dd,class=g,excl=excl,row.w=row_weights)
  out<-list(call=match.call(),active=active,group=group,passive=passive %||% character(),data=dd,
            group_coord=as.matrix(fit$row$coord),category_coord=as.matrix(fit$col$coord),
            eigen=as.matrix(fit$eig),between_ratio=as.numeric(fit$ratio),backend_fit=fit,engine="GDAtools::bcMCA",category_map=cmap,row_weights=row_weights,design_inference=FALSE)
  class(out)<-"agri_mca_between";out
}

#' Convert a survey design to replicate weights
#'
#' @param design An `agri_form_design` or survey design.
#' @param type Replicate-weight type supported by `survey::as.svrepdesign`.
#' @param fay_rho Fay coefficient for Fay BRR.
#' @param ... Additional arguments passed to `survey::as.svrepdesign`.
#' @return An `agri_form_design` containing an `svyrep.design` object.
#' @export
#' @examples
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d<-data.frame(y=1:12,w=rep(1,12),str=factor(rep(1:3,each=4)),psu=rep(1:6,each=2))
#'   des <- form_design(d, weights="w", strata="str", cluster="psu")
#'   form_replicate_design(des, type="bootstrap", replicates=20)
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'   d <- data.frame(y=1:10, w=1)
#'   des <- form_design(d, weights="w")
#'   form_replicate_design(des, type="bootstrap", replicates=10)
#' }
#' if(requireNamespace("survey",quietly=TRUE)) {
#'  d<-data.frame(y=1:8,w=1); des<-form_design(d,weights="w");
#'  form_replicate_design(des,type="JK1")
#' }
form_replicate_design <- function(design,type=c("auto","JK1","JKn","BRR","bootstrap","subbootstrap","mrbbootstrap","Fay"),fay_rho=0,...) {
  type<-match.arg(type);.aff_require("survey","replicate-weight survey design");u<-.aff_unwrap_design(design);des<-u$design
  if(inherits(des,"svyrep.design")){.aff_warn("The supplied design is already an svyrep.design; it is returned unchanged.");return(u$wrapper %||% structure(list(metadata=list(),survey_design=des,data=des$variables),class="agri_form_design"))}
  args<-list(design=des,type=type,...);if(type=="Fay")args$fay.rho<-fay_rho
  repdes<-do.call(survey::as.svrepdesign,args)
  wrapper<-u$wrapper %||% list(metadata=list(),data=repdes$variables);wrapper$survey_design<-repdes;wrapper$data<-repdes$variables;wrapper$metadata$replicate_design<-list(type=type,fay_rho=if(type=="Fay")fay_rho else NULL,time=Sys.time());class(wrapper)<-"agri_form_design";wrapper
}

#' Flag or explicitly collapse sparse categorical levels
#'
#' @param data A data frame or `agri_form_data`.
#' @param variables Categorical variables inspected; defaults to all categorical
#'  variables.
#' @param min_n Minimum count before a category is flagged.
#' @param min_prop Minimum proportion before a category is flagged.
#' @param action `flag` or `collapse`. Collapsing is never automatic.
#' @param mapping Named list of named vectors `old_level = new_level`, required for
#'  `collapse`.
#' @return An `agri_sparse_categories` object with diagnostics and an updated
#'  `agri_form_data` object.
#' @details Collapsing cannot change protected missingness or passive categories.
#' @export
#' @examples
#' d <- data.frame(
#'   irrig=factor(c(rep("drip",10),rep("rainfed",8),"other")),
#'   soil=factor(rep(c("tested","not"), length.out=19)))
#' form_sparse_categories(d,min_n=3)
#' form_sparse_categories(d,variables="irrig",min_prop=.10)
#' form_sparse_categories(d,action="collapse",mapping=list(irrig=c(other="rainfed")),
#'  min_n=3)
form_sparse_categories <- function(data,variables=NULL,min_n=10,min_prop=.02,action=c("flag","collapse"),mapping=NULL) {
  action<-match.arg(action);x<-.aff_form(data);d<-x$data;vars<-intersect(variables %||% names(d)[vapply(d,.aff_is_cat,logical(1))],names(d));if(!length(vars)).aff_abort("No categorical variables were selected.")
  diag<-do.call(rbind,lapply(vars,function(v){tt<-table(d[[v]],useNA="no");n<-sum(tt);data.frame(variable=v,category=names(tt),n=as.integer(tt),proportion=as.numeric(tt)/max(1,n),flag=as.integer(tt)<min_n | as.numeric(tt)/max(1,n)<min_prop,stringsAsFactors=FALSE)}))
  applied<-data.frame(variable=character(),old=character(),new=character(),stringsAsFactors=FALSE)
  if(action=="collapse") {
    if(is.null(mapping)||!length(mapping)).aff_abort("`mapping` is required for action='collapse'; sparse categories are never collapsed automatically.")
    for(v in intersect(names(mapping),vars)){mp<-mapping[[v]];if(is.null(names(mp))).aff_abort("Each mapping must be a named vector with old levels as names.");z<-as.character(d[[v]]);hit<-match(z,names(mp));chg<-!is.na(hit);z[chg]<-unname(mp[hit[chg]]);d[[v]]<-if(is.ordered(d[[v]]))ordered(z,levels=unique(c(levels(d[[v]]),unname(mp))))else factor(z);applied<-rbind(applied,data.frame(variable=v,old=names(mp),new=unname(mp),stringsAsFactors=FALSE))}
     .aff_protect_recodes(x,d);x$dictionary<-.aff_refresh_dictionary(x,d);x$data<-d;x$audit_log<-c(x$audit_log,list(list(time=Sys.time(),action="form_sparse_categories",mapping=applied)))
  }
  out<-list(data=x,diagnostics=diag,flagged=diag[diag$flag,,drop=FALSE],action=action,mapping=applied,min_n=min_n,min_prop=min_prop);class(out)<-"agri_sparse_categories";out
}

#' Compare questionnaire schemas across versions or waves
#'
#' @param old,new Data frames or `agri_form_data` objects.
#' @return An `agri_schema_diff` object describing variables, types, factor levels,
#' and available dictionary metadata that changed.
#' @export
#' @examples
#' a<-data.frame(irrig=factor(c("drip","rainfed")),yield=1:2)
#' b<-data.frame(irrig=factor(c("drip","sprinkler")),yield=1:2,new_item=c("yes","no"))
#' form_schema_diff(a,b)
#' form_schema_diff(form_data(a),form_data(b))
#' b$yield<-as.character(b$yield); form_schema_diff(a,b)
form_schema_diff <- function(old,new) {
  oldf<-.aff_form(old);newf<-.aff_form(new);a<-oldf$data;b<-newf$data;common<-intersect(names(a),names(b))
  added<-setdiff(names(b),names(a));removed<-setdiff(names(a),names(b))
  ta<-vapply(a,.aff_var_type,character(1));tb<-vapply(b,.aff_var_type,character(1));tc<-data.frame(variable=common,old_type=ta[common],new_type=tb[common],stringsAsFactors=FALSE);tc<-tc[tc$old_type!=tc$new_type,,drop=FALSE]
  level_changes<-do.call(rbind,lapply(common,function(v){if(!(.aff_is_cat(a[[v]])||is.ordered(a[[v]])||.aff_is_cat(b[[v]])||is.ordered(b[[v]])))return(NULL);la<-unique(as.character(stats::na.omit(a[[v]])));lb<-unique(as.character(stats::na.omit(b[[v]])));add<-setdiff(lb,la);rem<-setdiff(la,lb);rbind(if(length(add))data.frame(variable=v,change="added_level",level=add)else NULL,if(length(rem))data.frame(variable=v,change="removed_level",level=rem)else NULL)}))
  if(is.null(level_changes))level_changes<-data.frame(variable=character(),change=character(),level=character())
  da<-oldf$dictionary;db<-newf$dictionary;meta<-data.frame()
  if(!is.null(da)&&!is.null(db)&&all(c("variable","question","block","unit")%in%intersect(names(da),names(db)))){
    aa<-da[match(common,da$variable),];bb<-db[match(common,db$variable),];rows<-list();for(field in intersect(c("question","block","unit"),intersect(names(aa),names(bb)))){xo<-as.character(aa[[field]]);xn<-as.character(bb[[field]]);changed<-!(is.na(xo)&is.na(xn)) & (is.na(xo)!=is.na(xn) | (!is.na(xo)&!is.na(xn)&xo!=xn));if(any(changed))rows[[field]]<-data.frame(variable=common[changed],field=field,old=xo[changed],new=xn[changed],stringsAsFactors=FALSE)};if(length(rows))meta<-do.call(rbind,rows)}
  out<-list(added_variables=added,removed_variables=removed,type_changes=tc,level_changes=level_changes,metadata_changes=meta,old_dictionary=da,new_dictionary=db)
  class(out)<-"agri_schema_diff";out
}

#' @export
print.agri_mca_ordered <- function(x,...){cat("Ordered MCA |",x$engine,"\nActive:",paste(x$active,collapse=", "),"\n");print(utils::head(x$inertia,10),row.names=FALSE);invisible(x)}
#' @export
print.agri_mca_between <- function(x,...){cat("Between-class MCA |",x$engine,"\nGroup:",x$group,"| Between-class inertia ratio:",sprintf("%.2f%%",100*x$between_ratio),"\n");invisible(x)}
#' @export
print.agri_sparse_categories <- function(x,...){cat("Sparse-category audit | action:",x$action,"\n");cat(nrow(x$flagged),"flagged category rows\n");if(nrow(x$flagged))print(x$flagged,row.names=FALSE);invisible(x)}
#' @export
print.agri_schema_diff <- function(x,...){cat("Questionnaire schema difference\nAdded variables:",if(length(x$added_variables))paste(x$added_variables,collapse=", ")else "none","\nRemoved variables:",if(length(x$removed_variables))paste(x$removed_variables,collapse=", ")else "none","\nType changes:",nrow(x$type_changes),"| Level changes:",nrow(x$level_changes),"| Metadata changes:",nrow(x$metadata_changes),"\n");invisible(x)}
