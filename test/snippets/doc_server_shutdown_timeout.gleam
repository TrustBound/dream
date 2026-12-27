//// Doc comment example: dream/servers/mist/shutdown_timeout

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{listen, router, server, shutdown_timeout}

pub fn main() {
  let assert Ok(Nil) = listen(app(), 3000)
}

pub fn app() {
  server()
  |> router(my_router())
  // Docker waits 10 seconds after SIGTERM before it kills the app
  |> shutdown_timeout(8000)
}

fn my_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello")
}
