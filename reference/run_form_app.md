# Launch the interactive agriFormFlow application

Launch the interactive agriFormFlow application

## Usage

``` r
run_form_app(data = NULL, launch = TRUE, launch.browser = interactive(), ...)
```

## Arguments

- data:

  Optional initial data frame or \`agri_form_data\`.

- launch:

  Logical. If \`FALSE\`, return the Shiny app object without launching.

- launch.browser:

  Passed to \`shiny::runApp\` when launching.

- ...:

  Additional arguments passed to \`shiny::runApp\`.

## Value

A Shiny app object when \`launch=FALSE\`; otherwise launches the app.

## Details

The Interactive / Bootstrap tab provides display filters, axis
selection, explicit bootstrap execution and HTML, PNG and table
downloads. HTML export requires optional plotly, htmlwidgets and local
Pandoc. Static plots require ggplot2.

## Examples

``` r
if (requireNamespace("shiny", quietly=TRUE)) {
  d <- data.frame(a=factor(c("x","y")), b=factor(c("m","n")))
  app <- run_form_app(d, launch=FALSE)
  inherits(app, "shiny.appobj")
}
#> [1] TRUE
if (requireNamespace("shiny", quietly=TRUE)) {
  app <- run_form_app(launch=FALSE)
  inherits(app, "shiny.appobj")
}
#> [1] TRUE
if (interactive() && requireNamespace("shiny", quietly=TRUE)) {
  d <- data.frame(a=factor(rep(c("x","y"),10)),
                  b=factor(rep(c("m","n"),10)),
                  c=factor(rep(c("u","v"),10)))
  run_form_app(d)
}
```
