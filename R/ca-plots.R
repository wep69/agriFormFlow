#' Publication graphics for correspondence analysis
#'
#' @param x A current CA fit, or native CA stability result for regions.
#' @param type Plot family. Maps: symmetric, rowprincipal, colprincipal,
#'   contribution_biplot. Diagnostics: scree, contribution, cos2, cos2_heatmap,
#'   residual, cell_contribution, regions. `map` is an alias for symmetric.
#' @param axes One or two axes for maps, two for regions, or a vector for diagnostics.
#' @param cloud Rows, columns, or both. For contribution_biplot, choose the
#'   cloud in principal coordinates (both defaults to rows).
#' @param top_n Maximum labels per cloud for maps, or points per cloud and axis
#'   for contribution/cos2 plots. NULL keeps all; zero hides map labels only.
#' @param min_cos2,min_contribution Optional label thresholds, in fractions.
#'   They do not remove points or alter the fit.
#' @param language Language of plot labels and methodological captions.
#' @param decimal_mark Decimal mark, or NULL for language default.
#' @param repel Use optional ggrepel (otherwise overlap checking).
#' @param seed Label placement seed.
#' @param base_size Base text size in points.
#' @param cell_scope Reference table or selected residual block.
#' @param style Bar or lollipop for point diagnostics.
#' @return An editable ggplot object with `form_plot_data` and `form_alt_text`
#'   attributes. Values in plot data retain their original precision.
#' @details Maps use equal physical axis scales. Distances between row and
#'   column points are not interpreted as chi-square distances. Contribution
#'   coordinates are standard coordinates multiplied by square-root mass;
#'   supplementary points in that cloud cannot be displayed in this scaling.
#'   Bootstrap ellipses describe approximate dispersion conditional on success,
#'   not calibrated confidence coverage. No inferential tests are performed.
#' @references Greenacre M (2017). Correspondence Analysis in Practice, 3rd ed.
#' @export
#' @examples
#' f <- ca_fit(matrix(c(30,10,5,12,35,8,7,9,40),3),backend="native")
#' if(requireNamespace("ggplot2",quietly=TRUE)) form_plot_ca(f,"scree")
form_plot_ca <- function(x, type="symmetric", axes=c(1,2), cloud=c("both","rows","columns"),
                         top_n=NULL,min_cos2=NULL,min_contribution=NULL,
                         language=c("en","pt-BR"),decimal_mark=NULL,repel=FALSE,
                         seed=123L,base_size=11,cell_scope=c("reference","selected"),
                         style=c("bar","lollipop")) {
  .aff_require("ggplot2","CA publication graphics")
  if(utils::packageVersion("ggplot2") < "3.4.0") .aff_abort("CA publication graphics require ggplot2 >= 3.4.0.")
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  cloud <- match.arg(cloud); cell_scope <- match.arg(cell_scope); style <- match.arg(style)
  type <- match.arg(type,c("map","symmetric","rowprincipal","colprincipal","contribution_biplot",
    "scree","contribution","cos2","cos2_heatmap","residual","cell_contribution","regions"))
  if(type=="map") type <- "symmetric"
  if(is.null(decimal_mark)) decimal_mark <- tr(".",",")
  if(!is.character(decimal_mark)||length(decimal_mark)!=1L||is.na(decimal_mark)||!decimal_mark%in%c(".",",")) .aff_abort("Invalid decimal mark.")
  if(!is.null(top_n)&&(!is.numeric(top_n)||length(top_n)!=1L||!is.finite(top_n)||top_n<0||top_n!=floor(top_n))) .aff_abort("top_n must be a nonnegative integer or NULL.")
  .aff_ca_diag_limit(min_cos2,"min_cos2"); .aff_ca_diag_limit(min_contribution,"min_contribution")
  if(!is.logical(repel)||length(repel)!=1L||is.na(repel)) .aff_abort("repel must be TRUE or FALSE.")
  if(!is.numeric(base_size)||length(base_size)!=1L||!is.finite(base_size)||base_size<=0) .aff_abort("Invalid base_size.")
  if(!is.numeric(seed)||length(seed)!=1L||!is.finite(seed)||seed!=floor(seed)||abs(seed)>.Machine$integer.max) .aff_abort("Invalid label seed.")
  boot <- NULL
  if(type=="regions") {
    boot <- x
    if(!inherits(boot,"agri_ca_stability")||!identical(boot$backend,"native")||!isTRUE(boot$adequate)) .aff_abort("Regions require an adequate native CA stability result.")
    x <- boot$reference
  }
  if(!inherits(x,"agri_ca")||is.null(x$reference_table)||is.null(x$row$status)) .aff_abort("Refit CA with the current geometry contract.")
  maps <- c("symmetric","rowprincipal","colprincipal","contribution_biplot","regions")
  uses_axes <- !type%in%c("scree","residual","cell_contribution")
  if(uses_axes) {
    if(!is.numeric(axes)||!length(axes)||any(!is.finite(axes))||any(axes<1|axes!=floor(axes))||anyDuplicated(axes)) .aff_abort("Invalid axis indices.")
    if(missing(axes)&&ncol(x$row$principal)==1L) axes <- 1L
    if(any(axes>ncol(x$row$principal))) .aff_abort("Requested CA axes are unavailable.")
    if(type%in%maps&&length(axes)>2L) .aff_abort("Maps require one or two axes.")
    if(type=="regions"&&length(axes)!=2L) .aff_abort("Regions require two axes.")
  }
  d <- ca_diagnostics(x,axes=if(uses_axes) axes else integer(),top_n=0L)
  rowname <- tr("Rows","Linhas"); colname <- tr("Columns","Colunas")
  clouds <- if(cloud=="both") c(rowname,colname) else if(cloud=="rows") rowname else colname
  fmt <- function(z) format(z,trim=TRUE,digits=4,decimal.mark=decimal_mark,scientific=FALSE)
  pct <- function(z) paste0(fmt(100*z),"%")
  axisname <- function(j) paste0(tr("Axis ","Eixo "),j," (",fmt(x$percent[j]),"%)")
  theme <- ggplot2::theme_bw(base_size=base_size)+ggplot2::theme(panel.grid.minor=ggplot2::element_blank(),legend.position="bottom",plot.caption=ggplot2::element_text(hjust=0))
  alt <- note <- ""; extra <- NULL
  if(type=="scree") {
    z <- d$eigen
    p <- ggplot2::ggplot(z,ggplot2::aes(dimension,percent))+ggplot2::geom_col(fill="#0072B2")+
      ggplot2::geom_line(ggplot2::aes(y=cumulative),colour="#D55E00",linewidth=.7)+
      ggplot2::geom_point(ggplot2::aes(y=cumulative),colour="#D55E00",shape=17)+
      ggplot2::scale_x_continuous(breaks=z$dimension)+ggplot2::scale_y_continuous(labels=function(v) paste0(fmt(v),"%"),breaks=seq(0,100,25))+ggplot2::expand_limits(y=c(0,100))+
      ggplot2::labs(title=tr("CA inertia spectrum","Espectro de in\u00e9rcia da AC"),x=tr("Axis","Eixo"),y=tr("Inertia (%)","In\u00e9rcia (%)"))
    note <- tr("Bars: axis inertia. Triangles and line: cumulative inertia. Full spectrum, including numerical zeros.","Barras: in\u00e9rcia por eixo. Tri\u00e2ngulos e linha: in\u00e9rcia acumulada. Espectro completo, incluindo zeros num\u00e9ricos.")
    if(!x$rank) note <- paste(note,tr("No positive inertia; percentages undefined.","Sem in\u00e9rcia positiva; percentuais indefinidos."))
  } else if(type%in%maps) {
    row_scale <- if(type=="colprincipal") "standard" else "principal"
    col_scale <- if(type=="rowprincipal") "standard" else "principal"
    if(type=="contribution_biplot") {
      if(cloud=="columns") row_scale <- "contribution" else col_scale <- "contribution"
      clouds <- c(rowname,colname)
    }
    points <- function(o,diag,kind,sc) {
      v <- if(sc=="principal") o$principal else o$standard
      if(sc=="contribution") v <- sweep(v,1,sqrt(o$mass[rownames(v)]),"*")
      v <- v[,axes,drop=FALSE]
      q <- diag[match(rownames(v),diag$point),,drop=FALSE]
      data.frame(point=rownames(v),Dim1=v[,1],Dim2=if(length(axes)==2L)v[,2] else rep(0,nrow(v)),
        set=kind,status=q$status,cos2=q$cos2_selected,contribution=q$contribution_selected,
        scaling=sc,stringsAsFactors=FALSE)
    }
    all <- rbind(points(x$row,d$row_points,rowname,row_scale),points(x$col,d$col_points,colname,col_scale))
    z <- all[all$set%in%clouds & is.finite(all$Dim1)&is.finite(all$Dim2),,drop=FALSE]
    if(!nrow(z)) .aff_abort("No finite CA coordinates available.")
    active_label <- tr("Active","Ativo"); supp_label <- tr("Supplementary","Suplementar")
    z$role <- paste(z$set,ifelse(z$status=="active",active_label,supp_label),sep=": ")
    z$label <- ""
    for(g in clouds) {
      i <- which(z$set==g)
      if(!is.null(min_cos2)) i <- i[is.finite(z$cos2[i])&z$cos2[i]>=min_cos2]
      if(!is.null(min_contribution)) i <- i[is.finite(z$contribution[i])&z$contribution[i]>=min_contribution]
      i <- i[order(-z$contribution[i],-z$cos2[i],i,na.last=TRUE)]
      if(!is.null(top_n)) i <- utils::head(i,top_n)
      z$label[i] <- z$point[i]
    }
    p <- ggplot2::ggplot(z,ggplot2::aes(Dim1,Dim2,colour=set,shape=role))+
      ggplot2::geom_hline(yintercept=0,linetype=3,colour="grey55")+ggplot2::geom_vline(xintercept=0,linetype=3,colour="grey55")+
      ggplot2::scale_colour_manual(values=stats::setNames(c("#0072B2","#D55E00"),c(rowname,colname)))+
      ggplot2::scale_shape_manual(values=stats::setNames(c(16,1,17,2),paste(rep(c(rowname,colname),each=2),rep(c(active_label,supp_label),2),sep=": ")))+
      ggplot2::coord_equal()+ggplot2::scale_x_continuous(labels=fmt)+ggplot2::scale_y_continuous(labels=fmt)+
      ggplot2::labs(title=tr("Correspondence analysis map","Mapa de an\u00e1lise de correspond\u00eancia"),x=axisname(axes[1]),y=if(length(axes)==2L)axisname(axes[2]) else tr("Display baseline (not an axis)","Linha de base visual (n\u00e3o \u00e9 um eixo)"),colour=NULL,shape=NULL)
    if(type=="regions") {
      paths <- function(a,g) {
        if(is.null(a)||max(axes)>dim(a)[2]) .aff_abort("Bootstrap draw axes unavailable.")
        e <- .aff_boot_ellipse(a[,axes,,drop=FALSE],boot$replicate_log$success,boot$conf_level)
        theta <- seq(0,2*pi,length.out=101L)
        out <- lapply(seq_len(nrow(e)),function(i) {
          r <- e[i,]; if(!all(is.finite(unlist(r[c("center1","center2","axis1","axis2","angle")])))) return(NULL)
          phi <- r$angle*pi/180; u <- r$axis1*cos(theta); v <- r$axis2*sin(theta)
          data.frame(point=r$point,set=g,Dim1=r$center1+u*cos(phi)-v*sin(phi),Dim2=r$center2+u*sin(phi)+v*cos(phi))
        }); do.call(rbind,out)
      }
      extra <- rbind(if(rowname%in%clouds)paths(boot$row_draws,rowname),if(colname%in%clouds)paths(boot$col_draws,colname))
      if(is.null(extra)||!nrow(extra)) .aff_abort("No finite bootstrap regions available.")
      p <- p+ggplot2::geom_path(data=extra,ggplot2::aes(Dim1,Dim2,colour=set,group=interaction(set,point)),inherit.aes=FALSE,alpha=.65)
    }
    p <- p+ggplot2::geom_point(size=2.5)
    lab <- z[nzchar(z$label),,drop=FALSE]
    if(nrow(lab)) {
      if(repel) { .aff_require("ggrepel","CA non-overlapping labels"); p <- p+ggrepel::geom_text_repel(data=lab,ggplot2::aes(label=label),seed=seed,show.legend=FALSE) }
      else p <- p+ggplot2::geom_text(data=lab,ggplot2::aes(label=label),check_overlap=TRUE,vjust=-.7,show.legend=FALSE)
    }
    scale_label <- function(s) switch(s,principal=tr("principal","principal"),standard=tr("standard","padr\u00e3o"),contribution=tr("contribution","contribui\u00e7\u00e3o"))
    note <- paste0(rowname,": ",scale_label(row_scale),"; ",colname,": ",scale_label(col_scale),". ",tr("Between-cloud distances are not chi-square distances.","Dist\u00e2ncias entre nuvens n\u00e3o s\u00e3o dist\u00e2ncias qui-quadrado."))
    if(type=="contribution_biplot") note <- paste(note,tr("Squared contribution coordinates equal axis contributions; supplementary points in that cloud are omitted.","Coordenadas de contribui\u00e7\u00e3o ao quadrado equivalem \u00e0s contribui\u00e7\u00f5es por eixo; suplementares dessa nuvem s\u00e3o omitidos."))
    if(type=="regions") note <- paste(note,tr("Approximate bootstrap dispersion ellipses conditional on success; coverage not calibrated.","Elipses aproximadas de dispers\u00e3o bootstrap condicionadas ao sucesso; cobertura n\u00e3o calibrada."),paste0(fmt(100*boot$conf_level),"%; B=",boot$B,"; ",tr("successful","sucesso"),"=",boot$successful,"; ",boot$alignment))
    if(nrow(z)<sum(all$set%in%clouds)) note <- paste(note,tr("Nonfinite or unavailable coordinates omitted.","Coordenadas indispon\u00edveis ou n\u00e3o finitas omitidas."))
  } else if(type%in%c("contribution","cos2","cos2_heatmap")) {
    r <- d$row_axes; r$set <- rep(rowname,nrow(r)); c <- d$col_axes; c$set <- rep(colname,nrow(c)); z <- rbind(r,c)
    z <- z[z$set%in%clouds,,drop=FALSE]; metric <- if(type=="contribution") "contribution" else "cos2"
    z$value <- z[[metric]]; z$axis_label <- factor(paste(tr("Axis","Eixo"),z$axis),levels=paste(tr("Axis","Eixo"),axes))
    if(type=="cos2_heatmap") {
      p <- ggplot2::ggplot(z,ggplot2::aes(axis_label,point,fill=value))+ggplot2::geom_tile(colour="white")+
        ggplot2::facet_grid(set~.,scales="free_y",space="free_y")+ggplot2::scale_fill_gradient(low="#F0F4F8",high="#0072B2",limits=c(0,1),labels=pct,na.value="grey75")+
        ggplot2::labs(x=NULL,y=NULL,fill="cos\u00b2",title=tr("Quality of representation","Qualidade de representa\u00e7\u00e3o"))
    } else {
      z <- z[is.finite(z$value),,drop=FALSE]
      if(!is.null(top_n)) { if(top_n==0) .aff_abort("top_n must be positive for ranking plots."); ids <- split(seq_len(nrow(z)),interaction(z$set,z$axis,drop=TRUE)); z <- z[unlist(lapply(ids,function(i)utils::head(i[order(-z$value[i],i)],top_n))),,drop=FALSE] }
      if(!nrow(z)) .aff_abort("No finite diagnostic values available.")
      # Unique panel-specific keys retain local ordering, including repeated labels.
      z <- z[order(z$value),,drop=FALSE]; z$key <- factor(seq_len(nrow(z)),levels=seq_len(nrow(z))); keys <- stats::setNames(z$point,as.character(z$key))
      p <- ggplot2::ggplot(z,ggplot2::aes(value,key))
      if(style=="bar") p <- p+ggplot2::geom_col(fill="#0072B2",orientation="y") else p <- p+ggplot2::geom_segment(ggplot2::aes(x=0,xend=value,yend=key),colour="#0072B2")+ggplot2::geom_point(colour="#0072B2",size=2)
      if(metric=="contribution") p <- p+ggplot2::geom_vline(data=unique(z[c("set","axis_label","mean_contribution")]),ggplot2::aes(xintercept=mean_contribution),linetype=2,colour="#D55E00")
      p <- p+ggplot2::facet_wrap(ggplot2::vars(set,axis_label),scales="free_y")+ggplot2::scale_y_discrete(labels=function(v) unname(keys[v]))+ggplot2::scale_x_continuous(labels=pct,breaks=seq(0,1,.25))+ggplot2::expand_limits(x=c(0,1))+
        ggplot2::labs(x=if(metric=="contribution")tr("Contribution","Contribui\u00e7\u00e3o")else "cos\u00b2",y=NULL,title=if(metric=="contribution")tr("Axis contributions","Contribui\u00e7\u00f5es por eixo")else tr("Quality of representation","Qualidade de representa\u00e7\u00e3o"))
    }
    note <- if(metric=="contribution")tr("Dashed line: equal-share reference among active points, not significance.","Linha tracejada: refer\u00eancia de contribui\u00e7\u00e3o m\u00e9dia entre ativos, n\u00e3o signific\u00e2ncia.") else tr("Cos-squared uses full point distance; undefined values are not zeros.","Cos\u00b2 usa a dist\u00e2ncia total do ponto; valores indefinidos n\u00e3o s\u00e3o zeros.")
  } else {
    z <- d$cells; if(cell_scope=="selected") z <- z[z$selected,,drop=FALSE]
    z$value <- if(type=="residual") z$pearson_residual else if(cell_scope=="selected") z$selected_share else z$reference_share
    z$row <- factor(z$row,levels=rev(unique(z$row))); z$column <- factor(z$column,levels=unique(z$column))
    p <- ggplot2::ggplot(z,ggplot2::aes(column,row,fill=value))+ggplot2::geom_tile(colour="white")+
      ggplot2::labs(x=NULL,y=NULL,title=if(type=="residual")tr("Pearson residuals","Res\u00edduos de Pearson")else tr("Cell contributions","Contribui\u00e7\u00f5es das c\u00e9lulas"))+
      ggplot2::theme(axis.text.x=ggplot2::element_text(angle=45,hjust=1))
    if(type=="residual") p <- p+ggplot2::scale_fill_gradient2(low="#0072B2",mid="white",high="#D55E00",midpoint=0,labels=fmt,na.value="grey75",name=tr("Residual","Res\u00edduo"))
    else p <- p+ggplot2::scale_fill_gradient(low="#F0F4F8",high="#0072B2",limits=c(0,1),labels=pct,na.value="grey75",name=tr("Share","Propor\u00e7\u00e3o"))
    note <- paste(if(cell_scope=="selected")tr("Selected residual block; reference expectations retained.","Bloco residual selecionado; frequ\u00eancias esperadas de refer\u00eancia mantidas.")else tr("Reference table and denominator.","Tabela e denominador de refer\u00eancia."),tr("Descriptive geometry, not cell-level inference.","Geometria descritiva, sem infer\u00eancia por c\u00e9lula."))
  }
  alt <- paste(p$labels$title,note)
  if(type%in%maps) alt <- paste(alt,tr("Displayed points:","Pontos apresentados:"),nrow(z),tr("Axes:","Eixos:"),paste(axes,collapse=", "))
  if(type=="scree"&&x$rank>0) alt <- paste(alt,tr("First-axis inertia:","In\u00e9rcia do primeiro eixo:"),paste0(fmt(x$percent[1]),"%."))
  p <- p+theme+ggplot2::labs(caption=note,alt=alt)
  attr(p,"form_plot_data") <- z; attr(p,"form_region_data") <- extra; attr(p,"form_alt_text") <- alt
  p
}

