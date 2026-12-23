import dream/http/error.{BadRequest, get_error_message}
import dream/http/request.{type Request, get_int_param}
import dream/http/response.{create_json_response, create_text_response}
import dream/http/status.{bad_request, ok}
import gleam/json.{object, string, to_string}
import gleam/result

pub type Services {
  Services(find_user: fn(Int) -> Result(String, String))
}

pub fn show_user(request: Request, _context, services: Services) {
  let result = {
    use id <- result.try(get_int_param(request, "id"))
    services.find_user(id) |> result.map_error(BadRequest)
  }

  case result {
    Ok(user) -> create_json_response(ok, user_to_json(user))
    Error(reason) ->
      create_text_response(bad_request, get_error_message(reason))
  }
}

fn user_to_json(name: String) -> String {
  to_string(object([#("name", string(name))]))
}
