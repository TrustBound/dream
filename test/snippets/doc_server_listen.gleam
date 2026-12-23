//// Doc comment example: dream/servers/mist/listen

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{type Router, route}
import dream/servers/mist/server.{listen, router, server, services}

pub type Services {
  Services(greeting: String)
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> services(initialize_services())
    |> router(create_router())
    |> listen(3000)
}

pub fn initialize_services() -> Services {
  Services(greeting: "Hello from Dream")
}

pub fn create_router() -> Router(context, Services) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, services: Services) {
  create_text_response(ok, services.greeting)
}
