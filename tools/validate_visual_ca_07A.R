# Run from an installed development version, with Rscript in a writable directory.
# Inspect exported files before accepting any visual snapshot baselines.
if(!requireNamespace("agriFormFlow",quietly=TRUE)) stop("Install the candidate package first.")
if(!requireNamespace("ggplot2",quietly=TRUE)) stop("Install ggplot2 first.")
f <- agriFormFlow::ca_fit(matrix(c(52,12,8,4,11,46,13,7,7,9,48,13,4,8,12,39),4,
  dimnames=list(LETTERS[1:4],letters[1:4])),backend="native",nd=3)
dir.create("ca_visual_07A",showWarnings=FALSE)
for(t in c("scree","symmetric","rowprincipal","colprincipal","contribution_biplot","contribution","cos2","cos2_heatmap","residual","cell_contribution")) {
  p <- agriFormFlow::form_plot_ca(f,t,language="pt-BR")
  agriFormFlow::form_export_figure(p,file.path("ca_visual_07A",paste0(t,".pdf")),overwrite=TRUE)
  if(capabilities("png")) agriFormFlow::form_export_figure(p,file.path("ca_visual_07A",paste0(t,".png")),dpi=300,overwrite=TRUE)
  if(capabilities("tiff")) agriFormFlow::form_export_figure(p,file.path("ca_visual_07A",paste0(t,".tiff")),dpi=600,overwrite=TRUE)
  if(requireNamespace("svglite",quietly=TRUE)) agriFormFlow::form_export_figure(p,file.path("ca_visual_07A",paste0(t,".svg")),overwrite=TRUE)
}
# No approved snapshot baselines are shipped before local visual review.
