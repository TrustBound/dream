//// Starts a test server on 127.0.0.1, for the tests that build their own
//// router.
////
//// The route tables live in the tests, so the server setup lives here: each
//// module then uses only one function named `router`.

import dream/context.{type EmptyContext}
import dream/router.{type EmptyServices, type Router}
import dream/servers/mist/server.{
  type ServerHandle, bind, listen_with_handle, router, server, services,
}
import gleam/otp/actor

/// Starts a server with `app_router` on 127.0.0.1 and `port`.
pub fn start_local_server(
  app_router: Router(EmptyContext, EmptyServices),
  port: Int,
) -> Result(ServerHandle, actor.StartError) {
  server()
  |> router(app_router)
  |> bind("127.0.0.1")
  |> listen_with_handle(port)
}

/// Starts a server with `app_router` and `app_services` on 127.0.0.1 and
/// `port`.
pub fn start_local_server_with_services(
  app_router: Router(EmptyContext, services),
  app_services: services,
  port: Int,
) -> Result(ServerHandle, actor.StartError) {
  server()
  |> services(app_services)
  |> router(app_router)
  |> bind("127.0.0.1")
  |> listen_with_handle(port)
}
