//// Doc comment example: dream/servers/mist/context

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{type Router, route}
import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/option.{type Option, None, Some}

pub type MyContext {
  MyContext(request_id: String, user: Option(User))
}

pub type User {
  User(name: String)
}

pub type Services {
  Services(greeting: String)
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> context(MyContext(request_id: "", user: None))
    |> services(my_services())
    |> router(my_router())
    |> listen(3000)
}

pub fn my_services() -> Services {
  Services(greeting: "Hello")
}

pub fn my_router() -> Router(MyContext, Services) {
  router.router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, context: MyContext, services: Services) {
  create_text_response(ok, services.greeting <> ", " <> user_name(context.user))
}

fn user_name(user: Option(User)) -> String {
  case user {
    Some(User(name:)) -> name
    None -> "guest"
  }
}
