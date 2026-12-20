# agriFormFlow: Guided analysis of agricultural form and survey data

\`agriFormFlow\` provides an auditable workflow for questionnaire, form,
farm survey, extension, and structured field-assessment data. The
package focuses on categorical and ordinal variables while supporting
quantitative variables collected in the same instrument. Established
engines are integrated for CA, MCA/JCA, specific MCA, FAMD/MFA, complex
survey inference, missing-data imputation, categorical visualization,
bootstrap validation, and interactive reporting.

## Details

The recommended entry point is \[form_plan()\], followed by
\[form_analysis()\] for an integrated workflow or the lower-level
analysis functions when the scientific question requires explicit
control.

## References

Greenacre M (2017). Correspondence Analysis in Practice, 3rd edition.
CRC Press.

Nenadic O, Greenacre M (2007). Correspondence Analysis in R, with Two-
and Three-dimensional Graphics: The ca Package. Journal of Statistical
Software, 20(3), 1-13. doi:10.18637/jss.v020.i03.

## Author

**Maintainer**: Walter Esfrain Pereira <walterufpb@yahoo.com.br>
([ORCID](https://orcid.org/0000-0003-1085-0191)) \[copyright holder\]

Authors:

- Walter Esfrain Pereira <walterufpb@yahoo.com.br>
  ([ORCID](https://orcid.org/0000-0003-1085-0191)) \[copyright holder\]

- Magali Haidee Pereira Martinez
  ([ORCID](https://orcid.org/0009-0009-5419-959X))

## Examples

``` r
# Example 1: installed version and teaching datasets
packageVersion("agriFormFlow")
#> [1] ‘0.3.0’
data(package = "agriFormFlow")$results[, "Item"]
#> [1] "farmer_adoption"       "missing_questionnaire" "mixed_farm_survey"    
#> [4] "soil_practices"        "weighted_extension"   
```
