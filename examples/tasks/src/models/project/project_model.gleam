//// Project model - data access layer

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors.{get_kind_name}
import dream_postgres/pool.{type Connection}
import gleam/float.{truncate}
import gleam/int.{to_string}
import gleam/io.{println_error}
import gleam/list
import gleam/option.{Some, unwrap}
import gleam/time/timestamp.{type Timestamp, to_unix_seconds}
import models/project/sql.{
  type CreateProjectRow, type GetProjectRow, type ListProjectsRow,
  create_project, delete_project, find_projects, get_project,
}
import types/project.{type Project, type ProjectData, Project}

/// Get a single project by ID
///
/// ```gleam
/// import models/project/project_model.{get}
///
/// pub fn load_example(database) {
///   get(3, database)
/// }
/// ```
pub fn get(project_id: Int, database: Connection) -> Result(Project, Error) {
  case get_project(project_id, database) {
    Ok(row) -> Ok(row_to_project(row))
    Error(dream_errors.NotFound(..)) -> Error(NotFound("Project not found"))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// List all projects
///
/// ```gleam
/// import models/project/project_model.{list}
///
/// pub fn load_example(database) {
///   list(database)
/// }
/// ```
pub fn list(database: Connection) -> Result(List(Project), Error) {
  case find_projects(database) {
    Ok(rows) -> Ok(list.map(rows, list_row_to_project))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Create a new project
///
/// ```gleam
/// import models/project/project_model.{create}
///
/// pub fn preview(data, database) {
///   create(data, database)
/// }
/// ```
pub fn create(
  data: ProjectData,
  database: Connection,
) -> Result(Project, Error) {
  let description = unwrap(data.description, "")
  let color = unwrap(data.color, "")

  case create_project(data.name, Some(description), Some(color), database) {
    Ok(row) -> Ok(create_row_to_project(row))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Delete a project
///
/// ```gleam
/// import models/project/project_model.{delete}
///
/// pub fn change_example(database) {
///   delete(3, database)
/// }
/// ```
pub fn delete(project_id: Int, database: Connection) -> Result(Nil, Error) {
  case delete_project(project_id, database) {
    Ok(_) -> Ok(Nil)
    Error(reason) -> Error(handle_database_error(reason))
  }
}

// Convert a row of the generated module to the domain type
fn row_to_project(row: GetProjectRow) -> Project {
  Project(
    id: row.id,
    name: row.name,
    description: row.description,
    color: row.color,
    created_at: timestamp_to_string(row.created_at),
  )
}

fn list_row_to_project(row: ListProjectsRow) -> Project {
  Project(
    id: row.id,
    name: row.name,
    description: row.description,
    color: row.color,
    created_at: timestamp_to_string(row.created_at),
  )
}

fn create_row_to_project(row: CreateProjectRow) -> Project {
  Project(
    id: row.id,
    name: row.name,
    description: row.description,
    color: row.color,
    created_at: timestamp_to_string(row.created_at),
  )
}

fn timestamp_to_string(ts: Timestamp) -> String {
  let unix_float = to_unix_seconds(ts)
  let unix_int = truncate(unix_float)
  to_string(unix_int)
}

// Log only the category. SQL values and connection details stay private.
fn handle_database_error(reason: dream_errors.Error(cause)) -> Error {
  println_error("Database operation failed. " <> get_kind_name(reason))
  InternalServerError("Database error")
}
