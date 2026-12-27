//// Multi-format example - demonstrating JSON, HTML, HTMX, CSV, and streaming responses

import context.{AppContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/io.{println}
import router.{create_router}
import services as app_services

/// Start the multi format application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  // Initialize services
  let app_services = app_services.initialize_services()

  // Start the server
  let assert Ok(Nil) =
    server()
    |> context(AppContext(request_id: ""))
    |> services(app_services)
    |> router(create_router())
    |> bind("localhost")
    |> listen(3000)

  println("Multi-format example server listening on http://localhost:3000")
  println("Try:")
  println("  /products/1       - HTML")
  println("  /products/1.json  - JSON")
  println("  /products/1.htmx  - HTMX partial")
  println("  /products/1.csv   - CSV")
  println("  /products.json    - JSON list")
  println("  /products.csv     - Streaming CSV")
}
