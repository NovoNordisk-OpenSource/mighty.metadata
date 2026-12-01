# resolve_components() - errors

    Code
      resolve_components(study)
    Condition
      Error in `render_column_component()`:
      ! ADSL.FIXED: Component `missing_component` not found.
      Caused by error in `mighty.component::get_component()`:
      ! Component `missing_component` not found

---

    Code
      resolve_components(study)
    Condition
      Error in `render_column_component()`:
      ! ADSL.FIXED: Failed to render component `test_col_mutate`.
      Caused by error in `ms_render()`:
      ! Parameter names not matching component requirements:
      x `column` not specified
      x `source_column` not specified

