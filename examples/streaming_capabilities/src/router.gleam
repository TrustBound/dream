//// Routes for the streaming capabilities application.

import controllers/stream_controller.{apply_echo, download, proxy, upload}
import dream/context.{type EmptyContext}
import dream/http/request.{Get, Post}
import dream/router.{type Router, route, route_stream, router}
import middleware/transform_middleware.{
  apply_space_replacement, apply_uppercase_incoming,
}
import services.{type Services}

/// Register the streaming capabilities routes and their middleware in dispatch order.
///
/// ```gleam
/// import router.{create}
///
/// pub fn application_routes() {
///   create()
/// }
/// ```
pub fn create() -> Router(EmptyContext, Services) {
  router()
  // 1. Ingress Streaming (Uploads)
  // POST /upload - Streams data directly to "disk" (simulated)
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload,
    middleware: [],
  )
  // 2. Egress Streaming (Downloads)
  // GET /download - Streams generated data back to client
  |> route(method: Get, path: "/download", controller: download, middleware: [])
  // 3. Bi-Directional Streaming Middleware
  // POST /echo_transform - Uppercase IN -> Underscore OUT
  |> route_stream(
    method: Post,
    path: "/echo_transform",
    controller: apply_echo,
    middleware: [
      apply_uppercase_incoming,
      apply_space_replacement,
    ],
  )
  // 4. Proxy Streaming
  // GET /proxy - Streams from external API to client
  |> route(method: Get, path: "/proxy", controller: proxy, middleware: [])
}
