//// Naming conventions: Configuration (Builder Pattern Exception)
////
//// The server builder uses short verbs such as `bind` and `listen`, because
//// the builder gives the context.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{bind, router, server, start_with_handle}

pub fn start(port: Int) {
  server()
  |> router(app_router())
  |> bind("localhost")
  |> start_with_handle(port)
}

fn app_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Home")
}
