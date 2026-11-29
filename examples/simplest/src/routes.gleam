//// routes.gleam
////
//// The route table of the simplest possible Dream application.
//// One route, with an inline controller.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, text_response}
import dream/http/status
import dream/router.{type EmptyServices, route, router}

/// Inline controller - returns "Hello, World!"
fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  text_response(status.ok, "Hello, World!")
}

/// The app's routes
pub fn app_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}
