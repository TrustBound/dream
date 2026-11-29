//// Doc comment example: dream/servers/mist/server.bind, the route table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route, router}
import snippets/local_only/services.{type Services}

pub fn my_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, services: Services) {
  text_response(ok, services.greeting)
}
