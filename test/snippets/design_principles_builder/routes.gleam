//// Design principles: the builder pattern, the route module.

import dream/http.{type Request, type Response, ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

fn show_home(_request: Request, _context, _services) -> Response {
  text_response(ok, "Home")
}

pub fn create_router() {
  router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
}
