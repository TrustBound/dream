//// Authentication guide: middleware, routes and a controller
////
//// Shown in docs/guides/routing.md.

import dream/http/api.{
  type Request, type Response, bad_request, create_json_response,
  create_text_response, created, get_header, ok, unauthorized,
}
import dream/http/request.{
  Get, InvalidUtf8, MalformedBody, Post, ReadFailed, get_body_as_string,
}
import dream/router.{type Router, route, router}
import gleam/json.{object, string, to_string}
import gleam/list.{key_find}
import gleam/option.{None, Some}
import snippets/authentication_guide_context.{
  type AuthContext, type User, AuthContext,
}

pub type Services {
  Services(tokens: List(#(String, User)))
}

pub fn auth_middleware(
  request: Request,
  context: AuthContext,
  services: Services,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  case get_header(request.headers, "Authorization") {
    None -> create_text_response(unauthorized, "Missing Authorization header")
    Some(header) -> verify_token(request, context, services, header, next)
  }
}

pub fn create_router() -> Router(AuthContext, Services) {
  router()
  // Public route
  |> route(method: Get, path: "/", controller: public_index, middleware: [])
  // Protected routes
  |> route(method: Get, path: "/profile", controller: show_profile, middleware: [
    auth_middleware,
  ])
  |> route(method: Post, path: "/posts", controller: create_post, middleware: [
    auth_middleware,
  ])
}

pub fn show_profile(
  _request: Request,
  context: AuthContext,
  _services: Services,
) -> Response {
  case context.user {
    Some(user) -> create_json_response(ok, user_to_json(user))
    None -> create_text_response(unauthorized, "Authentication required")
  }
}

fn verify_token(
  request: Request,
  context: AuthContext,
  services: Services,
  header: String,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  case validate_token(services, header) {
    Error(Nil) -> create_text_response(unauthorized, "Invalid token")
    Ok(user) -> {
      // Enrich context with authenticated user
      let updated_context = AuthContext(..context, user: Some(user))
      next(request, updated_context, services)
    }
  }
}

// Replace with real validation logic (for example, JWT verification)
fn validate_token(services: Services, header: String) -> Result(User, Nil) {
  case header {
    "Bearer " <> token -> key_find(services.tokens, token)
    _ -> Error(Nil)
  }
}

fn public_index(
  _request: Request,
  _context: AuthContext,
  _services: Services,
) -> Response {
  create_text_response(ok, "Welcome")
}

fn create_post(
  request: Request,
  context: AuthContext,
  _services: Services,
) -> Response {
  case context.user, get_body_as_string(request) {
    Some(user), Ok(text) ->
      create_text_response(created, user.email <> " wrote: " <> text)
    Some(_user), Error(InvalidUtf8)
    | Some(_user), Error(ReadFailed(MalformedBody))
    -> create_text_response(bad_request, "Request body is not text")
    None, _ -> create_text_response(unauthorized, "Authentication required")
  }
}

fn user_to_json(user: User) -> String {
  object([
    #("id", string(user.id)),
    #("email", string(user.email)),
    #("role", string(user.role)),
  ])
  |> to_string
}
