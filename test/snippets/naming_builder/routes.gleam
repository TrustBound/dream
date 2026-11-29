//// Naming conventions: Configuration (Builder Pattern Exception), the route
//// module.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

pub fn app_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  text_response(ok, "Home")
}
