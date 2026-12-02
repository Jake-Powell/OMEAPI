############################
## test flatten_df()
############################
testthat::test_that("flatten_df leaves non-nested data unchanged", {
  df <- tibble::tibble(
    id = c(1, 2),
    name = c("Alice", "Bob")
  )

  result <- flatten_df(df)

  testthat::expect_identical(result, df)
})


testthat::test_that("flatten_df flattens a single list-column", {
  df <- tibble::tibble(
    id = c(1, 2),
    details = list(
      data.frame(name = "Alice", age = 25),
      data.frame(name = "Bob", age = 30)
    )
  )

  expected <- tibble::tibble(
    id = c(1, 2),
    details__name = c("Alice", "Bob"),
    details__age = c(25, 30)
  )

  result <- flatten_df(df)

  testthat::expect_equal(result, expected)
})


testthat::test_that("flatten_df expands list elements with multiple rows", {
  df <- tibble::tibble(
    id = c(1, 2),
    details = list(
      data.frame(name = c("Alice", "Bob")),
      data.frame(name = "Charlie")
    )
  )

  expected <- tibble::tibble(
    id = c(1, 1, 2),
    details__name = c("Alice", "Bob", "Charlie")
  )

  result <- flatten_df(df)

  testthat::expect_equal(result, expected)
})


testthat::test_that("flatten_df retains empty list elements", {
  df <- tibble::tibble(
    id = c(1, 2, 3),
    details = list(
      data.frame(name = "Alice", age = 25),
      data.frame(name = character(0), age = numeric(0)),
      data.frame(name = "Charlie", age = 35)
    )
  )

  expected <- tibble::tibble(
    id = c(1, 2, 3),
    details__name = c("Alice", NA_character_, "Charlie"),
    details__age = c(25, NA_real_, 35)
  )

  result <- flatten_df(df)

  testthat::expect_equal(result, expected)
})


testthat::test_that("flatten_df flattens multiple list-columns", {
  df <- tibble::tibble(
    id = c(1, 2),
    details = list(
      data.frame(name = "Alice"),
      data.frame(name = "Bob")
    ),
    scores = list(
      data.frame(maths = 80),
      data.frame(maths = 90)
    )
  )

  expected <- tibble::tibble(
    id = c(1, 2),
    details__name = c("Alice", "Bob"),
    scores__maths = c(80, 90)
  )

  result <- flatten_df(df)

  testthat::expect_equal(result, expected)
})


testthat::test_that("flatten_df recursively flattens nested list-columns", {
  df <- tibble::tibble(
    id = c(1, 2),
    details = list(
      tibble::tibble(
        name = "Alice",
        scores = list(data.frame(maths = 80))
      ),
      tibble::tibble(
        name = "Bob",
        scores = list(data.frame(maths = 90))
      )
    )
  )

  expected <- tibble::tibble(
    id = c(1, 2),
    details__name = c("Alice", "Bob"),
    details__scores__maths = c(80, 90)
  )

  result <- flatten_df(df)

  testthat::expect_equal(result, expected)
})


testthat::test_that("flatten_df produces Cartesian combinations", {
  df <- tibble::tibble(
    id = 1,
    students = list(data.frame(name = c("Alice", "Bob"))),
    subjects = list(data.frame(name = c("Maths", "English")))
  )

  expected <- tibble::tibble(
    id = rep(1, 4),
    students__name = c("Alice", "Alice", "Bob", "Bob"),
    subjects__name = c("Maths", "English", "Maths", "English")
  )

  result <- flatten_df(df)

  testthat::expect_equal(result, expected)
})


testthat::test_that("flatten_df removes all list-columns", {
  df <- tibble::tibble(
    id = 1,
    details = list(
      tibble::tibble(
        scores = list(data.frame(maths = 80))
      )
    )
  )

  result <- flatten_df(df)

  testthat::expect_false(any(vapply(result, is.list, logical(1))))
})


testthat::test_that("flatten_df handles data frames with zero rows", {
  df <- tibble::tibble(
    id = integer(0),
    name = character(0)
  )

  result <- flatten_df(df)

  testthat::expect_identical(result, df)
})
