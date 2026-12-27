//// REST API guide: header-based versioning
////
//// A controller that picks the API version from the `API-Version` header,
//// as shown in docs/guides/api-patterns.md.

import dream/context.{type AppContext}
import dream/http/api.{
  type Request, type Response, bad_request, create_json_response, get_header, ok,
}
import gleam/option.{unwrap}

pub type Services {
  Services
}

pub fn index(
  request: Request,
  _context: AppContext,
  _services: Services,
) -> Response {
  let version =
    get_header(request.headers, "API-Version")
    |> unwrap("1")

  get_version_response(version)
}

// Implement version-specific controllers
fn v1_index() -> Response {
  create_json_response(ok, "{\"version\": \"1\"}")
}

fn v2_index() -> Response {
  create_json_response(ok, "{\"version\": \"2\"}")
}

fn get_version_response(version) {
  case version {
    "1" -> v1_index()
    "2" -> v2_index()
    _ ->
      create_json_response(
        bad_request,
        "{\"error\": \"Unsupported API version\"}",
      )
  }
}
