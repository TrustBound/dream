//// Design principles: implicit configuration, the route module.

import dream/http.{type Request, type Response, ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}
import snippets/design_principles_implicit/services.{type Services}

pub fn create_router() {
  router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
}

fn show_home(_request: Request, _context, _services: Services) -> Response {
  text_response(ok, "Home")
}
