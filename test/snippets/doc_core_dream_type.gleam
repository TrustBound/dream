//// Example for the doc comment of the `dream/dream.Dream` type.

import dream/dream.{type Dream}
import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{type Router, route}
import dream/servers/mist/server.{context, router, server, services}
import gleam/option.{type Option, None}
import mist.{type Builder, type Connection, type ResponseData}

// Your application types
pub type MyContext {
  MyContext(request_id: String, user: Option(User))
}

pub type Services {
  Services(database_url: String, cache_size: Int)
}

pub type User {
  User(name: String)
}

// Dream server with your types
pub fn create_server() -> Dream(
  Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(Services(
    database_url: "postgres://localhost/app",
    cache_size: 100,
  ))
  |> router(my_router())
}

pub fn my_router() -> Router(MyContext, Services) {
  router.router()
  |> route(method: Get, path: "/", controller: home, middleware: [])
}

fn home(_request, _context, _services) {
  create_text_response(ok, "Home")
}
