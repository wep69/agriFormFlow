# Run after installing the candidate package, from a writable directory.
for(p in c("agriFormFlow","ca","ggplot2")) if(!requireNamespace(p,quietly=TRUE)) stop("Install ",p," first.")
set.seed(721)
d <- data.frame(a=factor(sample(letters[1:3],240,TRUE)),b=factor(sample(LETTERS[1:3],240,TRUE)),c=factor(sample(1:4,240,TRUE)))
f <- agriFormFlow::mca_fit(d,method="indicator",nd=3)
plots <- lapply(c("categories","individuals","variables","contribution","cos2","cos2_heatmap","eta2","v_test","arch"),function(t) agriFormFlow::form_plot_mca(f,t,language="pt-BR",top_n=10))
names(plots) <- c("categories","individuals","variables","contribution","cos2","cos2_heatmap","eta2","v_test","arch")
plots$scree <- agriFormFlow::form_plot_mca(f,"scree",inertia="all",language="pt-BR")
plots$pairs <- agriFormFlow::form_plot_mca(f,"pairs",axes=1:3,language="pt-BR",top_n=6)
plots$groups <- agriFormFlow::form_plot_mca(f,"individuals",group=rep(c("A","B"),120),group_ellipses=TRUE,language="pt-BR")
b <- agriFormFlow::mca_stability(f,B=99,nd=3,seed=27)
if(isTRUE(b$adequate)) plots$regions <- agriFormFlow::form_plot_mca(b,"regions",language="pt-BR")
bm <- agriFormFlow::form_boot_metrics(f,B=99,nd=2,seed=27)
if(isTRUE(bm$adequate)) {plots$uncertainty <- agriFormFlow::form_plot_mca(bm,"uncertainty",language="pt-BR");plots$ranking <- agriFormFlow::form_plot_mca(bm,"ranking",language="pt-BR")}
burt <- agriFormFlow::mca_fit(d,method="Burt",nd=3)
plots$compare <- agriFormFlow::form_plot_mca(list(indicator=f,Burt=burt),"compare",language="pt-BR")
dir.create("mca_visual_07B",showWarnings=FALSE)
for(n in names(plots)) {
  p <- plots[[n]]
  agriFormFlow::form_export_figure(p,file.path("mca_visual_07B",paste0(n,".pdf")),width=9,height=7,overwrite=TRUE)
  if(capabilities("png")) agriFormFlow::form_export_figure(p,file.path("mca_visual_07B",paste0(n,".png")),dpi=300,width=9,height=7,overwrite=TRUE)
  if(requireNamespace("svglite",quietly=TRUE)) agriFormFlow::form_export_figure(p,file.path("mca_visual_07B",paste0(n,".svg")),width=9,height=7,overwrite=TRUE)
}
# Review the files before creating visual baselines with vdiffr.
