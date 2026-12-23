//// Starts the example over HTTPS, for the HTTP/2 run of the integration
//// tests. It is the same server as `main`, plus `tls()` with the test
//// certificate that `integration/run-scenarios.sh` writes.

import dream/servers/mist/server.{bind, listen, router, server, services, tls}
import dream_mock_server/server.{start} as _
import gleam/io.{println}
import router.{create}
import services.{new}

pub fn main() {
  // Start mock server for proxy endpoint
  let assert Ok(_mock_server) = start(9876)

  // Initialize services (empty for now)
  let services_instance = new()

  // Create router
  let router_instance = create()

  println("Starting streaming capabilities server on port 3000...")

  let assert Ok(Nil) =
    server()
    |> services(services_instance)
    |> router(router_instance)
    |> bind("localhost")
    |> tls(
      certfile: "build/test_tls/cert.pem",
      keyfile: "build/test_tls/key.pem",
    )
    |> listen(3000)
}
