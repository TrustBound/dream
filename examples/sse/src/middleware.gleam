//// Apply origin and authorization checks to incoming requests.

import dream/context.{type EmptyContext}
import dream/http/header.{Header}
import dream/http/request.{type Request}
import dream/http/response.{type Response, Response}
import dream/http/status.{unauthorized}
import services.{type Services}

/// Add the cross-origin response headers for the event stream.
///
/// ```gleam
/// import middleware.{cors}
///
/// pub fn process_request(request, context, services, next) {
///   cors(request, context, services, next)
/// }
/// ```
pub fn cors(
  request: Request,
  context: EmptyContext,
  services: Services,
  next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  let response = next(request, context, services)
  Response(..response, headers: [
    Header("Access-Control-Allow-Origin", "*"),
    Header("Access-Control-Allow-Methods", "GET, POST, OPTIONS"),
    ..response.headers
  ])
}

/// Reject unauthorized requests before starting the stream.
///
/// ```gleam
/// import middleware.{authorize_request}
///
/// pub fn process_request(request, context, services, next) {
///   authorize_request(request, context, services, next)
/// }
/// ```
pub fn authorize_request(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
  _next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  response.create_text_response(unauthorized, "Unauthorized")
}

/// Attach the security headers to the response from the next handler.
///
/// ```gleam
/// import middleware.{add_security_headers}
///
/// pub fn process_request(request, context, services, next) {
///   add_security_headers(request, context, services, next)
/// }
/// ```
pub fn add_security_headers(
  request: Request,
  context: EmptyContext,
  services: Services,
  next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  let response = next(request, context, services)
  Response(..response, headers: [
    Header("X-Content-Type-Options", "nosniff"),
    Header("X-Frame-Options", "DENY"),
    ..response.headers
  ])
}
