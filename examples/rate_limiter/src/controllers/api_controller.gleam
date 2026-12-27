//// API Controller
////
//// Simple controller demonstrating rate-limited endpoints.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_text_response}
import dream/http/status
import services.{type Services}
import views/api_view.{format_index, format_status, format_welcome}

/// Index action - simple API endpoint
///
/// ```gleam
/// import controllers/api_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  create_text_response(status.ok, format_index())
}

/// Status action - shows rate limit info
///
/// ```gleam
/// import controllers/api_controller.{status}
///
/// pub fn handle_request(request, context, services) {
///   status(request, context, services)
/// }
/// ```
pub fn status(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  create_text_response(status.ok, format_status())
}

/// Welcome action - public endpoint without rate limiting
///
/// ```gleam
/// import controllers/api_controller.{welcome}
///
/// pub fn handle_request(request, context, services) {
///   welcome(request, context, services)
/// }
/// ```
pub fn welcome(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  create_text_response(status.ok, format_welcome())
}
