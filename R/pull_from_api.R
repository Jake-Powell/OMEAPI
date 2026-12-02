#' Query an API endpoint with automatic pagination
#'
#' @description
#' Queries an API endpoint using bearer token authentication, automatically
#' retrieving and combining paginated responses into a single data frame.
#'
#' @param url_path Character string specifying the API endpoint URL.
#' @param filter Additional query parameters to append to the URL,
#'   prefixed with `&`. Defaults to an empty string.
#' @param token API bearer token used for authentication.
#' @param verbose Logical indicating whether to display a progress bar.
#'   Defaults to `FALSE`.
#' @param pageSize Positive integer specifying the maximum number of
#'   records requested per page. Defaults to `1000`.
#' @param n Non-negative integer specifying the maximum number of records
#'   to retrieve. Defaults to `0`, which retrieves all available records.
#'
#' @return A data frame containing the retrieved API records.
#'
#' @details
#' The function handles pagination automatically using the `pageNumber`,
#' `pageSize` and `hasNextPage` API parameters and response fields.
#' JSON responses are parsed and flattened where possible, with records
#' from individual pages combined into a single data frame.
#'
#' If `n` is greater than zero, the page size is limited to the smaller
#' of `pageSize` and `n` and remains consistent across all requests.
#' Any excess records retrieved from the final page are removed.
#'
#' @examplesIf FALSE
#' # Retrieve all available records
#' get_query(
#'   url_path = "https://api.example.com/students",
#'   token = "API_TOKEN"
#' )
#'
#' @export
get_query <- function(url_path, filter = '', token = '',
                      verbose = FALSE, pageSize = 1000, n = 0) {

  if (length(pageSize) != 1L || is.na(pageSize) ||
      !is.numeric(pageSize) || !is.finite(pageSize) ||
      pageSize < 1 || pageSize != floor(pageSize)) {
    stop("pageSize must be a positive integer.")
  }

  if (length(n) != 1L || is.na(n) ||
      !is.numeric(n) || !is.finite(n) ||
      n < 0 || n != floor(n)) {
    stop("n must be a non-negative integer.")
  }

  page = 1
  records_pulled = 0
  data_all = list()

  sym = if (grepl("\\?", url_path)) "&" else "?"

  if (verbose) {
    cli::cli_progress_bar(
      name = "Pulling from API...",
      total = if (n > 0) n else NA
    )
    on.exit(cli::cli_progress_done(), add = TRUE)
  }

  # Maintain a consistent page size across all requests
  current_pageSize = if (n == 0) {
    pageSize
  } else {
    min(pageSize, n)
  }

  repeat {

    url_use = paste0(
      url_path, sym,
      "pageNumber=", page,
      "&pageSize=", current_pageSize,
      filter
    )

    req = httr2::request(url_use) |>
      httr2::req_user_agent("OMEAPI") |>
      httr2::req_auth_bearer_token(token = token) |>
      httr2::req_perform()

    body = req$body |>
      rawToChar() |>
      jsonlite::fromJSON(
        simplifyDataFrame = TRUE,
        flatten = TRUE
      )

    if ("list" %in% names(body)) {
      data = as.data.frame(body$list)
    } else {
      for (i in seq_along(body)) {
        if (is.list(body[[i]]) && length(body[[i]]) == 0) {
          body[[i]] = NA
        }
      }
      data = as.data.frame(body)
    }

    # Ensure we never return more than n records
    if (n > 0 && nrow(data) > n - records_pulled) {
      data = utils::head(data, n - records_pulled)
    }

    data_all[[page]] = data
    records_pulled = records_pulled + nrow(data)

    if (verbose) {
      if (n > 0) {
        cli::cli_progress_update(set = records_pulled)
      } else {
        cli::cli_progress_update(
          set = page,
          total = if ("totalPages" %in% names(body)) {
            body$totalPages
          } else {
            NA
          }
        )
      }
    }

    # Stop if requested number of records has been reached
    if (n > 0 && records_pulled >= n) break

    # Stop if API has no more pages
    if (!"hasNextPage" %in% names(body)) break
    if (!isTRUE(body$hasNextPage)) break

    # Avoid infinite pagination on empty responses
    if (nrow(data) == 0) break

    page = page + 1
  }

  if (length(data_all) == 0) return(data.frame())

  dplyr::bind_rows(data_all)
}


#' Get base url
#' @noRd
cs_url <- function(){
  return("https://mathscohortstudies-prod-backend.azurewebsites.net/api/Public/")
}

