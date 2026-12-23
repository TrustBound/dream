//// Example for the doc comment of `dream/controllers/static.serve`.

import dream/controllers/static.{default_config, serve}
import dream/http/error.{get_error_message}
import dream/http/request.{type Request, get_param}
import dream/http/response.{type Response, create_json_response}
import dream/http/status.{bad_request}
import gleam/json.{object, string, to_string}

pub fn serve_public(request: Request, context, services) -> Response {
  case get_param(request, "filepath") {
    // param.raw keeps the file extension
    Ok(param) ->
      serve(
        request: request,
        context: context,
        services: services,
        root: "./public",
        filepath: param.raw,
        config: default_config(),
      )
    Error(reason) ->
      create_json_response(bad_request, error_json(get_error_message(reason)))
  }
}

fn error_json(message: String) -> String {
  to_string(object([#("error", string(message))]))
}
