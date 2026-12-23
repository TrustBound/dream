//// Tasks controller - HTTP handlers with HTMX support
////
//// Thin HTTP layer that validates inputs, calls operations, and renders views.

import context.{type TasksContext}
import dream/http/api.{
  type Request, type Response, create_empty_response, create_html_response,
  get_optional_field, get_query_param, no_content, ok, require_field_int,
  require_form, require_int,
}
import gleam/int.{parse, to_string}
import gleam/io.{println}
import gleam/list.{length, map}
import gleam/option.{None, Some, then, unwrap}
import gleam/result
import gleam/string.{inspect}
import operations/task_operations.{
  create_task, delete_task, find_tasks_with_tags, get_task, get_task_with_tags,
  set_completion, set_field, set_position, set_task,
}
import services.{type Services}
import types/task.{TaskData}
import utilities/response_helpers.{
  get_tags_by_task, get_task_from_pair, handle_error,
}
import views/task_view.{card, create_index_page, editor}

/// Show single task
///
/// ```gleam
/// import controllers/tasks_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    get_task_with_tags(task_id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, card(task, tags))
    Error(failure) -> handle_error(failure)
  }
}

/// Show edit form for a task (returns inline editor)
///
/// ```gleam
/// import controllers/tasks_controller.{edit}
///
/// pub fn handle_request(request, context, services) {
///   edit(request, context, services)
/// }
/// ```
pub fn edit(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    get_task_with_tags(task_id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, editor(task, tags))
    Error(failure) -> handle_error(failure)
  }
}

/// List all tasks
///
/// ```gleam
/// import controllers/tasks_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  println("Index controller: Fetching tasks...")

  case find_tasks_with_tags(services.database) {
    Ok(tasks_with_tags) -> {
      println(
        "Index controller: Got "
        <> to_string(length(tasks_with_tags))
        <> " tasks",
      )

      // Separate tasks and tags_by_task for the view
      let tasks = map(tasks_with_tags, get_task_from_pair)
      let tags_by_task = map(tasks_with_tags, get_tags_by_task)

      create_html_response(ok, create_index_page(tasks, tags_by_task))
    }
    Error(failure) -> {
      println("Index controller: Error fetching tasks")
      handle_error(failure)
    }
  }
}

/// Create a new task
///
/// ```gleam
/// import controllers/tasks_controller.{create}
///
/// pub fn handle_request(request, context, services) {
///   create(request, context, services)
/// }
/// ```
pub fn create(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use form <- result.try(require_form(request))

    let title = get_optional_field(form, "title") |> unwrap("New Task")
    let description = get_optional_field(form, "description")
    let priority =
      require_field_int(form, "priority")
      |> result.unwrap(3)
    let due_date = get_optional_field(form, "due_date")
    let project_id =
      get_optional_field(form, "project_id")
      |> then(get_project_id)

    let data =
      TaskData(
        title: title,
        description: description,
        completed: False,
        priority: priority,
        due_date: due_date,
        position: 0,
        project_id: project_id,
      )

    use task <- result.try(create_task(data, services.database))
    get_task_with_tags(task.id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, card(task, tags))
    Error(e) -> {
      println(inspect(e))
      handle_error(e)
    }
  }
}

/// Update a task
///
/// ```gleam
/// import controllers/tasks_controller.{update}
///
/// pub fn handle_request(request, context, services) {
///   update(request, context, services)
/// }
/// ```
pub fn update(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))

    use existing_task <- result.try(get_task(task_id, services.database))

    use form <- result.try(require_form(request))

    let title =
      get_optional_field(form, "title")
      |> unwrap(existing_task.title)
    let description = get_optional_field(form, "description")
    let priority =
      require_field_int(form, "priority")
      |> result.unwrap(existing_task.priority)
    let due_date = get_optional_field(form, "due_date")

    let data =
      TaskData(
        title: title,
        description: description,
        completed: existing_task.completed,
        priority: priority,
        due_date: due_date,
        position: existing_task.position,
        project_id: existing_task.project_id,
      )

    use task <- result.try(set_task(task_id, data, services.database))

    get_task_with_tags(task.id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, card(task, tags))
    Error(failure) -> handle_error(failure)
  }
}

/// Delete a task
///
/// ```gleam
/// import controllers/tasks_controller.{delete}
///
/// pub fn handle_request(request, context, services) {
///   delete(request, context, services)
/// }
/// ```
pub fn delete(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    delete_task(task_id, services.database)
  }

  case result {
    Ok(_) -> create_empty_response(no_content)
    Error(failure) -> handle_error(failure)
  }
}

/// Toggle task completion
///
/// ```gleam
/// import controllers/tasks_controller.{toggle}
///
/// pub fn handle_request(request, context, services) {
///   toggle(request, context, services)
/// }
/// ```
pub fn toggle(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))

    use task <- result.try(set_completion(task_id, services.database))

    get_task_with_tags(task.id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, card(task, tags))
    Error(failure) -> handle_error(failure)
  }
}

/// Reorder task (update position)
///
/// ```gleam
/// import controllers/tasks_controller.{reorder}
///
/// pub fn handle_request(request, context, services) {
///   reorder(request, context, services)
/// }
/// ```
pub fn reorder(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    use form <- result.try(require_form(request))

    let new_position =
      require_field_int(form, "position")
      |> result.unwrap(0)

    use task <- result.try(set_position(
      task_id,
      new_position,
      services.database,
    ))

    get_task_with_tags(task.id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, card(task, tags))
    Error(failure) -> handle_error(failure)
  }
}

/// Render inline editor for new task
///
/// ```gleam
/// import controllers/tasks_controller.{new_inline}
///
/// pub fn handle_request(request, context, services) {
///   new_inline(request, context, services)
/// }
/// ```
pub fn new_inline(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let project_id = get_requested_project(request)

  let data =
    TaskData(
      title: "",
      description: None,
      completed: False,
      priority: 3,
      due_date: None,
      position: 0,
      project_id: project_id,
    )

  case create_task(data, services.database) {
    Ok(task) -> create_html_response(ok, editor(task, []))
    Error(failure) -> handle_error(failure)
  }
}

/// Update a single field (auto-save)
///
/// ```gleam
/// import controllers/tasks_controller.{update_field}
///
/// pub fn handle_request(request, context, services) {
///   update_field(request, context, services)
/// }
/// ```
pub fn update_field(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    use form <- result.try(require_form(request))

    let field = get_optional_field(form, "field") |> unwrap("")
    let value = get_optional_field(form, field) |> unwrap("")

    set_field(task_id, field, value, services.database)
  }

  case result {
    Ok(_) -> create_empty_response(ok)
    Error(failure) -> handle_error(failure)
  }
}

fn get_project_id(id_str) {
  case parse(id_str) {
    Ok(id) -> Some(id)
    Error(Nil) -> None
  }
}

fn get_requested_project(request: Request) {
  case get_query_param(request.query, "project_id") {
    Some(id_str) -> {
      get_project_id(id_str)
    }
    None -> None
  }
}
