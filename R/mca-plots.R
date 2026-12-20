# `panel` is the facet variable in form_plot_mca() (ggplot2 NSE).
utils::globalVariables("panel")

# Build ellipse paths from explicit covariance parameters (descriptive only).
.aff_mca_ellipse_path <- function(e, id) {
  if (!all(is.finite(unlist(e[c("center1","center2","axis1","axis2","angle")])))) return(NULL)
  t <- seq(0, 2*pi, length.out=101L); a <- e$angle*pi/180
  u <- e$axis1*cos(t); v <- e$axis2*sin(t)
  data.frame(point=id,Dim1=e$center1+u*cos(a)-v*sin(a),Dim2=e$center2+u*sin(a)+v*cos(a))
}

#' Publication graphics for multiple correspondence analysis
#' @param x Current MCA fit; native MCA stability result for regions; metric
#'   bootstrap result for uncertainty/ranking; or named list of fits for compare.
#' @param type categories (map alias), individuals, variables, pairs, scree,
#'   contribution, cos2, cos2_heatmap, eta2, v_test, regions, uncertainty,
#'   ranking, arch or compare.
#' @param axes Retained axis indices, one or two for maps, two for arch and
#'   regions, two to six for pairs, or any retained axes for diagnostics.
#' @param cloud categories, variables or individuals, for applicable diagnostics.
#' @param inertia fitted, indicator, Burt, Benzecri, Greenacre or all for scree.
#' @param top_n Maximum labels per map panel or points per axis in rankings.
#'   NULL retains all; zero hides map labels.
#' @param min_cos2,min_contribution Label-only thresholds for category/individual maps.
#' @param language English or Brazilian Portuguese.
#' @param decimal_mark Period, comma or NULL for language default.
#' @param repel Use optional ggrepel for labels.
#' @param seed Label placement seed.
#' @param base_size Base text size in points.
#' @param style bar or lollipop for nonnegative diagnostic metrics.
#' @param group Optional group vector in fitted respondent order for individual maps.
#' @param group_ellipses Draw descriptive group covariance ellipses (equal weights only).
#' @param ellipse_level Reference Gaussian probability for group dispersion, not
#'  confidence.
#' @param show_individual_labels Allow original respondent identifiers in plot data and
#'  labels.
#'   Pseudonyms do not anonymize scores or serialized plot environments.
#' @param metric Bootstrap metric for uncertainty: contribution, cos2, eta2, v_test,
#'  eigenvalue, percent, indicator_percent, Burt_percent, Benzecri_percent or
#'  Greenacre_percent.
#' @param third_axis_min Descriptive minimum fitted inertia fraction for considering a
#'  3D view.
#' @return Editable ggplot with form_plot_data, form_alt_text, form_region_data and
#'   form_3d_assessment attributes. Raw plotted values are not rounded.
#' @details No automatic 3D rendering: pairs preserve equal coordinate scales.
#'   The 3D assessment is a heuristic for ordinary indicator MCA only. Group
#'   ellipses describe dispersion and do not estimate confidence regions. Bootstrap
#'   intervals condition on successful draws. Adjusted inertia uses mca_inertia();
#'  JCA fitted percentages are not fabricated. Passive categories have no map coordinates.
#'   Comparing methods does not equate their inertia denominators or coordinate scales.
#' @export
#' @examples
#' if (requireNamespace("ca", quietly=TRUE) && requireNamespace("ggplot2",
#'  quietly=TRUE)) {
#'   d <- expand.grid(a=factor(1:3),b=factor(1:2),c=factor(1:3))
#'   f <- mca_fit(d,method="indicator",nd=3)
#'   form_plot_mca(f,"scree",inertia="all")
#'   form_plot_mca(f,"variables")
#' }
form_plot_mca <- function(x,type="categories",axes=c(1,2),cloud=c("categories","variables","individuals"),
                          inertia=c("fitted","indicator","Burt","Benzecri","Greenacre","all"),
                          top_n=NULL,min_cos2=NULL,min_contribution=NULL,
                          language=c("en","pt-BR"),decimal_mark=NULL,repel=FALSE,seed=123L,base_size=11,
                          style=c("bar","lollipop"),group=NULL,group_ellipses=FALSE,ellipse_level=.95,
                          show_individual_labels=FALSE,metric="contribution",third_axis_min=.10) {
  .aff_require("ggplot2","MCA publication graphics")
  if(utils::packageVersion("ggplot2") < "3.4.0") .aff_abort("MCA publication graphics require ggplot2 >= 3.4.0.")
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  type <- match.arg(type,c("map","categories","individuals","variables","pairs","scree","contribution","cos2","cos2_heatmap","eta2","v_test","regions","uncertainty","ranking","arch","compare"))
  if(type=="map") type <- "categories"
  cloud <- match.arg(cloud); inertia <- match.arg(inertia); style <- match.arg(style)
  if(is.null(decimal_mark)) decimal_mark <- tr(".",",")
  if(!is.character(decimal_mark)||length(decimal_mark)!=1L||is.na(decimal_mark)||!decimal_mark%in%c(".",",")) .aff_abort("Invalid decimal mark.")
  if(!is.null(top_n)&&(!is.numeric(top_n)||length(top_n)!=1L||!is.finite(top_n)||top_n<0||top_n!=floor(top_n))) .aff_abort("top_n must be a nonnegative integer or NULL.")
  .aff_ca_diag_limit(min_cos2,"min_cos2"); .aff_ca_diag_limit(min_contribution,"min_contribution"); .aff_ca_diag_limit(third_axis_min,"third_axis_min",optional=FALSE)
  .aff_ca_probability(ellipse_level,"ellipse_level")
  for(v in list(repel,group_ellipses,show_individual_labels)) if(!is.logical(v)||length(v)!=1L||is.na(v)) .aff_abort("Logical plot controls must be TRUE or FALSE.")
  if(!is.numeric(seed)||length(seed)!=1L||!is.finite(seed)||seed!=floor(seed)||abs(seed)>.Machine$integer.max) .aff_abort("Invalid label seed.")
  if(!is.numeric(base_size)||length(base_size)!=1L||!is.finite(base_size)||base_size<=0) .aff_abort("Invalid base_size.")
  fmt <- function(v) format(v,trim=TRUE,digits=4,decimal.mark=decimal_mark,scientific=FALSE)
  pct <- function(v) paste0(fmt(100*v),"%")
  axisword <- tr("Axis","Eixo"); ax <- function(j) paste(axisword,j)
  blue <- "#0072B2"; orange <- "#D55E00"
  palette <- c(blue,orange,"#009E73","#CC79A7","#56B4E9","#E69F00","#333333")
  theme <- ggplot2::theme_bw(base_size=base_size)+ggplot2::theme(panel.grid.minor=ggplot2::element_blank(),legend.position="bottom",plot.caption=ggplot2::element_text(hjust=0))
  role_label <- function(v) unname(c(active=tr("Active","Ativa"),supplementary=tr("Supplementary","Suplementar"),passive=tr("Passive","Passiva"))[v])
  fit_ok <- function(f) inherits(f,"agri_mca")&&!is.null(f$category_map)&&!is.null(f$geometry)
  extra <- assessment <- NULL; note <- ""; boot <- NULL
  if((!is.null(min_cos2)||!is.null(min_contribution))&&!type%in%c("categories","individuals","pairs","regions")) .aff_abort("Label thresholds apply only to category or individual maps.")
  if(type=="compare"&&(!is.null(group)||group_ellipses)) .aff_abort("Groups are supported only for individual maps.")
  if(type=="compare") {
    if(!is.list(x)||length(x)<2L||!all(vapply(x,fit_ok,logical(1)))) .aff_abort("Compare requires a list of at least two current MCA fits.")
    if(!all(vapply(x,function(f) identical(f$data,x[[1]]$data)&&identical(f$active,x[[1]]$active),logical(1)))) .aff_abort("Comparison requires identical fitted data and active variables.")
    ids <- names(x); if(is.null(ids)) ids <- vapply(x,`[[`,character(1),"method")
    if(anyNA(ids)||any(!nzchar(ids))||anyDuplicated(ids)) .aff_abort("Comparison fits need distinct nonempty names.")
    z <- do.call(rbind,lapply(seq_along(x),function(i) {
      f <- x[[i]]; n <- length(f$eigen)
      data.frame(dimension=seq_len(n),value=f$eigen,percent=f$percent[seq_len(n)],method=f$method,solution=paste0(ids[i]," [",f$method,"]"),retained=seq_len(n)<=ncol(f$categories$coord))
    }))
    if(!any(is.finite(z$percent))) .aff_abort("No fitted axis percentages are available for comparison.")
    p <- ggplot2::ggplot(z,ggplot2::aes(dimension,percent,fill=retained))+ggplot2::geom_col(na.rm=TRUE)+ggplot2::facet_wrap(ggplot2::vars(solution),scales="free_x")+ggplot2::scale_fill_manual(values=c(`TRUE`=blue,`FALSE`="grey70"),labels=c(`TRUE`=tr("Retained","Retido"),`FALSE`=tr("Not retained","N\u00e3o retido")))+ggplot2::labs(title=tr("MCA fitted spectra by variant","Espectros ajustados por variante de ACM"),x=axisword,y=tr("Method-specific inertia (%)","In\u00e9rcia espec\u00edfica do m\u00e9todo (%)"),fill=NULL)
    note <- tr("Denominators differ by method; missing percentages (including JCA) are not zeros. Compare as descriptive spectra, not common-scale model fit.","Os denominadores diferem por m\u00e9todo; percentuais ausentes (inclusive JCA) n\u00e3o s\u00e3o zeros. Compara\u00e7\u00e3o descritiva, sem escala comum de ajuste.")
  } else {
    if(type=="regions") {
      boot <- x
      if(!inherits(boot,"agri_mca_stability")||!identical(boot$backend,"native")||!isTRUE(boot$adequate)) .aff_abort("Regions require an adequate native MCA stability result.")
      x <- boot$reference
    }
    if(type%in%c("uncertainty","ranking")) {
      boot <- x
      if(!inherits(boot,"agri_boot_metrics")||!isTRUE(boot$adequate)) .aff_abort("An adequate MCA metric bootstrap is required.")
      x <- boot$reference
    }
    if(!fit_ok(x)) .aff_abort("Refit MCA with the current category-map contract.")
    k <- ncol(x$categories$coord)
    if(missing(axes)&&k==1L) axes <- 1L
    if(type!="scree"&&(!is.numeric(axes)||!length(axes)||any(!is.finite(axes))||any(axes<1|axes!=floor(axes)|axes>k)||anyDuplicated(axes))) .aff_abort("Requested MCA axes are unavailable or duplicated.")
    if(type%in%c("categories","individuals","variables")&&length(axes)>2L) .aff_abort("Maps require one or two axes.")
    if(type%in%c("regions","arch")&&length(axes)!=2L) .aff_abort("Two axes are required.")
    if(type=="pairs"&&(!length(axes)%in%2:6||cloud=="variables")) .aff_abort("Pairs require two to six axes and a category or individual cloud.")
    individual_map <- type=="individuals"||(type=="pairs"&&cloud=="individuals")
    if((!is.null(group)||group_ellipses)&&!individual_map) .aff_abort("Groups are supported only for individual maps.")
    if(group_ellipses&&(is.null(group)||length(axes)<2L)) .aff_abort("Group ellipses need groups and two or more axes.")
    if(!is.null(group)) {
      if(!is.atomic(group)||length(group)!=nrow(x$data)||anyNA(group)||any(!nzchar(as.character(group)))) .aff_abort("group must identify each fitted respondent, without missing values.")
      if(!is.null(names(group))&&!identical(names(group),rownames(x$data))) .aff_abort("Named groups must match fitted respondent order.")
      group <- as.character(group)
      if(length(unique(group))>12L) .aff_abort("At most 12 groups are supported for a readable map.")
    }
    if(group_ellipses&&!is.null(x$row_weights)&&diff(range(x$row_weights))>1e-12*max(x$row_weights)) .aff_abort("Group ellipses require equal respondent weights.")
    id <- function(v) if(show_individual_labels) v else paste0("ID",match(v,rownames(x$individuals$coord)))
    axis_name <- function(j) if(is.finite(x$percent[j])) paste0(ax(j)," (",fmt(x$percent[j]),"%)") else ax(j)
    title_method <- paste0(" [",x$method,"]")
    if(type=="scree") {
      if(inertia=="fitted") {
        z <- data.frame(dimension=seq_along(x$eigen),value=x$eigen,percent=x$percent[seq_along(x$eigen)],basis=x$method,retained=seq_along(x$eigen)<=k)
        if(!any(is.finite(z$percent))) .aff_abort("Fitted axis percentages are unavailable for this variant.")
      } else {
        s <- mca_inertia(x)$spectrum
        choices <- if(inertia=="all") c("indicator","Burt","Benzecri","Greenacre") else inertia
        z <- do.call(rbind,lapply(choices,function(b) data.frame(dimension=s$dimension,value=s[[if(b%in%c("Benzecri","Greenacre")) "adjusted" else b]],percent=s[[paste0(b,"_percent")]],basis=b,retained=s$retained)))
      }
      z$cumulative <- stats::ave(z$percent,z$basis,FUN=cumsum)
      p <- ggplot2::ggplot(z,ggplot2::aes(dimension,percent))+ggplot2::geom_col(fill=blue,na.rm=TRUE)+ggplot2::geom_line(ggplot2::aes(y=cumulative),colour=orange,linewidth=.7,na.rm=TRUE)+ggplot2::geom_point(ggplot2::aes(y=cumulative),colour=orange,shape=17,na.rm=TRUE)+ggplot2::facet_wrap(ggplot2::vars(basis))+ggplot2::scale_x_continuous(breaks=sort(unique(z$dimension)))+ggplot2::scale_y_continuous(labels=function(v) paste0(fmt(v),"%"))+ggplot2::labs(title=paste0(tr("MCA inertia spectrum","Espectro de in\u00e9rcia da ACM"),title_method),x=axisword,y=tr("Inertia (%)","In\u00e9rcia (%)"))
      note <- tr("Bars: axis percentages; triangles: cumulative. Corrections use the complete indicator spectrum; Greenacre need not sum to 100%. Undefined percentages remain missing.","Barras: percentuais por eixo; tri\u00e2ngulos: acumulado. As corre\u00e7\u00f5es usam o espectro indicador completo; Greenacre n\u00e3o precisa somar 100%. Percentuais indefinidos permanecem ausentes.")
    } else if(type%in%c("categories","individuals","variables","pairs","regions")) {
      kind <- if(type=="pairs") cloud else if(type=="regions") "categories" else type
      if(kind=="variables"&&(!is.null(min_cos2)||!is.null(min_contribution))) .aff_abort("Variable maps use eta2; category label thresholds do not apply.")
      panel_axes <- if(type=="pairs") utils::combn(axes,2,simplify=FALSE) else list(axes)
      make_panel <- function(a) {
        d <- mca_diagnostics(x,axes=a)
        if(kind=="categories") {
          t <- d$categories[d$categories$dimension==a[1]&d$categories$role!="passive",,drop=FALSE]
          b <- d$categories[d$categories$dimension==a[length(a)],,drop=FALSE]
          z <- data.frame(point=t$label,Dim1=t$coordinate,Dim2=if(length(a)==2L)b$coordinate[match(t$label,b$label)] else 0,role=t$role,sparse=t$sparse,cos2=t$cos2_selected,contribution=t$contribution)
          if(length(a)==2L) z$contribution <- rowMeans(cbind(t$contribution,b$contribution[match(t$label,b$label)]))
          z$set <- role_label(z$role)
        } else if(kind=="variables") {
          t <- d$variables[d$variables$dimension==a[1],,drop=FALSE]; b <- d$variables[d$variables$dimension==a[length(a)],,drop=FALSE]
          z <- data.frame(point=t$variable,Dim1=t$eta2,Dim2=if(length(a)==2L)b$eta2[match(t$variable,b$variable)] else 0,role=t$role,sparse=FALSE,cos2=NA_real_,contribution=NA_real_,set=role_label(t$role))
        } else {
          t <- d$individuals[d$individuals$dimension==a[1],,drop=FALSE]; b <- d$individuals[d$individuals$dimension==a[length(a)],,drop=FALSE]
          z <- data.frame(point=id(t$individual),Dim1=t$coordinate,Dim2=if(length(a)==2L)b$coordinate[match(t$individual,b$individual)] else 0,role="active",sparse=FALSE,cos2=t$cos2_selected,contribution=t$contribution,set=if(is.null(group)) tr("Respondents","Respondentes") else group[match(t$individual,rownames(x$data))])
          if(length(a)==2L) z$contribution <- rowMeans(cbind(t$contribution,b$contribution[match(t$individual,b$individual)]))
        }
        z <- z[is.finite(z$Dim1)&is.finite(z$Dim2),,drop=FALSE]
        z$panel <- paste(ax(a),collapse=" / "); z$label <- ""
        ii <- seq_len(nrow(z)); if(!is.null(min_cos2)) ii <- ii[is.finite(z$cos2[ii])&z$cos2[ii]>=min_cos2]
        if(!is.null(min_contribution)) ii <- ii[is.finite(z$contribution[ii])&z$contribution[ii]>=min_contribution]
        score <- if(kind=="variables") z$Dim1+z$Dim2 else z$contribution
        ii <- ii[order(-score[ii],-z$cos2[ii],ii,na.last=TRUE)]
        if(!is.null(top_n)) ii <- utils::head(ii,top_n)
        if(kind!="individuals"||show_individual_labels) z$label[ii] <- z$point[ii]
        z
      }
      z <- do.call(rbind,lapply(panel_axes,make_panel)); if(!nrow(z)) .aff_abort("No finite coordinates to display.")
      z$panel <- factor(z$panel,levels=unique(z$panel)); rownames(z) <- NULL
      sets <- unique(z$set)
      p <- ggplot2::ggplot(z,ggplot2::aes(Dim1,Dim2,colour=set))+
        ggplot2::geom_hline(yintercept=0,linetype=3,colour="grey60")+ggplot2::geom_vline(xintercept=0,linetype=3,colour="grey60")+
        ggplot2::scale_colour_manual(values=stats::setNames(rep(palette,length.out=length(sets)),sets))+
        ggplot2::coord_equal()+ggplot2::scale_x_continuous(labels=fmt)+ggplot2::scale_y_continuous(labels=fmt)
      if(kind=="variables") p <- p+ggplot2::expand_limits(x=c(0,1),y=if(length(axes)==2L)c(0,1) else 0)
      if(type=="regions") {
        if(is.null(boot$draws)||max(axes)>dim(boot$draws)[2]) .aff_abort("Bootstrap draw axes unavailable.")
        e <- .aff_boot_ellipse(boot$draws[,axes,,drop=FALSE],boot$replicate_log$success,boot$conf_level)
        e$label <- x$category_map$label[match(e$point,x$category_map$coordinate_label)]
        extra <- do.call(rbind,lapply(seq_len(nrow(e)),function(i) .aff_mca_ellipse_path(e[i,],e$label[i])))
        if(is.null(extra)||!nrow(extra)) .aff_abort("No finite bootstrap regions available.")
        extra$set <- z$set[match(extra$point,z$point)]
        if(anyNA(extra$set)) .aff_abort("Bootstrap region/category mapping failed.")
        p <- p+ggplot2::geom_path(data=extra,ggplot2::aes(Dim1,Dim2,group=point,colour=set),inherit.aes=FALSE,linewidth=.4,alpha=.6)
      }
      if(group_ellipses) {
        spl <- split(z,interaction(z$panel,z$set,drop=TRUE)); skipped <- 0L
        extra <- do.call(rbind,lapply(spl,function(g) {
          if(nrow(g)<3L) {skipped <<- skipped+1L;return(NULL)}
          M <- as.matrix(g[c("Dim1","Dim2")]); E <- eigen(stats::cov(M),symmetric=TRUE)
          if(E$values[2]<=1e-12*E$values[1]||E$values[1]<=0) {skipped <<- skipped+1L;return(NULL)}
          r <- sqrt(stats::qchisq(ellipse_level,2)*E$values)
          path <- .aff_mca_ellipse_path(list(center1=mean(M[,1]),center2=mean(M[,2]),axis1=r[1],axis2=r[2],angle=atan2(E$vectors[2,1],E$vectors[1,1])*180/pi),g$set[1])
          path$set <- g$set[1]; path$panel <- g$panel[1]; path
        }))
        if(!is.null(extra)&&nrow(extra)) p <- p+ggplot2::geom_path(data=extra,ggplot2::aes(Dim1,Dim2,colour=set,group=point),inherit.aes=FALSE,linewidth=.5)
        note <- paste(tr("Group ellipses describe covariance dispersion, not confidence. Skipped group panels:","Elipses de grupos descrevem dispers\u00e3o, n\u00e3o confian\u00e7a. Pain\u00e9is de grupos omitidos:"),skipped)
      }
      z$shape_key <- if(kind=="categories") ifelse(z$sparse,tr("Rare","Rara"),tr("Other","Demais")) else if(kind=="individuals"&&!is.null(group)) z$set else z$set
      p$data <- z
      shapes <- if(kind=="categories") stats::setNames(c(17,16),c(tr("Rare","Rara"),tr("Other","Demais"))) else stats::setNames(c(16,17,15,18,0,1,2,5,6,7,8,9)[seq_along(unique(z$shape_key))],unique(z$shape_key))
      p <- p+ggplot2::geom_point(ggplot2::aes(shape=shape_key),alpha=if(kind=="individuals") .65 else 1)+ggplot2::scale_shape_manual(values=shapes)
      lab <- z[nzchar(z$label),,drop=FALSE]
      if(nrow(lab)) {
        if(repel&&requireNamespace("ggrepel",quietly=TRUE)) p <- p+ggrepel::geom_text_repel(data=lab,ggplot2::aes(label=label),seed=seed,show.legend=FALSE,max.overlaps=Inf)
        else p <- p+ggplot2::geom_text(data=lab,ggplot2::aes(label=label),check_overlap=TRUE,vjust=-.5,show.legend=FALSE)
      }
      if(type=="pairs") p <- p+ggplot2::facet_wrap(ggplot2::vars(panel))
      p <- p+ggplot2::labs(title=paste0(switch(kind,categories=tr("Category map","Mapa de categorias"),variables=tr("Variable association map","Mapa de associa\u00e7\u00e3o das vari\u00e1veis"),individuals=tr("Respondent map","Mapa de respondentes")),title_method),x=if(type=="pairs")tr("First panel axis","Primeiro eixo do painel")else if(kind=="variables")paste0("\u03b7\u00b2: ",ax(axes[1]))else axis_name(axes[1]),y=if(type=="pairs")tr("Second panel axis","Segundo eixo do painel")else if(length(axes)==1L)tr("Display baseline (not an axis)","Linha de base visual (n\u00e3o \u00e9 um eixo)")else if(kind=="variables")paste0("\u03b7\u00b2: ",ax(axes[2]))else axis_name(axes[2]),colour=NULL,shape=NULL)
      note <- paste(note,if(kind=="variables")tr("Coordinates are descriptive eta-squared, not factor scores.","Coordenadas s\u00e3o \u03b7\u00b2 descritivos, n\u00e3o escores fatoriais.")else tr("Fitted coordinates; equal physical scales. Label filters do not remove points.","Coordenadas ajustadas; escalas f\u00edsicas iguais. Filtros de r\u00f3tulos n\u00e3o removem pontos."))
      if(kind=="categories") note <- paste(note,tr("Passive categories lack coordinates; rare categories are flagged, not removed.","Categorias passivas n\u00e3o t\u00eam coordenadas; categorias raras s\u00e3o sinalizadas, n\u00e3o removidas."))
      if(kind=="individuals") note <- paste(note,tr("Respondent labels are opt-in; coordinates can still be sensitive.","R\u00f3tulos de respondentes exigem autoriza\u00e7\u00e3o; as coordenadas ainda podem ser sens\u00edveis."))
      if(type=="regions") note <- paste(note,tr("Conditional bootstrap dispersion; coverage not calibrated. Alignment:","Dispers\u00e3o bootstrap condicional; cobertura n\u00e3o calibrada. Alinhamento:"),boot$alignment,paste0(boot$successful,"/",boot$B))
      eligible <- x$method=="indicator"&&!length(x$passive)&&is.null(x$row_weights)&&k>=3L&&is.finite(x$percent[3])&&x$percent[3]/100>=third_axis_min
      assessment <- list(eligible=isTRUE(eligible),threshold=third_axis_min,third_axis_fraction=if(x$method=="indicator"&&k>=3L)x$percent[3]/100 else NA_real_,criterion="ordinary unweighted indicator MCA, three retained axes and axis 3 fraction >= threshold; descriptive only",rendered_3d=FALSE)
      if(type=="pairs") note <- paste(note,tr("Static pair panels are the default; a 3D view is not rendered.","Pain\u00e9is de pares s\u00e3o a alternativa est\u00e1tica; n\u00e3o \u00e9 renderizada uma vista 3D."))
    } else if(type=="arch") {
      if(cloud=="variables") .aff_abort("Arch requires categories or individuals.")
      a <- form_arch(x,cloud=cloud,axes=axes); z <- a$points
      if(cloud=="individuals") z$label <- id(z$label)
      z <- z[order(z$axis1),,drop=FALSE]; rownames(z) <- NULL
      p <- ggplot2::ggplot(z,ggplot2::aes(axis1,axis2))+ggplot2::geom_point(colour=blue)+ggplot2::geom_line(ggplot2::aes(y=fitted),colour=orange,linewidth=.7)+ggplot2::coord_equal()+ggplot2::scale_x_continuous(labels=fmt)+ggplot2::scale_y_continuous(labels=fmt)+ggplot2::labs(title=tr("Exploratory arch diagnostic","Diagn\u00f3stico explorat\u00f3rio de ferradura"),x=axis_name(axes[1]),y=axis_name(axes[2]))
      note <- paste(tr("Weighted quadratic fit; incremental R\u00b2:","Ajuste quadr\u00e1tico ponderado; R\u00b2 incremental:"),fmt(a$delta_r2),tr("No ordinary regression inference or automatic detrending.","Sem infer\u00eancia usual de regress\u00e3o ou remo\u00e7\u00e3o autom\u00e1tica da curvatura."))
    } else {
      is_boot <- type%in%c("uncertainty","ranking")
      m <- if(type=="ranking") "contribution" else if(type=="uncertainty") match.arg(metric,c("contribution","cos2","eta2","v_test","eigenvalue","percent","indicator_percent","Burt_percent","Benzecri_percent","Greenacre_percent")) else if(type=="cos2_heatmap") "cos2" else type
      spectral <- is_boot&&m%in%c("eigenvalue","percent","indicator_percent","Burt_percent","Benzecri_percent","Greenacre_percent")
      if(is_boot) {
        if(cloud=="individuals") .aff_abort("Metric bootstrap does not track individual identities.")
        if(!spectral&&any(axes>boot$metadata$nd)) .aff_abort("Requested axes were not included in the metric bootstrap.")
        cl <- if(spectral) "spectrum" else if(cloud=="categories") "category" else "variable"
        z <- boot$summary[boot$summary$cloud==cl&boot$summary$metric==m&boot$summary$dimension%in%axes,,drop=FALSE]
        z$value <- if(type=="ranking") z$prob_top_n else z$estimate
        if(spectral) z$point <- paste(tr("Dimension","Dimens\u00e3o"),z$dimension)
        z$reference <- z$threshold
      } else {
        d <- mca_diagnostics(x,axes=axes); if(m=="eta2") cloud <- "variables"; if(m=="v_test") cloud <- "categories"
        z <- d[[cloud]]; if(!m%in%names(z)) .aff_abort("Metric is not available for the selected cloud.")
        z$point <- switch(cloud,categories=z$label,variables=z$variable,individuals=id(z$individual))
        if(cloud=="individuals") z$individual <- NULL
        z$value <- z[[m]]
        z$reference <- if(m=="contribution") switch(cloud,categories=1/sum(x$category_map$role=="active"),variables=1/length(x$active),individuals=1/nrow(x$data)) else NA_real_
      }
      # Heatmaps preserve undefined entries; rankings never replace NA by zero.
      if(!nrow(z)||!any(is.finite(z$value))) .aff_abort("Requested metric is unavailable for this MCA geometry or bootstrap.")
      if(type=="uncertainty"&&!any(is.finite(z$lower)&is.finite(z$upper))) .aff_abort("No valid bootstrap intervals for the selected metrics.")
      z$axis_label <- factor(ax(z$dimension),levels=ax(axes)); z$rank_score <- if(m=="v_test"&&type!="ranking") abs(z$value) else z$value
      if(!is.null(top_n)&&top_n<1L) .aff_abort("Diagnostic plots require positive top_n or NULL.")
      if(!is.null(top_n)) z <- do.call(rbind,lapply(split(z,z$dimension),function(g) utils::head(g[order(-g$rank_score,seq_len(nrow(g)),na.last=TRUE),,drop=FALSE],top_n)))
      if(type=="uncertainty"&&!any(is.finite(z$lower)&is.finite(z$upper))) .aff_abort("No valid bootstrap intervals after filtering.")
      fraction <- m%in%c("cos2","eta2","contribution")||type=="ranking"
      labfun <- if(fraction) pct else fmt
      label_metric <- switch(m,contribution=tr("Contribution","Contribui\u00e7\u00e3o"),cos2="cos\u00b2",eta2="\u03b7\u00b2",v_test=tr("Descriptive v-test","Valor-teste descritivo"),m)
      if(type=="ranking") label_metric <- tr("Bootstrap top-N frequency","Frequ\u00eancia bootstrap no Top N")
      if(type%in%c("cos2_heatmap","v_test")) {
        z$point <- factor(z$point,levels=rev(unique(z$point)))
        p <- ggplot2::ggplot(z,ggplot2::aes(axis_label,point,fill=value))+ggplot2::geom_tile(colour="white")
        if(m=="v_test") p <- p+ggplot2::scale_fill_gradient2(low=blue,mid="white",high=orange,midpoint=0,na.value="grey70",name=label_metric,labels=fmt)
        else p <- p+ggplot2::scale_fill_gradient(low="#F0F4F8",high=blue,limits=c(0,1),na.value="grey70",name=label_metric,labels=pct)
        p <- p+ggplot2::labs(x=NULL,y=NULL)
      } else {
        z <- z[is.finite(z$value),,drop=FALSE]; if(!nrow(z)) .aff_abort("No finite metric after filtering.")
        z$key <- paste0("p",seq_len(nrow(z))); keys <- stats::setNames(as.character(z$point),z$key)
        z$key <- factor(z$key,levels=z$key[order(z$dimension,z$rank_score,seq_len(nrow(z)))])
        p <- ggplot2::ggplot(z,ggplot2::aes(value,key))
        if(type=="uncertainty") p <- p+ggplot2::geom_segment(ggplot2::aes(x=lower,xend=upper,yend=key),colour=blue,na.rm=TRUE)+ggplot2::geom_point(colour=orange)
        else if(style=="lollipop") p <- p+ggplot2::geom_segment(ggplot2::aes(x=0,xend=value,yend=key),colour=blue)+ggplot2::geom_point(colour=blue)
        else p <- p+ggplot2::geom_col(fill=blue,orientation="y")
        if(m=="contribution"&&type!="ranking") p <- p+ggplot2::geom_vline(data=unique(z[c("axis_label","reference")]),ggplot2::aes(xintercept=reference),linetype=2,colour=orange,na.rm=TRUE)
        p <- p+ggplot2::facet_wrap(ggplot2::vars(axis_label),scales="free_y")+ggplot2::scale_y_discrete(labels=function(v) unname(keys[v]))+ggplot2::scale_x_continuous(labels=labfun)+ggplot2::labs(x=label_metric,y=NULL)
        if(fraction) p <- p+ggplot2::expand_limits(x=c(0,1))
      }
      p <- p+ggplot2::labs(title=paste0(label_metric,title_method))
      note <- if(m=="contribution") tr("Dashed line, when shown: equal-share reference; not significance. Individual shares in adjusted/Burt MCA describe projected scores.","Linha tracejada, quando exibida: refer\u00eancia de contribui\u00e7\u00e3o m\u00e9dia, n\u00e3o signific\u00e2ncia. Contribui\u00e7\u00f5es individuais em ACM ajustada/Burt descrevem escores projetados.") else if(m=="v_test") tr("Descriptive signed standardized means; not confirmatory tests.","M\u00e9dias padronizadas com sinal, descritivas; n\u00e3o s\u00e3o testes confirmat\u00f3rios.") else if(m=="cos2")tr("Undefined quality remains missing; adjusted/Burt category quality is method-specific.","Qualidade indefinida permanece ausente; qualidade de categorias ajustada/Burt \u00e9 espec\u00edfica do m\u00e9todo.")else tr("Descriptive metric from fitted geometry.","M\u00e9trica descritiva da geometria ajustada.")
      if(is_boot) note <- paste(note,tr("Conditional on valid draws; ordered eigenaxes, not rotated map coordinates. Validity counts retained in plot data.","Condicional \u00e0s r\u00e9plicas v\u00e1lidas; eixos ordenados, n\u00e3o coordenadas rotacionadas. Contagens v\u00e1lidas preservadas nos dados do gr\u00e1fico."),if(type=="ranking")paste(tr("Bootstrap ranking cutoff:","Limite do ranking bootstrap:"),boot$metadata$top_n)else paste(tr("Interval level:","N\u00edvel do intervalo:"),pct(boot$conf_level)))
    }
  }
  alt <- paste(p$labels$title,note); p <- p+theme+ggplot2::labs(caption=trimws(note),alt=alt)
  attr(p,"form_plot_data") <- z; attr(p,"form_region_data") <- extra; attr(p,"form_alt_text") <- alt; attr(p,"form_3d_assessment") <- assessment
  p
}
