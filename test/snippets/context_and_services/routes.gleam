//// Doc comment example: dream/servers/mist/server.server, with context
//// and services, the route table.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{type Router, route, router}
import snippets/context_and_services/context.{type MyContext}
import snippets/context_and_services/services.{type Services}

pub fn my_router() -> Router(MyContext, Services) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
}

fn index(_request, _context: MyContext, services: Services) {
  text_response(ok, services.greeting)
}
