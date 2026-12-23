//// Starts the example over HTTPS, for the HTTP/2 run of the integration
//// tests. It is the same server as `main`, plus `tls()` with the test
//// certificate that `integration/run-scenarios.sh` writes.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{context, listen, router, server, services, tls}
import router.{create}
import services.{initialize}

/// Application entry point
///
/// Initializes services and starts the Dream server.
pub fn main() {
  let app_services = initialize()

  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(app_services)
    |> router(create())
    |> tls(
      certfile: "build/test_tls/cert.pem",
      keyfile: "build/test_tls/key.pem",
    )
    |> listen(8080)
}
