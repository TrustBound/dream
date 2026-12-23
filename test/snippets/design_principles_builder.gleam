//// Design principles: the builder pattern
////
//// Each step takes the server configuration and returns a new one. The last
//// step starts the server.

import dream/http/api.{type Request, type Response, create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{
  bind, listen, router, server, set_max_body_size,
}

pub fn configure_server() {
  server()
  |> router(
    router.router()
    |> route(method: Get, path: "/", controller: show_home, middleware: []),
  )
  |> bind("localhost")
  |> set_max_body_size(1_000_000)
}

pub fn main() {
  let assert Ok(Nil) =
    configure_server()
    |> listen(3000)
}

fn show_home(_request: Request, _context, _services) -> Response {
  create_text_response(ok, "Home")
}
