# Escape strings used by plotly's HTML tooltips. Never pass the fitted data frame
# or the original respondent IDs to a widget by default.
.aff_widget_escape <- function(x) {
  x <- gsub("&", "&amp;", as.character(x), fixed=TRUE)
  x <- gsub("<", "&lt;", x, fixed=TRUE)
  x <- gsub(">", "&gt;", x, fixed=TRUE)
  x <- gsub('"', "&quot;", x, fixed=TRUE)
  gsub("'", "&#39;", x, fixed=TRUE)
}

#' Interactive CA and MCA graphics with a static alternative
#' @param x Current CA/MCA fit, native stability object or metric bootstrap.
#' @param type Plot type: map, categories, variables, individuals, symmetric,
#' rowprincipal, colprincipal, contribution_biplot, scree, contribution,
#' cos2, cos2_heatmap, residual, cell_contribution, eta2, v_test, arch,
#' regions, uncertainty, ranking, or 3d (ordinary indicator MCA only).
#' @param axes Selected axis indices. 3d requires exactly 1:3.
#' @param cloud Cloud selector appropriate to the fit; NULL selects the default.
#' @param min_cos2,min_contribution Fractions for displayed map points (not refits).
#' @param exclude_sparse Omit flagged rare points from maps (not from fits).
#' @param top_n Number of labels or diagnostic entries per axis; NULL for all.
#' @param language,decimal_mark Language and decimal display mark.
#' @param inertia MCA scree basis (fitted, indicator, Burt, Benzecri, Greenacre, all).
#' @param metric Metric for uncertainty, or contribution for ranking.
#' @param third_axis_min Minimum third-axis inertia fraction for 3d, descriptive.
#' @param interactive Return plotly when TRUE, ggplot2 otherwise. Static 3d
#' returns paired-axis panels. No engine is substituted silently.
#' @param show_individual_labels Explicit opt-in; even masked coordinates may be
#'  sensitive.
#' @details Standalone widgets support hover, zoom and legend toggles. Axis, threshold
#' and bootstrap selection are provided in Shiny. Export embeds plotted values.
#' @return A plotly widget or ggplot object. Map filtering never changes the fitted model.
#' @export
form_plot_interactive <- function(x,type="map",axes=c(1,2),cloud=NULL,
                                  min_cos2=NULL,min_contribution=NULL,exclude_sparse=FALSE,
                                  top_n=10L,language=c("en","pt-BR"),decimal_mark=NULL,
                                  inertia="fitted",metric="contribution",third_axis_min=.10,
                                  interactive=TRUE,show_individual_labels=FALSE) {
  language <- .aff_language(language); tr <- function(en,pt) .aff_tr(language,en,pt)
  for(v in list(interactive,exclude_sparse,show_individual_labels))
    if(!is.logical(v)||length(v)!=1L||is.na(v)) .aff_abort("Logical controls must be TRUE or FALSE.")
  .aff_ca_diag_limit(min_cos2,"min_cos2"); .aff_ca_diag_limit(min_contribution,"min_contribution")
  .aff_ca_diag_limit(third_axis_min,"third_axis_min",optional=FALSE)
  if(!is.null(top_n)&&(!is.numeric(top_n)||length(top_n)!=1L||!is.finite(top_n)||top_n<0||top_n!=floor(top_n))) .aff_abort("Invalid top_n.")
  if(is.null(decimal_mark)) decimal_mark <- tr(".",",")
  if(!is.character(decimal_mark)||length(decimal_mark)!=1L||is.na(decimal_mark)||!decimal_mark%in%c(".",",")) .aff_abort("Invalid decimal mark.")
  .aff_require("ggplot2","interactive plot data and static alternative")
  if(interactive) .aff_require("plotly","interactive graphics")
  fit <- if(inherits(x,c("agri_ca_stability","agri_mca_stability","agri_boot_metrics"))) x$reference else x
  ca <- inherits(fit,"agri_ca"); mca <- inherits(fit,"agri_mca")&&!is.null(fit$category_map)
  if(!ca&&!mca) .aff_abort("A current CA or MCA fit is required.")
  k <- if(ca) ncol(fit$row$principal) else ncol(fit$categories$coord)
  if(missing(axes)&&k==1L) axes <- 1L
  if(type!="scree"&&(!is.numeric(axes)||!length(axes)||any(!is.finite(axes))||any(axes<1|axes!=floor(axes)|axes>k)||anyDuplicated(axes))) .aff_abort("Requested axes are unavailable or duplicated.")
  cloud <- cloud %||% if(ca) "both" else "categories"
  fmt <- function(v) ifelse(is.finite(v),formatC(v,digits=4,format="g",decimal.mark=decimal_mark),tr("Unavailable","Indispon\u00edvel"))
  esc <- .aff_widget_escape
  metrics <- type%in%c("uncertainty","ranking")
  if(metrics) {
    if(!inherits(x,"agri_boot_metrics")||!isTRUE(x$adequate)) .aff_abort("An adequate metric bootstrap is required.")
    if(type=="ranking") metric <- "contribution"
    if(!is.null(min_cos2)||!is.null(min_contribution)||exclude_sparse) .aff_abort("Map filters do not apply to metric bootstrap plots.")
    if(!is.null(top_n)&&top_n<1L) .aff_abort("Metric plots require positive top_n or NULL.")
    spectral <- metric%in%c("eigenvalue","percent","indicator_percent","Burt_percent","Benzecri_percent","Greenacre_percent")
    cl <- if(spectral) "spectrum" else if(ca) switch(cloud,both=c("row","col"),rows="row",columns="col",.aff_abort("Invalid CA cloud.")) else switch(cloud,categories="category",variables="variable",.aff_abort("Metric bootstrap does not track individual identities."))
    if(any(axes>x$metadata$nd)&&!spectral) .aff_abort("Requested axes were not included in metric bootstrap.")
    z <- x$summary[x$summary$cloud%in%cl&x$summary$metric==metric&x$summary$dimension%in%axes,,drop=FALSE]
    z$value <- if(type=="ranking") z$prob_top_n else z$estimate
    z <- z[is.finite(z$value),,drop=FALSE]
    if(!nrow(z)) .aff_abort("No finite metric available.")
    z <- do.call(rbind,lapply(split(z,interaction(z$cloud,z$dimension,drop=TRUE)),function(g) {
      g <- g[order(-abs(g$value),g$point),,drop=FALSE]; if(!is.null(top_n)) g <- utils::head(g,top_n); g
    }))
    z$key <- paste(z$cloud,z$point,tr("Axis","Eixo"),z$dimension,sep=" / ")
    z$key <- factor(z$key,levels=rev(unique(z$key)))
    z$hover <- paste0(esc(z$key),"<br>",tr("Point estimate: ","Estimativa pontual: "),fmt(z$estimate),
      "<br>",tr("Percentile interval: ","Intervalo percentil: "),fmt(z$lower)," / ",fmt(z$upper),
      "<br>",tr("Valid metric draws: ","R\u00e9plicas v\u00e1lidas da m\u00e9trica: "),z$n_valid,
      if(type=="ranking") paste0("<br>",tr("Top-N frequency: ","Frequ\u00eancia Top N: "),fmt(z$value),"<br>",tr("Valid ranking draws: ","R\u00e9plicas v\u00e1lidas do ranking: "),z$n_rank_valid) else "")
    note <- tr("Conditional on valid draws; ordered eigenaxes, not rotated coordinates.","Condicional \u00e0s r\u00e9plicas v\u00e1lidas; eixos ordenados, n\u00e3o coordenadas rotacionadas.")
    note <- paste(note,if(type=="ranking") paste(tr("Bootstrap Top N:","Top N bootstrap:"),x$metadata$top_n) else paste(tr("Interval level:","N\u00edvel do intervalo:"),fmt(x$conf_level)))
    title <- if(type=="ranking") tr("Bootstrap ranking stability","Estabilidade bootstrap do ranking") else paste(tr("Bootstrap metric uncertainty","Incerteza bootstrap da m\u00e9trica"),metric)
    p <- ggplot2::ggplot(z,ggplot2::aes(x=value,y=key))+ggplot2::geom_point(colour="#0072B2")+ggplot2::theme_bw()+ggplot2::labs(title=title,x=metric,y=NULL,caption=note,alt=paste(title,note))
    if(type=="uncertainty") p <- p+ggplot2::geom_segment(ggplot2::aes(x=lower,xend=upper,yend=key),na.rm=TRUE,colour="#0072B2")
    attr(p,"form_plot_data") <- z; attr(p,"form_alt_text") <- paste(title,note)
    if(!interactive) return(p)
    w <- plotly::plot_ly(x=z$value,y=as.character(z$key),text=z$hover,hoverinfo="text",type="scatter",mode="markers",marker=list(color="#0072B2"),name=tr("Estimate","Estimativa"))
    if(type=="uncertainty") {
      valid <- which(is.finite(z$lower)&is.finite(z$upper))
      if(length(valid)) w <- plotly::add_trace(w,x=as.vector(rbind(z$lower[valid],z$upper[valid],NA_real_)),y=as.vector(rbind(as.character(z$key[valid]),as.character(z$key[valid]),NA_character_)),type="scatter",mode="lines",inherit=FALSE,hoverinfo="skip",line=list(color="#0072B2"),name=tr("Percentile interval","Intervalo percentil"))
    }
    return(plotly::layout(w,title=list(text=esc(title)),xaxis=list(title=metric),yaxis=list(title="",categoryorder="array",categoryarray=levels(z$key)),annotations=list(list(text=esc(note),xref="paper",yref="paper",x=0,y=-.18,showarrow=FALSE)),margin=list(l=160,b=100)))
  }
  if(type=="map") type <- if(ca) "symmetric" else "categories"
  if(type=="3d") {
    if(!mca||!identical(as.integer(axes),1:3)||cloud!="categories") .aff_abort("3d requires category coordinates of MCA on axes 1:3.")
    if(!is.null(min_cos2)||!is.null(min_contribution)||exclude_sparse) .aff_abort("3d does not accept 2D point filters; use a two-axis map.")
    p <- form_plot_mca(fit,"pairs",axes=axes,language=language,decimal_mark=decimal_mark,top_n=top_n,third_axis_min=third_axis_min)
    assessment <- attr(p,"form_3d_assessment")
    if(!interactive) return(p)
    if(!isTRUE(assessment$eligible)) .aff_abort("3d criterion not met; use interactive two-axis maps or static pairs.")
    z <- attr(p,"form_plot_data"); first <- z[z$panel==levels(z$panel)[1L],,drop=FALSE]; second <- z[z$panel==levels(z$panel)[2L],,drop=FALSE]
    first$Dim3 <- second$Dim2[match(first$point,second$point)]
    first <- first[is.finite(first$Dim3),,drop=FALSE]
    h <- paste0(esc(first$point),"<br>",tr("Axis 1: ","Eixo 1: "),fmt(first$Dim1),"<br>",tr("Axis 2: ","Eixo 2: "),fmt(first$Dim2),"<br>",tr("Axis 3: ","Eixo 3: "),fmt(first$Dim3))
    w <- plotly::plot_ly(x=first$Dim1,y=first$Dim2,z=first$Dim3,text=h,hoverinfo="text",type="scatter3d",mode="markers",color=first$set,colors=c("#0072B2","#D55E00"))
    note <- paste(tr("Descriptive third-axis fraction:","Fra\u00e7\u00e3o descritiva do terceiro eixo:"),fmt(assessment$third_axis_fraction),tr("threshold:","limiar:"),fmt(third_axis_min))
    w <- plotly::layout(w,title=list(text=tr("MCA category map (3D)","Mapa de categorias da ACM (3D)")),scene=list(aspectmode="data",xaxis=list(title=tr("Axis 1","Eixo 1")),yaxis=list(title=tr("Axis 2","Eixo 2")),zaxis=list(title=tr("Axis 3","Eixo 3"))),annotations=list(list(text=esc(note),xref="paper",yref="paper",x=0,y=0,showarrow=FALSE)))
    attr(w,"form_3d_assessment") <- utils::modifyList(assessment,list(rendered_3d=TRUE)); return(w)
  }
  maps <- if(ca) c("symmetric","rowprincipal","colprincipal","contribution_biplot","regions") else c("categories","variables","individuals","regions")
  map <- type%in%maps
  if(!map&&(!is.null(min_cos2)||!is.null(min_contribution)||exclude_sparse)) .aff_abort("Point filters apply only to maps.")
  if(mca&&type=="variables"&&(!is.null(min_cos2)||!is.null(min_contribution)||exclude_sparse)) .aff_abort("Variable maps use eta2, not category filters.")
  obj <- if(type=="regions") x else fit
  p <- if(ca) form_plot_ca(obj,type,axes=axes,cloud=cloud,top_n=top_n,language=language,decimal_mark=decimal_mark) else form_plot_mca(obj,type,axes=axes,cloud=cloud,top_n=top_n,language=language,decimal_mark=decimal_mark,inertia=inertia,show_individual_labels=show_individual_labels)
  if(!map) {
    if(!interactive) return(p)
    if(mca&&cloud=="individuals"&&!show_individual_labels) .aff_abort("Use the masked individual map or explicitly authorize individual diagnostic labels.")
    return(plotly::ggplotly(p,tooltip=c("x","y","fill","colour")))
  }
  z <- attr(p,"form_plot_data"); extra <- attr(p,"form_region_data")
  if(ca) {
    d <- ca_diagnostics(fit,axes=axes,top_n=0L)
    z$sparse <- rep(NA,nrow(z))
    for(g in c("Rows","Columns")) {
      ii <- which(z$set==(if(g=="Rows") tr("Rows","Linhas") else tr("Columns","Colunas")))
      dd <- if(g=="Rows") d$row_points else d$col_points
      z$sparse[ii] <- dd$low_mass[match(z$point[ii],dd$point)]
    }
    z$role <- z$status
  }
  keep <- rep(TRUE,nrow(z))
  if(!is.null(min_cos2)) keep <- keep&is.finite(z$cos2)&z$cos2>=min_cos2
  if(!is.null(min_contribution)) keep <- keep&is.finite(z$contribution)&z$contribution>=min_contribution
  if(exclude_sparse) keep <- keep&!(z$sparse%in%TRUE)
  z <- z[keep,,drop=FALSE]; if(!nrow(z)) .aff_abort("No map points satisfy the selected filters.")
  if(!is.null(extra)&&nrow(extra)) extra <- extra[paste(extra$set,extra$point,sep="\r")%in%paste(z$set,z$point,sep="\r"),,drop=FALSE]
  note <- paste(p$labels$caption,tr("Filters hide points only; fitted masses and axes are unchanged.","Filtros ocultam apenas pontos; massas e eixos ajustados n\u00e3o mudam."))
  if(type=="regions") note <- paste(note,tr("Regions are conditional dispersion, not calibrated coverage.","Regi\u00f5es de dispers\u00e3o condicional, sem cobertura calibrada."))
  if(!interactive) {
    if(all(keep)) return(p)
    q <- ggplot2::ggplot(z,ggplot2::aes(Dim1,Dim2,colour=set))+ggplot2::geom_point()+ggplot2::coord_equal()+ggplot2::theme_bw()+ggplot2::labs(title=p$labels$title,x=p$labels$x,y=p$labels$y,caption=note,alt=paste(p$labels$title,note))
    if(!is.null(extra)&&nrow(extra)) q <- q+ggplot2::geom_path(data=extra,ggplot2::aes(Dim1,Dim2,group=interaction(set,point),colour=set),inherit.aes=FALSE)
    if(any(nzchar(z$label))) q <- q+ggplot2::geom_text(ggplot2::aes(label=label),check_overlap=TRUE,vjust=-.5)
    attr(q,"form_plot_data") <- z; attr(q,"form_region_data") <- extra; attr(q,"form_alt_text") <- paste(p$labels$title,note); return(q)
  }
  h <- paste0(esc(z$point),"<br>",esc(z$role),"<br>",esc(p$labels$x),": ",fmt(z$Dim1),"<br>",esc(p$labels$y),": ",fmt(z$Dim2),"<br>cos\u00b2: ",fmt(z$cos2),"<br>",tr("Contribution: ","Contribui\u00e7\u00e3o: "),fmt(z$contribution),"<br>",tr("Rare: ","Rara: "),ifelse(is.na(z$sparse),tr("Unavailable","Indispon\u00edvel"),ifelse(z$sparse,tr("Yes","Sim"),tr("No","N\u00e3o"))))
  w <- plotly::plot_ly(); colors <- c("#0072B2","#D55E00","#009E73","#CC79A7")
  for(i in seq_along(unique(z$set))) {
    s <- unique(z$set)[i]; j <- which(z$set==s); color <- colors[(i-1L)%%length(colors)+1L]
    # Coordinates carry point names into plotly; note plotly_build/JSON drops
    # vector names, so point identity in the widget is the hover text.
    w <- plotly::add_trace(w,x=stats::setNames(z$Dim1[j],z$point[j]),y=stats::setNames(z$Dim2[j],z$point[j]),text=h[j],hoverinfo="text",type="scatter",mode="markers",name=esc(s),legendgroup=esc(s),marker=list(color=color,symbol=ifelse(z$sparse[j]%in%TRUE,"triangle-up","circle")),inherit=FALSE)
    lab <- j[nzchar(z$label[j])]
    if(length(lab)) w <- plotly::add_trace(w,x=z$Dim1[lab],y=z$Dim2[lab],text=esc(z$label[lab]),type="scatter",mode="text",textposition="top center",hoverinfo="skip",name=esc(s),legendgroup=esc(s),showlegend=FALSE,inherit=FALSE)
    if(!is.null(extra)&&nrow(extra)) for(pt in unique(extra$point[extra$set==s])) {
      e <- extra[extra$set==s&extra$point==pt,,drop=FALSE]
      w <- plotly::add_trace(w,x=e$Dim1,y=e$Dim2,text=esc(pt),type="scatter",mode="lines",hoverinfo="text",name=esc(pt),legendgroup=esc(s),showlegend=FALSE,line=list(color=color,width=1),inherit=FALSE)
    }
  }
  plotly::layout(w,title=list(text=esc(p$labels$title)),xaxis=list(title=esc(p$labels$x),zeroline=TRUE),yaxis=list(title=esc(p$labels$y),scaleanchor="x",scaleratio=1,zeroline=TRUE),annotations=list(list(text=esc(note),xref="paper",yref="paper",x=0,y=-.18,showarrow=FALSE)),margin=list(b=100))
}

