//// Doc comment example: dream/servers/mist/new, simple example.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{listen, router, server}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(my_router())
    |> listen(3000)
}

pub fn my_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello from Dream")
}
