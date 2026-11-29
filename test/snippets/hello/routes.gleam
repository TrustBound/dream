//// README: A Quick Example, the route module.
////
//// The route table of the smallest useful Dream server.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

fn index(_request, _context, _services) {
  text_response(ok, "Hello, world!")
}

pub fn app_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}
