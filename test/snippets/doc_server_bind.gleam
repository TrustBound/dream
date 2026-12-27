//// Doc comment example: dream/servers/mist/bind

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{bind, listen, router, server, services}

pub type Services {
  Services(greeting: String)
}

pub fn main() {
  // Only accept local connections
  let assert Ok(Nil) =
    server()
    |> services(my_services())
    |> router(my_router())
    |> bind("localhost")
    |> listen(3000)
}

pub fn my_services() -> Services {
  Services(greeting: "Hello from localhost")
}

pub fn my_router() {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, services: Services) {
  create_text_response(ok, services.greeting)
}
