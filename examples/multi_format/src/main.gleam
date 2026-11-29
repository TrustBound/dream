//// Multi-format example - demonstrating JSON, HTML, HTMX, CSV, and streaming responses

import context.{AppContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/io
import routes.{create_router}
import services.{initialize_services}

pub fn main() {
  // Initialize services
  let app_services = initialize_services()

  // Start the server
  server()
  |> context(AppContext(request_id: ""))
  |> services(app_services)
  |> router(create_router())
  |> bind("localhost")
  |> listen(3000)

  io.println("Multi-format example server listening on http://localhost:3000")
  io.println("Try:")
  io.println("  /products/1       - HTML")
  io.println("  /products/1.json  - JSON")
  io.println("  /products/1.htmx  - HTMX partial")
  io.println("  /products/1.csv   - CSV")
  io.println("  /products.json    - JSON list")
  io.println("  /products.csv     - Streaming CSV")
}
