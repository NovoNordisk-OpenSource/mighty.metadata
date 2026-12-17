# Populate Predecessor Metadata

Populates column metadata from predecessor references. Columns with a
`method` in the format `domain.column` (e.g., `ADSL.USUBJID`) inherit
metadata from the referenced predecessor. Predecessors that are
themselves predecessors are resolved along the chain in one run, the
nearest predecessor wins per field, and circular references give an
error.

## Usage

``` r
populate_sparse(x, ...)
```

## Arguments

- x:

  A
  [mighty_study](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_study.md)
  or
  [mighty_domain](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_domain.md)
  object.

- ...:

  Additional arguments passed to methods.

## Value

A modified
[mighty_study](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_study.md)
or
[mighty_domain](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_domain.md)
with predecessor column metadata populated.

## Details

### Fields

- `origin`: kept if set, otherwise `"Predecessor"`.

- `method`: unchanged.

- `component`: kept if set, otherwise mapped as below. Never inherited.

- Other fields: inherited from the predecessor if not set, also when
  `component` is set.

### Components

The `component` is mapped from the predecessor `SOURCE.COLUMN`. Base
domains are the `domain` entries of `population.base` of the current
domain.

|                                    |                     |
|------------------------------------|---------------------|
| Condition                          | `component.id`      |
| Current domain                     | `mighty_col_mutate` |
| Only base domain, same column      | none                |
| Only base domain, column in domain | `mighty_col_mutate` |
| Only base domain, shared source    | `mighty_col_mutate` |
| Only base domain, other column     | `mighty_col_rename` |
| Any other domain                   | `mighty_col_echo`   |

The first matching row applies. `SOURCE` is the predecessor domain. A
source is shared when several columns in the current domain reference
the same `SOURCE.COLUMN`. With several base domains, references to them
are treated as any other domain.

`component.with` holds `domain` and `column` (the current domain and
column) and `source_column` (the predecessor column). For
`mighty_col_echo` it also holds `source_domain` and `by`, the keys of
the source domain: from the study domain if it is in the study,
otherwise from `external_data` in `_mighty.yml`. Missing keys give an
error.

No component is written if the study has no `@mighty` config.

## See also

[mighty_study](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_study.md),
[`populate_core()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/populate_core.md),
[`create_md_col()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md_col.md)

## Examples

``` r
study <- mighty_study(
  path = system.file("examples", package = "mighty.metadata")
)
study <- populate_sparse(study)
```
