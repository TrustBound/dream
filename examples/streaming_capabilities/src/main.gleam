//// Start the streaming capabilities server and connect its routes to the application services.

import dream/servers/mist/server.{bind, listen, router, server, services}
import dream_mock_server/server.{start} as _
import gleam/io.{println}
import router.{create}
import services.{new}

/// Start the streaming capabilities application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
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
    |> listen(3000)
}
