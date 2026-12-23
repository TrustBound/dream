//// Example for the doc comment of `dream/dream.create`: the builder that
//// most applications use instead.

import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{route}
import dream/servers/mist/server.{
  bind, context, router, server, services, set_max_body_size,
}

pub type MyContext {
  MyContext
}

pub type MyServices {
  MyServices
}

pub fn my_router() {
  router.router()
  |> route(method: Get, path: "/", controller: home, middleware: [])
}

pub fn create_server() {
  server()
  |> context(MyContext)
  |> services(MyServices)
  |> router(my_router())
  |> set_max_body_size(10_000_000)
  |> bind("0.0.0.0")
}

fn home(_request, _context, _services) {
  create_text_response(ok, "Home")
}
