import dream/http/api.{type Request, type Response, method_to_string}
import gleam/io.{println}
import gleam/json.{int, object, string, to_string}

pub fn log_request(request: Request, response: Response, duration_ms: Int) {
  format_request_line(request, response, duration_ms)
  |> println
}

pub fn format_request_line(
  request: Request,
  response: Response,
  duration_ms: Int,
) -> String {
  object([
    #("type", string("request")),
    #("method", string(method_to_string(request.method))),
    #("path", string(request.path)),
    #("status", int(response.status)),
    #("duration_ms", int(duration_ms)),
  ])
  |> to_string
}
