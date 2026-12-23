//// Starts the lists app on port 3000: `gleam run -m lists/main`. It needs
//// `DATABASE_URL`, and the schema of `priv/schema.sql`.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import lists/router.{create_router}
import lists/services.{initialize_services}

/// Start the lists application and listen for incoming requests.
///
/// ```gleam
/// import lists/main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let assert Ok(app_services) = initialize_services()
  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(app_services)
    |> router(create_router())
    |> bind("localhost")
    |> listen(3000)
}
