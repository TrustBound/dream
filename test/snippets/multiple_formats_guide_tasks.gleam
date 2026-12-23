//// Multiple formats guide: one controller, many formats
////
//// Shown in excerpts in docs/guides/templates.md.

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_html_response, create_json_response,
  create_text_response, get_header, get_param, ok, require_int,
}
import dream/http/error.{type Error, BadRequest, NotFound, get_error_message}
import dream/http/request.{PathParam}
import gleam/io.{println_error}
import gleam/list.{find}
import gleam/option.{Some}
import gleam/result
import snippets/multiple_formats_guide_task_view.{card, page, to_json}
import snippets/templates_guide_task.{type Task}

pub type Services {
  Services(tasks: List(Task))
}

pub fn show(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let result = {
    use id <- result.try(require_int(request, "id"))
    find_task(services.tasks, id)
  }

  case result {
    Ok(task) -> respond_with_format(task, detect_format(request))
    Error(error) -> respond_with_error(error)
  }
}

// /tasks/1.json and /tasks/1.html: Dream puts the extension in
// PathParam.format
pub fn detect_format(request: Request) -> String {
  case get_param(request, "id") {
    Ok(PathParam(format: Some(format), ..)) -> format
    Ok(_) | Error(BadRequest(_)) -> detect_format_from_headers(request)
    Error(reason) -> handle_format_error(request, reason)
  }
}

fn respond_with_format(task: Task, format: String) -> Response {
  case format {
    // HTMX request asking for just the card partial
    "htmx" -> create_html_response(ok, card(task))

    // Full HTML page
    "html" -> create_html_response(ok, page(task))

    // Default to JSON
    _ -> create_json_response(ok, to_json(task))
  }
}

fn detect_format_from_headers(request: Request) -> String {
  case get_header(request.headers, "HX-Request") {
    Some("true") -> "htmx"
    // Default
    _ -> "json"
  }
}

fn find_task(tasks: List(Task), id: Int) -> Result(Task, Error) {
  find(tasks, fn(task) { task.id == id })
  |> result.replace_error(NotFound("Task not found"))
}

fn respond_with_error(failure: Error) -> Response {
  create_text_response(
    error.error_to_status_code(failure),
    error.get_error_message(failure),
  )
}

fn handle_format_error(request: Request, reason) {
  println_error(get_error_message(reason))
  detect_format_from_headers(request)
}
