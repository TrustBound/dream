import dream/http/response.{create_json_response}
import dream/http/status.{ok}
import gleam/json.{int, object, string, to_string}

pub fn show_user(_request, _context, _services) {
  let user_json =
    object([
      #("id", int(123)),
      #("name", string("Alice")),
    ])

  create_json_response(ok, to_string(user_json))
}
