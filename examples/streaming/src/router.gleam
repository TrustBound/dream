//// router.gleam - Routes for streaming example
////
//// This router demonstrates both streaming and non-streaming HTTP client usage.

import controllers/stream_controller.{index, new, show}
import dream/context.{type EmptyContext}
import dream/http/request.{Get}
import dream/router.{type EmptyServices, type Router, route, router}

/// Create a router with streaming examples
///
/// ```gleam
/// import router.{create_router}
///
/// pub fn application_routes() {
///   create_router()
/// }
/// ```
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(method: Get, path: "/stream", controller: show, middleware: [])
  |> route(method: Get, path: "/fetch", controller: new, middleware: [])
}
