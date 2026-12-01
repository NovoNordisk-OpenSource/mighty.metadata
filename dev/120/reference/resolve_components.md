# Resolve column components

Fills the `origin` and `method` of columns with a `component` from the
`@origin` and `@method` tags of the component. The component is found in
the `repos` of `@mighty` and rendered with its `with` parameters.

## Usage

``` r
resolve_components(x)
```

## Arguments

- x:

  A
  [mighty_study](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_study.md)
  object.

## Value

The input object with column `origin` and `method` filled from
components.

## Details

Only missing fields are filled. Values already set, by the user or by
the predecessor mapping in
[`populate_sparse()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/populate_sparse.md),
are kept.

If `@mighty` is `NULL`, the study is returned unchanged.

## See also

[`populate_sparse()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/populate_sparse.md)

## Examples

``` r
if (FALSE) { # interactive() && rlang::is_installed(c("gh", "remotes"))
study <- mighty_study(
  path = system.file("examples", package = "mighty.metadata")
)

# Add a column created by a component, without origin and method
study$ADAE <- add_column(
  study$ADAE,
  id = "AETERM2",
  component = list(
    id = "mighty_col_mutate",
    with = list(
      domain = "ADAE",
      column = "AETERM2",
      source_column = "AETERM"
    )
  )
)

# `origin` and `method` are filled from the component
study |>
  resolve_components() |>
  getElement("ADAE") |>
  select_column("AETERM2") |>
  str()
}
```
