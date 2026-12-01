withr::local_options(mighty.component.verbosity_level = "quiet")

local_component_study <- function() {
  study <- test_path("test_study") |>
    mighty_study()
  study@mighty$repos <- test_path("components")
  study
}

test_that("resolve_components() - fills origin and method", {
  study <- local_component_study()

  study$ADAE <- study$ADAE |>
    add_column(
      id = "AETERM2",
      component = list(
        id = "test_col_mutate",
        with = list(
          domain = "ADAE",
          column = "AETERM2",
          source_column = "AETERM"
        )
      )
    )
  study$ADSL <- study$ADSL |>
    add_column(
      id = "FIXED",
      component = list(id = "test_col_assigned")
    )

  expect_idempotent(study, resolve_components)

  study <- resolve_components(study)

  study$ADAE |>
    select_column("AETERM2") |>
    expect_equal(
      list(
        id = "AETERM2",
        component = list(
          id = "test_col_mutate",
          with = list(
            domain = "ADAE",
            column = "AETERM2",
            source_column = "AETERM"
          )
        ),
        origin = "Derived",
        method = "Copy of ADAE.AETERM"
      )
    )

  study$ADSL |>
    select_column("FIXED") |>
    expect_equal(
      list(
        id = "FIXED",
        component = list(id = "test_col_assigned"),
        origin = "Assigned",
        method = "Set to 1"
      )
    )
})

test_that("resolve_components() - user-set origin and method win", {
  study <- local_component_study()

  study$ADSL <- study$ADSL |>
    add_column(
      id = "FIXED",
      origin = "Protocol",
      component = list(id = "test_col_assigned")
    ) |>
    add_column(
      id = "FIXED2",
      method = "User method",
      component = list(id = "test_col_assigned")
    ) |>
    add_column(
      id = "FIXED3",
      origin = "Protocol",
      method = "User method",
      component = list(id = "missing_component")
    )

  study <- resolve_components(study)

  study$ADSL |>
    select_column("FIXED") |>
    expect_equal(
      list(
        id = "FIXED",
        origin = "Protocol",
        component = list(id = "test_col_assigned"),
        method = "Set to 1"
      )
    )

  study$ADSL |>
    select_column("FIXED2") |>
    expect_equal(
      list(
        id = "FIXED2",
        method = "User method",
        component = list(id = "test_col_assigned"),
        origin = "Assigned"
      )
    )

  study$ADSL |>
    select_column("FIXED3") |>
    expect_equal(
      list(
        id = "FIXED3",
        origin = "Protocol",
        method = "User method",
        component = list(id = "missing_component")
      )
    )
})

test_that("resolve_components() - populate_sparse() values win", {
  study <- local_component_study() |>
    populate_sparse()

  study$ADVS |>
    select_column("PARAMCD") |>
    getElement("component") |>
    expect_type("list")

  study |>
    resolve_components() |>
    expect_identical(study)
})

test_that("resolve_components() - no change without @mighty", {
  study <- local_component_study()
  study@mighty <- NULL

  study$ADSL <- study$ADSL |>
    add_column(
      id = "FIXED",
      component = list(id = "missing_component")
    )

  study |>
    resolve_components() |>
    expect_identical(study)
})

test_that("resolve_components() - rows and parameters unchanged", {
  study <- local_component_study()

  study$ADVS <- study$ADVS |>
    add_row(
      id = "NEW_ROW",
      component = list(id = "missing_component")
    ) |>
    update_parameter(
      id = "BMI",
      component = list(id = "missing_component")
    )

  study |>
    resolve_components() |>
    expect_identical(study)
})

test_that("resolve_components() - errors", {
  study <- local_component_study()

  study$ADSL <- study$ADSL |>
    add_column(
      id = "FIXED",
      component = list(id = "missing_component")
    )

  expect_snapshot(resolve_components(study), error = TRUE)

  study$ADSL <- study$ADSL |>
    update_column(
      id = "FIXED",
      component = list(
        id = "test_col_mutate",
        with = list(domain = "ADSL")
      )
    )

  expect_snapshot(resolve_components(study), error = TRUE)
})

test_that("resolve_components() - fetches and renders each component once", {
  study <- local_component_study()

  with_a <- list(domain = "ADSL", column = "A", source_column = "AGE")
  with_b <- list(domain = "ADSL", column = "B", source_column = "AGE")

  component_a <- list(id = "test_col_mutate", with = with_a)
  component_b <- list(id = "test_col_mutate", with = with_b)

  study$ADSL <- study$ADSL |>
    add_column(id = "A", component = component_a) |>
    add_column(id = "B", component = component_b)
  study$ADAE <- study$ADAE |>
    add_column(id = "A", component = component_a)

  get_component <- mighty.component::get_component
  calls <- new.env()
  calls$get <- 0L
  calls$render <- 0L

  local_mocked_bindings(
    get_component = function(component, repos) {
      calls$get <- calls$get + 1L
      x <- get_component(component = component, repos = repos)
      list(
        render = function(...) {
          calls$render <- calls$render + 1L
          x$render(...)
        }
      )
    },
    .package = "mighty.component"
  )

  study <- resolve_components(study)

  expect_equal(calls$get, 1L)
  expect_equal(calls$render, 2L)

  study$ADAE |>
    select_column("A") |>
    getElement("method") |>
    expect_equal("Copy of ADSL.AGE")
})
