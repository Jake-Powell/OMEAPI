# Query survey endpoints

Functions to query survey-related information and survey responses from
DOME.

## Usage

``` r
cs_surveys(token = NULL, id = NA, cohortId = NA)

cs_surveys_responses(
  token = NULL,
  id = NA,
  name = NA,
  respondentIds = "",
  teacherIds = "",
  schoolIds = "",
  classIds = "",
  output_type = "wide",
  n = 0,
  verbose = F,
  ...
)
```

## Arguments

- token:

  API bearer token used for authentication.

- id:

  Survey ID in DOME. If `NA`, all surveys are pulled when using
  `cs_surveys()`.

- cohortId:

  Cohort ID in DOME. If `NA`, no cohort filter is applied.

- name:

  Survey name in DOME (case-insensitive). Used to identify the survey if
  `id` is not supplied.

- respondentIds:

  Vector of respondent IDs to filter responses by.

- teacherIds:

  Vector of teacher IDs to filter responses by.

- schoolIds:

  Vector of school IDs to filter responses by.

- classIds:

  Vector of class IDs to filter responses by.

- output_type:

  Format of the returned survey responses. Accepted values are
  `"original"`, `"long"` and `"wide"` (default).

- n:

  Non-negative integer specifying the maximum number of records to
  retrieve. Defaults to `0`, which retrieves all available records.

- verbose:

  Logical indicating whether to display a progress bar. Defaults to
  `FALSE`.

- ...:

  Additional arguments passed to
  [`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md),
  such as `pageSize`.

## Value

A data frame containing the retrieved survey information or survey
responses.

## Details

`cs_surveys()` queries the `/api/Public/surveys` and
`/api/Public/surveys/{id}` endpoints. Surveys can also be filtered by
cohort using the `cohortId` parameter.

`cs_surveys_responses()` queries the
`/api/Public/surveys/{id}/responses` endpoint. Either the survey `id` or
`name` must be supplied. If both are supplied, `id` takes precedence.

Survey responses can be filtered by respondent, teacher, school and/or
class IDs. Multiple IDs can be supplied as a vector. By default, no
filters are applied.

Survey responses can be returned in three formats by setting
`output_type`:

- `"original"`: Retains the original nested structure of the data
  returned from the API.

- `"long"`: Unnests survey responses such that each row represents a
  response to an individual question.

- `"wide"`: Converts survey responses such that each row represents a
  respondent and each question is a separate column.

If the selected survey has no responses, the original data frame is
returned, with a warning if long or wide format was requested.

## See also

[`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md),
[`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md)

## Examples

``` r
if (FALSE) {
# The following examples assume an API token has been configured
# using cs_use_token().

# Query all surveys
surveys = cs_surveys()

# Query a single survey
id = surveys$id[1]
survey = cs_surveys(id = id)

# Query surveys associated with a particular cohort
surveys = cs_surveys(cohortId = 1)

# Query survey responses using the survey ID
responses = cs_surveys_responses(id = id)

# Query survey responses using the survey name
responses = cs_surveys_responses(name = "Example Survey")

# Query survey responses in their original nested format
responses_original = cs_surveys_responses(
  id = id,
  output_type = "original"
)

# Query survey responses in long format
responses_long = cs_surveys_responses(
  id = id,
  output_type = "long"
)

# Query survey responses for particular schools
responses = cs_surveys_responses(
  id = id,
  schoolIds = c(1, 2, 3)
)

# Query survey responses for particular classes
responses = cs_surveys_responses(
  id = id,
  classIds = c(1, 2, 3),
  verbose = TRUE
)
}
```
