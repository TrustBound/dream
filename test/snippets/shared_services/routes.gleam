//// Doc comment example: dream/servers/mist/server.services, the route
//// table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import snippets/shared_services/services.{type Services}

pub fn my_router() -> Router(context, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, services: Services) {
  text_response(ok, services.database.url)
}
