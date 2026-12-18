//// Project model - data access layer

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/pool.{type Connection}
import gleam/float
import gleam/int
import gleam/list
import gleam/option
import gleam/time/timestamp
import models/project/sql
import types/project.{type Project, type ProjectData, Project}

/// Get a single project by ID
pub fn get(db: Connection, project_id: Int) -> Result(Project, Error) {
  case sql.get_project(db, project_id) {
    Ok(row) -> Ok(row_to_project(row))
    Error(dream_errors.NotFound(..)) -> Error(NotFound("Project not found"))
    Error(_) -> Error(InternalServerError("Database error"))
  }
}

/// List all projects
pub fn list(db: Connection) -> Result(List(Project), Error) {
  case sql.list_projects(db) {
    Ok(rows) -> Ok(list.map(rows, list_row_to_project))
    Error(_) -> Error(InternalServerError("Database error"))
  }
}

/// Create a new project
pub fn create(db: Connection, data: ProjectData) -> Result(Project, Error) {
  let description = option.unwrap(data.description, "")
  let color = option.unwrap(data.color, "")

  case
    sql.create_project(
      db,
      data.name,
      option.Some(description),
      option.Some(color),
    )
  {
    Ok(row) -> Ok(create_row_to_project(row))
    Error(_) -> Error(InternalServerError("Database error"))
  }
}

/// Delete a project
pub fn delete(db: Connection, project_id: Int) -> Result(Nil, Error) {
  case sql.delete_project(db, project_id) {
    Ok(_) -> Ok(Nil)
    Error(_) -> Error(InternalServerError("Database error"))
  }
}

// Convert a row of the generated module to the domain type
fn row_to_project(row: sql.GetProjectRow) -> Project {
  Project(
    id: row.id,
    name: row.name,
    description: row.description,
    color: row.color,
    created_at: timestamp_to_string(row.created_at),
  )
}

fn list_row_to_project(row: sql.ListProjectsRow) -> Project {
  Project(
    id: row.id,
    name: row.name,
    description: row.description,
    color: row.color,
    created_at: timestamp_to_string(row.created_at),
  )
}

fn create_row_to_project(row: sql.CreateProjectRow) -> Project {
  Project(
    id: row.id,
    name: row.name,
    description: row.description,
    color: row.color,
    created_at: timestamp_to_string(row.created_at),
  )
}

fn timestamp_to_string(ts: timestamp.Timestamp) -> String {
  let unix_float = timestamp.to_unix_seconds(ts)
  let unix_int = float.truncate(unix_float)
  int.to_string(unix_int)
}
