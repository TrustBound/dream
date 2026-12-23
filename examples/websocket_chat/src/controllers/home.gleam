//// Serve the chat room page.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_html_response}
import dream/http/status.{ok}
import services.{type Services}
import views/chat_view.{render_page}

/// Show the chat interface
///
/// Serves the HTML page for the WebSocket chat application.
///
/// ```gleam
/// import controllers/home.{show}
///
/// pub fn preview(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  create_html_response(ok, render_page())
}