#' Query meta-information endpoints
#'
#' @description
#' A collection of functions to query "meta-information" from DOME.
#'
#' @inheritParams get_query
#'
#' @return Query result in a data frame.
#' @export
#'
#' @details
#' Query specific meta-information endpoints of DOME, in particular:
#'
#' \itemize{
#' \item cs_academic_years(): queries /api/Public/academic-years endpoint.
#' \item cs_school_years(): queries /api/Public/school-years endpoint.
#' \item cs_response_types(): queries /api/Public/response-types endpoint.
#' \item cs_response_value_groups(): queries /api/Public/response-value-groups endpoint.
#' \item cs_person_types(): queries /api/Public/person-types endpoint.
#' \item cs_cohorts(): queries /api/Public/cohorts endpoint.
#' \item cs_school_types(): queries /api/Public/school-types endpoint.
#' }
#'
#' Each function uses [`get_query()`][get_query]  to query specific endpoints.
#'
#' @examplesIf FALSE
#' # The following will work is API token is setup via cs_use_token().

#' # Query each endpoint
#' academic_years = cs_academic_years()
#' school_years = cs_school_years()
#' response_types = cs_response_types()
#' response_value_groups = cs_response_value_groups()
#' person_types = cs_person_types()
#' cohorts = cs_cohorts()
#' school_types = cs_school_types()
cs_academic_years <- function(token = NULL){
 cs_endpoint(token, endpoint = 'academic-years')
}


#' @rdname cs_academic_years
#' @export
cs_school_years <- function(token = NULL){
  cs_endpoint(token, endpoint = 'school-years')
}

#' @rdname cs_academic_years
#' @export
cs_response_types <- function(token = NULL){
  cs_endpoint(token, endpoint = 'response-types')
}

#' @rdname cs_academic_years
#' @export
cs_response_value_groups <- function(token = NULL){
  cs_endpoint(token, endpoint = 'response-value-groups')
}

#' @rdname cs_academic_years
#' @export
cs_person_types <- function(token = NULL){
  cs_endpoint(token, endpoint = 'person-types')
}

#' @rdname cs_academic_years
#' @export
cs_cohorts <- function(token = NULL){
  cs_endpoint(token, endpoint = 'cohorts')
}

#' @rdname cs_academic_years
#' @export
cs_school_types <- function(token = NULL){
  cs_endpoint(token, endpoint = 'school-types')
}

#' Pull from meta endpoints
#'
#' @param token token
#' @param endpoint endpoint
#'
#' @noRd
cs_endpoint <- function(token = NULL, endpoint = ''){
  if(!endpoint %in% c('academic-years', 'school-years', 'response-types', 'response-value-groups', 'person-types', 'school-types', 'cohorts', 'surveys')){
    stop('Invalid endpoint')
  }
  url_use = paste0(cs_url(), endpoint)
  get_query(url_use, token = check_token(token))
}


#' Query school endpoints
#'
#' @description
#' Queries school-related information from DOME, with options to include
#' associated classes, students and teachers.
#'
#' @inheritParams get_query
#' @param include Character vector specifying related objects to include.
#'   Accepted values are `"class"`, `"student"` and `"teacher"`.
#' @param id School ID in DOME. If `NA` (default), all schools are queried.
#' @param flatten Logical indicating whether to flatten nested data frames
#'   and list-columns. Defaults to `FALSE`.
#' @param ... Additional arguments passed to [get_query()], such as
#'   `verbose`, `pageSize` and `n`.
#'
#' @return A data frame containing the retrieved school information
#' @export
#'
#' @details
#' Queries the `/api/Public/schools` and `/api/Public/schools/{id}`
#' endpoints.
#'
#' Schools are structured such that classes are nested within schools,
#' and students and teachers are nested within classes. Therefore,
#' to include `"student"` and/or `"teacher"`, `"class"` must also be
#' specified in the `include` parameter.
#'
#' By default, the returned data frame retains this nested structure.
#' Setting `flatten = TRUE` removes the nested structure using
#' [flatten_df()]. This may increase the number of rows and produce
#' multiple student-teacher combinations within each class.
#'
#' @seealso [get_query()], [flatten_df()], [cs_use_token()]
#'
#' @examplesIf FALSE
#' # The following will work is API token is setup via cs_use_token().
#'
#' # Query all schools.
#' schools = cs_schools()
#'
#' # Query schools with all include options.
#' schools_with_details = cs_schools(include = c('class', 'student', 'teacher'))
#'
#' # Query schools with only student include option
#' # (note that without class this is the same as including no options).
#' schools_with_details = cs_schools(include = c('student'))
#'
#' # Query a single school
#' id = schools[[1]][1]
#' school = cs_schools(id = id,  include = c('class', 'student', 'teacher'))
#'
#' # Query a single school where we flattern the student/teacher information.
#' school_flat = cs_schools(id = id,
#'   include = c('class', 'student', 'teacher'),
#'    flatten = T)
#'
cs_schools <- function(token = NULL, id = NA, include = NA, flatten = F, ...){

  if(any(!include %in% c('class', 'teacher', 'student', NA))) stop('Invalid `include` values!')

  url_use = paste0(cs_url(), 'schools')
  if(!is.na(id)){
    url_use = paste0(url_use, '/', id)

  }
  if(!is.na(include[1])){
    filter = paste0('&include=',paste0(include, collapse = '%2C%20'))
  }else{
    filter =''
  }

  out = get_query(url_use, token = check_token(token),filter = filter, ...)

  if(!flatten){
    return(out)
  }
  out |> flatten_df()

}


