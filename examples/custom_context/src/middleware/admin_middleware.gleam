//// admin_middleware.gleam
////
//// Authorization middleware that ensures the user has admin role.
//// Expects auth_middleware to have already validated token and populated context.

import context.{type AuthContext, User}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{forbidden, unauthorized}
import gleam/option.{None, Some}
import services.{type Services}

/// Allow the request to proceed only for an administrator.
///
/// ```gleam
/// import middleware/admin_middleware.{apply_admin_middleware}
///
/// pub fn process_request(request, context, services, next) {
///   apply_admin_middleware(request, context, services, next)
/// }
/// ```
pub fn apply_admin_middleware(
  request: Request,
  context: AuthContext,
  services: Services,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  // Check user role from context (auth_middleware should have populated this)
  case context.user {
    None ->
      create_text_response(unauthorized, "Unauthorized: Not authenticated")
    Some(User(_id, _email, role)) ->
      authorize_role(role, request, context, services, next)
  }
}

fn authorize_role(
  role: String,
  request: Request,
  context: AuthContext,
  services: Services,
  next: fn(Request, AuthContext, Services) -> Response,
) -> Response {
  case role {
    "admin" -> next(request, context, services)
    _ ->
      create_text_response(
        forbidden,
        "Forbidden: Admin access required. Your role: " <> role,
      )
  }
}
