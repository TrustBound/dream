//// Doc comment example: dream/servers/mist/server.stop, the route table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

pub fn test_router() {
  router()
  |> route(method: Get, path: "/test", controller: index, middleware: [])
}

fn index(_request, _context, _services) {
  text_response(ok, "test passed")
}
