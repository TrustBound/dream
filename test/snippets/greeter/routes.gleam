//// Doc comment example: dream/servers/mist/server.listen, the route table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import snippets/greeter/services.{type Services}

pub fn create_router() -> Router(context, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context, services: Services) {
  text_response(ok, services.greeting)
}
