#' Populate Predecessor Metadata
#'
#' @description
#' Populates column metadata from predecessor references. Columns with a
#' `method` in the format `domain.column` (e.g., `ADSL.USUBJID`) inherit
#' metadata from the referenced predecessor. Predecessors that are themselves
#' predecessors are resolved along the chain in one run, the nearest
#' predecessor wins per field, and circular references give an error.
#'
#' @details
#' ## Fields
#'
#' - `origin`: kept if set, otherwise `"Predecessor"`.
#' - `method`: unchanged.
#' - `component`: kept if set, otherwise mapped as below. Never inherited.
#' - Other fields: inherited from the predecessor if not set, also when
#'   `component` is set.
#'
#' ## Components
#'
#' The `component` is mapped from the predecessor `SOURCE.COLUMN`. Base
#' domains are the `domain` entries of `population.base` of the current
#' domain.
#'
#' | Condition                          | `component.id`      |
#' |------------------------------------|---------------------|
#' | Current domain                     | `mighty_col_mutate` |
#' | Only base domain, same column      | none                |
#' | Only base domain, column in domain | `mighty_col_mutate` |
#' | Only base domain, shared source    | `mighty_col_mutate` |
#' | Only base domain, other column     | `mighty_col_rename` |
#' | Any other domain                   | `mighty_col_echo`   |
#'
#' The first matching row applies. `SOURCE` is the predecessor domain. A
#' source is shared when several columns in the current domain reference
#' the same `SOURCE.COLUMN`. With several base domains, references to them
#' are treated as any other domain.
#'
#' `component.with` holds `domain` and `column` (the current domain and
#' column) and `source_column` (the predecessor column). For
#' `mighty_col_echo` it also holds `source_domain` and `by`, the keys of the
#' source domain: from the study domain if it is in the study, otherwise from
#' `external_data` in `_mighty.yml`. Missing keys give an error.
#'
#' No component is written if the study has no `@mighty` config.
#'
#' @param x A [mighty_study] or [mighty_domain] object.
#' @param ... Additional arguments passed to methods.
#'
#' @return A modified [mighty_study] or [mighty_domain] with predecessor
#'   column metadata populated.
#'
#' @seealso [mighty_study], [populate_core()], [create_md_col()]
#'
#' @examples
#' study <- mighty_study(
#'   path = system.file("examples", package = "mighty.metadata")
#' )
#' study <- populate_sparse(study)
#'
#' @export
populate_sparse <- S7::new_generic(
  name = "populate_sparse",
  dispatch_args = "x"
)

#' @noRd
S7::method(populate_sparse, mighty_study) <- function(x) {
  populate_sparse_study(study = x)
}

#' @noRd
S7::method(populate_sparse, mighty_domain) <- function(x, study) {
  populate_sparse_domain(domain = x, study = study)
}

#' @noRd
populate_sparse_study <- function(study) {
  study[] <- lapply(
    X = study,
    FUN = populate_sparse_domain,
    study = study
  )

  study
}

#' @noRd
populate_sparse_domain <- function(domain, study) {
  predecessors <- list_predecessors(domain)
  if (!length(predecessors)) {
    return(domain)
  }

  methods <- lapply(domain$columns, \(x) x[["method"]]) |>
    unlist()
  shared_methods <- methods[duplicated(methods)]

  S7::valid_eventually(domain, \(domain) {
    Reduce(
      f = \(init, x) {
        update_predecessor(
          x = init,
          id = x,
          study = study,
          shared_methods = shared_methods
        )
      },
      x = predecessors,
      init = domain
    )
  })
}

#' Helper function to updated a single column list entry with its predecessor information.
#' For consistency it does not change the properties in `discard`.
#' @noRd
update_predecessor <- function(
  x,
  id,
  study,
  shared_methods,
  discard = predecessor_discard
) {
  column <- select_column(x = x, id = id)

  pred <- resolve_predecessor(
    column = column,
    study = study,
    path = paste(x$id, id, sep = "."),
    discard = discard
  )

  updated_values <- names(pred) |>
    setdiff(y = discard) |>
    setdiff(y = names(column))

  updates <- pred[updated_values]
  if (is.null(column[["origin"]])) {
    updates[["origin"]] <- "Predecessor"
  }
  if (is.null(column[["component"]])) {
    updates[["component"]] <- predecessor_component(
      column = column,
      domain = x,
      study = study,
      shared_methods = shared_methods
    )
  }

  do.call(
    what = update_column,
    args = c(
      x = list(x),
      id = list(id),
      updates
    )
  )
}

