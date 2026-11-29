//// Routes for the TLS tests. GET /tls/hello answers with a greeting.

import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, text_response}
import dream/router.{route, router}

pub fn tls_router() {
  router()
  |> route(
    method: Get,
    path: "/tls/hello",
    controller: hello_controller,
    middleware: [],
  )
}

fn hello_controller(_request: Request, _context, _services) -> Response {
  text_response(200, "hello over tls")
}
