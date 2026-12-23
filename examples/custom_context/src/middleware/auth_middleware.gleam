//// auth_middleware.gleam
////
//// Authentication middleware that validates tokens and populates user context.

import context.{type AuthContext, type User, AuthContext, User}
import dream/http/header.{get_header}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{unauthorized}
import gleam/option.{type Option, None, Some}
import services.{type Services}

/// Identify the user before invoking the next handler.
///
/// ```gleam
/// import middleware/auth_middleware.{apply_auth_middleware}
///
/// pub fn process_request(request, context, services, next) {
///   apply_auth_middleware(request, context, services, next)
/// }
/// ```
pub fn apply_auth_middleware(
  request: Request,
  context: AuthContext,
  services: Services,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  case get_header(request.headers, "Authorization") {
    None ->
      create_text_response(
        unauthorized,
        "Unauthorized: Missing Authorization header",
      )
    Some(token) ->
      validate_and_authenticate(request, context, services, token, next)
  }
}

fn validate_and_authenticate(
  request: Request,
  context: AuthContext,
  services: Services,
  token: String,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  case validate_token(token) {
    None -> create_text_response(unauthorized, "Unauthorized: Invalid token")
    Some(user) -> {
      let updated_context =
        AuthContext(request_id: context.request_id, user: Some(user))
      next(request, updated_context, services)
    }
  }
}

fn validate_token(token: String) -> Option(User) {
  case token {
    "Bearer admin-token" ->
      Some(User(id: "1", email: "admin@example.com", role: "admin"))
    "Bearer user-token" ->
      Some(User(id: "2", email: "user@example.com", role: "user"))
    _ -> None
  }
}
