# Import questionnaire or form data

Import questionnaire or form data

## Usage

``` r
form_import(path, sheet = 1, ...)
```

## Arguments

- path:

  File path to CSV, TSV, XLSX, SAV, or RDS data.

- sheet:

  Sheet for Excel files.

- ...:

  Additional arguments passed to the reader.

## Value

An \`agri_form_data\` object.

## Examples

``` r
tf <- tempfile(fileext=".csv")
utils::write.csv(data.frame(a=1:3,b=c("x","y","x")),
                 tf, row.names=FALSE)
form_import(tf)
#> $data
#>   a b
#> 1 1 x
#> 2 2 y
#> 3 3 x
#> 
#> $dictionary
#>   variable question         type n_levels block unit
#> a        a     <NA> quantitative       NA  <NA> <NA>
#> b        b     <NA>       binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> $provenance$path
#> [1] "/tmp/Rtmpt2jHi2/file26426534192c.csv"
#> 
#> $provenance$imported
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_import(tf, na.strings=c("", "NA"))
#> $data
#>   a b
#> 1 1 x
#> 2 2 y
#> 3 3 x
#> 
#> $dictionary
#>   variable question         type n_levels block unit
#> a        a     <NA> quantitative       NA  <NA> <NA>
#> b        b     <NA>       binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> $provenance$path
#> [1] "/tmp/Rtmpt2jHi2/file26426534192c.csv"
#> 
#> $provenance$imported
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
form_import(tf, stringsAsFactors=FALSE)
#> $data
#>   a b
#> 1 1 x
#> 2 2 y
#> 3 3 x
#> 
#> $dictionary
#>   variable question         type n_levels block unit
#> a        a     <NA> quantitative       NA  <NA> <NA>
#> b        b     <NA>       binary        2  <NA> <NA>
#> 
#> $design
#> NULL
#> 
#> $missing_map
#> NULL
#> 
#> $passive_categories
#> character(0)
#> 
#> $provenance
#> $provenance$path
#> [1] "/tmp/Rtmpt2jHi2/file26426534192c.csv"
#> 
#> $provenance$imported
#> [1] "2026-08-23 14:53:49 UTC"
#> 
#> 
#> $audit_log
#> list()
#> 
#> attr(,"class")
#> [1] "agri_form_data"
```
