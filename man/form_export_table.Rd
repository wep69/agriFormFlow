\name{form_export_table}
\alias{form_export_table}
\title{Export standardized scientific tables}
\usage{
form_export_table(x, file, format = c("html", "docx", "xlsx", "tex"),
  overwrite = FALSE)
}
\arguments{
\item{x}{Object returned by \code{form_table()}.}
\item{file}{Output path; the extension must match the format.}
\item{format}{Export format; tex produces a LaTeX fragment. If omitted, inferred from a
  supplied extension.}
\item{overwrite}{Allow replacing an existing file.}
}
\value{Invisibly, the normalized path of the exported file.}
\description{Write standalone HTML, editable Word tables, Excel worksheets with finite
  numeric cells, or LaTeX fragments.}
\details{DOCX requires officer and XLSX requires openxlsx. Excel uses its local decimal
  mark and precision limits; nonfinite numeric values are stored as missing. Notes
  appear after the tables or in the Notes worksheet. Use column selection for wide
  tables. LaTeX fragments require a compatible Unicode-capable engine. The raw object is
  not modified.}
\examples{
t <- form_table(ca_fit(matrix(c(30,10,12,28),2),backend="native"),tables="eigen")
form_export_table(t,tempfile(fileext=".html"))
}