#' Save an interactive plot as a self-contained HTML file
#' @param plot Plotly widget returned by form_plot_interactive.
#' @param file Destination HTML filename.
#' @param overwrite Allow replacement of an existing file.
#' @return Destination path, invisibly. Requires Pandoc available locally.
#' @export
#' @examples
#' if (requireNamespace("plotly", quietly = TRUE) &&
#'     requireNamespace("htmlwidgets", quietly = TRUE)) {
#'   data(soil_practices)
#'   fit <- mca_fit(soil_practices,
#'                  active = c("soil_testing", "fertilizer_plan", "liming",
#'                             "cover_crop", "no_till"))
#'   w <- form_plot_interactive(fit)
#'   # Example 1: save the interactive map as self-contained HTML
#'   f <- tempfile(fileext = ".html")
#'   form_export_html(w, f)
#'   file.exists(f)
#'   # Example 2: explicit overwrite
#'   form_export_html(w, f, overwrite = TRUE)
#'   unlink(f)
#' }
#' @seealso Worked usage in \code{vignette("v13-reporting-interface")}. Follow the
#'  prerequisites and inspect the diagnostics; some chunks require optional packages or
#'  prior chunks.
form_export_html <- function(plot,file,overwrite=FALSE) {
  .aff_require("htmlwidgets","self-contained HTML export")
  .aff_require("rmarkdown","Pandoc discovery for self-contained HTML export")
  if(!inherits(plot,"plotly")) .aff_abort("A plotly widget is required.")
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||tolower(tools::file_ext(file))!="html") .aff_abort("Specify an HTML filename.")
  if(!is.logical(overwrite)||length(overwrite)!=1L||is.na(overwrite)) .aff_abort("overwrite must be TRUE or FALSE.")
  if(file.exists(file)&&!overwrite) .aff_abort("File exists; use overwrite=TRUE.")
  if(!dir.exists(dirname(file))) .aff_abort("Destination directory does not exist.")
  if(!rmarkdown::pandoc_available()) .aff_abort("Pandoc is required for self-contained HTML; no external-resource fallback is used.")
  tmp <- tempfile("aff-widget-"); dir.create(tmp); on.exit(unlink(tmp,recursive=TRUE),add=TRUE)
  dest <- file.path(tmp,"widget.html")
  htmlwidgets::saveWidget(plot,dest,selfcontained=TRUE,title="agriFormFlow")
  if(!file.exists(dest)||file.info(dest)$size<=0) .aff_abort("HTML export failed.")
  if(!file.copy(dest,file,overwrite=overwrite)) .aff_abort("Could not write HTML destination.")
  invisible(file)
}
