//// Database Example
////
//// This example demonstrates how to use the PostgreSQL service with Dream.
//// It shows how to:
//// - Start a PostgreSQL connection pool
//// - Create database tables
//// - Perform CRUD operations (Create, Read, Update, Delete)
//// - Use the service pattern for database connections

import context as database_context
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import router.{create_router}
import services.{initialize_services}

/// Start the database application and listen for incoming requests.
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
    |> context(database_context.context)
    |> services(initialize_services())
    |> router(create_router())
    |> bind("localhost")
    |> listen(3002)
}
