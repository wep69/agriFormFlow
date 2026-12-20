#' Farmer technology-adoption questionnaire
#'
#' Synthetic teaching dataset representing categorical farm characteristics,
#' technology adoption, extension access, irrigation, soil testing, ordinal farm
#' size, and quantitative farm area/yield. It is not field evidence.
#' @format A data frame with 240 rows.
#' @examples
#' # Example 1: structure of the synthetic teaching data
#' data(farmer_adoption)
#' str(farmer_adoption)
#' # Example 2: adoption by extension access
#' table(farmer_adoption$extension, farmer_adoption$adoption)
#' # Example 3: association test on the same table
#' assoc_test(farmer_adoption, "extension", "adoption")
"farmer_adoption"

#' Soil-management questionnaire
#'
#' Synthetic teaching dataset for conservation practices, soil testing,
#' fertilizer planning, liming, erosion perception, and region.
#' @format A data frame with 220 rows.
#' @examples
#' # Example 1: soil-management questionnaire structure
#' data(soil_practices)
#' str(soil_practices)
#' # Example 2: soil testing by region
#' table(soil_practices$region, soil_practices$soil_testing)
#' # Example 3: MCA of the practice items
#' mca_fit(soil_practices,
#'         active = c("soil_testing", "fertilizer_plan", "liming",
#'                    "cover_crop", "no_till"))
"soil_practices"

#' Mixed qualitative and quantitative farm survey
#'
#' Synthetic teaching dataset designed for FAMD/PCAmix examples.
#' @format A data frame with 200 rows.
#' @examples
#' # Example 1: mixed qualitative and quantitative variables
#' data(mixed_farm_survey)
#' str(mixed_farm_survey)
#' # Example 2: production system by market access
#' table(mixed_farm_survey$production_system, mixed_farm_survey$market)
#' # Example 3: quantitative summary by production system
#' aggregate(area_ha ~ production_system, data = mixed_farm_survey, mean)
"mixed_farm_survey"

#' Weighted agricultural-extension survey
#'
#' Synthetic teaching dataset containing strata, PSU identifiers and sampling
#' weights for design-aware examples. It is not a probability sample from a real
#'  population.
#' @format A data frame with 360 rows.
#' @examples
#' # Example 1: complex-survey teaching data with weights
#' data(weighted_extension)
#' str(weighted_extension)
#' # Example 2: unweighted adoption counts (descriptive only)
#' table(weighted_extension$extension_contact, weighted_extension$adoption)
#' # Example 3: weight distribution
#' summary(weighted_extension$weight)
"weighted_extension"

#' Questionnaire with semantic nonresponse
#'
#' Synthetic teaching dataset containing explicit `DK`, `NAP`, and `REF` codes.
#' @format A data frame with 180 rows.
#' @examples
#' # Example 1: semantic nonresponse codes are kept as text
#' data(missing_questionnaire)
#' head(missing_questionnaire)
#' # Example 2: frequency of each response code
#' table(missing_questionnaire$soil_advice, useNA = "ifany")
#' # Example 3: missingness diagnostics
#' form_missing_diagnostics(missing_questionnaire)
"missing_questionnaire"
