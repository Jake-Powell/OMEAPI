testthat::test_that("get_query validates pageSize", {
  for (value in list(0, -1, 1.5, NA, Inf, "100", c(1, 2))) {
    testthat::expect_error(
      get_query("https://example.com", pageSize = value),
      "pageSize must be a positive integer"
    )
  }
})


testthat::test_that("get_query validates n", {
  for (value in list(-1, 1.5, NA, Inf, "100", c(1, 2))) {
    testthat::expect_error(
      get_query("https://example.com", n = value),
      "n must be a non-negative integer"
    )
  }
})


testthat::test_that("get_query retrieves a single page", {
  httr2::local_mocked_responses(function(req) {
    httr2::response(
      status_code = 200,
      body = charToRaw(
        '{"list":[{"id":1},{"id":2}],"hasNextPage":false}'
      )
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token"
  )

  testthat::expect_s3_class(result, "data.frame")
  testthat::expect_equal(result$id, c(1, 2))
})


testthat::test_that("get_query retrieves multiple pages", {
  requests <- character(0)

  httr2::local_mocked_responses(function(req) {
    requests <<- c(requests, req$url)

    body <- if (length(requests) == 1) {
      '{"list":[{"id":1},{"id":2}],"hasNextPage":true}'
    } else {
      '{"list":[{"id":3},{"id":4}],"hasNextPage":false}'
    }

    httr2::response(
      status_code = 200,
      body = charToRaw(body)
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token",
    pageSize = 2
  )

  testthat::expect_equal(result$id, 1:4)

  testthat::expect_equal(
    requests,
    c(
      "https://example.com/schools?pageNumber=1&pageSize=2",
      "https://example.com/schools?pageNumber=2&pageSize=2"
    )
  )
})


testthat::test_that("get_query limits the number of records", {
  requests <- character(0)

  httr2::local_mocked_responses(function(req) {
    requests <<- c(requests, req$url)

    body <- if (length(requests) == 1) {
      '{"list":[{"id":1},{"id":2}],"hasNextPage":true}'
    } else {
      '{"list":[{"id":3},{"id":4}],"hasNextPage":true}'
    }

    httr2::response(
      status_code = 200,
      body = charToRaw(body)
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token",
    pageSize = 2,
    n = 3
  )

  testthat::expect_equal(nrow(result), 3)
  testthat::expect_equal(result$id, 1:3)
  testthat::expect_length(requests, 2)

  testthat::expect_equal(
    requests,
    c(
      "https://example.com/schools?pageNumber=1&pageSize=2",
      "https://example.com/schools?pageNumber=2&pageSize=2"
    )
  )
})

testthat::test_that("get_query trims excess records", {
  httr2::local_mocked_responses(function(req) {
    httr2::response(
      status_code = 200,
      body = charToRaw(
        '{"list":[{"id":1},{"id":2},{"id":3}],"hasNextPage":true}'
      )
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token",
    n = 2
  )

  testthat::expect_equal(nrow(result), 2)
  testthat::expect_equal(result$id, c(1, 2))
})


testthat::test_that("get_query handles existing query parameters", {
  httr2::local_mocked_responses(function(req) {
    testthat::expect_equal(
      req$url,
      paste0(
        "https://example.com/schools?active=true",
        "&pageNumber=1&pageSize=1000&include=class"
      )
    )

    httr2::response(
      status_code = 200,
      body = charToRaw('{"id":1}')
    )
  })

  get_query(
    url_path = "https://example.com/schools?active=true",
    filter = "&include=class",
    token = "test_token"
  )
})


testthat::test_that("get_query handles non-paginated responses", {
  httr2::local_mocked_responses(function(req) {
    httr2::response(
      status_code = 200,
      body = charToRaw('{"id":1,"name":"Example school"}')
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools/1",
    token = "test_token"
  )

  testthat::expect_equal(
    result,
    data.frame(id = 1, name = "Example school")
  )
})


testthat::test_that("get_query stops on an empty page", {
  calls <- 0

  httr2::local_mocked_responses(function(req) {
    calls <<- calls + 1

    httr2::response(
      status_code = 200,
      body = charToRaw('{"list":[],"hasNextPage":true}')
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token"
  )

  testthat::expect_equal(nrow(result), 0)
  testthat::expect_equal(calls, 1)
})


testthat::test_that("get_query propagates authentication errors", {
  httr2::local_mocked_responses(function(req) {
    httr2::response(
      status_code = 401,
      body = charToRaw('{"message":"Unauthorized"}')
    )
  })

  testthat::expect_error(
    get_query(
      url_path = "https://example.com/schools",
      token = "invalid_token"
    ),
    class = "httr2_http_401"
  )
})

testthat::test_that("get_query limits records without changing page size", {
  requests <- character(0)

  httr2::local_mocked_responses(function(req) {
    requests <<- c(requests, req$url)

    body <- if (length(requests) == 1) {
      '{"list":[{"id":1},{"id":2}],"hasNextPage":true}'
    } else {
      '{"list":[{"id":3},{"id":4}],"hasNextPage":true}'
    }

    httr2::response(
      status_code = 200,
      body = charToRaw(body)
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token",
    pageSize = 2,
    n = 3
  )

  testthat::expect_equal(nrow(result), 3)
  testthat::expect_equal(result$id, 1:3)
  testthat::expect_length(requests, 2)

  testthat::expect_equal(
    requests,
    c(
      "https://example.com/schools?pageNumber=1&pageSize=2",
      "https://example.com/schools?pageNumber=2&pageSize=2"
    )
  )
})


testthat::test_that("get_query reduces page size when n is smaller", {
  requests <- character(0)

  httr2::local_mocked_responses(function(req) {
    requests <<- c(requests, req$url)

    httr2::response(
      status_code = 200,
      body = charToRaw(
        '{"list":[{"id":1},{"id":2}],"hasNextPage":true}'
      )
    )
  })

  result <- get_query(
    url_path = "https://example.com/schools",
    token = "test_token",
    pageSize = 1000,
    n = 2
  )

  testthat::expect_equal(nrow(result), 2)
  testthat::expect_equal(result$id, 1:2)
  testthat::expect_length(requests, 1)

  testthat::expect_equal(
    requests,
    "https://example.com/schools?pageNumber=1&pageSize=2"
  )
})
