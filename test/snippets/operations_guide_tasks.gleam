//// Operations guide: an operation and the controller that calls it
////
//// Shown in excerpts in docs/guides/database-api.md.

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_json_response, create_text_response, ok,
  require_field_int, require_form, require_int,
}
import dream/http/error.{
  type Error, BadRequest, NotFound, error_to_status_code, get_error_message,
}
import gleam/json.{array, int, to_string}
import gleam/list.{filter, find, flatten, length, split}
import gleam/result

pub type Task {
  Task(id: Int, title: String)
}

pub type Services {
  Services(tasks: List(Task))
}

pub fn reorder_task(
  services: Services,
  task_id: Int,
  new_position: Int,
) -> Result(List(Task), Error) {
  // In a real app, this might also:
  // 1. Check permissions
  // 2. Save the new order in the database
  // 3. Log the activity
  // 4. Broadcast an event via WebSocket
  use task <- result.try(find_task(services.tasks, task_id))
  use Nil <- result.try(check_position(services.tasks, new_position))
  let other_tasks = filter(services.tasks, fn(other) { other.id != task_id })
  // Shift the other tasks to make room
  let #(before, after) = split(other_tasks, new_position - 1)
  Ok(flatten([before, [task], after]))
}

pub fn reorder(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let result = {
    use id <- result.try(require_int(request, "id"))
    use form <- result.try(require_form(request))
    use new_position <- result.try(require_field_int(form, "position"))
    reorder_task(services, id, new_position)
  }

  case result {
    Ok(tasks) -> create_json_response(ok, task_ids_to_json(tasks))
    Error(failure) -> respond_with_error(failure)
  }
}

fn find_task(tasks: List(Task), task_id: Int) -> Result(Task, Error) {
  find(tasks, fn(task) { task.id == task_id })
  |> result.replace_error(NotFound("Task not found"))
}

fn check_position(tasks: List(Task), position: Int) -> Result(Nil, Error) {
  case is_valid_position(position, tasks) {
    True -> Ok(Nil)
    False -> Error(BadRequest("Position must be between 1 and the task count"))
  }
}

fn task_ids_to_json(tasks: List(Task)) -> String {
  array(tasks, fn(task) { int(task.id) })
  |> to_string
}

fn respond_with_error(failure: Error) -> Response {
  create_text_response(
    error_to_status_code(failure),
    get_error_message(failure),
  )
}

fn is_valid_position(position: Int, tasks: List(a)) -> Bool {
  position >= 1 && position <= length(tasks)
}
