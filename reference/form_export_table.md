# Export standardized scientific tables

Write standalone HTML, editable Word tables, Excel worksheets with
finite numeric cells, or LaTeX fragments.

## Usage

``` r
form_export_table(x, file, format = c("html", "docx", "xlsx", "tex"),
  overwrite = FALSE)
```

## Arguments

- x:

  Object returned by
  [`form_table()`](https://wep69.github.io/agriFormFlow/reference/form_table.md).

- file:

  Output path; the extension must match the format.

- format:

  Export format; tex produces a LaTeX fragment. If omitted, inferred
  from a supplied extension.

- overwrite:

  Allow replacing an existing file.

## Value

Invisibly, the normalized path of the exported file.

## Details

DOCX requires officer and XLSX requires openxlsx. Excel uses its local
decimal mark and precision limits; nonfinite numeric values are stored
as missing. Notes appear after the tables or in the Notes worksheet. Use
column selection for wide tables. LaTeX fragments require a compatible
Unicode-capable engine. The raw object is not modified.

## Examples

``` r
t <- form_table(ca_fit(matrix(c(30,10,12,28),2),backend="native"),tables="eigen")
form_export_table(t,tempfile(fileext=".html"))
```
