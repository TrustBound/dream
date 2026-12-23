//// Reorder tasks operation - business logic for drag-and-drop reordering

import dream/http/error.{type Error}
import dream_postgres/pool.{type Connection}
import gleam/list.{reverse}
import gleam/result.{try}
import models/task/task_model.{set_position}
import types/task.{type Task}

/// Reorder a task by moving it to a new position
/// This operation could be extended to handle complex reordering logic,
/// such as updating positions of other tasks in the list
///
/// ```gleam
/// import operations/reorder_tasks.{execute}
///
/// pub fn preview(database) {
///   execute(7, 2, database)
/// }
/// ```
pub fn execute(
  task_id: Int,
  new_position: Int,
  database: Connection,
) -> Result(Task, Error) {
  set_position(task_id, new_position, database)
}

/// Batch reorder multiple tasks
/// Useful for drag-and-drop operations that affect multiple items
///
/// ```gleam
/// import operations/reorder_tasks.{apply_order}
///
/// pub fn preview(updates, database) {
///   apply_order(updates, database)
/// }
/// ```
pub fn apply_order(
  updates: List(#(Int, Int)),
  database: Connection,
) -> Result(List(Task), Error) {
  apply_order_recursive(updates, [], database)
}

fn apply_order_recursive(
  updates: List(#(Int, Int)),
  results: List(Task),
  database: Connection,
) -> Result(List(Task), Error) {
  case updates {
    [] -> Ok(reverse(results))
    [#(task_id, position), ..rest] -> {
      use task_item <- try(set_position(task_id, position, database))
      apply_order_recursive(rest, [task_item, ..results], database)
    }
  }
}
