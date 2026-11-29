//// Routes for the chunked stream tests. POST /echo streams the request body
//// back as the response body.

import dream/http/request.{type Request, Post}
import dream/http/response.{type Response, stream_response, text_response}
import dream/router.{router, stream_route}

fn echo_stream_controller(request: Request, _context, _services) -> Response {
  case request.body {
    request.Stream(chunks) -> stream_response(200, chunks, "text/plain")
    request.Text(_text) -> text_response(400, "Expected streaming request body")
    request.Bytes(_bytes) ->
      text_response(400, "Expected streaming request body")
  }
}

pub fn echo_router() {
  router()
  |> stream_route(
    method: Post,
    path: "/echo",
    controller: echo_stream_controller,
    middleware: [],
  )
}
