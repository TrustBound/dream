//// Example for the doc comment of `dream/dream.create`: the builder that
//// most applications use instead, the route table.

import dream/http/request.{Get}
import dream/http/response.{text_response}
import dream/http/status
import dream/router.{route, router}

fn home(_request, _context, _services) {
  text_response(status.ok, "Home")
}

pub fn my_router() {
  router()
  |> route(method: Get, path: "/", controller: home, middleware: [])
}
