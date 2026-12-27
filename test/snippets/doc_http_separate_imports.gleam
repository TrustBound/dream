import dream/http/error.{error_to_status_code}
import dream/http/params.{require_int}
import dream/http/request.{type Request}
import dream/http/response.{create_json_response}
import dream/http/status.{ok}
import gleam/json.{int, object, string, to_string}

pub fn show(request: Request, _context, _services) {
  case require_int(request, "id") {
    Ok(id) -> create_json_response(ok, user_to_json(id))
    Error(reason) ->
      create_json_response(error_to_status_code(reason), error_json())
  }
}

fn user_to_json(id: Int) -> String {
  to_string(object([#("id", int(id))]))
}

fn error_json() -> String {
  to_string(object([#("error", string("id must be an integer"))]))
}
