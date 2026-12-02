testthat::test_that("cs_schools queries all schools", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, token, filter, ...) {
      data.frame(url = url_path, filter = filter)
    }
  )

  result <- cs_schools(token = "test_token")

  testthat::expect_equal(result$url, paste0(cs_url(), "schools"))
  testthat::expect_equal(result$filter, "")
})


testthat::test_that("cs_schools queries a single school", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, ...) {
      data.frame(url = url_path)
    }
  )

  result <- cs_schools(token = "test_token", id = 123)

  testthat::expect_equal(
    result$url,
    paste0(cs_url(), "schools/123")
  )
})


testthat::test_that("cs_schools handles include options", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, token, filter, ...) {
      data.frame(filter = filter)
    }
  )

  result <- cs_schools(
    token = "test_token",
    include = c("class", "student", "teacher")
  )

  testthat::expect_equal(
    result$filter,
    "&include=class%2C%20student%2C%20teacher"
  )

  result <- cs_schools(
    token = "test_token",
    include = "class"
  )

  testthat::expect_equal(result$filter, "&include=class")
})


testthat::test_that("cs_schools rejects invalid include options", {
  testthat::expect_error(
    cs_schools(include = "invalid"),
    "Invalid `include` values!"
  )

  testthat::expect_error(
    cs_schools(include = c("class", "invalid")),
    "Invalid `include` values!"
  )
})


testthat::test_that("cs_schools passes additional query arguments", {
  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(url_path, token, filter,
                         pageSize, n, verbose) {
      data.frame(
        pageSize = pageSize,
        n = n,
        verbose = verbose
      )
    }
  )

  result <- cs_schools(
    token = "test_token",
    pageSize = 500,
    n = 100,
    verbose = TRUE
  )

  testthat::expect_equal(result$pageSize, 500)
  testthat::expect_equal(result$n, 100)
  testthat::expect_true(result$verbose)
})

testthat::test_that("cs_schools flattens data when requested", {
  df <- data.frame(id = 1)
  df$class <- list(data.frame(id = 10, name = "Class A"))

  expected <- data.frame(
    id = 1,
    class__id = 10,
    class__name = "Class A"
  )

  testthat::local_mocked_bindings(
    check_token = function(token) token,
    get_query = function(...) df
  )

  original <- cs_schools(
    token = "test_token",
    flatten = FALSE
  )

  flattened <- cs_schools(
    token = "test_token",
    flatten = TRUE
  )

  testthat::expect_equal(original, df)
  testthat::expect_s3_class(flattened, "data.frame")
  testthat::expect_equal(as.data.frame(flattened), expected)
  testthat::expect_false(any(vapply(flattened, is.list, logical(1))))
})
