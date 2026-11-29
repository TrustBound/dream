//// Doc comment example: dream/servers/mist/server.max_body_size, the route
//// table.

import dream/http.{bad_request, ok, text_response}
import dream/http/request.{type Request, Post, body_as_string}
import dream/router.{route, router}
import snippets/uploads/services.{type Services}

pub fn my_router() {
  router()
  |> route(method: Post, path: "/upload", controller: upload, middleware: [])
}

fn upload(request: Request, _context, services: Services) {
  case body_as_string(request) {
    Ok(body) -> text_response(ok, services.greeting <> " " <> body)
    Error(Nil) -> text_response(bad_request, "Request body is not text")
  }
}
