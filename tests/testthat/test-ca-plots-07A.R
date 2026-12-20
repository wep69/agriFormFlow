.ca07_fit <- function(...) ca_fit(matrix(c(52,12,8,4, 11,46,13,7, 7,9,48,13, 4,8,12,39),4,
  dimnames=list(LETTERS[1:4],letters[1:4])),backend="native",nd=3,...)

test_that("CA maps use the exact requested scaling", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- .ca07_fit()
  for(type in c("symmetric","rowprincipal","colprincipal","contribution_biplot")) {
    p <- form_plot_ca(f,type,axes=c(2,3)); z <- attr(p,"form_plot_data")
    for(g in c("Rows","Columns")) {
      a <- z[z$set==g,]; o <- if(g=="Rows")f$row else f$col
      v <- if(a$scaling[1]=="principal")o$principal else o$standard
      if(a$scaling[1]=="contribution") v <- sweep(v,1,sqrt(o$mass),"*")
      expect_equal(unname(as.matrix(a[c("Dim1","Dim2")])),unname(v[,c(2,3)]))
    }
    expect_s3_class(p,"ggplot"); expect_silent(ggplot2::ggplot_build(p))
  }
})

test_that("squared contribution coordinates equal contributions", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- .ca07_fit(); p <- form_plot_ca(f,"contribution_biplot",cloud="columns")
  z <- subset(attr(p,"form_plot_data"),set=="Rows")
  expect_equal(unname(as.matrix(z[c("Dim1","Dim2")])^2),unname(f$row$contrib[,1:2]))
})

test_that("label filtering does not remove points and language is explicit", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- .ca07_fit(); a <- form_plot_ca(f); b <- form_plot_ca(f,top_n=1,language="pt-BR")
  expect_equal(nrow(attr(a,"form_plot_data")),nrow(attr(b,"form_plot_data")))
  expect_equal(sum(nzchar(attr(b,"form_plot_data")$label)),2)
  expect_match(attr(b,"form_alt_text"),"Mapa")
  expect_error(form_plot_ca(f,axes=c(1,4)),"unavailable")
  expect_error(form_plot_ca(f,axes=c(1,1)),"Invalid")
})

test_that("rank-one default uses a display baseline and zero rank has no map", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- ca_fit(matrix(c(6,1,1,6),2),backend="native")
  expect_true(all(attr(autoplot_form(f),"form_plot_data")$Dim2==0))
  f0 <- ca_fit(outer(1:3,1:3),backend="native")
  expect_error(form_plot_ca(f0),"unavailable")
  expect_true(all(is.na(attr(form_plot_ca(f0,"scree"),"form_plot_data")$percent)))
})

test_that("supplementary points have no mass-scaled contribution coordinate", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- .ca07_fit(supcol=4); a <- form_plot_ca(f); b <- form_plot_ca(f,"contribution_biplot")
  expect_true(any(attr(a,"form_plot_data")$status=="supplementary"))
  expect_false(any(attr(b,"form_plot_data")$status=="supplementary"))
})

test_that("scree and diagnostics preserve denominators and values", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- .ca07_fit(); d <- ca_diagnostics(f)
  expect_equal(attr(form_plot_ca(f,"scree"),"form_plot_data"),d$eigen)
  z <- attr(form_plot_ca(f,"cell_contribution"),"form_plot_data")
  expect_equal(sum(z$value),1,tolerance=1e-10)
  for(t in c("contribution","cos2","cos2_heatmap","residual","cell_contribution")) {
    p <- form_plot_ca(f,t); expect_silent(ggplot2::ggplot_build(p))
  }
  p <- form_plot_ca(f,"contribution",style="lollipop",top_n=1)
  expect_equal(nrow(attr(p,"form_plot_data")),4)
  expect_silent(ggplot2::ggplot_build(p))
})

test_that("bootstrap regions retain selected axes and reject failed fits", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  f <- .ca07_fit(); b <- ca_stability(f,B=30,nd=3,seed=27)
  skip_if_not(isTRUE(b$adequate))
  p <- form_plot_ca(b,"regions",axes=c(1,3)); z <- attr(p,"form_region_data")
  expect_true(nrow(z)>0); expect_true(all(is.finite(z$Dim1)))
  expect_match(attr(p,"form_alt_text"),"coverage not calibrated")
  b$adequate <- FALSE; expect_error(form_plot_ca(b,"regions"),"adequate")
})

test_that("vector export creates a file and protects existing destinations", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  p <- form_plot_ca(.ca07_fit(),"scree"); dest <- tempfile(fileext=".pdf")
  on.exit(unlink(dest)); form_export_figure(p,dest)
  expect_true(file.info(dest)$size>0)
  expect_error(form_export_figure(p,dest),"exists")
  expect_error(form_export_figure(p,tempfile(fileext=".jpg")),"Unsupported")
})

test_that("optional SVG and raster devices write output", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  skip_if_not_installed("svglite")
  p <- form_plot_ca(.ca07_fit()); dest <- tempfile(fileext=".svg")
  on.exit(unlink(dest)); form_export_figure(p,dest)
  expect_true(file.info(dest)$size>0)
  if(capabilities("png")) { dest2 <- tempfile(fileext=".png"); on.exit(unlink(dest2),add=TRUE); form_export_figure(p,dest2,dpi=100); expect_true(file.info(dest2)$size>0) }
})

test_that("CA visual snapshots can be reviewed locally", {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  skip_if_not_installed("vdiffr")
  skip_if(Sys.getenv("AFF_REVIEW_CA_SNAPSHOTS")!="1", "Requires local visual baseline review")
  f <- .ca07_fit()
  for(t in c("symmetric","contribution_biplot","contribution","cos2_heatmap","scree"))
    vdiffr::expect_doppelganger(paste("ca-07a",t),form_plot_ca(f,t))
})