#' Query survey endpoints
#'
#' @description
#' Functions to query survey-related information and survey responses
#' from DOME.
#'
#' @inheritParams get_query
#' @param id Survey ID in DOME. If `NA`, all surveys are pulled when
#'   using `cs_surveys()`.
#' @param name Survey name in DOME (case-insensitive). Used to identify
#'   the survey if `id` is not supplied.
#' @param cohortId Cohort ID in DOME. If `NA`, no cohort filter is applied.
#' @param respondentIds Vector of respondent IDs to filter responses by.
#' @param teacherIds Vector of teacher IDs to filter responses by.
#' @param schoolIds Vector of school IDs to filter responses by.
#' @param classIds Vector of class IDs to filter responses by.
#' @param output_type Format of the returned survey responses. Accepted
#'   values are `"original"`, `"long"` and `"wide"` (default).
#' @param n Non-negative integer specifying the maximum number of records
#'   to retrieve. Defaults to `0`, which retrieves all available records.
#' @param ... Additional arguments passed to [get_query()], such as
#'   `pageSize`.
#'
#' @return A data frame containing the retrieved survey information
#'   or survey responses.
#'
#' @details
#' `cs_surveys()` queries the `/api/Public/surveys` and
#' `/api/Public/surveys/{id}` endpoints. Surveys can also be filtered
#' by cohort using the `cohortId` parameter.
#'
#' `cs_surveys_responses()` queries the
#' `/api/Public/surveys/{id}/responses` endpoint. Either the survey
#' `id` or `name` must be supplied. If both are supplied, `id` takes
#' precedence.
#'
#' Survey responses can be filtered by respondent, teacher, school
#' and/or class IDs. Multiple IDs can be supplied as a vector.
#' By default, no filters are applied.
#'
#' Survey responses can be returned in three formats by setting
#' `output_type`:
#' \itemize{
#'   \item `"original"`: Retains the original nested structure of the
#'     data returned from the API.
#'   \item `"long"`: Unnests survey responses such that each row
#'     represents a response to an individual question.
#'   \item `"wide"`: Converts survey responses such that each row
#'     represents a respondent and each question is a separate column.
#' }
#'
#' If the selected survey has no responses, the original data frame
#' is returned, with a warning if long or wide format was requested.
#'
#' @seealso [get_query()], [cs_use_token()]
#'
#' @examplesIf FALSE
#' # The following examples assume an API token has been configured
#' # using cs_use_token().
#'
#' # Query all surveys
#' surveys = cs_surveys()
#'
#' # Query a single survey
#' id = surveys$id[1]
#' survey = cs_surveys(id = id)
#'
#' # Query surveys associated with a particular cohort
#' surveys = cs_surveys(cohortId = 1)
#'
#' # Query survey responses using the survey ID
#' responses = cs_surveys_responses(id = id)
#'
#' # Query survey responses using the survey name
#' responses = cs_surveys_responses(name = "Example Survey")
#'
#' # Query survey responses in their original nested format
#' responses_original = cs_surveys_responses(
#'   id = id,
#'   output_type = "original"
#' )
#'
#' # Query survey responses in long format
#' responses_long = cs_surveys_responses(
#'   id = id,
#'   output_type = "long"
#' )
#'
#' # Query survey responses for particular schools
#' responses = cs_surveys_responses(
#'   id = id,
#'   schoolIds = c(1, 2, 3)
#' )
#'
#' # Query survey responses for particular classes
#' responses = cs_surveys_responses(
#'   id = id,
#'   classIds = c(1, 2, 3),
#'   verbose = TRUE
#' )
#'
#' @export
cs_surveys <- function(token = NULL, id = NA, cohortId = NA){

  url_use = paste0(cs_url(), 'surveys')
  if(!is.na(id)){
    url_use = paste0(url_use, '/', id)

  }
  if(!is.na(cohortId)){
    url_use = paste0(url_use, '/?cohortId=', cohortId)

  }

  get_query(url_use, token = check_token(token))

}

