//// Routes for the certificate authority tests. GET /tls answers with a
//// greeting over TLS.

import dream/http/request.{Get}
import dream/http/response.{text_response}
import dream/router.{type Router, route, router}

/// The router that the TLS test server serves.
pub fn tls_router() -> Router(context, services) {
  router()
  |> route(method: Get, path: "/tls", controller: hello, middleware: [])
}

fn hello(_request, _context, _services) {
  text_response(200, "hello over tls")
}
