#' Autoplot agriFormFlow result objects
#'
#' @param object A supported agriFormFlow object.
#' @param type Plot type.
#' @param axes Axes for CA/MCA maps.
#' @param ... Additional arguments, forwarded to [form_plot_ca()] or [form_plot_mca()]
#'  for current correspondence objects.
#' @return A ggplot object.
#' @export
#' @examples
#' z <- assoc_table(data.frame(a=c("x","x","y","y"),b=c("m","m","n","m")),"a","b")
#' if(requireNamespace("ggplot2",quietly=TRUE)) autoplot_form(z)
#' if(requireNamespace("ggplot2",quietly=TRUE)) autoplot_form(z,type="observed")
#' if(requireNamespace("ggplot2",quietly=TRUE)) autoplot_form(z,type="contribution")
autoplot_form <- function(object, type = NULL, axes = c(1,2), ...) {
  .aff_require("ggplot2","agriFormFlow plots")
  if(inherits(object,"agri_assoc_table")) {
    type <- type %||% "residual"; g<-expand.grid(row=rownames(object$table),column=colnames(object$table),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
    g$value <- switch(type,residual=as.vector(object$adjusted_residual),observed=as.vector(object$table),expected=as.vector(object$expected),contribution=as.vector(object$contribution),.aff_abort("Unknown association plot type."))
    return(ggplot2::ggplot(g,ggplot2::aes(x=column,y=row,fill=value))+ggplot2::geom_tile()+ggplot2::geom_text(ggplot2::aes(label=round(value,2)))+ggplot2::labs(x=object$y,y=object$x,fill=type,title=paste("Association",type))+ggplot2::theme_minimal())
  }
  if(inherits(object,"agri_ca_stability")) return(form_plot_ca(object,type=type %||% "regions",axes=axes,...))
  if(inherits(object,"agri_ca")) {
    if(missing(axes)) return(form_plot_ca(object,type=type %||% "symmetric",...))
    return(form_plot_ca(object,type=type %||% "symmetric",axes=axes,...))
  }
  if(inherits(object,"agri_mca_stability") || (inherits(object,"agri_boot_metrics") && inherits(object$reference,"agri_mca")) || (inherits(object,"agri_mca") && !is.null(object$category_map))) {
    default_type <- if(inherits(object,"agri_mca_stability")) "regions" else if(inherits(object,"agri_boot_metrics")) "uncertainty" else "categories"
    if(missing(axes)) return(form_plot_mca(object,type=type %||% default_type,...))
    return(form_plot_mca(object,type=type %||% default_type,axes=axes,...))
  }
  if(inherits(object,"agri_mca")) {
    a<-axes[axes %in% seq_len(ncol(object$categories$coord))]; if(!length(a)) .aff_abort("Requested MCA axes are unavailable.")
    z<-as.data.frame(object$categories$coord[,a,drop=FALSE]); if(ncol(z)==1L){names(z)[1]<-"Dim1";z$Dim2<-0}else{z<-z[,1:2,drop=FALSE];names(z)<-c("Dim1","Dim2")};z$label<-rownames(z)
    return(ggplot2::ggplot(z,ggplot2::aes(Dim1,Dim2,label=label))+ggplot2::geom_hline(yintercept=0,lty=3)+ggplot2::geom_vline(xintercept=0,lty=3)+ggplot2::geom_point()+ggplot2::geom_text(check_overlap=TRUE,vjust=-.5)+ggplot2::theme_minimal()+ggplot2::labs(title=paste0("MCA category map (",object$method,")")))
  }
  if(inherits(object,"agri_mca_ordered")) {
    a<-axes[axes<=ncol(object$categories$coord)];if(!length(a)).aff_abort("Requested ordered-MCA axes are unavailable.")
    z<-as.data.frame(object$categories$coord[,a,drop=FALSE]);if(ncol(z)==1){z$Dim2<-0;names(z)[1]<-"Dim1"}else{names(z)[1:2]<-c("Dim1","Dim2");z<-z[,1:2,drop=FALSE]};z$label<-rownames(z)
    return(ggplot2::ggplot(z,ggplot2::aes(Dim1,Dim2,label=label))+ggplot2::geom_hline(yintercept=0,lty=3)+ggplot2::geom_vline(xintercept=0,lty=3)+ggplot2::geom_point()+ggplot2::geom_text(check_overlap=TRUE,vjust=-.5)+ggplot2::theme_minimal()+ggplot2::labs(title="Ordered MCA category map"))
  }
  if(inherits(object,"agri_mca_between")) {
    a<-axes[axes<=ncol(object$category_coord)];if(!length(a)).aff_abort("Requested between-class MCA axes are unavailable.")
    c<-as.data.frame(object$category_coord[,a,drop=FALSE]);g<-as.data.frame(object$group_coord[,a,drop=FALSE]);if(ncol(c)==1){c$Dim2<-0;g$Dim2<-0;names(c)[1]<-"Dim1";names(g)[1]<-"Dim1"}else{names(c)[1:2]<-c("Dim1","Dim2");names(g)[1:2]<-c("Dim1","Dim2");c<-c[,1:2,drop=FALSE];g<-g[,1:2,drop=FALSE]};c$label<-rownames(c);g$label<-rownames(g);c$set<-"Categories";g$set<-"Groups";z<-rbind(c,g)
    return(ggplot2::ggplot(z,ggplot2::aes(Dim1,Dim2,label=label,shape=set))+ggplot2::geom_hline(yintercept=0,lty=3)+ggplot2::geom_vline(xintercept=0,lty=3)+ggplot2::geom_point()+ggplot2::geom_text(check_overlap=TRUE,vjust=-.5)+ggplot2::theme_minimal()+ggplot2::labs(title="Between-class MCA map",shape=NULL))
  }
  if(inherits(object,"agri_assoc_matrix")) {
    m<-object$effect; g<-expand.grid(var1=rownames(m),var2=colnames(m),KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE);g$value<-as.vector(m)
    return(ggplot2::ggplot(g,ggplot2::aes(var1,var2,fill=value))+ggplot2::geom_tile()+ggplot2::geom_text(ggplot2::aes(label=round(value,2)))+ggplot2::theme_minimal()+ggplot2::labs(x=NULL,y=NULL,fill="Effect",title="Form association map")+ggplot2::theme(axis.text.x=ggplot2::element_text(angle=45,hjust=1)))
  }
  .aff_abort("No autoplot_form method is available for this object class.")
}

#' @export
plot.agri_assoc_table <- function(x,...) { if(requireNamespace("ggplot2",quietly=TRUE)) print(autoplot_form(x,...)) else graphics::image(t(x$adjusted_residual[nrow(x$adjusted_residual):1,,drop=FALSE]),axes=FALSE,main="Adjusted residuals"); invisible(x) }
#' @export
plot.agri_assoc_matrix <- function(x,...) { if(requireNamespace("ggplot2",quietly=TRUE)) print(autoplot_form(x,...)) else graphics::image(x$effect,main="Association effects"); invisible(x) }
