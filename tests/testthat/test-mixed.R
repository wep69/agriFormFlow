test_that("FAMD and PCAmix adapters run", {
  data("mixed_farm_survey",package="agriFormFlow")
  skip_if_not_installed("FactoMineR")
  z <- mixed_fit(mixed_farm_survey,nd=2)
  expect_s3_class(z,"agri_mixed")
  expect_equal(z$engine,"FactoMineR::FAMD")
  if(requireNamespace("PCAmixdata",quietly=TRUE)) expect_s3_class(mixed_fit(mixed_farm_survey,nd=2,backend="PCAmixdata"),"agri_mixed")
})

test_that("MFA and typology run on agricultural examples", {
  skip_if_not_installed("FactoMineR")
  data("mixed_farm_survey",package="agriFormFlow")
  g <- list(structure=c("area_ha","labor_units","yield_index","gross_margin_index"),management=c("production_system","region","irrigation","market","credit"))
  # Split by homogeneous type for MFA.
  z <- mfa_fit(mixed_farm_survey,list(structure=g$structure,management=g$management),types=c("s","n"),nd=2)
  expect_s3_class(z,"agri_mfa")
  skip_if_not_installed("ca")
  data("farmer_adoption",package="agriFormFlow")
  m <- mca_fit(farmer_adoption,active=c("region","farm_size","extension","adoption","soil_test","irrigation"),method="indicator",nd=2)
  t <- form_typology(m,k=3)
  expect_equal(length(t$cluster),nrow(farmer_adoption))
})
