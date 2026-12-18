//// Doc comment example: dream/servers/mist/new, with context and
//// services.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{type Router, route}
import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/option.{None}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> context(MyContext(request_id: "", user: None))
    |> services(my_services())
    |> router(my_router())
    |> listen(3000)
}

pub type MyContext {
  MyContext(request_id: String, user: option.Option(String))
}

pub type Services {
  Services(greeting: String)
}

pub fn my_services() -> Services {
  Services(greeting: "Hello from Dream")
}

pub fn my_router() -> Router(MyContext, Services) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context: MyContext, services: Services) {
  text_response(ok, services.greeting)
}
