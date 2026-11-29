//// Routes for the request body tests. POST /buffered and POST /streaming answer
//// with the kind of body the controller got and its bytes.

import dream/http/request.{type Request, Bytes, Post, Stream, Text}
import dream/http/response.{type Response, binary_response}
import dream/router.{route, router, stream_route}
import gleam/bit_array
import gleam/yielder

fn echo_body_controller(request: Request, _context, _services) -> Response {
  binary_response(200, describe_body(request), "application/octet-stream")
}

fn describe_body(request: Request) -> BitArray {
  case request.body {
    Text(text) -> <<"Text:":utf8, text:utf8>>
    Bytes(bytes) -> <<"Bytes:":utf8, bytes:bits>>
    Stream(chunks) -> yielder.fold(chunks, <<"Stream:":utf8>>, bit_array.append)
  }
}

pub fn echo_router() {
  router()
  |> route(
    method: Post,
    path: "/buffered",
    controller: echo_body_controller,
    middleware: [],
  )
  |> stream_route(
    method: Post,
    path: "/streaming",
    controller: echo_body_controller,
    middleware: [],
  )
}
