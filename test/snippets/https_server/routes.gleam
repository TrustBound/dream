//// Doc comment example: dream/servers/mist/server.tls, the route table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}

fn index(_request, _context, _services) {
  text_response(ok, "Hello over HTTPS")
}

pub fn app_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}
