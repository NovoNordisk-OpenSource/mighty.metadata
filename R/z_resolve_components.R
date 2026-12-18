#' Resolve column components
#'
#' Fills the `origin` and `method` of columns with a `component` from the
#' `@origin` and `@method` tags of the component. The component is found in
#' the `repos` of `@mighty` and rendered with its `with` parameters.
#'
#' Only missing fields are filled. Values already set, by the user or by the
#' predecessor mapping in [populate_sparse()], are kept.
#'
#' If `@mighty` is `NULL`, the study is returned unchanged.
#'
#' @param x A [mighty_study] object.
#' @returns The input object with column `origin` and `method` filled from
#'   components.
#' @seealso [populate_sparse()]
#' @examplesIf interactive() && rlang::is_installed(c("gh", "remotes"))
#' study <- mighty_study(
#'   path = system.file("examples", package = "mighty.metadata")
#' )
#'
#' # Add a column created by a component, without origin and method
#' study$ADAE <- add_column(
#'   study$ADAE,
#'   id = "AETERM2",
#'   component = list(
#'     id = "mighty_col_mutate",
#'     with = list(
#'       domain = "ADAE",
#'       column = "AETERM2",
#'       source_column = "AETERM"
#'     )
#'   )
#' )
#'
#' # `origin` and `method` are filled from the component
#' study |>
#'   resolve_components() |>
#'   getElement("ADAE") |>
#'   select_column("AETERM2") |>
#'   str()
#'
#' @export
resolve_components <- S7::new_generic(
  name = "resolve_components",
  dispatch_args = "x",
  fun = function(x) S7::S7_dispatch()
)

#' @noRd
S7::method(resolve_components, mighty_study) <- function(x) {
  resolve_components_study(study = x)
}

#' @noRd
resolve_components_study <- function(study) {
  if (is.null(study@mighty)) {
    return(study)
  }

  repos <- mighty.component::mighty_repos(repos = study@mighty$repos)
  cache <- list(components = new.env(), rendered = new.env())

  S7::S7_data(study) <- lapply(
    X = study,
    FUN = resolve_components_domain,
    repos = repos,
    cache = cache
  )

  study
}

#' @noRd
resolve_components_domain <- function(domain, repos, cache) {
  ids <- which(vapply(
    X = domain$columns,
    FUN = \(x) {
      !is.null(x[["component"]]) &&
        (is.null(x[["origin"]]) || is.null(x[["method"]]))
    },
    FUN.VALUE = logical(1)
  ))

  if (!length(ids)) {
    return(domain)
  }

  domain$columns[ids] <- lapply(
    X = domain$columns[ids],
    FUN = \(x) {
      rendered <- render_column_component(
        column = x,
        domain = domain$id,
        repos = repos,
        cache = cache
      )
      if (is.null(x[["origin"]])) {
        x[["origin"]] <- rendered$origin
      }
      if (is.null(x[["method"]])) {
        x[["method"]] <- rendered$method
      }
      x
    }
  )

  validate(domain)
}

#' Helper function to get and render the component of a column. Each
#' component `id` is fetched once and each `id` + `with` is rendered once.
#' @noRd
render_column_component <- function(column, domain, repos, cache) {
  id <- column$component$id
  key <- rlang::hash(column$component)

  if (is.null(cache$rendered[[key]])) {
    if (is.null(cache$components[[id]])) {
      cache$components[[id]] <- rlang::try_fetch(
        mighty.component::get_component(component = id, repos = repos),
        error = \(cnd) {
          cli::cli_abort(
            "{.field {domain}.{column$id}}: Component {.code {id}} not
            found.",
            parent = cnd
          )
        }
      )
    }

    cache$rendered[[key]] <- rlang::try_fetch(
      do.call(
        what = cache$components[[id]]$render,
        args = as.list(column$component$with)
      ),
      error = \(cnd) {
        cli::cli_abort(
          "{.field {domain}.{column$id}}: Failed to render component
          {.code {id}}.",
          parent = cnd
        )
      }
    )
  }

  cache$rendered[[key]]
}
