//// Naming: `{noun}_{property}` reads one property of a single item. The
//// error types of dream_postgres and dream_migrate are stood in below, so
//// the test needs no database.

import gleam/option.{type Option, None, Some}

pub fn error_facts(
  error: PostgresError,
  migrate_error: MigrateError,
) -> #(Option(String), Option(String), Option(String), Option(Int)) {
  let constraint = constraint_name(error)
  let state = sql_state(error)
  let path = migration_path(migrate_error)
  let line = line_number(migrate_error)
  #(constraint, state, path, line)
}

pub type PostgresError {
  PostgresError(constraint: Option(String), code: Option(String))
}

pub type MigrateError {
  MigrateError(path: Option(String), line: Option(Int))
}

pub fn constraint_name(error: PostgresError) -> Option(String) {
  error.constraint
}

pub fn sql_state(error: PostgresError) -> Option(String) {
  error.code
}

pub fn migration_path(error: MigrateError) -> Option(String) {
  error.path
}

pub fn line_number(error: MigrateError) -> Option(Int) {
  case error.line {
    Some(line) -> Some(line)
    None -> None
  }
}
