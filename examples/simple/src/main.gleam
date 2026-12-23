//// main.gleam

import dream/servers/mist/server.{
  bind, listen, router, server, set_max_body_size,
}
import router.{create_router}

/// Start the simple application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let assert Ok(Nil) =
    server()
    |> router(create_router())
    |> bind("localhost")
    // Refuse a buffered request body over 1 MB
    |> set_max_body_size(1_000_000)
    |> listen(3000)
}
