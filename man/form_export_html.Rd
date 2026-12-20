\name{form_export_html}
\alias{form_export_html}
\title{Save an interactive plot as a self-contained HTML file}
\usage{form_export_html(plot, file, overwrite = FALSE)}
\arguments{
\item{plot}{Plotly widget returned by form_plot_interactive.}
\item{file}{Destination HTML filename.}
\item{overwrite}{Allow replacement of an existing file.}
}
\description{Export via htmlwidgets with local Pandoc; no fallback to external resources.}
\value{Destination path, invisibly.}
\details{The exported document includes the plotted values. Do not share sensitive
  respondent coordinates or labels without authorization. Browser and offline behavior
  require local validation.}
\seealso{Worked usage in \code{vignette("v13-reporting-interface")}. Follow the
  prerequisites and inspect the diagnostics; some chunks require optional packages or
  prior chunks.}
\examples{
if (requireNamespace("plotly", quietly = TRUE) &&
    requireNamespace("htmlwidgets", quietly = TRUE)) {
  data(soil_practices)
  fit <- mca_fit(soil_practices,
                 active = c("soil_testing", "fertilizer_plan", "liming",
                            "cover_crop", "no_till"))
  w <- form_plot_interactive(fit)
  # Example 1: save the interactive map as self-contained HTML
  f <- tempfile(fileext = ".html")
  form_export_html(w, f)
  file.exists(f)
  # Example 2: explicit overwrite
  form_export_html(w, f, overwrite = TRUE)
  unlink(f)
}
}
