# Helper function for live DOME tests
get_test_dome_token <- function() {

  testthat::skip_on_cran()

  if (Sys.getenv("RUN_DOME_TESTS") != "TRUE") {
    testthat::skip("Live DOME tests are disabled")
  }

  token <- Sys.getenv("OME_CS_TOKEN")

  if (!nzchar(token)) {
    testthat::skip("OME_CS_TOKEN has not been configured")
  }

  token
}


testthat::test_that("DOME meta-information endpoints are accessible", {
  token <- get_test_dome_token()

  endpoints <- list(
    cs_academic_years,
    cs_school_years,
    cs_response_types,
    cs_response_value_groups,
    cs_person_types,
    cs_cohorts,
    cs_school_types
  )

  for (endpoint in endpoints) {
    result <- endpoint(token = token)

    testthat::expect_s3_class(result, "data.frame")
    testthat::expect_gt(nrow(result), 0)
  }
})


testthat::test_that("DOME schools endpoint is accessible", {
  token <- get_test_dome_token()

  result <- cs_schools(
    token = token,
    n = 5
  )

  testthat::expect_s3_class(result, "data.frame")
  testthat::expect_gt(nrow(result), 0)
  testthat::expect_lte(nrow(result), 5)
})


testthat::test_that("DOME individual school endpoint is accessible", {
  token <- get_test_dome_token()

  schools <- cs_schools(token = token, n = 1)

  testthat::expect_gt(nrow(schools), 0)
  testthat::expect_true("EST_ID" %in% names(schools))

  school <- cs_schools(
    token = token,
    id = schools$EST_ID[1]
  )

  testthat::expect_s3_class(school, "data.frame")
  testthat::expect_gt(nrow(school), 0)
  testthat::expect_true("EST_ID" %in% names(school))
  testthat::expect_true(all(school$EST_ID == schools$EST_ID[1]))
})
testthat::test_that("DOME surveys endpoint is accessible", {
  token <- get_test_dome_token()

  result <- cs_surveys(token = token)

  testthat::expect_s3_class(result, "data.frame")
  testthat::expect_gt(nrow(result), 0)
  testthat::expect_true(all(c("id", "name") %in% names(result)))
})


testthat::test_that("DOME individual survey endpoint is accessible", {
  token <- get_test_dome_token()

  surveys <- cs_surveys(token = token)

  testthat::expect_gt(nrow(surveys), 0)

  survey <- cs_surveys(
    token = token,
    id = surveys$id[1]
  )

  testthat::expect_s3_class(survey, "data.frame")
  testthat::expect_gt(nrow(survey), 0)
  testthat::expect_true(all(survey$id == surveys$id[1]))
})


testthat::test_that("DOME survey responses endpoint is accessible", {
  token <- get_test_dome_token()

  survey_id <- Sys.getenv("DOME_TEST_SURVEY_ID") |> as.numeric()

  if (!nzchar(survey_id)) {
    testthat::skip("DOME_TEST_SURVEY_ID has not been configured")
  }

  result <- cs_surveys_responses(
    token = token,
    id = survey_id,
    output_type = "original",
    n = 5
  )

  testthat::expect_s3_class(result, "data.frame")
  testthat::expect_lte(nrow(result), 5)
})


testthat::test_that("DOME parents endpoint is accessible", {
  token <- get_test_dome_token()

  result <- cs_parents(
    token = token,
    n = 5
  )

  testthat::expect_s3_class(result, "data.frame")
  testthat::expect_lte(nrow(result), 5)
})


testthat::test_that("DOME individual parent endpoint is accessible", {
  token <- get_test_dome_token()

  parents <- cs_parents(token = token, n = 1)

  if (nrow(parents) == 0) {
    testthat::skip("No parent records available")
  }

  testthat::expect_true("id" %in% names(parents))

  parent <- cs_parents(
    token = token,
    id = parents$id[1]
  )

  testthat::expect_s3_class(parent, "data.frame")
  testthat::expect_gt(nrow(parent), 0)
  testthat::expect_true(all(parent$id == parents$id[1]))
})

testthat::test_that("DOME pagination retrieves the requested records", {
  token <- get_test_dome_token()

  result <- cs_schools(
    token = token,
    pageSize = 2,
    n = 5
  )

  testthat::expect_s3_class(result, "data.frame")
  testthat::expect_equal(nrow(result), 5)
  testthat::expect_true("EST_ID" %in% names(result))
  testthat::expect_false(anyNA(result$EST_ID))
  testthat::expect_equal(length(unique(result$EST_ID)), 5)
})
