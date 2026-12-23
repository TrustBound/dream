//// main.gleam - Streaming example server
////
//// This example demonstrates how to use the Dream HTTP client
//// for both streaming and non-streaming requests.

import dream/servers/mist/server.{bind, listen, router, server}
import dream_mock_server/server.{start} as _
import router.{create_router}

/// Start the streaming application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  // Start mock server for HTTP client examples
  let assert Ok(_mock_server) = start(9876)

  // Start main example server
  let assert Ok(Nil) =
    server()
    |> router(create_router())
    |> bind("localhost")
    |> listen(3003)
}
