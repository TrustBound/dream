//// Architecture reference: the server, the route module.

import dream/http.{type Request, type Response, ok, text_response}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}

fn show_home(
  _request: Request,
  _context: context,
  _services: services,
) -> Response {
  text_response(ok, "Home")
}

pub fn create_router() -> Router(context, services) {
  router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
}
