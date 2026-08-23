# Mosaic plot using the vcd categorical-data engine

Mosaic plot using the vcd categorical-data engine

## Usage

``` r
assoc_mosaic(x, shade = TRUE, ...)
```

## Arguments

- x:

  An \`agri_assoc_table\` or contingency table.

- shade:

  Shade cells by residuals.

- ...:

  Passed to \`vcd::mosaic\`.

## Value

Invisibly returns the table.

## Examples

``` r
z<-assoc_table(data.frame(a=c("x","x","y","y"),b=c("m","m","n","m")),"a","b")
if(requireNamespace("vcd",quietly=TRUE)) assoc_mosaic(z)

if(requireNamespace("vcd",quietly=TRUE)) assoc_mosaic(z,shade=FALSE)

if(requireNamespace("vcd",quietly=TRUE)) assoc_mosaic(z,main="Agronomic association")
```
