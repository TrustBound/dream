//// Cache controller
////
//// Answers PURGE, a method that is not in the HTTP standard. The router
//// matches it with Other("PURGE").

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices}

/// PURGE /cache
///
/// ```gleam
/// import controllers/cache_controller.{purge}
///
/// pub fn handle_request(request, context, services) {
///   purge(request, context, services)
/// }
/// ```
pub fn purge(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Cache purged")
}
