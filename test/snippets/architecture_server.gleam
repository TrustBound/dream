//// Architecture reference: the server
////
//// Server builders for a simple app, for an app that uses AppContext, and
//// for an app with its own context and services.

import dream/context.{type AppContext, type EmptyContext, AppContext}
import dream/dream.{type Dream}
import dream/http/api.{type Request, type Response, create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{type EmptyServices, type Router, route}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/option.{type Option, None}
import mist.{type Builder, type Connection, type ResponseData}

pub type User {
  User(name: String)
}

pub type MyContext {
  MyContext(request_id: String, user: Option(User))
}

pub type Database {
  Database(users: List(User))
}

pub type Services {
  Services(database: Database)
}

pub fn initialize_services() -> Services {
  let database = Database(users: [User(name: "Ada")])
  Services(database: database)
}

pub fn create_router() -> Router(context, services) {
  router.router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
}

pub fn create_simple_server() -> Dream(
  Builder(Connection, ResponseData),
  EmptyContext,
  EmptyServices,
  Router(EmptyContext, EmptyServices),
) {
  server()
  |> router(create_router())
  |> bind("localhost")
}

pub fn create_app_context_server() -> Dream(
  Builder(Connection, ResponseData),
  AppContext,
  EmptyServices,
  Router(AppContext, EmptyServices),
) {
  server()
  |> context(AppContext(request_id: ""))
  |> router(create_router())
}

pub fn create_custom_server() -> Dream(
  Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(initialize_services())
  |> router(create_router())
  |> bind("localhost")
}

pub fn main() {
  let assert Ok(Nil) =
    create_custom_server()
    |> listen(3000)
}

fn show_home(
  _request: Request,
  _context: context,
  _services: services,
) -> Response {
  create_text_response(ok, "Home")
}