#' @rdname cs_surveys
#' @export
cs_surveys_responses <- function(token = NULL,
                                 id = NA,
                                 name = NA,
                                 respondentIds = '',
                                 teacherIds = '',
                                 schoolIds = '',
                                 classIds = '',
                                 output_type = 'wide',
                                 n = 0,
                                 verbose = F, ...){
  if(is.na(id) & is.na(name)) stop('Require id or name!')
  if(!output_type %in% c("original", "long", "wide")){
    stop("Invalid `output_type` value!")
  }
  if(is.na(id)){
    all_surveys = cs_surveys(token = token)
    id = all_surveys$id[match(name |> tolower(), all_surveys$name |> tolower())] |> as.numeric()
    if(is.na(id)) stop('`name` does not correspond to a survey in DOME!')
  }
  if(is.na(id)) stop('`id` not found in surveys list!')
  assert_is(id, 'numeric')

  url_use = paste0(cs_url(), 'surveys/',id,'/responses')
  url_use = paste0(url_use, '?respondentIds=', paste0(respondentIds, collapse = ','))
  url_use = paste0(url_use, '&teacherIds=', paste0(teacherIds, collapse = ','))
  url_use = paste0(url_use, '&schoolIds=', paste0(schoolIds, collapse = ','))
  url_use = paste0(url_use, '&classIds=', paste0(classIds, collapse = ','))


  raw = get_query(url_use, token = check_token(token), verbose = verbose,n=n, ...)
  if(output_type == 'original') return(raw)

  if(!'responses' %in% names(raw)){
    warning('Selected survey has no responses!')
    return(raw)
  }

  if(verbose) cli::cli_alert_info('Converting to long format')
  cleaned = raw |> convert_list_element_to_df(column_to_unnest = 'responses') |>
    tidyr::unnest(tidyselect::all_of('responses'), names_sep ='__', keep_empty  = T)
  if(output_type == 'long') return(cleaned)

  if(verbose) cli::cli_alert_info('Converting to wide format')

  cleaned |> survey_response_to_wide()


}

#' Query parent endpoints
#'
#' @description
#' Queries parent-related information from DOME.
#'
#' @inheritParams get_query
#' @param id Parent ID in DOME. If `NA` (default), all parents are pulled.
#' @param flatten Logical indicating whether to flatten nested data frames
#'   and list-columns. Defaults to `FALSE`.
#' @param ... Additional arguments passed to [get_query()], such as
#'   `verbose`, `pageSize` and `n`.
#'
#' @return A data frame containing the retrieved parent information,
#'   which may contain nested data frames and list-columns if
#'   `flatten = FALSE`.
#'
#' @details
#' Queries the `/api/Public/parents` and `/api/Public/parents/{id}`
#' endpoints.
#'
#' By default, the returned data frame retains the nested structure
#' of the data returned from the API. Setting `flatten = TRUE` removes
#' this nested structure using [flatten_df()], which may increase the
#' number of rows in the returned data frame.
#'
#' @seealso [get_query()], [flatten_df()], [cs_use_token()]
#'
#' @examplesIf FALSE
#' # The following examples assume an API token has been configured
#' # using cs_use_token().
#'
#' # Query all parents
#' parents = cs_parents()
#'
#' # Query a single parent
#' id = parents$id[1]
#' parent = cs_parents(id = id)
#'
#' # Query all parents and flatten the returned data
#' parents_flat = cs_parents(flatten = TRUE)
#'
#' # Query a single parent and flatten the returned data
#' parent_flat = cs_parents(id = id, flatten = TRUE)
#'
#' # Query a maximum of 100 parents with progress reporting
#' parents = cs_parents(n = 100, verbose = TRUE)
#'
#' @export
cs_parents <- function(token = NULL, id = NA, flatten = F, ...){

  url_use = paste0(cs_url(), 'parents')
  if(!is.na(id)){
    url_use = paste0(url_use, '/', id)
  }


  out = get_query(url_use, token = check_token(token),filter = '', ...)

  if(!flatten){
    return(out)
  }
  out |> flatten_df()

}
