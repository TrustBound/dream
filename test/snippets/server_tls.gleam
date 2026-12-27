//// Doc comment example: dream/servers/mist/tls
////
//// A server that serves HTTPS, with HTTP/2 for clients that ask for it.

import dream/http/api.{create_text_response, ok}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{router, server, start_with_handle, tls}

pub fn start(certfile: String, keyfile: String, port: Int) {
  server()
  |> router(
    router.router()
    |> route(method: Get, path: "/", controller: index, middleware: []),
  )
  |> tls(certfile:, keyfile:)
  |> start_with_handle(port)
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello over HTTPS")
}
