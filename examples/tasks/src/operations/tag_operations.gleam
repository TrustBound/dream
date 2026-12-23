//// Tag operations - Business logic for tag management
////
//// This module contains pure domain logic for tag operations.
//// It returns Result types with dream.Error.

import dream/http/error.{type Error}
import dream_postgres/pool.{type Connection}
import gleam/option.{None}
import gleam/result.{try, unwrap}
import models/tag/tag_model.{add_to_task, get_or_create, list, remove_from_task}
import models/task/task_model.{get}
import types/tag.{type Tag, TagData}
import types/task.{type Task}

/// Create a new tag and attach it to a task
///
/// Returns the newly created tag or an error.
///
/// ```gleam
/// import operations/tag_operations.{create_and_attach}
///
/// pub fn preview(database) {
///   create_and_attach(7, "work", database)
/// }
/// ```
pub fn create_and_attach(
  task_id: Int,
  tag_name: String,
  database: Connection,
) -> Result(Tag, Error) {
  let data = TagData(name: tag_name, color: None)

  use tag <- try(get_or_create(data, database))
  use _ <- try(add_to_task(task_id, tag.id, database))

  Ok(tag)
}

/// Add an existing tag to a task
///
/// ```gleam
/// import operations/tag_operations.{add_tag_to_task}
///
/// pub fn change_example(database) {
///   add_tag_to_task(7, 4, database)
/// }
/// ```
pub fn add_tag_to_task(
  task_id: Int,
  tag_id: Int,
  database: Connection,
) -> Result(Nil, Error) {
  add_to_task(task_id, tag_id, database)
}

/// Remove a tag from a task
///
/// ```gleam
/// import operations/tag_operations.{remove_tag_from_task}
///
/// pub fn change_example(database) {
///   remove_tag_from_task(7, 4, database)
/// }
/// ```
pub fn remove_tag_from_task(
  task_id: Int,
  tag_id: Int,
  database: Connection,
) -> Result(Nil, Error) {
  remove_from_task(task_id, tag_id, database)
}

/// Get all available tags
///
/// ```gleam
/// import operations/tag_operations.{find_all}
///
/// pub fn load_example(database) {
///   find_all(database)
/// }
/// ```
pub fn find_all(database: Connection) -> Result(List(Tag), Error) {
  list(database)
}

/// Get tags for a specific task
///
/// ```gleam
/// import operations/tag_operations.{get_tags_for_task}
///
/// pub fn load_example(database) {
///   get_tags_for_task(7, database)
/// }
/// ```
pub fn get_tags_for_task(
  task_id: Int,
  database: Connection,
) -> Result(List(Tag), Error) {
  tag_model.get_tags_for_task(task_id, database)
}

/// Get a task with its tags
///
/// Returns both the task and its associated tags in a single operation.
/// If getting tags fails, returns an empty list rather than failing the entire operation.
///
/// ```gleam
/// import operations/tag_operations.{get_task_with_tags}
///
/// pub fn load_example(database) {
///   get_task_with_tags(7, database)
/// }
/// ```
pub fn get_task_with_tags(
  task_id: Int,
  database: Connection,
) -> Result(#(Task, List(Tag)), Error) {
  use task <- try(get(task_id, database))

  let tags =
    tag_model.get_tags_for_task(task.id, database)
    |> unwrap([])

  Ok(#(task, tags))
}
