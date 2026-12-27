//// Task operations - Business logic for task management
////
//// This module contains pure domain logic for task operations.
//// It returns Result types with dream.Error.

import dream/http/error.{type Error}
import dream_postgres/pool.{type Connection}
import gleam/result.{try, unwrap}
import models/tag/tag_model.{get_tags_for_task}
import models/task/task_model.{create, delete, get, list, set_completed, update}
import types/tag.{type Tag}
import types/task.{type Task, type TaskData}

/// Create a new task
///
/// ```gleam
/// import operations/task_operations.{create_task}
///
/// pub fn preview(data, database) {
///   create_task(data, database)
/// }
/// ```
pub fn create_task(
  data: TaskData,
  database: Connection,
) -> Result(Task, Error) {
  create(data, database)
}

/// Update an existing task
///
/// ```gleam
/// import operations/task_operations.{set_task}
///
/// pub fn change_example(data, database) {
///   set_task(7, data, database)
/// }
/// ```
pub fn set_task(
  task_id: Int,
  data: TaskData,
  database: Connection,
) -> Result(Task, Error) {
  update(task_id, data, database)
}

/// Get a task by ID
///
/// ```gleam
/// import operations/task_operations.{get_task}
///
/// pub fn load_example(database) {
///   get_task(7, database)
/// }
/// ```
pub fn get_task(task_id: Int, database: Connection) -> Result(Task, Error) {
  get(task_id, database)
}

/// Get a task with its tags
///
/// ```gleam
/// import operations/task_operations.{get_task_with_tags}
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
    get_tags_for_task(task.id, database)
    |> unwrap([])

  Ok(#(task, tags))
}

/// List all tasks
///
/// ```gleam
/// import operations/task_operations.{find_tasks}
///
/// pub fn load_example(database) {
///   find_tasks(database)
/// }
/// ```
pub fn find_tasks(database: Connection) -> Result(List(Task), Error) {
  list(database)
}

/// List all tasks with their tags
///
/// Returns a list of tasks paired with a list of tags for each task.
///
/// ```gleam
/// import operations/task_operations.{find_tasks_with_tags}
///
/// pub fn load_example(database) {
///   find_tasks_with_tags(database)
/// }
/// ```
pub fn find_tasks_with_tags(
  database: Connection,
) -> Result(List(#(Task, List(Tag))), Error) {
  use tasks <- try(list(database))

  // Get tags for each task
  let tasks_with_tags = build_tasks_with_tags(tasks, database)

  Ok(tasks_with_tags)
}

/// Delete a task
///
/// ```gleam
/// import operations/task_operations.{delete_task}
///
/// pub fn change_example(database) {
///   delete_task(7, database)
/// }
/// ```
pub fn delete_task(task_id: Int, database: Connection) -> Result(Nil, Error) {
  delete(task_id, database)
}

/// Toggle task completion status
///
/// ```gleam
/// import operations/task_operations.{set_completion}
///
/// pub fn change_example(database) {
///   set_completion(7, database)
/// }
/// ```
pub fn set_completion(
  task_id: Int,
  database: Connection,
) -> Result(Task, Error) {
  set_completed(task_id, database)
}

/// Update task position (for reordering)
///
/// ```gleam
/// import operations/task_operations.{set_position}
///
/// pub fn change_example(database) {
///   set_position(7, 2, database)
/// }
/// ```
pub fn set_position(
  task_id: Int,
  new_position: Int,
  database: Connection,
) -> Result(Task, Error) {
  task_model.set_position(task_id, new_position, database)
}

/// Update a single field on a task
///
/// ```gleam
/// import operations/task_operations.{set_field}
///
/// pub fn change_example(database) {
///   set_field(7, "title", "Next step", database)
/// }
/// ```
pub fn set_field(
  task_id: Int,
  field: String,
  value: String,
  database: Connection,
) -> Result(Nil, Error) {
  use _task <- try(task_model.set_field(task_id, field, value, database))
  Ok(Nil)
}

fn build_tasks_with_tags(
  tasks: List(Task),
  database: Connection,
) -> List(#(Task, List(Tag))) {
  case tasks {
    [] -> []
    [task, ..rest] -> {
      let tags =
        get_tags_for_task(task.id, database)
        |> unwrap([])
      [#(task, tags), ..build_tasks_with_tags(rest, database)]
    }
  }
}
