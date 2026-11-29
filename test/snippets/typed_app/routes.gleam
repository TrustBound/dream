//// Example for the doc comment of the `dream/dream.Dream` type, the route table.

import dream/http/request.{Get}
import dream/http/response.{text_response}
import dream/http/status
import dream/router.{type Router, route, router}
import snippets/typed_app/context.{type MyContext}
import snippets/typed_app/services.{type Services}

fn home(_request, _context, _services) {
  text_response(status.ok, "Home")
}

pub fn my_router() -> Router(MyContext, Services) {
  router()
  |> route(method: Get, path: "/", controller: home, middleware: [])
}
