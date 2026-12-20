.ca08 <- function() {
  skip_if_not_installed("ggplot2", minimum_version="3.4.0")
  ca_fit(matrix(c(30,10,8,9,28,12,7,13,33),3,dimnames=list(c("a<b","B","C"),c("X","Y","Z"))),backend="native",nd=2)
}
.mca08 <- function() {
  skip_if_not_installed("ca"); skip_if_not_installed("ggplot2",minimum_version="3.4.0")
  d <- expand.grid(a=factor(letters[1:3]),b=factor(LETTERS[1:3]),c=factor(1:3))
  rownames(d) <- paste0("private-",seq_len(nrow(d)))
  mca_fit(d,method="indicator",nd=3)
}
test_that("static fallback uses exact fitted coordinates", {
  f <- .ca08(); p <- form_plot_interactive(f,interactive=FALSE)
  expect_equal(attr(p,"form_plot_data"),attr(form_plot_ca(f,top_n=10),"form_plot_data"))
  expect_silent(ggplot2::ggplot_build(p))
})
test_that("map filter preserves original geometry and rejects empty display", {
  f <- .ca08(); a <- form_plot_interactive(f,interactive=FALSE)
  z <- attr(a,"form_plot_data"); cut <- stats::median(z$contribution)
  b <- form_plot_interactive(f,min_contribution=cut,interactive=FALSE)
  expect_equal(attr(b,"form_plot_data")$Dim1,z$Dim1[z$contribution>=cut])
  expect_equal(attr(b,"form_plot_data")$contribution,z$contribution[z$contribution>=cut])
  expect_error(form_plot_interactive(f,min_contribution=1,interactive=FALSE),"No map points")
})
test_that("interactive trace uses coordinates and escaped hover", {
  skip_if_not_installed("plotly"); f <- .ca08(); w <- form_plot_interactive(f,top_n=0)
  expect_s3_class(w,"plotly"); b <- plotly::plotly_build(w)
  t <- Filter(function(a) identical(a$mode,"markers"),b$x$data)
  # plotly drops vector names in built traces, so compare coordinate values
  # unnamed and verify point identity through the hover text instead.
  expect_equal(sort(unlist(lapply(t,`[[`,"x"))),sort(unname(c(f$row$principal[,1],f$col$principal[,1]))))
  expect_equal(sort(unlist(lapply(t,`[[`,"y"))),sort(unname(c(f$row$principal[,2],f$col$principal[,2]))))
  hover <- unlist(lapply(t,`[[`,"text"))
  expect_true(any(grepl("a&lt;b",hover,fixed=TRUE)))
  for(pt in c(rownames(f$row$principal),rownames(f$col$principal)))
    expect_true(any(grepl(gsub("<","&lt;",pt,fixed=TRUE),hover,fixed=TRUE)))
})
test_that("MCA individual traces omit original identifiers by default", {
  skip_if_not_installed("plotly"); f <- .mca08(); w <- plotly::plotly_build(form_plot_interactive(f,"individuals"))
  expect_false(any(grepl("private-",unlist(lapply(w$x$data,`[[`,"text")),fixed=TRUE)))
})
test_that("3d requires an explicit eligible geometry and has static pairs", {
  skip_if_not_installed("plotly"); f <- .mca08()
  expect_error(form_plot_interactive(f,"3d",axes=1:2),"3d requires")
  expect_error(form_plot_interactive(f,"3d",axes=1:3,third_axis_min=1),"criterion not met")
  w <- form_plot_interactive(f,"3d",axes=1:3,third_axis_min=0)
  expect_true(attr(w,"form_3d_assessment")$rendered_3d)
  b <- plotly::plotly_build(w); expect_true(any(vapply(b$x$data,function(t) identical(t$type,"scatter3d"),logical(1))))
  p <- form_plot_interactive(f,"3d",axes=1:3,interactive=FALSE,third_axis_min=1)
  expect_equal(nlevels(attr(p,"form_plot_data")$panel),3L)
})
test_that("bootstrap metric plots reuse stored point estimates and bounds", {
  f <- .ca08(); b <- form_boot_metrics(f,B=30,nd=2,seed=25)
  expect_true(b$adequate)
  p <- form_plot_interactive(b,"uncertainty",axes=1,interactive=FALSE)
  z <- attr(p,"form_plot_data"); a <- b$summary
  i <- match(paste(z$cloud,z$point,z$dimension,z$metric),paste(a$cloud,a$point,a$dimension,a$metric))
  expect_equal(z$value,a$estimate[i]); expect_equal(z$lower,a$lower[i]); expect_equal(z$upper,a$upper[i])
  expect_silent(ggplot2::ggplot_build(p))
})
test_that("ranking shows stored bootstrap frequencies", {
  f <- .ca08(); b <- form_boot_metrics(f,B=30,nd=1,seed=25,top_n=2)
  z <- attr(form_plot_interactive(b,"ranking",axes=1,interactive=FALSE),"form_plot_data")
  expect_equal(z$value,z$prob_top_n); expect_true(all(z$value>=0&z$value<=1))
  expect_error(form_plot_interactive(f,"uncertainty",axes=1,interactive=FALSE),"metric bootstrap")
})
test_that("HTML export is self-contained and protects existing file", {
  skip_if_not_installed("plotly"); skip_if_not_installed("htmlwidgets"); skip_if_not_installed("rmarkdown")
  skip_if_not(rmarkdown::pandoc_available())
  f <- .ca08(); w <- form_plot_interactive(f); path <- tempfile(fileext=".html")
  on.exit(unlink(path),add=TRUE); form_export_html(w,path)
  expect_true(file.info(path)$size>1000); expect_false(dir.exists(sub("\\.html$","_files",path)))
  expect_error(form_export_html(w,path),"File exists")
})
test_that("interactive Shiny tab is available without launching", {
  skip_if_not_installed("shiny"); a <- run_form_app(launch=FALSE)
  expect_s3_class(a,"shiny.appobj")
})
