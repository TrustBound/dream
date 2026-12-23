//// Responses controller
////
//// The response builders that are not text or JSON: a redirect, an empty
//// answer, and a file download with headers of its own.

import dream/context.{type EmptyContext}
import dream/http/api.{type Request, type Response}
import dream/http/header.{add_header}
import dream/http/response.{
  Response, create_binary_response, create_empty_response,
  create_redirect_response,
}
import dream/http/status.{moved_permanently, no_content, ok}
import dream/router.{type EmptyServices}

/// GET /old-home: the page moved to /
///
/// ```gleam
/// import controllers/responses_controller.{moved}
///
/// pub fn handle_request(request, context, services) {
///   moved(request, context, services)
/// }
/// ```
pub fn moved(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_redirect_response(moved_permanently, "/")
}

/// DELETE /sessions: nothing to send back
///
/// ```gleam
/// import controllers/responses_controller.{sign_out}
///
/// pub fn handle_request(request, context, services) {
///   sign_out(request, context, services)
/// }
/// ```
pub fn sign_out(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_empty_response(no_content)
}

/// GET /report.csv: bytes that the browser saves as a file
///
/// ```gleam
/// import controllers/responses_controller.{download_report}
///
/// pub fn handle_request(request, context, services) {
///   download_report(request, context, services)
/// }
/// ```
pub fn download_report(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  let csv = <<"id,name\n1,Ada\n2,Grace\n":utf8>>
  let response = create_binary_response(ok, csv, "text/csv")
  Response(
    ..response,
    headers: add_header(
      response.headers,
      "Content-Disposition",
      "attachment; filename=\"report.csv\"",
    ),
  )
}
