//// Architecture reference: the builder pattern, the route module.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices, type Router, route, router}

fn show_home(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  text_response(ok, "Home")
}

fn show_about(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  text_response(ok, "About")
}

// Router
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
  |> route(method: Get, path: "/about", controller: show_about, middleware: [])
}
