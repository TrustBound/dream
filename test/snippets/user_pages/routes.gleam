//// Doc comment example: dream/servers/mist/server.router, the route table.

import dream/http.{ok, text_response}
import dream/http/request.{type Request, Get, get_string_param}
import dream/router.{type Router, route, router}
import snippets/user_pages/context.{type MyContext}
import snippets/user_pages/services.{type Services}

pub fn create_router() -> Router(MyContext, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(
    method: Get,
    path: "/users/:id",
    controller: show_user,
    middleware: [],
  )
}

fn index(_request, _context: MyContext, services: Services) {
  text_response(ok, services.greeting)
}

fn show_user(request, _context: MyContext, _services: Services) {
  text_response(ok, "User " <> user_id(request))
}

fn user_id(request: Request) -> String {
  case get_string_param(request, "id") {
    Ok(id) -> id
    Error(_message) -> "unknown"
  }
}
