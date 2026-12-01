# Package index

## Study level metadata

Work with ADaM metadata for an entire study.

- [`mighty_study()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_study.md)
  : Mighty Study
- [`mighty_config()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_config.md)
  : Mighty Config
- [`study_config()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/study_config.md)
  : Study Config
- [`resolve_includes()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/resolve_includes.md)
  : Resolve conditional metadata items
- [`resolve_subsets()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/resolve_subsets.md)
  : Resolve row subsets
- [`resolve_components()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/resolve_components.md)
  : Resolve column components
- [`populate_core()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/populate_core.md)
  : Populate Core Variables
- [`populate_sparse()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/populate_sparse.md)
  : Populate Predecessor Metadata
- [`create_md_col()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md_col.md)
  : Create Metadata Column Table
- [`filter_domains()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/filter_domains.md)
  : Filter domains in a study

## Domain level metadata

Work with metadata for a single ADaM data set.

- [`mighty_domain()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty_domain.md)
  : Mighty Domain
- [`list_columns()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/columns.md)
  [`remove_columns()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/columns.md)
  [`add_column()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/columns.md)
  [`move_column()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/columns.md)
  [`select_column()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/columns.md)
  [`update_column()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/columns.md)
  : Update columns in your metadata
- [`list_rows()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/rows.md)
  [`remove_rows()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/rows.md)
  [`add_row()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/rows.md)
  [`move_row()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/rows.md)
  [`update_row()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/rows.md)
  [`select_row()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/rows.md)
  : Update rows in your metadata
- [`list_parameters()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/parameters.md)
  [`remove_parameters()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/parameters.md)
  [`add_parameter()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/parameters.md)
  [`move_parameter()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/parameters.md)
  [`update_parameter()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/parameters.md)
  [`select_parameter()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/parameters.md)
  : Update parameters in your metadata

## Metadata data sets

Flatten a study or a single data set into tabular metadata.

- [`create_md()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md.md)
  : Create All Metadata Data Sets
- [`create_md_table()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md_table.md)
  : Create Metadata Dataset Table
- [`create_md_col()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md_col.md)
  : Create Metadata Column Table
- [`create_md_param()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md_param.md)
  : Create Metadata Parameter Table
- [`create_md_values()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/create_md_values.md)
  : Create Metadata Value Table

## Metadata for define.xml

Manage study-level documents and codelists referenced from domain
metadata and used when generating define.xml.

- [`mighty_documents()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  [`list_documents()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  [`select_document()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  [`remove_documents()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  [`add_document()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  [`update_document()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  [`check_document_references()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/documents.md)
  : Mighty Documents
- [`mighty_codelists()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`list_codelists()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`select_codelist()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`add_codelist()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`remove_codelist()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`update_codelist()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`add_codelist_values()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`extend_codelist_values()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`restore_codelist_values()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`subset_codelist_values()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`remove_codelist_value()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`move_codelist_value()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`update_codelist_value()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  [`check_codelist_references()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/codelists.md)
  : Mighty Codelists

## Utilities

- [`write_config()`](https://novonordisk-opensource.github.io/mighty.metadata/reference/write_config.md)
  : Write a mighty object to YAML
- [`reexports`](https://novonordisk-opensource.github.io/mighty.metadata/reference/reexports.md)
  [`validate`](https://novonordisk-opensource.github.io/mighty.metadata/reference/reexports.md)
  : Objects exported from other packages
- [`mighty.metadata-options`](https://novonordisk-opensource.github.io/mighty.metadata/reference/mighty.metadata-options.md)
  : Options for mighty.metadata