#' Helper function to map a predecessor column to a mighty component.
#' Returns `NULL` when no component applies: no `@mighty` config, or the
#' column is taken as is from the only base domain.
#' @noRd
predecessor_component <- function(column, domain, study, shared_methods) {
  if (is.null(study@mighty)) {
    return(NULL)
  }

  pred <- parse_predecessor(
    method = column$method,
    study_domains = names(study)
  )

  base_domains <- domain$population$base |>
    lapply(FUN = \(x) x[["domain"]]) |>
    unlist()
  single_base <- length(base_domains) == 1L && pred$domain %in% base_domains

  if (single_base && pred$column == column$id) {
    return(NULL)
  }

  if (pred$domain == domain$id || single_base) {
    shared <- column$method %in% shared_methods
    id <- if (shared || pred$column %in% list_ids(domain$columns)) {
      "mighty_col_mutate"
    } else {
      "mighty_col_rename"
    }
    with <- list(
      domain = domain$id,
      column = column$id,
      source_column = pred$column
    )
    return(list(id = id, with = with))
  }

  with <- list(
    domain = domain$id,
    column = column$id,
    source_domain = pred$domain,
    source_column = pred$column,
    by = predecessor_keys(
      domain = pred$domain,
      study = study,
      path = paste(domain$id, column$id, sep = ".")
    )
  )

  list(id = "mighty_col_echo", with = with)
}

#' Helper function to get the keys of a predecessor domain, either from the
#' study or from `external_data` in `_mighty.yml`.
#' @noRd
predecessor_keys <- function(domain, study, path) {
  if (domain %in% names(study)) {
    keys <- study[[domain]]$keys
  } else {
    external <- study@mighty$external_data
    keys <- lapply(
      X = external[list_ids(external) %in% domain],
      FUN = \(x) x[["keys"]]
    )
  }

  keys <- as.character(unlist(keys))

  if (!length(keys)) {
    chain <- format_chain(path) # nolint: object_usage_linter. Used in cli glue.
    cli::cli_abort(c(
      "{chain}: No keys found for predecessor domain {.code {domain}}.",
      "i" = "Add {.code {domain}} with its keys to {.field external_data} in
      {.file _mighty.yml}."
    ))
  }

  keys
}

#' Helper function to resolve the metadata of a predecessor, following
#' predecessors of the predecessor. The nearest predecessor wins per field.
#' `path` holds the visited `domain.column` references to detect cycles.
#' @noRd
resolve_predecessor <- function(column, study, path, discard) {
  chain <- format_chain(path) # nolint: object_usage_linter. Used in cli glue.
  predecessor_pattern <- "^[a-zA-Z0-9]+\\.[a-zA-Z0-9]+$"
  if (!isTRUE(grepl(pattern = predecessor_pattern, x = column$method))) {
    cli::cli_abort(
      "{chain}: Non standard predecessor method {.code {column$method}}.
      Must be in the {.code {{domain}}.{{column}}} format."
    )
  }

  if (column$method %in% path) {
    cycle <- c(path[match(column$method, path):length(path)], column$method)
    cycle <- format_chain(cycle)
    cli::cli_abort("Circular predecessor reference: {cycle}")
  }

  parsed <- parse_predecessor(
    method = column$method,
    study_domains = names(study)
  )
  pred_table <- parsed$domain
  pred_column <- parsed$column

  if (!pred_table %in% names(study)) {
    zephyr::msg_debug(
      "{chain}: Predecessor domain {.code {pred_table}} not found in study"
    )
    return(list())
  }

  if (!pred_column %in% list_columns(x = study[[pred_table]])) {
    cli::cli_abort(
      "{chain}: Predecessor {.code {column$method}} not found in study"
    )
  }

  pred <- study[[pred_table]] |>
    select_column(id = pred_column)

  if (!is_predecessor(pred)) {
    return(pred)
  }

  ancestor <- resolve_predecessor(
    column = pred,
    study = study,
    path = c(path, column$method),
    discard = discard
  )

  c(pred, ancestor[setdiff(names(ancestor), c(discard, names(pred)))])
}

#' Helper function to format a chain of `domain.column` references.
#' @noRd
format_chain <- function(x) paste0("`", x, "`", collapse = " -> ")