#' Export a publication figure
#' @param plot A ggplot object.
#' @param file Destination with pdf, svg, png or tiff extension.
#' @param width,height Physical size in inches.
#' @param dpi Raster resolution in dots per inch.
#' @param overwrite Allow replacement of an existing file.
#' @return Invisibly, the path of the written file.
#' @details PDF and SVG use vector devices; SVG requires optional svglite.
#' TIFF uses LZW compression. The destination directory must exist. Alternate
#' text is retained on the plot object, not embedded in the exported file.
#' @export
#' @examples
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   data(farmer_adoption)
#'   p <- ggplot2::ggplot(farmer_adoption,
#'                        ggplot2::aes(x = extension, fill = adoption)) +
#'     ggplot2::geom_bar(position = "fill")
#'   # Example 1: export a PDF figure to a temporary file
#'   f1 <- tempfile(fileext = ".pdf")
#'   form_export_figure(p, f1)
#'   file.exists(f1)
#'   # Example 2: raster export with explicit size and dpi
#'   f2 <- tempfile(fileext = ".png")
#'   form_export_figure(p, f2, width = 6, height = 4, dpi = 150)
#'   file.exists(f2)
#'   # Example 3: overwrite is explicit, never silent
#'   form_export_figure(p, f1, overwrite = TRUE)
#'   unlink(c(f1, f2))
#' }
#' @seealso Worked usage in \code{vignette("v06-correspondence-analysis")} ,
#'  \code{vignette("v07-mca")}. Follow the prerequisites and inspect the diagnostics;
#'  some chunks require optional packages or prior chunks.
form_export_figure <- function(plot,file,width=7,height=5,dpi=600,overwrite=FALSE) {
  .aff_require("ggplot2","figure export")
  if(!inherits(plot,"ggplot")) .aff_abort("plot must be a ggplot object.")
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))) .aff_abort("Invalid output path or missing directory.")
  if(!is.logical(overwrite)||length(overwrite)!=1L||is.na(overwrite)) .aff_abort("overwrite must be TRUE or FALSE.")
  if(file.exists(file)&&!overwrite) .aff_abort("Destination exists; set overwrite=TRUE.")
  for(v in list(width,height,dpi)) if(!is.numeric(v)||length(v)!=1L||!is.finite(v)||v<=0) .aff_abort("width, height and dpi must be positive finite numbers.")
  ext <- tolower(tools::file_ext(file)); if(!ext%in%c("pdf","svg","png","tiff","tif")) .aff_abort("Unsupported figure extension.")
  if(ext=="svg") .aff_require("svglite","SVG figure export")
  device <- if(ext=="tif") "tiff" else ext
  tmp <- tempfile(pattern=".aff-figure-",tmpdir=dirname(file),fileext=paste0(".",ext)); on.exit(unlink(tmp),add=TRUE)
  args <- list(filename=tmp,plot=plot,device=device,width=width,height=height,units="in",dpi=dpi,bg="white")
  if(device=="tiff") args$compression <- "lzw"
  do.call(ggplot2::ggsave,args)
  if(!file.exists(tmp)||file.info(tmp)$size<=0) .aff_abort("Figure device produced no output.")
  if(!file.copy(tmp,file,overwrite=overwrite)) .aff_abort("Unable to write destination.")
  invisible(normalizePath(file,mustWork=TRUE))
}
