//// Example for the doc of `request.convert_metadata` in
//// `dream/servers/mist/request`.

import dream/http/request.{method_to_string}
import dream/servers/mist/request.{request_to_metadata} as _
import gleam/bytes_tree.{from_string}
import gleam/http/request.{type Request} as _
import gleam/http/response.{type Response, new, set_body}
import mist.{type Connection, type ResponseData, Bytes}

pub fn describe(request: Request(Connection)) -> Response(ResponseData) {
  // The Dream request has the method, path, query and headers, with an
  // empty body
  let #(dream_request, _request_id) = request_to_metadata(request)
  // GET /users?page=2 gives "GET /users?page=2"
  let description =
    method_to_string(dream_request.method)
    <> " "
    <> dream_request.path
    <> "?"
    <> dream_request.query
  new(200)
  |> set_body(Bytes(from_string(description)))
}
