//// Doc comment example: dream/servers/mist/router

import dream/http/api.{create_text_response, ok}
import dream/http/error.{get_error_message}
import dream/http/request.{type Request, Get, get_string_param}
import dream/router.{type Router, route}
import dream/servers/mist/server.{context, listen, router, server, services}

pub type MyContext {
  MyContext(request_id: String)
}

pub type Services {
  Services(greeting: String)
}

pub fn create_router() -> Router(MyContext, Services) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(
    method: Get,
    path: "/users/:id",
    controller: show_user,
    middleware: [],
  )
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> context(MyContext(request_id: ""))
    |> services(initialize_services())
    |> router(create_router())
    |> listen(3000)
}

pub fn initialize_services() -> Services {
  Services(greeting: "Hello")
}

fn index(_request, _context: MyContext, services: Services) {
  create_text_response(ok, services.greeting)
}

fn show_user(request, _context: MyContext, _services: Services) {
  create_text_response(ok, "User " <> user_id(request))
}

fn user_id(request: Request) -> String {
  case get_string_param(request, "id") {
    Ok(id) -> id
    Error(reason) -> get_error_message(reason)
  }
}
