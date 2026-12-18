//// Doc comment example: dream/servers/mist/tls
////
//// A server that serves HTTPS, with HTTP/2 for clients that ask for it.

import dream/http.{ok, text_response}
import dream/http/request.{Get}
import dream/router.{route}
import dream/servers/mist/server.{listen_with_handle, router, server, tls}

fn index(_request, _context, _services) {
  text_response(ok, "Hello over HTTPS")
}

pub fn start(certfile: String, keyfile: String, port: Int) {
  server()
  |> router(
    router.router()
    |> route(method: Get, path: "/", controller: index, middleware: []),
  )
  |> tls(certfile:, keyfile:)
  |> listen_with_handle(port)
}
