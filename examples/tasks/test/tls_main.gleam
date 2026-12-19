//// Starts the example over HTTPS, for the HTTP/2 run of the integration
//// tests. It is the same server as `main`, plus `tls()` with the test
//// certificate that `integration/run-scenarios.sh` writes.
//// Task App - Main entry point
////
//// Demonstrates Dream's clean architecture with:
//// - HTMX for dynamic UI
//// - Semantic, classless HTML
//// - Composable matcha templates
//// - Clean separation of concerns

import config
import context
import dream/servers/mist/server.{
  bind, context, listen, router, server, services, tls,
}
import gleam/int
import gleam/io
import router
import services

pub fn main() {
  io.println("Loading configuration...")
  let assert Ok(cfg) = config.load()

  io.println("Initializing services...")
  let svc = services.initialize(cfg)

  io.println(
    "Starting server on " <> cfg.host <> ":" <> int.to_string(cfg.port),
  )

  let assert Ok(Nil) =
    server()
    |> context(context.new())
    |> services(svc)
    |> router(router.create_router())
    |> bind(cfg.host)
    |> tls(
      certfile: "build/test_tls/cert.pem",
      keyfile: "build/test_tls/key.pem",
    )
    |> listen(cfg.port)
}
