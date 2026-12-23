//// README: A Quick Example
////
//// The smallest useful Dream server, as shown in the root README.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{bind, listen, router, server}

pub fn app_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(app_router())
    |> bind("localhost")
    |> listen(3000)
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello, world!")
}
