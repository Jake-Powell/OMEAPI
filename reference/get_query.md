# Query an API endpoint with automatic pagination

Queries an API endpoint using bearer token authentication, automatically
retrieving and combining paginated responses into a single data frame.

## Usage

``` r
get_query(
  url_path,
  filter = "",
  token = "",
  verbose = FALSE,
  pageSize = 1000,
  n = 0
)
```

## Arguments

- url_path:

  Character string specifying the API endpoint URL.

- filter:

  Additional query parameters to append to the URL, prefixed with `&`.
  Defaults to an empty string.

- token:

  API bearer token used for authentication.

- verbose:

  Logical indicating whether to display a progress bar. Defaults to
  `FALSE`.

- pageSize:

  Positive integer specifying the maximum number of records requested
  per page. Defaults to `1000`.

- n:

  Non-negative integer specifying the maximum number of records to
  retrieve. Defaults to `0`, which retrieves all available records.

## Value

A data frame containing the retrieved API records.

## Details

The function handles pagination automatically using the `pageNumber`,
`pageSize` and `hasNextPage` API parameters and response fields. JSON
responses are parsed and flattened where possible, with records from
individual pages combined into a single data frame.

If `n` is greater than zero, the page size is limited to the smaller of
`pageSize` and `n` and remains consistent across all requests. Any
excess records retrieved from the final page are removed.

## Examples

``` r
if (FALSE) {
# Retrieve all available records
get_query(
  url_path = "https://api.example.com/students",
  token = "API_TOKEN"
)
}
```
