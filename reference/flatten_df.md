# Flatten nested list-columns in a data frame

Recursively flattens a data frame containing nested list-columns by
converting list elements into data frames and unnesting them until no
list-columns remain.

## Usage

``` r
flatten_df(df)
```

## Arguments

- df:

  A data frame or tibble containing zero or more nested list-columns.

## Value

A flattened data frame or tibble containing no list-columns, provided
all nested elements can be successfully unnested.

## Details

The function identifies list-columns within the supplied data frame and
processes each using `convert_list_element_to_df()` and
[`tidyr::unnest()`](https://tidyr.tidyverse.org/reference/unnest.html).
This process is repeated until all nested list-columns have been
flattened.

Column names generated during unnesting are prefixed with the parent
column name, separated by a double underscore (`__`). Empty list
elements are retained, with missing values introduced where required.

Note that unnesting list-columns containing multiple rows may increase
the number of rows in the resulting data frame. Where multiple
list-columns are present, sequential unnesting may produce Cartesian
combinations of their elements.

## See also

[`tidyr::unnest()`](https://tidyr.tidyverse.org/reference/unnest.html)

## Examples

``` r
if (FALSE) {
df <- tibble::tibble(
  id = c(1, 2, 3),
  details = list(
    data.frame(name = "Alice", age = 25),
    data.frame(name = c("Bob", "Charlie"), age = c(30, 35)),
    data.frame()
  )
)

flatten_df(df)
}
```
