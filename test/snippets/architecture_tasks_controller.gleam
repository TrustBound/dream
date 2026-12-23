//// Architecture reference: a controller
////
//// Reads the path parameter, calls the model, and calls the view for the
//// format that the client asks for.

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_html_response, create_json_response,
  create_text_response, ok, require_int,
}
import dream/http/error.{error_to_status_code, get_error_message}
import dream/http/header.{get_header}
import gleam/option.{Some}
import gleam/result.{try}
import snippets/architecture_task.{type Task}
import snippets/architecture_task_model.{get_task}
import snippets/architecture_task_view.{to_html, to_json}

pub type Services {
  Services(tasks: List(Task))
}

pub fn show_task(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let task_result = {
    use task_id <- try(require_int(request, "id"))
    get_task(services.tasks, task_id)
  }

  case task_result {
    Ok(task) -> respond_with_task(request, task)
    Error(http_error) ->
      create_text_response(
        error_to_status_code(http_error),
        get_error_message(http_error),
      )
  }
}

fn respond_with_task(request: Request, task: Task) -> Response {
  case get_header(request.headers, "Accept") {
    Some("application/json") -> create_json_response(ok, to_json(task))
    _ -> create_html_response(ok, to_html(task))
  }
}
