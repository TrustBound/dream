//// Streaming quick reference: Server Configuration
////
//// A server with a larger body limit for buffered routes, as shown in
//// docs/guides/streaming-quick-reference.md.

import dream/servers/mist/server.{bind, listen, max_body_size, router, server}
import snippets/large_bodies/routes.{create_router}

pub fn main() {
  create_server()
  |> listen(3000)
}

pub fn create_server() {
  server()
  |> router(create_router())
  // 100MB for buffered routes (default is 10MB)
  |> max_body_size(100_000_000)
  |> bind("localhost")
}
