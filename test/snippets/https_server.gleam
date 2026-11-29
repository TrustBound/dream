//// Doc comment example: dream/servers/mist/server.tls, the entry point.
////
//// A server that serves HTTPS, with HTTP/2 for clients that ask for it.

import dream/servers/mist/server.{listen_with_handle, router, server, tls}
import snippets/https_server/routes.{app_router}

pub fn start(certfile: String, keyfile: String, port: Int) {
  server()
  |> router(app_router())
  |> tls(certfile:, keyfile:)
  |> listen_with_handle(port)
}
