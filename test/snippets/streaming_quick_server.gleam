//// Streaming quick reference: Server Configuration
////
//// A server with a larger body limit for buffered routes, as shown in
//// the Recipes section of docs/reference/streaming-api.md.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices, type Router, route}
import dream/servers/mist/server.{
  bind, listen, router, server, set_max_body_size,
}

pub fn main() {
  let assert Ok(Nil) =
    create_server()
    |> listen(3000)
}

pub fn create_server() {
  server()
  |> router(create_router())
  // 100MB for buffered routes (default is 10MB)
  |> set_max_body_size(100_000_000)
  |> bind("localhost")
}

fn create_router() -> Router(EmptyContext, EmptyServices) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Hello")
}
