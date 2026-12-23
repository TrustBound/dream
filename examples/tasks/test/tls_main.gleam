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

import config.{load}
import context.{new}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services, tls,
}
import gleam/int.{to_string}
import gleam/io.{println}
import router.{create_router}
import services.{initialize}

pub fn main() {
  println("Loading configuration...")
  let assert Ok(config) = load()

  println("Initializing services...")
  let svc = initialize(config)

  println("Starting server on " <> config.host <> ":" <> to_string(config.port))

  let assert Ok(Nil) =
    server()
    |> context(new())
    |> services(svc)
    |> router(create_router())
    |> bind(config.host)
    |> tls(
      certfile: "build/test_tls/cert.pem",
      keyfile: "build/test_tls/key.pem",
    )
    |> listen(config.port)
}
