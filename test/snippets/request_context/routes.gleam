//// Doc comment example: dream/servers/mist/server.context, the route
//// table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import gleam/option.{type Option, None, Some}
import snippets/request_context/context.{type MyContext, type User, User}
import snippets/request_context/services.{type Services}

pub fn my_router() -> Router(MyContext, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, context: MyContext, services: Services) {
  text_response(ok, services.greeting <> ", " <> user_name(context.user))
}

fn user_name(user: Option(User)) -> String {
  case user {
    Some(User(name:)) -> name
    None -> "guest"
  }
}
