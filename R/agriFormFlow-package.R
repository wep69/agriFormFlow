#' agriFormFlow: Guided analysis of agricultural form and survey data
#'
#' `agriFormFlow` provides an auditable workflow for questionnaire, form, farm
#' survey, extension, and structured field-assessment data. The package focuses
#' on categorical and ordinal variables while supporting quantitative variables
#' collected in the same instrument. Established engines are integrated for CA,
#' MCA/JCA, specific MCA, FAMD/MFA, complex survey inference, missing-data
#' imputation, categorical visualization, bootstrap validation, and interactive
#' reporting.
#'
#' The recommended entry point is [form_plan()], followed by [form_analysis()]
#' for an integrated workflow or the lower-level analysis functions when the
#' scientific question requires explicit control.
#'
#' @references
#' Greenacre M (2017). Correspondence Analysis in Practice, 3rd edition. CRC Press.
#'
#' Nenadic O, Greenacre M (2007). Correspondence Analysis in R, with Two- and
#' Three-dimensional Graphics: The ca Package. Journal of Statistical Software,
#' 20(3), 1-13. doi:10.18637/jss.v020.i03.
#' @examples
#' # Example 1: installed version and teaching datasets
#' packageVersion("agriFormFlow")
#' data(package = "agriFormFlow")$results[, "Item"]
#' @keywords internal
"_PACKAGE"

utils::globalVariables(c("column", "value", "Dim1", "Dim2", "label", "set", "var1", "var2", "dimension", "percent", "cumulative", "role", "point",
                        "axis_label", "key", "mean_contribution", "row", "basis", "retained", "solution", "shape_key", "axis1", "axis2", "fitted", "lower", "upper", "reference", "metric", "estimate", "conf_low", "conf_high", "item", "item_total_corrected", ".data", "factor"))
