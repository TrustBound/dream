//// Tags controller - HTTP handlers
////
//// Thin HTTP layer that validates inputs, calls operations, and renders views.

import context.{type TasksContext}
import dream/http/api.{
  type Request, type Response, create_html_response, create_json_response, ok,
  require_field, require_field_int, require_form, require_int,
}
import dream/http/error.{InternalServerError}
import gleam/result
import operations/tag_operations.{
  add_tag_to_task, create_and_attach, find_all, get_task_with_tags,
  remove_tag_from_task,
}
import services.{type Services}
import templates/components/tag_components.{create_tag_selector_html}
import utilities/response_helpers.{handle_error}
import views/tag_view.{list_to_json}
import views/task_view.{card, editor}

/// List all tags
///
/// ```gleam
/// import controllers/tags_controller.{index}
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
  case find_all(services.database) {
    Ok(tags) -> create_json_response(ok, list_to_json(tags))
    Error(failure) -> handle_error(failure)
  }
}

/// Get tag selector for a task (returns HTML)
///
/// ```gleam
/// import controllers/tags_controller.{get_task_tags}
///
/// pub fn handle_request(request, context, services) {
///   get_task_tags(request, context, services)
/// }
/// ```
pub fn get_task_tags(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    use all_tags <- result.try(find_all(services.database))
    Ok(#(all_tags, task_id))
  }

  case result {
    Ok(#(all_tags, task_id)) ->
      create_html_response(ok, create_tag_selector_html(all_tags, task_id))
    Error(failure) -> handle_error(failure)
  }
}

/// Create a new tag
///
/// ```gleam
/// import controllers/tags_controller.{create}
///
/// pub fn handle_request(request, context, services) {
///   create(request, context, services)
/// }
/// ```
pub fn create(
  _request: Request,
  _context: TasksContext,
  _services: Services,
) -> Response {
  // Placeholder - would need JSON validation
  handle_error(InternalServerError("Not implemented"))
}

/// Create tag and add to task (returns updated tag selector HTML)
///
/// ```gleam
/// import controllers/tags_controller.{create_and_add_to_task}
///
/// pub fn handle_request(request, context, services) {
///   create_and_add_to_task(request, context, services)
/// }
/// ```
pub fn create_and_add_to_task(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    use form <- result.try(require_form(request))
    use tag_name <- result.try(require_field(form, "tag_name"))

    use _ <- result.try(create_and_attach(task_id, tag_name, services.database))

    use all_tags <- result.try(find_all(services.database))
    Ok(#(all_tags, task_id))
  }

  case result {
    Ok(#(all_tags, task_id)) ->
      create_html_response(ok, create_tag_selector_html(all_tags, task_id))
    Error(failure) -> handle_error(failure)
  }
}

/// Add tag to task
///
/// ```gleam
/// import controllers/tags_controller.{add_to_task}
///
/// pub fn handle_request(request, context, services) {
///   add_to_task(request, context, services)
/// }
/// ```
pub fn add_to_task(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    use form <- result.try(require_form(request))
    use tag_id <- result.try(require_field_int(form, "tag_id"))

    use _ <- result.try(add_tag_to_task(task_id, tag_id, services.database))

    get_task_with_tags(task_id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, editor(task, tags))
    Error(failure) -> handle_error(failure)
  }
}

/// Remove tag from task
///
/// ```gleam
/// import controllers/tags_controller.{remove_from_task}
///
/// pub fn handle_request(request, context, services) {
///   remove_from_task(request, context, services)
/// }
/// ```
pub fn remove_from_task(
  request: Request,
  _context: TasksContext,
  services: Services,
) -> Response {
  let result = {
    use task_id <- result.try(require_int(request, "task_id"))
    use tag_id <- result.try(require_int(request, "tag_id"))

    use _ <- result.try(remove_tag_from_task(task_id, tag_id, services.database))

    get_task_with_tags(task_id, services.database)
  }

  case result {
    Ok(#(task, tags)) -> create_html_response(ok, card(task, tags))
    Error(failure) -> handle_error(failure)
  }
}
