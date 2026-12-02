testthat::test_that("meta-information functions query the correct endpoints", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, token, ...) {
      data.frame(url = url_path, token = token)
    }
  )

  endpoints <- list(
    "academic-years" = cs_academic_years,
    "school-years" = cs_school_years,
    "response-types" = cs_response_types,
    "response-value-groups" = cs_response_value_groups,
    "person-types" = cs_person_types,
    "cohorts" = cs_cohorts,
    "school-types" = cs_school_types
  )

  for (endpoint in names(endpoints)) {
    result <- endpoints[[endpoint]](token = "test_token")

    testthat::expect_equal(
      result$url,
      paste0(cs_url(), endpoint)
    )

    testthat::expect_equal(result$token, "test_token")
  }
})


testthat::test_that("cs_endpoint rejects invalid endpoints", {
  testthat::expect_error(
    cs_endpoint(endpoint = "invalid-endpoint"),
    "Invalid endpoint"
  )
})


testthat::test_that("cs_url returns the correct DOME base URL", {
  testthat::expect_equal(
    cs_url(),
    paste0(
      "https://mathscohortstudies-prod-backend",
      ".azurewebsites.net/api/Public/"
    )
  )
})

