# Run locally after installing the current package and optional dependencies.
# Rscript tools/validate_interactive_08A.R [output-directory]
library(agriFormFlow)
stopifnot(requireNamespace("plotly",quietly=TRUE),requireNamespace("ggplot2",quietly=TRUE),
          requireNamespace("htmlwidgets",quietly=TRUE),requireNamespace("rmarkdown",quietly=TRUE),
          rmarkdown::pandoc_available())
args <- commandArgs(trailingOnly=TRUE)
out <- if(length(args)) args[1] else "interactive_validation_08A"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
f <- ca_fit(matrix(c(30,10,8,9,28,12,7,13,33),3,dimnames=list(LETTERS[1:3],letters[1:3])),backend="native")
for(t in c("map","scree","contribution","cos2_heatmap")) {
  p <- form_plot_interactive(f,t,language="pt-BR")
  stopifnot(inherits(plotly::plotly_build(p),"plotly"))
  form_export_html(p,file.path(out,paste0("CA_",t,".html")),overwrite=TRUE)
}
set.seed(123)
d <- data.frame(a=factor(sample(1:3,240,TRUE)),b=factor(sample(1:3,240,TRUE)),c=factor(sample(1:4,240,TRUE)))
f <- mca_fit(d,method="indicator",nd=3)
for(t in c("map","variables","individuals","scree","eta2")) {
  p <- form_plot_interactive(f,t,language="pt-BR")
  form_export_html(p,file.path(out,paste0("MCA_",t,".html")),overwrite=TRUE)
}
b <- form_boot_metrics(f,B=199,nd=3,seed=123)
for(t in c("uncertainty","ranking")) form_export_html(form_plot_interactive(b,t),file.path(out,paste0(t,".html")),overwrite=TRUE)
form_export_html(form_plot_interactive(f,"3d",axes=1:3,third_axis_min=0),file.path(out,"MCA_3D.html"),overwrite=TRUE)
form_export_figure(form_plot_interactive(f,"3d",axes=1:3,interactive=FALSE),file.path(out,"MCA_pairs.png"),dpi=600,overwrite=TRUE)
writeLines(c("Open each HTML with network disconnected; verify hover, zoom and legend controls.","Verify 3D rotation, axes and equal physical scales.","Launch run_form_app(d); change fit and bootstrap settings after a run, check stale result rejection.","Test HTML/PNG/table downloads and static mode; inspect data privacy before sharing."),file.path(out,"MANUAL_CHECKLIST.txt"))
cat("Files generated. Browser and Shiny manual checks remain pending.\n")
