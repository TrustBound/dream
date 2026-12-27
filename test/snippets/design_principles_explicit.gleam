//// Design principles: explicit configuration
////
//// main shows the services, the routes, the bind address and the port.

import dream/http/api.{type Request, type Response, create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{bind, listen, router, server, services}

pub type Services {
  Services(database_url: String)
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> services(initialize_services())
    |> router(create_router())
    |> bind("localhost")
    |> listen(3000)
}

pub fn initialize_services() -> Services {
  Services(database_url: "postgres://localhost/app")
}

pub fn create_router() {
  router.router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
}

fn show_home(_request: Request, _context, _services: Services) -> Response {
  create_text_response(ok, "Home")
}
