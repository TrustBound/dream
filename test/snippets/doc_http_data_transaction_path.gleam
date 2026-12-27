import dream/http/error.{get_error_message}
import dream/http/response.{type Response, create_json_response}
import dream/http/status.{bad_request, ok}
import dream/http/transaction.{type Request, get_int_param}
import gleam/json.{int, object, string, to_string}

pub fn show_user(request: Request, _context, _services) -> Response {
  let result = get_int_param(request, "id")

  case result {
    Ok(id) -> create_json_response(ok, user_to_json(id))
    Error(reason) ->
      create_json_response(bad_request, error_json(get_error_message(reason)))
  }
}

fn user_to_json(id: Int) -> String {
  to_string(object([#("id", int(id))]))
}

fn error_json(message: String) -> String {
  to_string(object([#("error", string(message))]))
}
