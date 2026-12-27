//// Tag model - data access layer

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors.{get_kind_name}
import dream_postgres/pool.{type Connection}
import gleam/io.{println_error}
import gleam/list
import gleam/option.{Some, unwrap}
import models/tag/sql.{
  type GetOrCreateTagRow, type GetTagsForTaskRow, type ListTagsRow,
  add_tag_to_task, find_tags, get_or_create_tag, remove_tag_from_task,
}
import types/tag.{type Tag, type TagData, Tag}

/// List all tags
///
/// ```gleam
/// import models/tag/tag_model.{list}
///
/// pub fn load_example(database) {
///   list(database)
/// }
/// ```
pub fn list(database: Connection) -> Result(List(Tag), Error) {
  case find_tags(database) {
    Ok(rows) -> Ok(list.map(rows, row_to_tag))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Get or create a tag by name
///
/// ```gleam
/// import models/tag/tag_model.{get_or_create}
///
/// pub fn load_example(data, database) {
///   get_or_create(data, database)
/// }
/// ```
pub fn get_or_create(
  data: TagData,
  database: Connection,
) -> Result(Tag, Error) {
  let color = unwrap(data.color, "")
  case get_or_create_tag(data.name, Some(color), database) {
    Ok(row) -> Ok(get_or_create_row_to_tag(row))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Get all tags for a specific task
///
/// ```gleam
/// import models/tag/tag_model.{get_tags_for_task}
///
/// pub fn load_example(database) {
///   get_tags_for_task(7, database)
/// }
/// ```
pub fn get_tags_for_task(
  task_id: Int,
  database: Connection,
) -> Result(List(Tag), Error) {
  case sql.get_tags_for_task(task_id, database) {
    Ok(rows) -> Ok(list.map(rows, get_tags_for_task_row_to_tag))
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Add a tag to a task
///
/// ```gleam
/// import models/tag/tag_model.{add_to_task}
///
/// pub fn change_example(database) {
///   add_to_task(7, 4, database)
/// }
/// ```
pub fn add_to_task(
  task_id: Int,
  tag_id: Int,
  database: Connection,
) -> Result(Nil, Error) {
  case add_tag_to_task(task_id, tag_id, database) {
    Ok(_) -> Ok(Nil)
    Error(reason) -> Error(handle_database_error(reason))
  }
}

/// Remove a tag from a task
///
/// ```gleam
/// import models/tag/tag_model.{remove_from_task}
///
/// pub fn change_example(database) {
///   remove_from_task(7, 4, database)
/// }
/// ```
pub fn remove_from_task(
  task_id: Int,
  tag_id: Int,
  database: Connection,
) -> Result(Nil, Error) {
  // Check if the relationship exists first
  case sql.get_tags_for_task(task_id, database) {
    Ok(rows) -> {
      let tag_ids = list.map(rows, fn(row) { row.id })
      remove_existing_tag(tag_ids, tag_id, task_id, database)
    }
    Error(reason) -> Error(handle_database_error(reason))
  }
}

// Convert a row of the generated module to the domain type
fn row_to_tag(row: ListTagsRow) -> Tag {
  Tag(id: row.id, name: row.name, color: row.color)
}

fn get_or_create_row_to_tag(row: GetOrCreateTagRow) -> Tag {
  Tag(id: row.id, name: row.name, color: row.color)
}

fn get_tags_for_task_row_to_tag(row: GetTagsForTaskRow) -> Tag {
  Tag(id: row.id, name: row.name, color: row.color)
}

fn remove_association(task_id: Int, tag_id: Int, database: Connection) {
  case remove_tag_from_task(task_id, tag_id, database) {
    Ok(_) -> Ok(Nil)
    Error(reason) -> Error(handle_database_error(reason))
  }
}

// Log only the category. SQL values and connection details stay private.
fn handle_database_error(reason: dream_errors.Error(cause)) -> Error {
  println_error("Database operation failed. " <> get_kind_name(reason))
  InternalServerError("Database error")
}

fn remove_existing_tag(
  tag_ids,
  tag_id: Int,
  task_id: Int,
  database: Connection,
) {
  case list.contains(tag_ids, tag_id) {
    True -> {
      remove_association(task_id, tag_id, database)
    }
    False -> Error(NotFound("Tag not found on task"))
  }
}
