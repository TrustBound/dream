import dream/http/error.{get_error_message}
import dream/http/transaction.{type PathParam, type Request, get_param}
import gleam/option.{unwrap}

pub fn describe_id(request: Request) -> String {
  // Request to /users/123.json
  let result = get_param(request, "id")

  case result {
    Ok(param) -> {
      // param.value is "123"
      // param.format is Some("json")
      // param.as_int is Ok(123)
      use_param_data(param)
    }
    Error(reason) -> handle_param_error(get_error_message(reason))
  }
}

fn use_param_data(param: PathParam) -> String {
  param.value <> " as " <> unwrap(param.format, "html")
}

fn handle_param_error(message: String) -> String {
  "Error: " <> message
}
