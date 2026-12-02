# Query school endpoints

Queries school-related information from DOME, with options to include
associated classes, students and teachers.

## Usage

``` r
cs_schools(token = NULL, id = NA, include = NA, flatten = F, ...)
```

## Arguments

- token:

  API bearer token used for authentication.

- id:

  School ID in DOME. If `NA` (default), all schools are queried.

- include:

  Character vector specifying related objects to include. Accepted
  values are `"class"`, `"student"` and `"teacher"`.

- flatten:

  Logical indicating whether to flatten nested data frames and
  list-columns. Defaults to `FALSE`.

- ...:

  Additional arguments passed to
  [`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md),
  such as `verbose`, `pageSize` and `n`.

## Value

A data frame containing the retrieved school information

## Details

Queries the `/api/Public/schools` and `/api/Public/schools/{id}`
endpoints.

Schools are structured such that classes are nested within schools, and
students and teachers are nested within classes. Therefore, to include
`"student"` and/or `"teacher"`, `"class"` must also be specified in the
`include` parameter.

By default, the returned data frame retains this nested structure.
Setting `flatten = TRUE` removes the nested structure using
[`flatten_df()`](https://jake-powell.github.io/OMEAPI/reference/flatten_df.md).
This may increase the number of rows and produce multiple
student-teacher combinations within each class.

## See also

[`get_query()`](https://jake-powell.github.io/OMEAPI/reference/get_query.md),
[`flatten_df()`](https://jake-powell.github.io/OMEAPI/reference/flatten_df.md),
[`cs_use_token()`](https://jake-powell.github.io/OMEAPI/reference/cs_use_token.md)

## Examples

``` r
if (FALSE) {
# The following will work is API token is setup via cs_use_token().

# Query all schools.
schools = cs_schools()

# Query schools with all include options.
schools_with_details = cs_schools(include = c('class', 'student', 'teacher'))

# Query schools with only student include option
# (note that without class this is the same as including no options).
schools_with_details = cs_schools(include = c('student'))

# Query a single school
id = schools[[1]][1]
school = cs_schools(id = id,  include = c('class', 'student', 'teacher'))

# Query a single school where we flattern the student/teacher information.
school_flat = cs_schools(id = id,
  include = c('class', 'student', 'teacher'),
   flatten = T)
}
```
