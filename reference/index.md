# Package index

## Query API endpoints

- [`cs_schools()`](https://jake-powell.github.io/OMEAPI/reference/cs_schools.md)
  : Query school endpoints
- [`cs_surveys()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md)
  [`cs_surveys_responses()`](https://jake-powell.github.io/OMEAPI/reference/cs_surveys.md)
  : Query survey endpoints
- [`cs_parents()`](https://jake-powell.github.io/OMEAPI/reference/cs_parents.md)
  : Query parent endpoints
- [`cs_academic_years()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  [`cs_school_years()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  [`cs_response_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  [`cs_response_value_groups()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  [`cs_person_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  [`cs_cohorts()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  [`cs_school_types()`](https://jake-powell.github.io/OMEAPI/reference/cs_academic_years.md)
  : Query meta-information endpoints

## Authentication functions

- [`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md)
  : \#' Set CS token to the environment. \#' \#' @param token token \#'
  \#' @export \#' \#' @details \#' Given an CS token to access the CS
  database, store the token in the local environment. This means you
  don't need to pass the token to each call to the API. Moreover, you
  can set once and delete thus not have the token on display in R files.
  \#' set_token \<- function(token) Sys.setenv("OME_CS_TOKEN" = token)
  Helper to get and save OME API token

## Misc

- [`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md)
  : Query an API endpoint with automatic pagination
- [`flatten_df()`](https://jake-powell.github.io/OMEAPI/reference/flatten_df.md)
  : Flatten nested list-columns in a data frame
