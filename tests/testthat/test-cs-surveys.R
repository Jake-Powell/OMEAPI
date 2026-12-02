########################
## Survey information
########################
testthat::test_that("cs_surveys queries all surveys", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys(token = "test_token")

  testthat::expect_equal(
    result$url,
    paste0(cs_url(), "surveys")
  )
})


testthat::test_that("cs_surveys queries a single survey", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys(token = "test_token", id = 123)

  testthat::expect_equal(
    result$url,
    paste0(cs_url(), "surveys/123")
  )
})


testthat::test_that("cs_surveys handles cohort filtering", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys(token = "test_token", cohortId = 2)

  testthat::expect_equal(
    result$url,
    paste0(cs_url(), "surveys/?cohortId=2")
  )
})

########################
## Survey responses
########################

testthat::test_that("cs_surveys_responses requires an ID or name", {
  testthat::expect_error(
    cs_surveys_responses(),
    "Require id or name!"
  )
})


testthat::test_that("cs_surveys_responses validates output_type", {
  testthat::expect_error(
    cs_surveys_responses(id = 1, output_type = "invalid"),
    "Invalid `output_type` value!"
  )
})


testthat::test_that("cs_surveys_responses queries the correct endpoint", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys_responses(
    token = "test_token",
    id = 123,
    output_type = "original"
  )

  testthat::expect_equal(
    result$url,
    paste0(
      cs_url(),
      "surveys/123/responses",
      "?respondentIds=&teacherIds=&schoolIds=&classIds="
    )
  )
})


testthat::test_that("cs_surveys_responses handles survey names", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    cs_surveys = function(token) {
      testthat::expect_equal(token, "test_token")

      data.frame(
        id = c(1, 2),
        name = c("Student Survey", "Teacher Survey")
      )
    },
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys_responses(
    token = "test_token",
    name = "student survey",
    output_type = "original"
  )

  testthat::expect_match(
    result$url,
    "surveys/1/responses",
    fixed = TRUE
  )
})


testthat::test_that("cs_surveys_responses rejects unknown survey names", {
  testthat::local_mocked_bindings(
    cs_surveys = function(...) {
      data.frame(
        id = 1,
        name = "Student Survey"
      )
    }
  )

  testthat::expect_error(
    cs_surveys_responses(
      token = "test_token",
      name = "Unknown Survey"
    ),
    "`name` does not correspond to a survey in DOME!"
  )
})


testthat::test_that("cs_surveys_responses prioritises ID over name", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    cs_surveys = function(...) {
      stop("Survey lookup should not be called")
    },
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys_responses(
    token = "test_token",
    id = 123,
    name = "Unknown Survey",
    output_type = "original"
  )

  testthat::expect_match(
    result$url,
    "surveys/123/responses",
    fixed = TRUE
  )
})


testthat::test_that("cs_surveys_responses handles response filters", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_surveys_responses(
    token = "test_token",
    id = 1,
    respondentIds = c(10, 11),
    teacherIds = c(20, 21),
    schoolIds = c(30, 31),
    classIds = c(40, 41),
    output_type = "original"
  )

  testthat::expect_equal(
    result$url,
    paste0(
      cs_url(),
      "surveys/1/responses",
      "?respondentIds=10,11",
      "&teacherIds=20,21",
      "&schoolIds=30,31",
      "&classIds=40,41"
    )
  )
})


testthat::test_that("cs_surveys_responses handles surveys without responses", {
  df <- data.frame(id = 1)

  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(...) df
  )

  testthat::expect_warning(
    result <- cs_surveys_responses(
      token = "test_token",
      id = 1,
      output_type = "wide"
    ),
    "Selected survey has no responses!"
  )

  testthat::expect_equal(result, df)

  testthat::expect_no_warning(
    result <- cs_surveys_responses(
      token = "test_token",
      id = 1,
      output_type = "original"
    )
  )

  testthat::expect_equal(result, df)
})


testthat::test_that("cs_surveys_responses passes additional query arguments", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, token, verbose, ...) {
      args <- list(...)

      list(
        verbose = verbose,
        args = args
      )
    }
  )

  result <- cs_surveys_responses(
    token = "test_token",
    id = 1,
    output_type = "original",
    verbose = TRUE,
    pageSize = 500,
    n = 100
  )

  testthat::expect_true(result$verbose)
  testthat::expect_equal(result$args$pageSize, 500)
  testthat::expect_equal(result$args$n, 100)
})

########################
## Survey output format
########################

testthat::test_that("cs_surveys_responses handles all output formats", {
  df <- data.frame(
    respondent.PERSON_ID = c("P001", "P002")
  )

  df$responses <- list(
    data.frame(
      question.value = c("Q1", "Q2"),
      value.responseValue.value = c(4, 5)
    ),
    data.frame(
      question.value = c("Q1", "Q2"),
      value.responseValue.value = c(3, 4)
    )
  )

  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(...) df
  )

  original <- cs_surveys_responses(
    token = "test_token",
    id = 1,
    output_type = "original"
  )

  long <- cs_surveys_responses(
    token = "test_token",
    id = 1,
    output_type = "long"
  )

  wide <- cs_surveys_responses(
    token = "test_token",
    id = 1,
    output_type = "wide"
  )

  testthat::expect_equal(original, df)
  testthat::expect_true(is.list(original$responses))

  testthat::expect_equal(nrow(long), 4)
  testthat::expect_true(
    "responses__question.value" %in% names(long)
  )

  testthat::expect_equal(nrow(wide), 2)
  testthat::expect_equal(
    names(wide),
    c("respondent.id", "Q1", "Q2")
  )

  testthat::expect_equal(wide$respondent.id, c("P001", "P002"))
  testthat::expect_equal(wide$Q1, c(4, 3))
  testthat::expect_equal(wide$Q2, c(5, 4))
})

