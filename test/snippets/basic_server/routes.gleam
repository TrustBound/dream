//// Doc comment example: dream/servers/mist/server.server, simple example, the
//// route table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

pub fn my_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  text_response(ok, "Hello from Dream")
}
