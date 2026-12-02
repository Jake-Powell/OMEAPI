# Query parent endpoints

Queries parent-related information from DOME.

## Usage

``` r
cs_parents(token = NULL, id = NA, flatten = F, ...)
```

## Arguments

- token:

  API bearer token used for authentication.

- id:

  Parent ID in DOME. If `NA` (default), all parents are pulled.

- flatten:

  Logical indicating whether to flatten nested data frames and
  list-columns. Defaults to `FALSE`.

- ...:

  Additional arguments passed to
  [`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md),
  such as `verbose`, `pageSize` and `n`.

## Value

A data frame containing the retrieved parent information, which may
contain nested data frames and list-columns if `flatten = FALSE`.

## Details

Queries the `/api/Public/parents` and `/api/Public/parents/{id}`
endpoints.

By default, the returned data frame retains the nested structure of the
data returned from the API. Setting `flatten = TRUE` removes this nested
structure using
[`flatten_df()`](https://jake-powell.github.io/OMEAPI/reference/flatten_df.md),
which may increase the number of rows in the returned data frame.

## See also

[`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md),
[`flatten_df()`](https://jake-powell.github.io/OMEAPI/reference/flatten_df.md),
[`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md)

## Examples

``` r
if (FALSE) {
# The following examples assume an API token has been configured
# using cs_use_token().

# Query all parents
parents = cs_parents()

# Query a single parent
id = parents$id[1]
parent = cs_parents(id = id)

# Query all parents and flatten the returned data
parents_flat = cs_parents(flatten = TRUE)

# Query a single parent and flatten the returned data
parent_flat = cs_parents(id = id, flatten = TRUE)

# Query a maximum of 100 parents with progress reporting
parents = cs_parents(n = 100, verbose = TRUE)
}
```
