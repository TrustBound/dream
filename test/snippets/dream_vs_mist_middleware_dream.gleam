//// Dream vs raw Mist: authentication with Dream
////
//// The auth middleware runs only on the route that lists it, and it passes
//// the user to the controller in the context.

import dream/http/api.{
  type Request, type Response, create_text_response, created, ok, unauthorized,
}
import dream/http/header.{get_header}
import dream/http/request.{Get, Post}
import dream/router.{type Router, route}
import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/list.{key_find}
import gleam/option.{type Option, None, Some, to_result}
import gleam/result.{try}

pub type User {
  User(name: String)
}

pub type Context {
  Context(request_id: String, user: Option(User))
}

pub type Services {
  Services(users_by_token: List(#(String, User)))
}

pub fn auth_middleware(
  request: Request,
  context: Context,
  services: Services,
  next: fn(Request, Context, Services) -> Response,
) -> Response {
  case authenticate(request, services) {
    Ok(user) -> {
      let enriched_context = Context(..context, user: Some(user))
      next(request, enriched_context, services)
    }
    Error(Nil) -> create_text_response(unauthorized, "Unauthorized")
  }
}

pub fn show_home(
  _request: Request,
  _context: Context,
  _services: Services,
) -> Response {
  create_text_response(ok, "Welcome")
}

pub fn create_post(
  _request: Request,
  context: Context,
  _services: Services,
) -> Response {
  case context.user {
    Some(user) -> create_text_response(created, "Post created by " <> user.name)
    None -> create_text_response(unauthorized, "Unauthorized")
  }
}

pub fn create_router() -> Router(Context, Services) {
  router.router()
  // Public
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
  // Protected
  |> route(method: Post, path: "/posts", controller: create_post, middleware: [
    auth_middleware,
  ])
}

pub fn initialize_services() -> Services {
  Services(users_by_token: [#("Bearer secret-token", User(name: "Ada"))])
}

pub fn main() {
  let assert Ok(Nil) =
    server()
    |> context(Context(request_id: "", user: None))
    |> services(initialize_services())
    |> router(create_router())
    |> listen(3000)
}

fn authenticate(request: Request, services: Services) -> Result(User, Nil) {
  use token <- try(
    get_header(request.headers, "Authorization") |> to_result(Nil),
  )
  key_find(services.users_by_token, token)
}
